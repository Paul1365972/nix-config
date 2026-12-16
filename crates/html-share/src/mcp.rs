use std::sync::Arc;

use rmcp::{ServerHandler, tool, tool_handler, tool_router};

use crate::sites::Sites;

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
        description = "Create an empty site at a new public, unguessable link and get the curl command that uploads to it. Each upload replaces all files of the site: pass one -F \"<path in the site>=@<local file>\" per file, such as -F \"index.html=@report.html\" -F \"img/chart.png=@out/chart.png\". The link serves index.html. Rerun the command to update the site. An upload takes up to 100 MB. In Windows PowerShell, call curl.exe.",
        annotations(
            title = "Create site",
            read_only_hint = false,
            destructive_hint = false,
            open_world_hint = true
        )
    )]
    async fn create_site(&self) -> Result<String, String> {
        let site = self.sites.create().await.map_err(|error| {
            tracing::error!(%error, "creating a site failed");
            format!("creating the site failed: {error}")
        })?;
        let url = format!("{}/{}/", self.site_url, site.slug);
        Ok(format!(
            "Site: {url}\nUpload: curl --fail-with-body -X PUT -H \"Authorization: Bearer {}\" -F \"index.html=@index.html\" {url}",
            site.key
        ))
    }
}

#[tool_handler(
    name = "html-share",
    instructions = "Publishes static pages, such as an HTML file with its scripts, styles and images, at public links nobody can guess."
)]
impl ServerHandler for SiteTools {}
