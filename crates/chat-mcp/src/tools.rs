use std::sync::Arc;

use base64::{Engine, engine::general_purpose::STANDARD};
use rmcp::{
    ServerHandler,
    handler::server::wrapper::Parameters,
    model::{CallToolResult, ContentBlock},
    schemars::{self, JsonSchema, Schema},
    tool, tool_handler, tool_router,
};
use serde::{Deserialize, Serialize};
use serde_json::Value;

use crate::{
    Config, chats,
    error::Error,
    media,
    messages::{Filter, Kind, Message, Reader},
};

const DEFAULT_LIMIT: usize = 50;
const MAX_LIMIT: usize = 200;
const INLINE_IMAGE_LIMIT_BYTES: i64 = 3 * 1024 * 1024;
const INLINE_IMAGE_TYPES: [&str; 4] = ["image/jpeg", "image/png", "image/gif", "image/webp"];

#[derive(Clone)]
pub struct ChatTools {
    config: Arc<Config>,
}

#[derive(Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
#[schemars(transform = plain_optionals)]
pub struct ListChatsParams {
    /// Only chats whose name contains this text.
    name: Option<String>,
    /// 1 to 200, default 50.
    limit: Option<usize>,
}

#[derive(Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
#[schemars(transform = plain_optionals)]
pub struct ReadMessagesParams {
    /// A chat_id from list_chats.
    /// Leave out to read across all chats.
    chat_id: Option<String>,
    /// Full-text search: whole words, "quoted phrases", `or`, and `-word` to exclude.
    query: Option<String>,
    /// Keep only messages with an attachment: `media` for any kind, or one kind.
    #[serde(default)]
    kind: Kind,
    /// Only messages before this event_id or time.
    /// Times look like 2026-03-01 or 2026-03-01T18:30, in the server's local time unless they carry an offset.
    before: Option<String>,
    /// Only messages after this event_id or from this time on.
    /// With `after` alone the page starts at the oldest match.
    after: Option<String>,
    /// Center the page on this message.
    /// Excludes `before` and `after`.
    around_event_id: Option<String>,
    /// 1 to 200, default 50.
    limit: Option<usize>,
}

#[derive(Deserialize, JsonSchema)]
#[serde(deny_unknown_fields)]
pub struct ViewImageParams {
    /// The event_id of a message whose kind is `image`.
    event_id: String,
}

// Vendors differ in how well their function calling copes with nullable type
// unions; optional parameters are left out instead.
fn plain_optionals(schema: &mut Schema) {
    let properties = schema.get_mut("properties").and_then(Value::as_object_mut);
    for property in properties
        .into_iter()
        .flatten()
        .map(|(_, property)| property)
    {
        if let Some(Value::Array(types)) = property.get("type")
            && let [named, Value::String(null)] = types.as_slice()
            && null == "null"
        {
            property["type"] = named.clone();
        }
    }
}

#[derive(Serialize)]
struct ChatPage {
    chats: Vec<chats::Chat>,
    has_more: bool,
}

#[derive(Serialize)]
struct MessagePage {
    messages: Vec<Message>,
    #[serde(skip_serializing_if = "Option::is_none")]
    has_older: Option<bool>,
    #[serde(skip_serializing_if = "Option::is_none")]
    has_newer: Option<bool>,
}

#[tool_router]
impl ChatTools {
    pub fn new(config: Arc<Config>) -> ChatTools {
        ChatTools { config }
    }

