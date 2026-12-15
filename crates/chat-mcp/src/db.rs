use tokio_postgres::{Client, Error, NoTls};

use crate::Config;

pub async fn synapse(config: &Config) -> Result<Client, Error> {
    let (client, connection) = config.synapse_database.connect(NoTls).await?;
    tokio::spawn(async move {
        if let Err(error) = connection.await {
            tracing::warn!(%error, "the postgres connection broke");
        }
    });
    Ok(client)
}
