use std::sync::Arc;

use rmcp::{ServerHandler, tool, tool_handler, tool_router};

use crate::sites::{Error, Sites};

#[derive(Clone)]
pub struct SiteTools {
    sites: Arc<Sites>,
    site_url: String,
}

#[tool_router]
impl SiteTools {
    pub fn new(sites: Arc<Sites>, site_url: String) -> SiteTools {
        SiteTools { sites, site_url }
    }

    #[tool(
        description = "Create an empty site; returns its public URL, upload key, and curl upload command.",
        annotations(
            title = "Create public site",
            read_only_hint = false,
            destructive_hint = false,
            open_world_hint = true
        )
    )]
    async fn create_site(&self) -> Result<String, String> {
        let site = self.sites.create().await.map_err(|error| {
            tracing::error!(%error, "creating a site failed");
            Error::from(error).to_string()
        })?;
        let url = format!("{}/{}/", self.site_url, site.slug);
        let key = site.key;
        Ok(format!(
            "URL: {url}\n\
             Key: {key} (never shown again; without it the site cannot be changed)\n\
             \n\
             Upload from anywhere (max 100 MB total; Windows PowerShell: curl.exe):\n\
             curl --fail-with-body -X PUT -H \"Authorization: Bearer {key}\" -F \"index.html=@<local-file>\" {url}\n\
             \n\
             One -F \"<site-path>=@<local-file>\" per file (local name may differ); the URL serves index.html.\n\
             Each PUT replaces the entire site (no files clears it)."
        ))
    }
}

#[tool_handler(
    name = "html-share",
    instructions = "Share static pages (HTML, assets, downloads) via a public html.paul.moe link."
)]
impl ServerHandler for SiteTools {}
