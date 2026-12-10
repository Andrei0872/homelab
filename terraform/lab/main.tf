resource "libvirt_volume" "ubuntu_base" {
  name   = "ubuntu-26.04-base.qcow2"
  pool   = "default"
  target = { format = { type = "qcow2" } }
  create = {
    content = {
      url = "https://cloud-images.ubuntu.com/resolute/current/resolute-server-cloudimg-amd64.img"
    }
  }
}

# copy-on-write layer per VM; the base image stays untouched
resource "libvirt_volume" "disk" {
  for_each = var.vms
  name     = "${each.key}.qcow2"
  pool     = "default"
  target   = { format = { type = "qcow2" } }
  capacity = each.value.disk_gb * 1024 * 1024 * 1024
  backing_store = {
    path   = libvirt_volume.ubuntu_base.path
    format = { type = "qcow2" }
  }
}

resource "libvirt_cloudinit_disk" "seed" {
  for_each = var.vms
  name     = "${each.key}-seed"
  user_data = templatefile("${path.module}/../../cloud-init/user-data.yaml.tftpl", {
    hostname       = each.key
    ssh_public_key = var.ssh_public_key
  })
  meta_data = yamlencode({
    instance-id    = each.key
    local-hostname = each.key
  })
  network_config = templatefile("${path.module}/../../cloud-init/network-config.yaml.tftpl", {
    ip      = each.value.ip
    gateway = var.gateway
  })
}

resource "libvirt_volume" "seed" {
  for_each = var.vms
  name     = "${each.key}-seed.iso"
  pool     = "default"
  create   = { content = { url = libvirt_cloudinit_disk.seed[each.key].path } }
}

resource "libvirt_domain" "vm" {
  for_each    = var.vms
  name        = each.key
  type        = "kvm"
  vcpu        = each.value.vcpu
  memory      = each.value.memory_mib
  memory_unit = "MiB"
  running     = true
  autostart   = true                          # not in the provider examples: verify
  cpu         = { mode = "host-passthrough" } # not in the provider examples: verify

  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
  }

  # libvirt omits ACPI unless asked; without it q35 can't power on the PCIe (virtio) devices
  features = {
    acpi = true
    apic = {}
  }

  devices = {
    disks = [
      {
        source = { file = { file = libvirt_volume.disk[each.key].path } }
        target = { dev = "vda", bus = "virtio" }
        driver = { type = "qcow2" }
      },
      {
        device = "cdrom"
        source = { file = { file = libvirt_volume.seed[each.key].path } }
        target = { dev = "sda", bus = "sata" }
      }
    ]
    interfaces = [
      {
        type   = "network"
        model  = { type = "virtio" }
        source = { network = { network = "lab" } }
      }
    ]
    graphics = [
      { vnc = { auto_port = true, listen = "127.0.0.1" } } # fallback console via SSH tunnel
    ]
  }
}
