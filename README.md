# azure-data-platform-terraform

A production-style Azure cloud data platform, fully provisioned with Terraform. The platform implements a medallion (bronze/silver/gold) data lakehouse architecture on Azure, using Databricks for compute, ADLS Gen2 for storage, and Key Vault for secrets management.

## Architecture

```
                                   +-------------------------+
                                   |   Terraform Cloud        |
                                   |   (remote state + runs)  |
                                   +-------------------------+
                                              |
                                              v
+-----------------------------------------------------------------------------+
|                          Azure Resource Group                               |
|                                                                              |
|   +-----------------------------------------------------------------+       |
|   |                        Virtual Network                          |       |
|   |                                                                  |       |
|   |   +----------------------+       +----------------------+       |       |
|   |   |   Public Subnet      |       |   Private Subnet     |       |       |
|   |   |   + NSG              |       |   + NSG              |       |       |
|   |   |   (Databricks host)  |       |   (Databricks        |       |       |
|   |   |                      |       |    container)        |       |       |
|   |   +----------+-----------+       +----------+-----------+       |       |
|   |              |                              |                   |       |
|   |              +--------------+---------------+                   |       |
|   |                             |                                   |       |
|   +-----------------------------------------------------------------+       |
|                                 |                                           |
|                                 v                                           |
|                    +-------------------------+                             |
|                    |  Azure Databricks        |                            |
|                    |  Workspace (VNet inject) |                            |
|                    +-------------------------+                             |
|                                 |                                           |
|          +----------------------+----------------------+                   |
|          v                      v                       v                  |
|   +-------------+        +-------------+         +-------------+           |
|   |   Bronze     | -----> |   Silver    | ------> |    Gold     |           |
|   |  (raw data)  |        | (cleansed)  |         | (curated)   |           |
|   +-------------+        +-------------+         +-------------+           |
|          ADLS Gen2 storage account (hierarchical namespace)                |
|                                                                              |
|                    +-------------------------+                             |
|                    |   Azure Key Vault        |                            |
|                    |   (secrets, credentials) |                            |
|                    +-------------------------+                             |
+-----------------------------------------------------------------------------+
```

## Design decisions

- **State backend**: Terraform Cloud is used for remote state storage and locking, rather than an Azure Storage Account backend, to keep state management decoupled from the infrastructure it describes.
- **Medallion architecture**: Data moves through bronze (raw, immutable), silver (cleansed, conformed), and gold (business-level, aggregated) layers, each backed by its own container in ADLS Gen2.
- **VNet injection for Databricks**: The Databricks workspace is deployed into a customer-managed VNet (public and private subnets) instead of the default managed VNet, allowing network-level control over the workspace's compute plane.
- **Environment isolation**: Dev and prod are separate Terraform configurations under `infrastructure/environments/`, both composed from the same set of modules, differing only in variable values.
- **Module boundaries**: Networking, storage, Key Vault, and Databricks are each isolated into their own module with a stable interface (`variables.tf` / `outputs.tf`), so any module can be tested, versioned, or replaced independently.
- **Naming convention**: Resources are named `${project_name}-${environment}-{resource_type}` for consistency and discoverability across the Azure portal and CLI.
- **Tagging**: Every resource carries at minimum `project`, `environment`, and `managed_by` tags for cost tracking and ownership.

## Project structure

```
azure-data-platform-terraform/
├── infrastructure/
│   ├── modules/
│   │   ├── networking/       # VNet, subnets (public/private), NSGs
│   │   ├── storage/          # ADLS Gen2 with bronze/silver/gold containers
│   │   ├── databricks/       # Databricks workspace with VNet injection
│   │   └── key-vault/        # Azure Key Vault for secrets
│   └── environments/
│       ├── dev/              # Dev environment calling all modules
│       └── prod/             # Prod environment (same modules, different vars)
├── pipelines/
│   ├── ingestion/            # Data ingestion scripts
│   └── transformation/       # Bronze -> Silver -> Gold transformations
├── .github/
│   └── workflows/            # CI/CD: terraform validate/plan on PRs
├── docs/
│   └── architecture.md       # Detailed architecture documentation
├── .gitignore
└── README.md
```

## Tech stack

- **Infrastructure as code**: Terraform (>= 1.5.0), `azurerm` provider (~> 3.80)
- **State management**: Terraform Cloud (free tier)
- **Cloud provider**: Microsoft Azure
- **Compute**: Azure Databricks (Premium SKU, Unity Catalog capable)
- **Storage**: Azure Data Lake Storage Gen2 (hierarchical namespace enabled)
- **Secrets management**: Azure Key Vault
- **Networking**: Azure Virtual Network, subnets, network security groups
- **CI/CD**: GitHub Actions (terraform validate, fmt, plan on pull requests)

## Prerequisites

- Terraform >= 1.5.0
- Azure CLI, authenticated against the target subscription (`az login`)
- A Terraform Cloud account and organization
- An Azure subscription with permissions to create resource groups, networking, storage, Key Vault, and Databricks resources

## Getting started

1. Clone the repository.
2. Create a Terraform Cloud organization (or use an existing one) and update `REPLACE_WITH_YOUR_ORG` in `infrastructure/environments/dev/main.tf` and `infrastructure/environments/prod/main.tf` with the organization name.
3. In Terraform Cloud, create workspaces named `data-platform-dev` and `data-platform-prod`, each configured for CLI-driven runs.
4. Authenticate Terraform against Terraform Cloud:
   ```
   terraform login
   ```
5. Authenticate the Azure CLI:
   ```
   az login
   ```
6. Initialize and plan the dev environment:
   ```
   cd infrastructure/environments/dev
   terraform init
   terraform plan
   ```
7. Apply once the plan looks correct:
   ```
   terraform apply
   ```
8. Repeat against `infrastructure/environments/prod` when ready to provision production.

## Environments

| Environment | Directory                              | Terraform Cloud workspace | Purpose                          |
|-------------|-----------------------------------------|----------------------------|-----------------------------------|
| dev         | `infrastructure/environments/dev`      | `data-platform-dev`        | Development and iteration         |
| prod        | `infrastructure/environments/prod`     | `data-platform-prod`       | Production workloads              |

## License

This project is licensed under the MIT License.
