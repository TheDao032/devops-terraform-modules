locals {
  dir_pages = var.pages_dir == null ? {} : {
    for f in fileset(var.pages_dir, "*.html") :
    "/${trimsuffix(f, ".html")}" => file("${var.pages_dir}/${f}")
  }
  pages = merge(local.dir_pages, var.pages)

  script = templatefile("${path.module}/worker.mjs.tftpl", {
    pages_json = jsonencode(local.pages)
    max_age    = var.cache_max_age_seconds
  })
}

resource "cloudflare_workers_script" "this" {
  account_id         = var.account_id
  script_name        = var.script_name
  content            = local.script
  main_module        = "worker.mjs"
  compatibility_date = var.compatibility_date

  lifecycle {
    precondition {
      condition     = length(local.pages) > 0
      error_message = "No pages: set var.pages_dir to a directory containing *.html, or var.pages."
    }
  }
}

resource "cloudflare_workers_route" "this" {
  for_each = toset(var.route_patterns)

  zone_id = var.zone_id
  pattern = each.value
  script  = cloudflare_workers_script.this.script_name
}
