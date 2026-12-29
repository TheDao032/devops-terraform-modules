variable "account_id" {
  description = "Cloudflare account ID (non-secret; from the dashboard URL)."
  type        = string
}

variable "zone_id" {
  description = "Cloudflare zone ID the routes live under (non-secret)."
  type        = string
}

variable "script_name" {
  description = "Worker script name as it appears in the dashboard."
  type        = string
}

variable "pages" {
  description = <<-EOT
    Exact request path -> complete, self-contained HTML. The Worker answers GET/HEAD for exactly
    these paths (a trailing slash is ignored) from Cloudflare's edge, and passes EVERY other request
    through to the origin untouched. The HTML must not reference the origin (no /_next/ assets),
    or it will render broken exactly when the origin is down — the case this module exists for.
  EOT
  type        = map(string)

  validation {
    condition     = length(var.pages) > 0 && alltrue([for p in keys(var.pages) : startswith(p, "/")])
    error_message = "Provide at least one page; every key must be a path starting with '/'."
  }
}

variable "route_patterns" {
  description = <<-EOT
    Cloudflare route patterns that send requests to this Worker, e.g. "fitmate.me/privacy*".
    A route pattern is a prefix match ("/privacy*" also catches "/privacy-foo"); the Worker itself
    only answers the exact paths in var.pages and forwards anything else to the origin.
  EOT
  type        = list(string)

  validation {
    condition     = length(var.route_patterns) > 0
    error_message = "Provide at least one route pattern."
  }
}

variable "cache_max_age_seconds" {
  description = "Cache-Control max-age on the served pages."
  type        = number
  default     = 300
}

variable "compatibility_date" {
  description = "Workers runtime compatibility date."
  type        = string
  default     = "2025-01-01"
}
