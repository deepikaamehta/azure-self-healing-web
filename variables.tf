variable "prefix" {
  description = "Short name used in every resource name."
  type        = string
  default     = "selfheal"
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "canadacentral"
}

variable "vm_size" {
  description = "VM size. Change it if your subscription has no capacity for the default."
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "my_ip" {
  description = "Your public IPv4 address. Only this address can open the site."
  type        = string

  validation {
    condition     = can(cidrhost("${var.my_ip}/32", 0))
    error_message = "Enter a plain IPv4 address such as 203.0.113.10."
  }
}

variable "alert_email" {
  description = "Where outage alerts are sent."
  type        = string
}

variable "ssh_public_key_path" {
  description = "Public key for the VM. Azure requires one even though SSH stays closed."
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}
