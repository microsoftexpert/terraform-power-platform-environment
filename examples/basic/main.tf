terraform {
 required_version = ">= 1.12.0"

 required_providers {
 powerplatform = {
 source = "microsoft/power-platform"
 version = "~> 4.1"
 }
 }
}

provider "powerplatform" {
 use_cli = true
}

module "dev_sandbox" {
 source = "../.."

 display_name = "Loan Origination — Dev"
 location = "unitedstates"

 dataverse = {
 currency_code = "USD"
 language_code = 1033
 security_group_id = "3fa85f64-5717-4562-b3fc-2c963f66afa6"
 }
}

output "environment_id" {
 value = module.dev_sandbox.id
}
