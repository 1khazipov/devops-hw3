locals {
  zone    = "ru-central1-d"
  vm_name = "ipiris26-docker-engine"
  ssh_key = trimspace(file(pathexpand("~/.ssh/${local.vm_name}.pub")))
}

resource "yandex_vpc_network" "bookstore" {
  name = "ipiris26-network"
}

resource "yandex_vpc_subnet" "bookstore" {
  name           = "ipiris26-subnet"
  zone           = local.zone
  network_id     = yandex_vpc_network.bookstore.id
  v4_cidr_blocks = ["192.168.10.0/24"]
}

resource "yandex_compute_instance" "bookstore" {
  name        = local.vm_name
  hostname    = local.vm_name
  platform_id = "standard-v3"
  zone        = local.zone

  resources {
    cores         = 2
    core_fraction = 20
    memory        = 8
  }

  scheduling_policy {
    preemptible = true
  }

  boot_disk {
    auto_delete = true

    initialize_params {
      name = "${local.vm_name}-boot-disk"
      type = "network-ssd"
      size = 25

      # container-optimized-image-v20261214
      image_id = "fd8img6ltcsjo3hb6ue6"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.bookstore.id
    nat       = true
  }

  metadata = {
    docker-compose = file("${path.module}/docker-compose.yaml")
    user-data      = <<-YAML
      #cloud-config
      users:
        - name: yc-user
          shell: /bin/bash
          sudo: ALL=(ALL) NOPASSWD:ALL
          ssh_authorized_keys:
            - ${local.ssh_key}
    YAML
  }
}
