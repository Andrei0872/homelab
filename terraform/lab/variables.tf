variable "ssh_public_key" { type = string }

variable "gateway" {
  type    = string
  default = "10.10.10.1"
}

variable "vms" {
  type = map(object({
    vcpu       = number
    memory_mib = number
    disk_gb    = number
    ip         = string
  }))
}
