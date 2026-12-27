variable "project_id" {
  description = "Google Cloud project that owns the VM and its subnetwork."
  type        = string
}

variable "region" {
  description = "Region of the subnetwork. A3 (H100) capacity is limited to some regions; check the zone list for a3-highgpu machines."
  type        = string
  default     = "asia-southeast1"
}

variable "zone" {
  description = "Zone for the VM; it must offer a3-highgpu machines."
  type        = string
  default     = "asia-southeast1-b"
}

variable "enable_ops_agent" {
  description = "Install the Google Cloud Ops Agent (logs and metrics in Cloud Monitoring) through an OS policy."
  type        = bool
  default     = true
}

variable "name" {
  description = "VM name, also used as the boot disk's device name."
  type        = string
  default     = "hopper-h100"
}

variable "machine_type" {
  description = "A3 High machine type. a3-highgpu-1g carries one NVIDIA H100 80 GB; -2g, -4g and -8g carry 2, 4 and 8."
  type        = string
  default     = "a3-highgpu-1g"
}

variable "boot_image" {
  description = "Boot image. The Fabric bootstrap needs a working NVIDIA driver (nvidia-smi) and does not install one, so the default is Google's Ubuntu 24.04 accelerator image with the NVIDIA driver preinstalled. List others with: gcloud compute images list --project ubuntu-os-accelerator-images --no-standard-images"
  type        = string
  default     = "ubuntu-os-accelerator-images/ubuntu-accelerator-2404-amd64-with-nvidia-570"
}

variable "boot_disk_size_gb" {
  description = "Boot disk size. Model weights are cached on the node; a 35B FP8 model is about 37.5 GB."
  type        = number
  default     = 300
}

variable "boot_disk_type" {
  description = "Boot disk type. A3 supports pd-balanced, pd-ssd and hyperdisk-balanced."
  type        = string
  default     = "pd-balanced"
}

variable "subnetwork" {
  description = "Subnetwork name in var.region."
  type        = string
  default     = "default"
}

variable "spot" {
  description = "Run on Spot capacity. a3-highgpu-1g, -2g and -4g require Spot (or Flex-start); only -8g runs on standard capacity."
  type        = bool
  default     = true
}

variable "service_account_email" {
  description = "Service account the VM runs as, usually the project's default compute service account."
  type        = string
}

variable "network_tags" {
  description = "Network tags; http-server and https-server open ports 80 and 443 for the stamp gateway and its TLS certificate."
  type        = list(string)
  default     = ["http-server", "https-server"]
}
