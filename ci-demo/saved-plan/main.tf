terraform {
  required_version = ">= 1.5.0, < 2.0.0"
}

variable "environment" {
  description = "Environment for the isolated CI demonstration."
  type        = string
  default     = "ci-demo"

  validation {
    condition     = var.environment == "ci-demo"
    error_message = "Only ci-demo is allowed in this isolated lab."
  }
}

resource "terraform_data" "deployment_demo" {
  input = {
    application = "jay-enterprise-demo"
    environment = var.environment
    version     = "1.0.0"
  }
}

output "deployment_summary" {
  description = "Summary of the isolated CI demonstration."
  value       = terraform_data.deployment_demo.output
}
