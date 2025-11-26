data "yandex_compute_image" "ubuntu-2404-lts-oslogin" {
  family = "ubuntu-2404-lts-oslogin"
}

# ВМ бастион для доступа к остальным ВМ в публичных и частных подсетях
resource "yandex_compute_instance" "bastion" {
  name        = "bastion"
  hostname    = "bastion"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"
  resources {
    cores         = 4
    memory        = 4
    core_fraction = 50
  }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu-2404-lts-oslogin.image_id
      type     = "network-hdd"
      size     = 20
    }
  }
  metadata = {
    user-data          = file("./cloud-init.yml")
    serial-port-enable = 1
  }
  scheduling_policy { preemptible = true }
  network_interface {
    subnet_id          = yandex_vpc_subnet.public_a.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.bastion.id]
  }
}

# Веб-сервер-NGINX-1
resource "yandex_compute_instance" "vm_nginx_1" {
  name        = "nginx-1"
  hostname    = "nginx-1"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"
  resources {
    cores         = 4
    memory        = 4
    core_fraction = 50
  }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu-2404-lts-oslogin.image_id
      type     = "network-hdd"
      size     = 20
    }
  }
  metadata = {
    user-data          = file("./cloud-init.yml")
    serial-port-enable = 1
  }
  scheduling_policy { preemptible = true }
  network_interface {
    subnet_id          = yandex_vpc_subnet.private_a.id
    security_group_ids = [yandex_vpc_security_group.web_sg.id]
  }
}

# Веб-сервер-NGINX-2
resource "yandex_compute_instance" "vm_nginx_2" {
  name        = "nginx-2"
  hostname    = "nginx-2"
  platform_id = "standard-v3"
  zone        = "ru-central1-b"
  resources {
    cores         = 4
    memory        = 4
    core_fraction = 50
  }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu-2404-lts-oslogin.image_id
      type     = "network-hdd"
      size     = 20
    }
  }
  metadata = {
    user-data          = file("./cloud-init.yml")
    serial-port-enable = 1
  }
  scheduling_policy { preemptible = true }
  network_interface {
    subnet_id          = yandex_vpc_subnet.private_b.id
    security_group_ids = [yandex_vpc_security_group.web_sg.id]
  }
}

# ВМ Prometheus
resource "yandex_compute_instance" "vm_prometheus" {
  name        = "prometheus"
  hostname    = "prometheus"
  platform_id = "standard-v3"
  zone        = "ru-central1-d"
  resources {
    cores         = 4
    memory        = 16
    core_fraction = 50
  }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu-2404-lts-oslogin.image_id
      type     = "network-hdd"
      size     = 40
    }
  }
  metadata = {
    user-data          = file("./cloud-init.yml")
    serial-port-enable = 1
  }
  scheduling_policy { preemptible = true }
  network_interface {
    subnet_id          = yandex_vpc_subnet.private_d.id
    security_group_ids = [yandex_vpc_security_group.prom_sg.id]
  }
}

# ВМ Grafana
resource "yandex_compute_instance" "vm_grafana" {
  name        = "grafana"
  hostname    = "grafana"
  platform_id = "standard-v3"
  zone        = "ru-central1-d"
  resources {
    cores         = 4
    memory        = 16
    core_fraction = 50
  }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu-2404-lts-oslogin.image_id
      type     = "network-hdd"
      size     = 40
    }
  }
  metadata = {
    user-data          = file("./cloud-init.yml")
    serial-port-enable = 1
  }
  scheduling_policy { preemptible = true }
  network_interface {
    subnet_id          = yandex_vpc_subnet.public_d.id
    security_group_ids = [yandex_vpc_security_group.graf_sg.id]
  }
}

# ВМ Elasticsearch + Logstash
resource "yandex_compute_instance" "vm_elasticsearch" {
  name        = "elasticsearch"
  hostname    = "elasticsearch"
  platform_id = "standard-v3"
  zone        = "ru-central1-d"
  resources {
    cores         = 4
    memory        = 16
    core_fraction = 50
  }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu-2404-lts-oslogin.image_id
      type     = "network-hdd"
      size     = 40
    }
  }
  metadata = {
    user-data          = file("./cloud-init.yml")
    serial-port-enable = 1
  }
  scheduling_policy { preemptible = true }
  network_interface {
    subnet_id          = yandex_vpc_subnet.private_d.id
    security_group_ids = [yandex_vpc_security_group.elk_sg.id]
  }
}

