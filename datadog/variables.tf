variable "datadogApiKey" {
  type        = string
  description = "API Key for Datadog"
}

variable "datadogAppKey" {
  type        = string
  description = "App Key for Datadog"
}

variable "envTag" {
  type        = string
  description = "The default env tag applied to the OTel Store Environment"
}

locals {
  otel-store-team-handle = datadog_team.otelStoreTeam.handle
}
