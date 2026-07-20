output "id" {
 description = "Environment id (GUID) — this module's primary output, referenced by every sibling module that consumes an environment_id."
 value = powerplatform_environment.this.id
}

output "display_name" {
 description = "Display name of the environment."
 value = powerplatform_environment.this.display_name
}

output "environment_type" {
 description = "Type of the environment (Sandbox, Production, Trial, Developer)."
 value = powerplatform_environment.this.environment_type
}

output "dataverse" {
 description = <<-EOT
 Dataverse read-only details when a database was provisioned (organization_id, unique_name,
 url, version, linked_app_id, linked_app_type, linked_app_url). Null when this environment has
 no embedded Dataverse database.
 EOT
 value = var.dataverse == null ? null: {
 organization_id = powerplatform_environment.this.dataverse.organization_id
 unique_name = powerplatform_environment.this.dataverse.unique_name
 url = powerplatform_environment.this.dataverse.url
 version = powerplatform_environment.this.dataverse.version
 linked_app_id = powerplatform_environment.this.dataverse.linked_app_id
 linked_app_type = powerplatform_environment.this.dataverse.linked_app_type
 linked_app_url = powerplatform_environment.this.dataverse.linked_app_url
 }
}

output "enterprise_policies" {
 description = "Enterprise policies currently linked to this environment (read-only; set via terraform-power-platform-enterprise-policy)."
 value = powerplatform_environment.this.enterprise_policies
}
