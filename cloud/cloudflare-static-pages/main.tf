locals {
  script = templatefile("${path.module}/worker.mjs.tftpl", {
    pages_json = jsonencode(var.pages)
    max_age    = var.cache_max_age_seconds
  })
}

resource "cloudflare_workers_script" "this" {
  account_id         = var.account_id
  script_name        = var.script_name
  content            = local.script
  main_module        = "worker.mjs"
  compatibility_date = var.compatibility_date
}

resource "cloudflare_workers_route" "this" {
  for_each = toset(var.route_patterns)

  zone_id = var.zone_id
  pattern = each.value
  script  = cloudflare_workers_script.this.script_name
}
