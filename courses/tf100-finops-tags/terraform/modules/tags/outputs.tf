output "tags" {
  description = "Standard cost-allocation tags merged with extra tags. Standard keys win."
  value       = merge(var.extra_tags, local.standard_tags)
}
