# Module 10 — Terraform Enterprise Security Review

## Review status

Security review completed for the Azure Terraform enterprise lab.
Checkov findings are assessed according to security impact, operational
requirements, connectivity, and lab cost.

## Checkov findings and decisions

| Policy | Finding | Decision | Rationale |
|---|---|---|---|
| CKV_AZURE_33 | Queue service logging | Document / verify | Modern Azure Monitor diagnostic settings are configured. Verify whether the Checkov policy requires legacy Storage Analytics logging. |
| CKV_AZURE_206 | Storage replication | Accepted lab exception | LRS is retained to control lab cost. It does not provide zone or geo-redundancy. |
| CKV_AZURE_59 | Storage public network access | Risk accepted with restrictions | Public endpoint remains enabled, but firewall default action is Deny and access is IP-restricted. AzureServices bypass remains enabled. |
| CKV_AZURE_50 | VM extensions | Accepted operational exception | Azure Monitor Agent is required for VM telemetry, syslog, and performance monitoring. |
| CKV2_AZURE_21 | Blob read logging | Document / verify | Modern Azure Monitor diagnostic settings are configured. Verify policy compatibility before adding legacy logging. |
| CKV2_AZURE_33 | Storage private endpoint | Deferred | Requires private DNS, routing, and Terraform backend connectivity design. Avoid accidental backend lockout. |
| CKV2_AZURE_1 | Customer-managed key | Deferred | Requires Key Vault, managed identity permissions, key lifecycle, and additional operational complexity. |

## Existing security controls

- Terraform state stored in a dedicated Azure Storage Account.
- Storage HTTPS-only and TLS 1.2 minimum.
- Anonymous blob access disabled.
- Shared key access disabled.
- Local storage users disabled.
- Storage firewall default action Deny.
- Public IP allowlist configured.
- Blob versioning and soft delete enabled.
- Storage diagnostic settings send logs to Log Analytics.
- Linux VMs use SSH key authentication.
- Azure Monitor Agent provides VM telemetry.
- CPU metric and scheduled query alerts configured.
- Bastion subnet and dedicated NSG configured.
- Workload subnet outbound traffic uses NAT Gateway.

## Important limitations

This document records risk decisions; it does not claim that all
Checkov findings are remediated or that every policy passes.

The storage account still has a public endpoint, although firewall
restrictions apply. LRS does not provide zone or geo-redundancy.
Customer-managed encryption keys and private endpoints remain
future enterprise-hardening activities.

## Future improvements

1. Design private endpoint and private DNS connectivity.
2. Evaluate zone-redundant or geo-redundant storage.
3. Design Key Vault CMK integration and rotation.
4. Verify Checkov storage logging policy requirements.
5. Reassess public network access and AzureServices bypass.
6. Review exceptions periodically.

## Completion criteria

- Terraform formatting and validation succeed.
- TFLint succeeds.
- Checkov findings are reviewed and documented.
- Terraform plan reports no unexpected changes.
- No unapproved infrastructure changes are applied.
