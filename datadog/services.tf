locals {
  services = yamldecode(templatefile("${path.module}/services.yaml.tftpl", {
    otel-store-team-handle = local.otel-store-team-handle
  })).services
}
resource "datadog_software_catalog" "otelDemoServices" {
  for_each = local.services
  entity   = yamlencode(each.value)
}
