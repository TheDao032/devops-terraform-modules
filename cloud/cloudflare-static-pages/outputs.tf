output "script_name" {
  description = "Deployed Worker script name."
  value       = cloudflare_workers_script.this.script_name
}

output "served_paths" {
  description = "Paths answered at the edge."
  value       = sort(keys(local.pages))
}

output "route_patterns" {
  description = "Route patterns bound to the Worker."
  value       = sort([for r in cloudflare_workers_route.this : r.pattern])
}

output "script_bytes" {
  description = "Size of the generated Worker script (free plan limit: 3 MB compressed)."
  value       = length(local.script)
}
