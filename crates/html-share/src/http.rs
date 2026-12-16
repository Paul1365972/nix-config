use std::sync::Arc;

use anyhow::{Context, Result};
use axum::{
    Router,
    extract::{DefaultBodyLimit, Multipart, Path, State},
    http::{HeaderMap, StatusCode, header::AUTHORIZATION},
    response::{IntoResponse, Response},
    routing::put,
};
use rmcp::transport::streamable_http_server::{
    StreamableHttpServerConfig, StreamableHttpService, session::local::LocalSessionManager,
};

use crate::{
    Config,
    mcp::SiteTools,
    sites::{Error, Sites},
};

const UPLOAD_LIMIT_BYTES: usize = 100 * 1024 * 1024;

pub async fn serve(config: Config) -> Result<()> {
    let sites = Sites::open(&config.state_dir)
        .await
        .with_context(|| format!("opening {}", config.state_dir.display()))?;
    let sites = Arc::new(sites);
    let tools = SiteTools::new(sites.clone(), config.site_url);
    let mcp = StreamableHttpService::new(
        move || Ok(tools.clone()),
        Arc::new(LocalSessionManager::default()),
        StreamableHttpServerConfig::default()
            .with_legacy_session_mode(false)
            .with_json_response(true)
            .with_allowed_hosts([config.mcp_host.as_str(), "localhost", "127.0.0.1", "::1"])
            .enforce_origin_validation(),
    );
    let router = Router::new()
        .route_service("/mcp", mcp)
        .route(
            "/{slug}/",
            put(upload).layer(DefaultBodyLimit::max(UPLOAD_LIMIT_BYTES)),
        )
        .with_state(sites);

    let listener = tokio::net::TcpListener::bind(config.listen)
        .await
        .with_context(|| format!("listening on {}", config.listen))?;
    tracing::info!(listen = %config.listen, "serving");
    axum::serve(listener, router).await.context("serving HTTP")
}

async fn upload(
    State(sites): State<Arc<Sites>>,
    Path(slug): Path<String>,
    headers: HeaderMap,
    files: Multipart,
) -> Result<String, Error> {
    let key = headers
        .get(AUTHORIZATION)
        .and_then(|value| value.to_str().ok())
        .and_then(|value| value.strip_prefix("Bearer "))
        .ok_or(Error::NotFound)?;
    let paths = sites.replace(&slug, key, files).await?;
    Ok(if paths.is_empty() {
        "Site cleared.\n".to_owned()
    } else {
        format!("Stored:\n{}\n", paths.join("\n"))
    })
}

impl IntoResponse for Error {
    fn into_response(self) -> Response {
        let status = match &self {
            Error::NotFound => StatusCode::NOT_FOUND,
            Error::InvalidPath(_) => StatusCode::BAD_REQUEST,
            Error::Multipart(error) => error.status(),
            Error::Storage(error) => {
                tracing::error!(%error, "upload failed");
                StatusCode::INTERNAL_SERVER_ERROR
            }
        };
        (status, format!("{self}\n")).into_response()
    }
}
