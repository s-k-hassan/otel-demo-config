variable "datadogApiKey" {
  type        = string
  description = "API Key for Datadog"
  default     = ""
}

variable "datadogAppKey" {
  type        = string
  description = "App Key for Datadog"
  default     = ""
}

variable "datadogEnvTag" {
  type        = string
  description = "The default env tag applied to the OTel Store Environment"
  default     = "demo"
}
