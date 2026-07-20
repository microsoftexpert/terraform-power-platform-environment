# SCOPE.md — terraform-power-platform-environment

## Design intent
Manages a Power Platform environment, the keystone resource of the entire Casey's Power Platform module
library. An environment is the tenant boundary that matters for almost every other resource in this
provider: nearly every sibling module either creates a child of an environment or consumes an
`environment_id` as an input. This module owns the environment itself, including its optionally
embedded Dataverse database (`dataverse` is a nested attribute on the same resource, not a separate
child resource in the live schema — there is no such thing as a Dataverse database independent of the
environment it lives in).

## In scope
- `powerplatform_environment.this` (single resource, no children — Dataverse is an embedded nested
  attribute of this same resource, not a `for_each` child)

## Consumes
| Input | Type | Source module |
|---|---|---|
| `billing_policy_id` | `string` (optional) | `terraform-power-platform-billing-policy` (`.id` output) |
| `environment_group_id` | `string` (optional) | `terraform-power-platform-environment-group` (`.id` output) |

This module otherwise consumes no sibling-module outputs — it is the catalog's keystone, referenced
by nearly every other module rather than the other way around.

## Required Entra App Registration Permissions & Power Platform Admin Role
- Power Platform Administrator, or Dynamics 365 Administrator, role on the authenticating principal.
- Confirm current Power Platform API app-registration permission scope names against the provider's
  Authentication guide at authoring time — Microsoft has renamed and restructured these scopes across
  provider versions; do not treat a specific scope string as final without re-verifying it live.

## Power Platform Prerequisites
- Power Platform Administrator or Dynamics 365 Administrator role.
- Service principals cannot create `Developer`-type environments — only Azure CLI (`use_cli`) or
  interactive user authentication supports this environment type, and Developer-environment creation
  is currently a **preview** capability of this provider.
- If provisioning Dataverse (`dataverse` supplied), the tenant must have available Dataverse database
  capacity, and the caller must know the target security group GUID in advance (this module requires
  an explicit choice — see "Provider gotchas" below).
- The Power Platform geo passed via `location` must be one available to the calling Entra tenant —
  query `powerplatform_locations` to confirm before applying.

## Emits
| Output | Description | Consumed by |
|---|---|---|
| `id` | Environment GUID — the catalog's primary cross-module reference | Nearly every sibling module (`terraform-power-platform-managed-environment`, `-environment-group`, `-data-loss-prevention-policy`, `-connection`, `-user`, `-environment-application-admin`, `-solution`, `-enterprise-policy`, `-environment-wave`, `-environment-settings`, `-copilot-studio-application-insights`, and the `-connection-share` aggregation module) |
| `display_name` | Environment display name | Human-facing documentation / reporting |
| `environment_type` | Sandbox / Production / Trial / Developer | Reporting; callers gating logic on environment tier |
| `dataverse` | Read-only Dataverse details (organization_id, unique_name, url, version, linked app info) — null if no Dataverse database was provisioned | `terraform-power-platform-solution` (needs a Dataverse-backed environment to import into), `terraform-power-platform-user`, `terraform-power-platform-environment-application-admin` |
| `enterprise_policies` | Read-only set of enterprise policies currently linked to this environment | Informational / audit; set via `terraform-power-platform-enterprise-policy` |

## Provider gotchas
- **`location` is force-new.** Changing it destroys and recreates the environment — and everything
  inside it, including Dataverse. Consider a `prevent_destroy` lifecycle guard on production
  environments in the caller's root module (this module intentionally does not hardcode one, since a
  module should not dictate the caller's lifecycle policy).
- **`azure_region` is also force-new**, for the same reason as `location`.
- **`environment_type` transitions are one-directional in practice.** Moving a Production environment
  back to Sandbox is not a supported in-place update; expect a provider error or a forced replacement.
- **Dataverse `currency_code` and `language_code` are immutable once the environment is provisioned.**
  There is no update path — changing either requires environment replacement.
- **`dataverse.security_group_id` is optional in the live provider schema** (omitting it means "no
  restriction" / open Dataverse membership) but this module makes it a **required** field of its
  `dataverse` object type whenever `dataverse` is supplied at all, per this suite's secure-by-default
  standard — the caller must pass a real security group GUID, or the explicit
  `00000000-0000-0000-0000-000000000000` sentinel to acknowledge open access on purpose. This is an
  intentional deviation from the provider's own permissive default, not an oversight.
- **Environment-group membership is set from THIS side of the relationship.** The
  `environment_group_id` attribute lives on `powerplatform_environment`, not on
  `powerplatform_environment_group` — the group resource itself does not enumerate its members. Any
  sibling module describing group membership as a child resource of the group should be re-verified
  against this fact.
- **Managed Environment settings silently do not apply while this environment is a member of a
  group.** The provider emits a warning, not an error, in `plan`/`apply` output in this case — a
  "successful" apply of `terraform-power-platform-managed-environment` is not confirmation the settings
  took effect; check `environment_group_id` first.
- **404 on read/delete is handled as "already deleted"** by the current provider version — this
  module's `main.tf` does not need defensive `try()`/`ignore_errors` workarounds for that case.

## Design decisions
- `dataverse.security_group_id` was tightened from the provider's optional attribute to a required
  field of this module's `dataverse` object type. Justification: this suite's secure-by-default convention
  requires "No `security_group_id` restriction on environment creation defaults to requiring the
  caller supply one — never silently open Dataverse membership to 'everyone'." Making the field
  required (rather than `optional(string)` with no default) is the mechanism that enforces this at
  `plan` time rather than relying on documentation alone.
- `environment_group_id` and `billing_policy_id` are modeled as plain optional strings (not enums or
  validated GUIDs) since their legal value sets are tenant-specific sibling-module outputs, not a
  fixed list this module can validate against.
