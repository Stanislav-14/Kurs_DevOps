# Создаем target group с нашими ВМ в private зонах
resource "yandex_alb_target_group" "target" {
  name = "target-group"

  target {
    subnet_id  = yandex_vpc_subnet.private_a.id
    ip_address = yandex_compute_instance.vm_nginx_1.network_interface[0].ip_address
  }

  target {
    subnet_id  = yandex_vpc_subnet.private_b.id
    ip_address = yandex_compute_instance.vm_nginx_2.network_interface[0].ip_address
  }
}