# ВМ Kibana
resource "yandex_compute_instance" "vm_kibana" {
  name        = "kibana"
  hostname    = "kibana"
  platform_id = "standard-v3"
  zone        = "ru-central1-d"
  resources {
    cores         = 4
    memory        = 16
    core_fraction = 50
  }
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu-2404-lts-oslogin.image_id
      type     = "network-hdd"
      size     = 40
    }
  }
  metadata = {
    user-data          = file("./cloud-init.yml")
    serial-port-enable = 1
  }
  scheduling_policy { preemptible = true }
  network_interface {
    subnet_id          = yandex_vpc_subnet.public_d.id
    security_group_ids = [yandex_vpc_security_group.kib_sg.id]
  }
}

# Файл для ansible
resource "local_file" "inventory" {
  content  = <<-XYZ
    [bastion]
    ${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}

    [webservers]
    ${yandex_compute_instance.vm_nginx_1.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'
    ${yandex_compute_instance.vm_nginx_2.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'
    
    [prometheus]
    ${yandex_compute_instance.vm_prometheus.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'

    [grafana]
    ${yandex_compute_instance.vm_grafana.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'

    [elasticsearch]
    ${yandex_compute_instance.vm_elasticsearch.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'

    [kibana]
    ${yandex_compute_instance.vm_kibana.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'

    [balancer]
    ${yandex_alb_load_balancer.balancer.listener[0].endpoint[0].address[0].external_ipv4_address[0].address} 

    [filebeat]
    ${yandex_compute_instance.vm_nginx_1.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'
    ${yandex_compute_instance.vm_nginx_2.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'
    ${yandex_compute_instance.vm_prometheus.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'
    ${yandex_compute_instance.vm_grafana.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'
    ${yandex_compute_instance.vm_elasticsearch.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'
    ${yandex_compute_instance.vm_kibana.network_interface.0.ip_address} ansible_ssh_common_args='-F ../ansible/config_kurs -o ProxyJump=stas@${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}'

    [all:vars]
    docker_version=9.1.3
    bastion_ip=${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}
    nginx1_host=${yandex_compute_instance.vm_nginx_1.network_interface.0.ip_address}
    nginx2_host=${yandex_compute_instance.vm_nginx_2.network_interface.0.ip_address}
    prometheus_host=${yandex_compute_instance.vm_prometheus.network_interface.0.ip_address}
    grafana_host=${yandex_compute_instance.vm_grafana.network_interface.0.ip_address}
    elasticsearch_host=${yandex_compute_instance.vm_elasticsearch.network_interface.0.ip_address}
    kibana_host=${yandex_compute_instance.vm_kibana.network_interface.0.ip_address}
    
    XYZ
  filename = "../ansible/hosts.ini"
}

# Файл для SSH, чтобы не перезаписывать каждый раз основной файл конфигурации
resource "local_file" "config_ssh" {
  content  = <<-XYZ
  Host bastion
    Hostname ${yandex_compute_instance.bastion.network_interface.0.nat_ip_address}
    User stas

  Host nginx-1
    Hostname ${yandex_compute_instance.vm_nginx_1.network_interface.0.ip_address}
    ProxyJump bastion
    IdentityFile ~/.ssh/key-for-yandex
    User stas

  Host nginx-2
    Hostname ${yandex_compute_instance.vm_nginx_2.network_interface.0.ip_address}
    ProxyJump bastion
    IdentityFile ~/.ssh/key-for-yandex
    User stas

  Host prometheus
    Hostname ${yandex_compute_instance.vm_prometheus.network_interface.0.ip_address}
    ProxyJump bastion
    IdentityFile ~/.ssh/key-for-yandex
    User stas

  Host grafana
    Hostname ${yandex_compute_instance.vm_grafana.network_interface.0.ip_address}
    ProxyJump bastion
    IdentityFile ~/.ssh/key-for-yandex
    User stas

  Host elasticsearch
    Hostname ${yandex_compute_instance.vm_elasticsearch.network_interface.0.ip_address}
    ProxyJump bastion
    IdentityFile ~/.ssh/key-for-yandex
    User stas

  Host kibana
    Hostname ${yandex_compute_instance.vm_kibana.network_interface.0.ip_address}
    ProxyJump bastion
    IdentityFile ~/.ssh/key-for-yandex
    User stas

  XYZ
  filename = "../ansible/config_kurs"
}