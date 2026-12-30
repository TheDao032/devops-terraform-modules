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
    Exact request path -> complete, self-contained HTML, passed inline. Fine for small pages.
    ⚠️ Terragrunt hands inputs to Terraform as TF_VAR_* environment variables, so large HTML here
    hits the OS limit ("fork/exec terraform: argument list too long" — measured at 2 pages ×
    ~580 KB on macOS). For real pages use var.pages_dir instead.
    The Worker answers GET/HEAD for exactly these paths (trailing slash ignored) and passes EVERY
    other request to the origin. The HTML must not reference the origin (no /_next/ assets).
  EOT
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for p in keys(var.pages) : startswith(p, "/")])
    error_message = "Every key must be a path starting with '/'."
  }
}

variable "pages_dir" {
  description = <<-EOT
    Absolute path to a directory of <name>.html files, each served at /<name>. Read by the module
    with file(), so the HTML never travels through TF_VAR_* environment variables. From terragrunt:
    pages_dir = "$${get_terragrunt_dir()}/content". Merged with var.pages (var.pages wins on clash).
  EOT
  type        = string
  default     = null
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
