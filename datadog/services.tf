locals {
  services = yamldecode(file("${path.module}/services.yaml")).services
}
resource "datadog_software_catalog" "otelDemoServices" {
  for_each = local.services
  entity   = yamlencode(each.value)
}
