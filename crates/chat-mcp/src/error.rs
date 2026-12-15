use std::error::Error as _;

use axum::{
    http::StatusCode,
    response::{IntoResponse, Response},
};
use rmcp::model::{ContentBlock, IntoContents};

#[derive(Debug, thiserror::Error)]
pub enum Error {
    #[error("{0}")]
    Invalid(String),
    #[error("database: {}", with_cause(.0))]
    Database(#[from] tokio_postgres::Error),
    #[error("media store: {0}")]
    MediaStore(#[from] std::io::Error),
    #[error("encoding the result: {0}")]
    Encoding(#[from] serde_json::Error),
}

fn with_cause(error: &tokio_postgres::Error) -> String {
    match error.source() {
        Some(cause) => format!("{error}: {cause}"),
        None => error.to_string(),
    }
}

impl IntoContents for Error {
    fn into_contents(self) -> Vec<ContentBlock> {
        vec![ContentBlock::text(self.to_string())]
    }
}

impl IntoResponse for Error {
    fn into_response(self) -> Response {
        match self {
            Error::Invalid(reason) => (StatusCode::NOT_FOUND, reason).into_response(),
            error => {
                tracing::error!(%error, "media download failed");
                StatusCode::INTERNAL_SERVER_ERROR.into_response()
            }
        }
    }
}
