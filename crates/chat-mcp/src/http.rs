use std::sync::Arc;

use anyhow::{Context, Result};
use axum::{Router, http::Uri, routing::get};
use rmcp::transport::streamable_http_server::{
    StreamableHttpServerConfig, StreamableHttpService, session::local::LocalSessionManager,
};

use crate::{Config, media, tools::ChatTools};

pub async fn serve(config: Config) -> Result<()> {
    let public_host = config
        .public_url
        .parse::<Uri>()
        .ok()
        .and_then(|url| url.host().map(str::to_owned))
        .with_context(|| format!("{} has no host", config.public_url))?;
    let public_origin = format!("{}:*", config.public_url);
    let config = Arc::new(config);
    let tools = ChatTools::new(config.clone());
    let mcp = StreamableHttpService::new(
        move || Ok(tools.clone()),
        Arc::new(LocalSessionManager::default()),
        StreamableHttpServerConfig::default()
            .with_legacy_session_mode(false)
            .with_json_response(true)
            .with_allowed_hosts([public_host.as_str(), "localhost", "127.0.0.1", "::1"])
            .with_allowed_origins([
                public_origin.as_str(),
                "http://localhost:*",
                "http://127.0.0.1:*",
                "http://[::1]:*",
            ]),
    );
    let router = Router::new()
        .route_service("/mcp", mcp)
        .route("/media/{media_id}", get(media::download))
        .route("/media/{media_id}/{filename}", get(media::download))
        .with_state(config.clone());

    let listener = tokio::net::TcpListener::bind(config.listen)
        .await
        .with_context(|| format!("listening on {}", config.listen))?;
    tracing::info!(listen = %config.listen, public_url = %config.public_url, "serving");
    axum::serve(listener, router).await.context("serving HTTP")
}
