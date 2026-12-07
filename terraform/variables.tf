# Azure Subscription ID
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

# Azure Region
variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "malaysiawest"
}

# Project Name
variable "project_name" {
  description = "Project name"
  type        = string
  default     = "labreserve"
}

# Virtual Machine Size
variable "vm_size" {
  description = "Azure virtual machine size"
  type        = string
  default     = "Standard_B2als_v2"
}

# VM Administrator Username
variable "admin_username" {
  description = "Linux VM administrator username"
  type        = string
  default     = "azureuser"
}

# SSH Public Key
variable "ssh_public_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

# SSH Allowed Public IP
variable "ssh_allowed_ip" {
  description = "Public IP allowed to SSH into the VM"
  type        = string
}
