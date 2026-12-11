# Azure Landing Zone with Terraform

A hub-and-spoke landing zone for Microsoft Azure, written entirely in Terraform and checked on every commit by a CI pipeline that runs formatting, validation, linting and a security scan.

It sets up the foundation a team needs **before** the first application is deployed: networks that are isolated by default, guardrails that stop mistakes at creation time, access that is reviewed in code, and central logging of every change.

![terraform](https://github.com/sajidkhan-DevOps/azure-landing-zone/actions/workflows/terraform.yml/badge.svg)

---

## Architecture

```mermaid
flowchart TB
    subgraph SUB["Azure subscription"]
        direction TB
        POL["Azure Policy<br/>allowed regions · required tags · tag inheritance"]
        RBAC["RBAC<br/>role assignments from code"]
        LAW["Log Analytics<br/>subscription activity log"]

        subgraph HUB["Hub VNet · 10.0.0.0/22"]
            GW["GatewaySubnet<br/>(reserved for VPN)"]
            SH["snet-shared-services<br/>+ NSG"]
        end

        subgraph DEV["Spoke: dev · 10.1.0.0/22"]
            DA["snet-app + NSG"]
            DD["snet-data + NSG"]
        end

        subgraph PROD["Spoke: prod · 10.2.0.0/22"]
            PA["snet-app + NSG"]
            PD["snet-data + NSG"]
        end

        HUB <-- "VNet peering" --> DEV
        HUB <-- "VNet peering" --> PROD
    end
```

| Area | What it does |
|---|---|
| **Networking** | Hub VNet with a reserved gateway subnet and a shared-services subnet. Each environment gets its own spoke VNet, peered to the hub in both directions. Every subnet has its own NSG that blocks inbound internet traffic by default. |
| **Governance** | Azure Policy restricts resources to approved regions, requires `environment` and `owner` tags on every resource group, and makes resources inherit those tags (a managed identity with *Tag Contributor* fixes existing resources). |
| **Access** | Role assignments are a Terraform map, so every permission change goes through a pull request instead of the portal. |
| **Logging** | The subscription activity log (administrative, security and policy events) is sent to a Log Analytics workspace with a daily ingestion cap to keep costs predictable. |

---

## Repository layout

```
.
├── modules/
│   ├── network-hub/      # hub VNet, subnets, NSG
│   ├── network-spoke/    # spoke VNet, subnets, NSGs, two-way peering
│   ├── policy/           # policy assignments + remediation identity
│   ├── rbac/             # role assignments from a map
│   └── monitoring/       # Log Analytics + activity log export
├── environments/
│   └── prod/             # root module that wires everything together
└── .github/workflows/
    └── terraform.yml     # CI/CD pipeline
```

Adding a new spoke is a three-line change in `variables.tf` (or `terraform.tfvars`):

```hcl
spokes = {
  staging = {
    address_space = "10.3.0.0/22"
    subnets       = { app = "10.3.0.0/24", data = "10.3.1.0/24" }
  }
}
```

---

## CI/CD pipeline

```mermaid
flowchart LR
    PR["Pull request / push"] --> V["fmt · validate · tflint"]
    PR --> S["checkov security scan<br/>→ GitHub Security tab"]
    V --> P["terraform plan<br/>(OIDC login)"]
    S --> P
    P --> A["terraform apply<br/>manual approval"]
```

- **validate:** `terraform fmt`, `terraform validate` and `tflint` with the AzureRM ruleset.
- **security:** Checkov scans every module; results are uploaded as SARIF so findings show up in the repository's *Security* tab.
- **plan / apply:** log in to Azure with **OIDC (federated credentials)**, so there is no client secret stored in GitHub. The plan is saved as an artifact and `apply` runs exactly that plan, only on `main` and only after a manual approval on the `production` environment.

The plan and apply jobs stay skipped until the Azure repository variables are set, so the repo can be forked and checked without a subscription.

---

## How to run it

**Prerequisites:** Terraform ≥ 1.6, Azure CLI, an Azure subscription with Owner (needed for policy and role assignments), and a storage account for remote state.

```bash
az login
cd environments/prod

cp backend.hcl.example backend.hcl          # remote state settings
cp terraform.tfvars.example terraform.tfvars

terraform init -backend-config=backend.hcl
terraform plan -out=tfplan
terraform apply tfplan
```

**Setting up OIDC for the pipeline**

1. Create an app registration (or user-assigned managed identity) and add a federated credential for `repo:<owner>/azure-landing-zone:environment:production` and for pull requests.
2. Give it *Owner* on the subscription (or *Contributor* + *User Access Administrator*) and *Storage Blob Data Contributor* on the state container.
3. Add repository variables: `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `TFSTATE_RG`, `TFSTATE_ACCOUNT`, `OWNER_TAG`.
4. Create a `production` environment with required reviewers.

---

## Design decisions

- **Remote state with Azure AD auth.** State lives in Azure Storage and is accessed with the pipeline's identity, not a storage key.
- **No secrets in the repo.** `.tfvars`, `backend.hcl` and state files are ignored; examples are committed instead.
- **Deny by default.** NSGs block inbound internet traffic on every subnet; workloads open only what they need.
- **Cost guardrails.** Log Analytics has a daily cap and short retention; the gateway subnet is reserved but no gateway is deployed until it is needed.

## What I would add next

- Azure Firewall in the hub with forced tunneling from the spokes
- Private DNS zones for private endpoints
- Management groups and policy initiatives once there is more than one subscription
- Budget alerts per environment

---

Built by **Sajid Khan** · [LinkedIn](https://www.linkedin.com/in/sajid-khan-524542396) · [GitHub](https://github.com/sajidkhan-DevOps)
