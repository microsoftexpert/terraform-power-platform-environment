variable "display_name" {
 type = string
 description = "Display name of the Power Platform environment."
}

variable "location" {
 type = string
 description = <<-EOT
 Power Platform geo (e.g. "europe", "unitedstates") — NOT an Azure region. Query the legal,
 tenant-dependent set via the powerplatform_locations data source rather than assuming a fixed
 list; the region of your Entra tenant constrains which geos are selectable.

 FORCE-NEW: changing this value after creation destroys and recreates the environment — and
 everything inside it, including Dataverse. Consider a prevent_destroy lifecycle guard in the
 caller's root module for production environments.
 EOT
}

variable "environment_type" {
 type = string
 default = "Sandbox"
 description = <<-EOT
 Environment type. One of: Sandbox, Production, Trial, Developer.

 Defaults to Sandbox (secure default — never default to Production; the caller must type
 "Production" explicitly to provision one).

 Developer-type environments cannot be created via a Service Principal — only Azure CLI
 (use_cli) / interactive user authentication supports this type, and creating a Developer
 environment is currently a preview capability of this provider.

 environment_type transitions are one-directional in practice: moving a Production environment
 back to Sandbox is not a supported in-place update and will likely force a replacement or a
 provider error.
 EOT

 validation {
 condition = contains(["Sandbox", "Production", "Trial", "Developer"], var.environment_type)
 error_message = "environment_type must be one of: Sandbox, Production, Trial, Developer."
 }
}

variable "azure_region" {
 type = string
 default = null
 description = <<-EOT
 Azure region to pin the environment's underlying compute within the chosen location/geo (e.g.
 "northeurope", "eastus2"). Only set this if you need finer-grained data residency than the
 geo alone provides, or need co-location with specific Azure/Fabric resources. Query legal
 values via the powerplatform_locations data source; no closed validation enum is applied here
 since the legal set is tenant- and geo-dependent and would go stale.

 FORCE-NEW: changing this value after creation destroys and recreates the environment, same as
 location.
 EOT
}

variable "description" {
 type = string
 default = null
 description = "Description of the environment."
}

variable "cadence" {
 type = string
 default = null
 description = <<-EOT
 Update cadence for the environment. One of: Frequent, Moderate. Leave unset to use the
 provider's default cadence.
 EOT

 validation {
 condition = var.cadence == null || contains(["Frequent", "Moderate"], var.cadence)
 error_message = "cadence must be one of: Frequent, Moderate."
 }
}

variable "release_cycle" {
 type = string
 default = null
 description = <<-EOT
 Opts the environment into early-access feature releases ahead of the standard release
 schedule. See: https://learn.microsoft.com/power-platform/admin/early-release. No closed
 validation enum is applied here — the provider's own docs do not enumerate a definitive legal
 set for this attribute; confirm against the live provider schema before relying on a specific
 value in production.
 EOT
}

variable "billing_policy_id" {
 type = string
 default = null
 description = <<-EOT
 GUID of a pay-as-you-go billing policy (see terraform-power-platform-billing-policy) to link this
 environment to. Set to "00000000-0000-0000-0000-000000000000" to explicitly remove the
 environment from its current billing policy.
 EOT
}

variable "environment_group_id" {
 type = string
 default = null
 description = <<-EOT
 GUID of an environment group (see terraform-power-platform-environment-group) this environment
 should join. Group membership is set from THIS side of the relationship — the
 powerplatform_environment_group resource itself does not enumerate its members. Set to
 "00000000-0000-0000-0000-000000000000" to explicitly remove the environment from its current
 group.

 NOTE: Managed Environment settings applied via terraform-power-platform-managed-environment
 silently do not apply while this environment is a member of a group — the provider emits a
 warning, not an error, in plan/apply output in this case. A "successful" apply is not
 confirmation the settings took effect; check group membership first.
 EOT
}

variable "owner_id" {
 type = string
 default = null
 description = <<-EOT
 Entra ID user GUID to set as the owner when creating a Developer-type environment. Only
 relevant when environment_type = "Developer"; ignored otherwise. Developer environment
 creation requires interactive/Azure-CLI authentication — a Service Principal cannot set this.
 EOT
}

variable "allow_bing_search" {
 type = bool
 default = null
 description = "Allow Bing search within the environment. Leave unset to use the provider's default."
}

variable "allow_moving_data_across_regions" {
 type = bool
 default = null
 description = "Allow moving data across regions for this environment. Leave unset to use the provider's default."
}

variable "dataverse" {
 type = object({
 currency_code = string
 language_code = number
 security_group_id = string
 administration_mode_enabled = optional(bool)
 background_operation_enabled = optional(bool)
 domain = optional(string)
 template_metadata = optional(string)
 templates = optional(list(string))
 })
 default = null
 description = <<-EOT
 Embedded Dataverse database configuration. Omit entirely to provision an environment with no
 database. When supplied:
 currency_code - required by the provider; IMMUTABLE once the environment is
 provisioned. There is no update path — changing it requires
 environment replacement.
 language_code - required by the provider; Dataverse language LCID (e.g. 1033 for
 English), passed as a number.
 security_group_id - REQUIRED HERE (secure by default): the live provider schema allows
 omitting this to mean "no restriction" (open Dataverse membership).
 This module never defaults to that silently — pass the real security
 group GUID that should be allowed to use this environment, or pass the
 explicit sentinel "00000000-0000-0000-0000-000000000000" to
 acknowledge open/ungoverned membership on purpose.
 administration_mode_enabled - optional; enables admin mode on the environment.
 background_operation_enabled - optional.
 domain - optional; the environment's Dataverse domain name.
 template_metadata - optional; additional D365 template metadata, if any.
 templates - optional; D365 instance provisioning templates, if any.
 EOT
}

variable "timeouts" {
 type = object({
 create = optional(string)
 read = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = {}
 description = <<-EOT
 Per-operation timeout overrides, e.g. { create = "30m" }. Uses provider defaults when unset.
 This provider has no tagging concept — do not add a tags variable.
 EOT
}
