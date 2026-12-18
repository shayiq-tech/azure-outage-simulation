# Azure Outage Simulation Runbook

## Proven Baseline (Verified 2026-12-18)
- Region: ukwest
- VM Size: Standard_D2s_v6 (2 vCPUs, ~7.7 GiB RAM)
- Access: No public IP, no inbound SSH; managed via Azure Run Command
- Cost Governance: Always destroy immediately after testing

## Known SKU / Quota Findings
- uksouth: Bsv2 SKUs are restricted (NotAvailableForSubscription) and standardBsv2Family quota limit is 0.
- ukwest: Bsv2 SKUs show Restrictions: None, but standardBsv2Family quota limit is 0. Legacy Standard_B1s and Standard_B2s failed with SkuNotAvailable (capacity restrictions).
- ukwest (Standard_D2s_v6): Non-zero Dsv6 family quota (10), deployed cleanly in ~48 seconds.

## Smoke Test Commands (Run from terraform/)
1. terraform fmt -check && terraform validate
2. terraform plan -var="location=ukwest" -var="vm_size=Standard_D2s_v6" -out=ukwest-d2s.tfplan
3. terraform apply ukwest-d2s.tfplan
4. az vm get-instance-view -g azure-outage-sim-lab-rg -n azure-outage-sim-lab-vm --query instanceView.statuses[].displayStatus -o tsv
5. az vm run-command invoke -g azure-outage-sim-lab-rg -n azure-outage-sim-lab-vm --command-id RunShellScript --scripts "hostname && uptime && free -h"
6. terraform destroy -var="location=ukwest" -var="vm_size=Standard_D2s_v6" -auto-approve && rm -f *.tfplan
