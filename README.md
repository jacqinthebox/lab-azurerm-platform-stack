# lab-azurerm-platform-stack

A self-contained lab stack for a public AKS cluster with Flux. It uses Azure
Verified Modules (AVM) for each resource.

## Resources

- Resource group `rg-<suffix>`
- VNet with a node subnet and an NSG
- Control plane, kubelet and workload identities
- Container registry, Basic SKU
- Key Vault, RBAC mode
- Log Analytics workspace for Container Insights
- AKS, Free tier, public API server limited to `allowed_ip_ranges`
- Flux extension and Flux configuration

The instance values are in `../lab-config/lab.terraform.tfvars`.

## Deploy

The Makefile reads `../lab-config/lab.terraform.tfvars` by default.
Run `make ci` for the offline checks. Run `make apply` to deploy.

Without make, log in to Azure and apply the stack:

```bash
az login
terraform init
terraform apply \
  -var-file=../lab-config/lab.terraform.tfvars
```

For a private repo, create the Flux secret after the apply:

```bash
kubectl create secret generic gitops-deploy-key -n flux-system \
  --from-literal=username=git \
  --from-literal=password=<read-pat>
```

## Remove

```bash
terraform destroy \
  -var-file=../lab-config/lab.terraform.tfvars
```

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
