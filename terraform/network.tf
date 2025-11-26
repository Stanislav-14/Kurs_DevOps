# Создаем облачную сеть
resource "yandex_vpc_network" "devops" {
  name = "devops-${var.flow}"
}


# Создаем NAT для выхода в интернет
resource "yandex_vpc_gateway" "nat_gateway" {
  name = "devops-${var.flow}"
  shared_egress_gateway {}
}

# Создаем сетевой маршрут для выхода в интернет через NAT
resource "yandex_vpc_route_table" "route_table" {
  name       = "devops-route-table-${var.flow}"
  network_id = yandex_vpc_network.devops.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat_gateway.id
  }
}

