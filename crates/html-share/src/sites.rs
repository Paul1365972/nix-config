use std::{
    io,
    path::{Component, Path, PathBuf},
    sync::atomic::{AtomicU64, Ordering},
};

use axum::extract::{Multipart, multipart::MultipartError};
use base64::{Engine, engine::general_purpose::URL_SAFE_NO_PAD};
use rustix::fs::{CWD, RenameFlags, renameat_with};
use sha2::{Digest, Sha256};
use tokio::{fs, io::AsyncWriteExt};

const SLUG_LEN: usize = 26;

pub struct Sites {
    root: PathBuf,
    staging: PathBuf,
    uploads: AtomicU64,
}

pub struct Site {
    pub slug: String,
    pub key: String,
}

#[derive(Debug, thiserror::Error)]
pub enum Error {
    #[error("Unknown site, or missing/invalid key.")]
    NotFound,
    #[error("Invalid site path \"{0}\": use a non-empty relative path without . or .. segments.")]
    InvalidPath(String),
    #[error(transparent)]
    Multipart(#[from] MultipartError),
    #[error("Server storage error: {0}")]
    Storage(#[from] io::Error),
}

impl Sites {
    pub async fn open(state_dir: &Path) -> io::Result<Sites> {
        let staging = state_dir.join("staging");
        if fs::try_exists(&staging).await? {
            fs::remove_dir_all(&staging).await?;
        }
        fs::create_dir(&staging).await?;
        let root = state_dir.join("sites");
        fs::create_dir_all(&root).await?;
        Ok(Sites {
            root,
            staging,
            uploads: AtomicU64::new(0),
        })
    }

    pub async fn create(&self) -> io::Result<Site> {
        let mut secret = [0; 32];
        getrandom::fill(&mut secret)?;
        let key = URL_SAFE_NO_PAD.encode(secret);
        let slug = site_slug(&key);
        fs::create_dir(self.root.join(&slug)).await?;
        Ok(Site { slug, key })
    }

    pub async fn replace(
        &self,
        slug: &str,
        key: &str,
        mut files: Multipart,
    ) -> Result<Vec<String>, Error> {
        if slug != site_slug(key) {
            return Err(Error::NotFound);
        }
        let site = self.root.join(slug);
        if !fs::try_exists(&site).await? {
            return Err(Error::NotFound);
        }
        let staging = self
            .staging
            .join(self.uploads.fetch_add(1, Ordering::Relaxed).to_string());
        fs::create_dir(&staging).await?;
        let replaced: Result<Vec<String>, Error> = async {
            let paths = write(&staging, &mut files).await?;
            renameat_with(CWD, &staging, CWD, &site, RenameFlags::EXCHANGE)
                .map_err(io::Error::from)?;
            Ok(paths)
        }
        .await;
        fs::remove_dir_all(&staging).await?;
        replaced
    }
}

fn site_slug(key: &str) -> String {
    let mut slug = URL_SAFE_NO_PAD.encode(Sha256::digest(key));
    slug.truncate(SLUG_LEN);
    slug
}

async fn write(dir: &Path, files: &mut Multipart) -> Result<Vec<String>, Error> {
    let mut paths = Vec::new();
    while let Some(mut field) = files.next_field().await? {
        let name = field.name().unwrap_or_default().to_owned();
        if !is_site_path(&name) {
            return Err(Error::InvalidPath(name));
        }
        let path = dir.join(&name);
        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent).await?;
        }
        let mut file = fs::File::create(&path).await?;
        while let Some(chunk) = field.chunk().await? {
            file.write_all(&chunk).await?;
        }
        file.flush().await?;
        paths.push(name);
    }
    Ok(paths)
}

fn is_site_path(name: &str) -> bool {
    !name.is_empty()
        && Path::new(name)
            .components()
            .all(|part| matches!(part, Component::Normal(_)))
}
