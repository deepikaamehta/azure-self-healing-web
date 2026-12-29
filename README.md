# Self-healing web server on Azure

A Linux web server that notices when it goes down, restarts itself, and emails you about it. Built with Terraform.

```mermaid
flowchart LR
  You -->|HTTP, your IP only| NSG --> VM[Ubuntu VM + nginx]
  Timer[systemd timer, every minute] --> Script[webheal.sh]
  Script -->|restart if down| VM
  Script -->|syslog| AMA[Azure Monitor Agent] --> LAW[Log Analytics]
  LAW --> Alert[Log alert] --> Email
```

## Design choices

- **No SSH open to the internet.** Admin commands go through `az vm run-command`, which is controlled by Azure RBAC.
- **HTTP only from one IP**, set in the network security group.
- **Managed identity** for the monitoring agent, so no keys are stored.
- **Nightly auto-shutdown** at 23:00 Eastern to limit cost.

## Deploy (Azure Cloud Shell, Bash)
If you get a quota or capacity error, check which VM families you have quota for:

```bash
az vm list-usage -l canadacentral -o table
```

Then set `vm_size` in `terraform.tfvars` to an x64 size from one of those families.```bash
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
[ -f ~/.ssh/id_rsa.pub ] || ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""

terraform init
terraform apply
```

Terraform asks for `my_ip` (search "what is my IP" in your browser and use the IPv4 address) and `alert_email`.
Wait about 5 minutes after it finishes, then open `site_url`.

If the VM size is unavailable, list others with
`az vm list-skus -l canadacentral --size Standard_B --query "[?length(restrictions)==\`0\`].name" -o tsv`
and pass one: `terraform apply -var vm_size=NAME`. Choose an x64 size, not an Arm one (Arm names have a `p`, such as `B2pts_v2`).

## Break it

```bash
eval "$(terraform output -raw break_it)"
```

Refresh the site: it fails, then comes back within about a minute. The email usually takes 5 to 15 minutes.

See the evidence in the Log Analytics workspace, under Logs:

```kusto
Syslog
| where ProcessName == "webheal"
| project TimeGenerated, SeverityLevel, SyslogMessage
| order by TimeGenerated desc
```

## Clean up

```bash
terraform destroy
```

The VM, disk, public IP and alert rule cost money while they exist. Auto-shutdown stops only the VM charge, so destroy everything when you finish.
