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

# Production environment, explicit opt-in, joined to an environment group, with a locked-down
# posture (no Bing search, no cross-region data movement) and custom create/delete timeouts.
module "production" {
 source = "../.."

 display_name = "Claims Processing — Production"
 location = "unitedstates"
 environment_type = "Production"

 environment_group_id = var.environment_group_id
 billing_policy_id = var.billing_policy_id
 allow_bing_search = false
 allow_moving_data_across_regions = false

 dataverse = {
 currency_code = "USD"
 language_code = 1033
 security_group_id = var.dataverse_security_group_id
 }

 timeouts = {
 create = "45m"
 delete = "30m"
 }
}

variable "environment_group_id" {
 type = string
 description = "GUID of the environment group this environment should join (see terraform-power-platform-environment-group)."
}

variable "billing_policy_id" {
 type = string
 description = "GUID of the pay-as-you-go billing policy this environment should link to (see terraform-power-platform-billing-policy)."
}

variable "dataverse_security_group_id" {
 type = string
 description = "GUID of the security group allowed Dataverse membership in this environment. Never pass the all-zeros sentinel here — this is a production example."
}

output "environment_id" {
 value = module.production.id
}

output "dataverse" {
 value = module.production.dataverse
}
