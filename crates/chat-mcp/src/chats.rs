use serde::Serialize;

use crate::{Config, db, error::Error, messages::format_time};

const CHATS: &str = "
SELECT joined.room_id, chat.name, members.joined_members, latest.origin_server_ts,
       EXISTS (
           SELECT 1
           FROM current_state_events child
           JOIN room_stats_state space ON space.room_id = child.room_id
           WHERE child.type = 'm.space.child'
             AND child.state_key = joined.room_id
             AND space.room_type = 'm.space'
             AND space.name = 'WhatsApp Archive'
       ) AS archive
FROM local_current_membership joined
LEFT JOIN room_stats_state room ON room.room_id = joined.room_id
LEFT JOIN room_stats_current members ON members.room_id = joined.room_id
CROSS JOIN LATERAL (
    SELECT coalesce(room.name, string_agg(coalesce(profile.displayname, other.user_id), ', ')) AS name
    FROM local_current_membership other
    LEFT JOIN profiles profile ON profile.full_user_id = other.user_id
    WHERE other.room_id = joined.room_id AND other.membership = 'join'
      AND other.user_id <> joined.user_id
) chat
LEFT JOIN LATERAL (
    SELECT e.origin_server_ts FROM events e
    WHERE e.room_id = joined.room_id
      AND e.type IN ('m.room.message', 'm.sticker')
      AND NOT e.outlier
      AND NOT EXISTS (SELECT 1 FROM redactions r WHERE r.redacts = e.event_id)
      AND NOT EXISTS (
          SELECT 1 FROM event_relations rel
          WHERE rel.event_id = e.event_id AND rel.relation_type = 'm.replace'
      )
    ORDER BY e.origin_server_ts DESC
    LIMIT 1
) latest ON true
WHERE joined.user_id = $1 AND joined.membership = 'join'
  AND room.room_type IS DISTINCT FROM 'm.space'
  AND ($2::text IS NULL OR strpos(lower(chat.name), lower($2)) > 0)
ORDER BY latest.origin_server_ts DESC NULLS LAST, joined.room_id
LIMIT $3";

#[derive(Serialize)]
pub struct Chat {
    chat_id: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    name: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    members: Option<i32>,
    #[serde(skip_serializing_if = "Option::is_none")]
    last_message_at: Option<String>,
    #[serde(skip_serializing_if = "std::ops::Not::not")]
    archive: bool,
}

pub async fn list(config: &Config, name: Option<&str>, limit: i64) -> Result<Vec<Chat>, Error> {
    let synapse = db::synapse(config).await?;
    let rows = synapse
        .query(CHATS, &[&config.user.mxid, &name, &limit])
        .await?;
    rows.iter()
        .map(|row| {
            Ok(Chat {
                chat_id: row.try_get("room_id")?,
                name: row.try_get("name")?,
                members: row.try_get("joined_members")?,
                last_message_at: row
                    .try_get::<_, Option<i64>>("origin_server_ts")?
                    .map(format_time),
                archive: row.try_get("archive")?,
            })
        })
        .collect()
}
