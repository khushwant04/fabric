# Infrastructure as code

Terraform for the machines Fabric runs on. The platform itself (control plane, edge, stamps)
is installed with Helm and the bootstrap scripts; this folder only creates the VMs.

| Path | What it creates |
|---|---|
| [`gcp/rtx-pro-6000/`](gcp/rtx-pro-6000/) | A Google Cloud G4 VM with one NVIDIA RTX PRO 6000 (Blackwell, 96 GB) on Spot capacity, used as a GPU stamp |
| [`gcp/h100/`](gcp/h100/) | A Google Cloud A3 VM with one NVIDIA H100 (Hopper, 80 GB) on Spot capacity, used as a GPU stamp |

## Create the RTX PRO 6000 stamp VM

```bash
cd infra/gcp/rtx-pro-6000
cp terraform.tfvars.example terraform.tfvars   # set project_id and service_account_email
terraform init
terraform plan
terraform apply
```

Then:

1. Point the stamp's DNS name at the `external_ip` output.
2. SSH in with the `ssh_command` output.
3. In the console, open **Inference stamps → Enroll stamp**, and run the setup command it gives you on the VM.

Spot VMs are much cheaper but Google can stop them at any time; set `spot = false` for a
demo that must not be interrupted. Stop the VM when you are not using it
(`gcloud compute instances stop <name> --zone <zone>`), or remove it with `terraform destroy`.

The VM defaults to `asia-southeast1-a`. With `enable_ops_agent = true` (the default), the VM is
labelled and an OS policy installs the Google Cloud Ops Agent on it, so its logs and metrics
show up in Cloud Monitoring. The policy needs the OS Config API enabled on the project.

The project needs G4 quota in the chosen region (`NVIDIA_RTX_PRO_6000_GPUS` or the Spot
equivalent). `terraform.tfvars` and state files are git-ignored: they hold project details.

## Create the H100 stamp VM

```bash
cd infra/gcp/h100
cp terraform.tfvars.example terraform.tfvars   # set project_id and service_account_email
terraform init
terraform apply
```

Then follow the same three steps as above (DNS, SSH, **Enroll stamp**).

- `a3-highgpu-1g` (one H100 80 GB) is offered only on Spot or Flex-start capacity, so keep
  `spot = true`. Only `a3-highgpu-8g` runs on standard capacity.
- The default boot image is Google's Ubuntu 24.04 accelerator image, which comes with the NVIDIA
  driver installed. The stamp bootstrap needs `nvidia-smi` to work and does not install a driver.
- The project needs H100 quota in the chosen region (`PREEMPTIBLE_NVIDIA_H100_GPUS` for Spot).
  The default zone is `asia-southeast1-b`; pick another zone that offers `a3-highgpu` machines
  if it has no capacity.
- The catalog's **Qwen3.6 35B-A3B (FP8) on H100** asks for an `h100`-class GPU, so it places on
  this stamp: 37.5 GB of FP8 weights plus the KV cache fit in 80 GB. Its API name is
  `qwen3.6-35b-h100`, separate from the RTX PRO 6000 entry's `qwen3.6-35b`.
