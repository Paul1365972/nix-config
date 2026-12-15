mod chats;
mod db;
mod error;
mod http;
mod media;
mod messages;
mod tools;

use std::{net::SocketAddr, path::PathBuf, process::ExitCode};

use anyhow::{Context, Result};
use clap::Parser;

#[derive(Parser)]
#[command(
    version,
    about = "Read-only MCP server over the chats one Matrix user has joined on a Synapse homeserver"
)]
pub struct Config {
    #[arg(long)]
    listen: SocketAddr,
    #[arg(long)]
    public_url: String,
    #[arg(long, value_parser = parse_user_id)]
    user: UserId,
    #[arg(long)]
    media_store: PathBuf,
    #[arg(long)]
    synapse_database: tokio_postgres::Config,
}

#[derive(Clone)]
pub struct UserId {
    pub mxid: String,
    pub server_name: String,
}

fn parse_user_id(mxid: &str) -> Result<UserId> {
    let (_, server_name) = mxid
        .strip_prefix('@')
        .and_then(|rest| rest.split_once(':'))
        .context("expected a Matrix user ID such as @name:example.org")?;
    Ok(UserId {
        mxid: mxid.to_owned(),
        server_name: server_name.to_owned(),
    })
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
            eprintln!("chat-mcp: {error:#}");
            ExitCode::FAILURE
        }
    }
}