    #[tool(
        description = "List the chats the user is in, most recently active first, with their chat_id, name, member count, last message time, and archive: true for imported backup rooms.",
        annotations(title = "List chats", read_only_hint = true, open_world_hint = false)
    )]
    async fn list_chats(
        &self,
        Parameters(params): Parameters<ListChatsParams>,
    ) -> Result<String, Error> {
        logged("list_chats", async {
            let limit = page_limit(params.limit)?;
            let mut chats =
                chats::list(&self.config, params.name.as_deref(), limit as i64 + 1).await?;
            let has_more = chats.len() > limit;
            chats.truncate(limit);
            Ok(serde_json::to_string(&ChatPage { chats, has_more })?)
        })
        .await
    }

    #[tool(
        description = "Read messages from one chat or, without chat_id, from all chats. Returns the newest messages, oldest first within the page. To page back while has_older is true, pass the first message's event_id as `before`; `after` pages forward the same way. `query` searches the text, `kind` keeps only attachments, `around_event_id` shows a search hit in its context. Edits are applied. `from_me` marks the user's own messages and is left out for everyone else's. A message with an attachment has `media` with a download_url for the original file.",
        annotations(
            title = "Read messages",
            read_only_hint = true,
            open_world_hint = false
        )
    )]
    async fn read_messages(
        &self,
        Parameters(params): Parameters<ReadMessagesParams>,
    ) -> Result<String, Error> {
        logged("read_messages", self.message_page(&params)).await
    }

    #[tool(
        description = "Show the original image of a message. Works for JPEG, PNG, GIF and WebP up to 3 MiB; fetch anything else from the message's download_url.",
        annotations(title = "View image", read_only_hint = true, open_world_hint = false)
    )]
    async fn view_image(
        &self,
        Parameters(params): Parameters<ViewImageParams>,
    ) -> Result<CallToolResult, Error> {
        logged("view_image", async {
            let reader = Reader::open(&self.config).await?;
            let message = reader.message(&params.event_id).await?;
            let invalid = |reason: &str| Error::Invalid(format!("{} {reason}", params.event_id));
            let image = message
                .media
                .as_ref()
                .ok_or_else(|| invalid("has no attachment"))?;
            let mime_type = image
                .mime_type
                .as_deref()
                .filter(|mime_type| INLINE_IMAGE_TYPES.contains(mime_type))
                .ok_or_else(|| invalid("is no JPEG, PNG, GIF or WebP; use its download_url"))?;
            if image.size_bytes > INLINE_IMAGE_LIMIT_BYTES {
                return Err(invalid("is larger than 3 MiB; use its download_url"));
            }
            let bytes = tokio::fs::read(media::stored_path(&self.config, &image.id)?).await?;
            Ok(CallToolResult::success(vec![
                ContentBlock::image(STANDARD.encode(bytes), mime_type),
                ContentBlock::text(serde_json::to_string(&message)?),
            ]))
        })
        .await
    }

    async fn message_page(&self, params: &ReadMessagesParams) -> Result<String, Error> {
        let limit = page_limit(params.limit)?;
        let reader = Reader::open(&self.config).await?;
        if let Some(chat_id) = &params.chat_id {
            reader.require_chat(chat_id).await?;
        }
        let mut filter = Filter {
            chat_id: params.chat_id.as_deref(),
            query: params.query.as_deref(),
            kind: params.kind,
            ..Filter::default()
        };
        let page = match (&params.around_event_id, &params.before, &params.after) {
            (Some(event_id), None, None) => {
                let anchor = reader.message(event_id).await?;
                filter.chat_id = Some(&anchor.room_id);
                filter.before = Some(anchor.position);
                let (mut messages, has_older) = reader.page(&filter, true, limit / 2).await?;
                filter.before = None;
                filter.after = Some(anchor.position.predecessor());
                let (newer, has_newer) = reader.page(&filter, false, limit - limit / 2).await?;
                messages.extend(newer);
                MessagePage {
                    messages,
                    has_older: Some(has_older),
                    has_newer: Some(has_newer),
                }
            }
            (Some(_), _, _) => {
                return Err(Error::Invalid(
                    "around_event_id excludes before and after".to_owned(),
                ));
            }
            (None, before, after) => {
                if let Some(before) = before {
                    filter.before = Some(reader.position(before).await?);
                }
                if let Some(after) = after {
                    filter.after = Some(reader.position(after).await?);
                }
                let newest_first = before.is_some() || after.is_none();
                let (messages, has_more) = reader.page(&filter, newest_first, limit).await?;
                MessagePage {
                    messages,
                    has_older: newest_first.then_some(has_more),
                    has_newer: (!newest_first).then_some(has_more),
                }
            }
        };
        Ok(serde_json::to_string(&page)?)
    }
}

#[tool_handler(
    name = "chat-mcp",
    instructions = "The user's WhatsApp and Signal chats, read-only, as bridged into their Matrix homeserver. Start with list_chats to find a chat_id, or search every chat with read_messages and a query."
)]
impl ServerHandler for ChatTools {}

fn page_limit(limit: Option<usize>) -> Result<usize, Error> {
    match limit.unwrap_or(DEFAULT_LIMIT) {
        limit @ 1..=MAX_LIMIT => Ok(limit),
        limit => Err(Error::Invalid(format!(
            "limit must be between 1 and {MAX_LIMIT}, not {limit}"
        ))),
    }
}

async fn logged<T>(
    tool: &'static str,
    work: impl Future<Output = Result<T, Error>>,
) -> Result<T, Error> {
    work.await
        .inspect_err(|error| tracing::warn!(tool, %error, "tool call failed"))
}
