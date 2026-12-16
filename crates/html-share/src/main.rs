mod http;
mod mcp;
mod sites;

use std::{net::SocketAddr, path::PathBuf, process::ExitCode};

use clap::Parser;

#[derive(Parser)]
#[command(
    version,
    about = "Static sites at unguessable links, created over MCP and uploaded with curl"
)]
pub struct Config {
    #[arg(long)]
    listen: SocketAddr,
    #[arg(long)]
    mcp_host: String,
    #[arg(long)]
    site_url: String,
    #[arg(long)]
    state_dir: PathBuf,
}

#[tokio::main]
async fn main() -> ExitCode {
    tracing_subscriber::fmt()
        .with_writer(std::io::stdout)
        .with_ansi(false)
        .with_env_filter(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "info,rmcp=warn".into()),
        )
        .init();

    match http::serve(Config::parse()).await {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("html-share: {error:#}");
            ExitCode::FAILURE
        }
    }
}
