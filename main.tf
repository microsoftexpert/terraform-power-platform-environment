# location is FORCE-NEW (destroys and recreates the environment, including any embedded
# Dataverse database) and environment_type defaults to "Sandbox" per the secure-by-default
# standard — the caller must type "Production" explicitly to provision one.
resource "powerplatform_environment" "this" {
 display_name = var.display_name
 location = var.location
 environment_type = var.environment_type

 azure_region = var.azure_region
 description = var.description
 cadence = var.cadence
 release_cycle = var.release_cycle
 billing_policy_id = var.billing_policy_id
 environment_group_id = var.environment_group_id
 owner_id = var.owner_id
 allow_bing_search = var.allow_bing_search
 allow_moving_data_across_regions = var.allow_moving_data_across_regions

 dataverse = var.dataverse
 timeouts = var.timeouts
}
