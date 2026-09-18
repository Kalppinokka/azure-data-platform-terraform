# Architecture

This document describes the network topology, data flow, security model, environment strategy, and cost considerations for the Azure data platform.

## Network topology

Each environment provisions its own virtual network, scoped to a single resource group:

- **Virtual network**: address space `10.0.0.0/16` for dev, `10.1.0.0/16` for prod, keeping the two environments on non-overlapping ranges.
- **Public subnet**: hosts the Databricks control-plane-facing (host) side of the workspace. Delegated to `Microsoft.Databricks/workspaces` and protected by its own network security group.
- **Private subnet**: hosts the Databricks data-plane (container) side of the workspace, where cluster nodes run. Also delegated to `Microsoft.Databricks/workspaces` and protected by its own network security group.
- **VNet injection**: rather than letting Databricks create and manage its own VNet, the workspace is injected into the platform-managed VNet via `custom_parameters` on the workspace resource, giving the platform control over subnet sizing, NSG rules, and future peering.

Storage and Key Vault are regional resources attached to the resource group directly; they are not placed inside the VNet in the current configuration, but the module boundaries allow private endpoints to be added later without restructuring the codebase.

## Data flow

The platform follows a medallion architecture, with each layer implemented as a container in a single ADLS Gen2 storage account:

1. **Bronze**: raw data lands here largely unmodified, preserving the original source format and structure. Ingestion scripts under `pipelines/ingestion/` are responsible for landing data in this layer.
2. **Silver**: data is cleansed, deduplicated, and conformed to a consistent schema. Transformation scripts under `pipelines/transformation/` read from bronze and write to silver.
3. **Gold**: business-level, aggregated data ready for consumption by analytics and reporting tools. Transformation scripts read from silver and write to gold.

Databricks is the compute layer for both the ingestion and transformation stages, reading and writing directly against the ADLS Gen2 containers via the storage account's DFS endpoint.

## Security model

- **Identity**: the Terraform service principal used to provision the platform is granted an access policy on the Key Vault via `azurerm_client_config`, rather than a hardcoded object ID, so the policy always matches whichever identity is running Terraform.
- **Secrets**: credentials and connection strings used by pipelines are stored in Key Vault rather than in code, environment variables, or Databricks notebook state.
- **Key Vault hardening**: soft delete and purge protection are both enabled, preventing accidental or malicious permanent deletion of secrets.
- **Network segmentation**: separating Databricks' host and container traffic into distinct subnets, each with its own NSG, allows independent traffic rules for control-plane versus data-plane communication.
- **Storage isolation**: containers default to private access, and the hierarchical namespace (HNS) on the storage account enables folder-level access control (ACLs) inside each medallion layer as the platform matures.

## Environment strategy

Dev and prod are deliberately implemented as two separate root Terraform configurations under `infrastructure/environments/`, both composed from the same four modules (`networking`, `storage`, `key-vault`, `databricks`). This means:

- The two environments cannot accidentally share state, since each points at its own Terraform Cloud workspace (`data-platform-dev` and `data-platform-prod`).
- Behavioral differences between environments (address space, subnet sizing) are expressed purely through variable defaults, not through conditional logic inside the modules themselves.
- A change proven safe in dev is applied to prod by running the same `terraform plan` / `terraform apply` sequence against the prod root configuration, with no additional module changes required.

## Cost considerations

- **Databricks Premium SKU**: required for Unity Catalog support, at a higher hourly rate than the Standard SKU. This is the platform's largest fixed cost driver and the first candidate for review if costs need to be reduced.
- **Storage replication**: the storage account uses locally redundant storage (LRS) by default, the lowest-cost replication tier. Prod workloads that need higher durability guarantees should move to zone-redundant (ZRS) or geo-redundant (GRS) storage, at increased cost.
- **Networking**: VNets, subnets, and NSGs carry no direct cost; cost exposure here comes indirectly from any data egress across peered networks or to the public internet.
- **Terraform Cloud**: the free tier is sufficient for this platform's state storage and run volume; a paid tier would only become necessary for team-based governance features (Sentinel policies, SSO) at a larger scale.
- **Environment lifecycle**: because dev and prod are fully independent Terraform configurations, the dev environment can be destroyed and recreated on demand between working sessions to avoid paying for idle compute and workspace uptime.
