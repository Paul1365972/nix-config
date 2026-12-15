use std::{io::ErrorKind, path::PathBuf, sync::Arc};

use axum::{
    body::Body,
    extract::{Path, State},
    http::{
        StatusCode,
        header::{
            CONTENT_DISPOSITION, CONTENT_LENGTH, CONTENT_SECURITY_POLICY, CONTENT_TYPE,
            X_CONTENT_TYPE_OPTIONS,
        },
    },
    response::{IntoResponse, Response},
};
use percent_encoding::{AsciiSet, NON_ALPHANUMERIC, utf8_percent_encode};
use serde::{Deserialize, Serialize};
use tokio::fs::File;
use tokio_util::io::ReaderStream;

use crate::{Config, db, error::Error};

const STORED_MEDIA: &str = "
SELECT media_type, upload_name FROM local_media_repository
WHERE media_id = $1 AND quarantined_by IS NULL";

const UNRESERVED: &AsciiSet = &NON_ALPHANUMERIC
    .remove(b'-')
    .remove(b'.')
    .remove(b'_')
    .remove(b'~');

const SCRIPTLESS_IMAGE_SUBTYPES: [&str; 6] = ["jpeg", "png", "apng", "gif", "webp", "avif"];

#[derive(Serialize)]
pub struct Media {
    #[serde(skip)]
    pub id: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub filename: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub mime_type: Option<String>,
    pub size_bytes: i64,
    pub download_url: String,
}

#[derive(Deserialize)]
pub struct Download {
    media_id: String,
    filename: Option<String>,
}

pub fn download_url(config: &Config, media_id: &str, filename: Option<&str>) -> String {
    let mut url = format!("{}/media/{media_id}", config.public_url);
    if let Some(filename) = filename {
        url += &format!("/{}", utf8_percent_encode(filename, UNRESERVED));
    }
    url
}

fn is_shown_in_browser(mime_type: &str) -> bool {
    let essence = mime_type.split(';').next().unwrap_or_default().trim();
    match essence.to_ascii_lowercase().split_once('/') {
        Some(("audio" | "video", _)) => true,
        Some(("image", subtype)) => SCRIPTLESS_IMAGE_SUBTYPES.contains(&subtype),
        _ => false,
    }
}

pub fn stored_path(config: &Config, media_id: &str) -> Result<PathBuf, Error> {
    let is_plain = media_id
        .bytes()
        .all(|byte| byte.is_ascii_alphanumeric() || byte == b'_' || byte == b'-');
    if !is_plain || media_id.len() <= 4 {
        return Err(Error::Invalid(format!("no media {media_id}")));
    }
    Ok(config
        .media_store
        .join("local_content")
        .join(&media_id[..2])
        .join(&media_id[2..4])
        .join(&media_id[4..]))
}

pub async fn download(
    State(config): State<Arc<Config>>,
    Path(download): Path<Download>,
) -> Result<Response, Error> {
    let path = stored_path(&config, &download.media_id)?;
    let synapse = db::synapse(&config).await?;
    let Some(stored) = synapse
        .query_opt(STORED_MEDIA, &[&download.media_id])
        .await?
    else {
        return Ok(StatusCode::NOT_FOUND.into_response());
    };
    let file = match File::open(path).await {
        Ok(file) => file,
        Err(error) if error.kind() == ErrorKind::NotFound => {
            return Ok(StatusCode::NOT_FOUND.into_response());
        }
        Err(error) => return Err(error.into()),
    };

    let mime_type = stored
        .try_get::<_, Option<String>>("media_type")?
        .unwrap_or_else(|| "application/octet-stream".to_owned());
    let mut disposition = if is_shown_in_browser(&mime_type) {
        "inline".to_owned()
    } else {
        "attachment".to_owned()
    };
    let upload_name: Option<String> = stored.try_get("upload_name")?;
    if let Some(filename) = download.filename.or(upload_name) {
        disposition += &format!(
            "; filename*=UTF-8''{}",
            utf8_percent_encode(&filename, UNRESERVED)
        );
    }
    Ok((
        [
            (CONTENT_TYPE, mime_type),
            (CONTENT_LENGTH, file.metadata().await?.len().to_string()),
            (CONTENT_DISPOSITION, disposition),
            (CONTENT_SECURITY_POLICY, "sandbox".to_owned()),
            (X_CONTENT_TYPE_OPTIONS, "nosniff".to_owned()),
        ],
        Body::from_stream(ReaderStream::new(file)),
    )
        .into_response())
}
