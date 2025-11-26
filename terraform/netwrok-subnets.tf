#создаем публичную подсеть в zone A
resource "yandex_vpc_subnet" "public_a" {
  name           = "devops-${var.flow}-public-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.devops.id
  v4_cidr_blocks = ["10.0.1.0/24"]
  route_table_id = yandex_vpc_route_table.route_table.id
}

#создаем приватную подсеть в zone A
resource "yandex_vpc_subnet" "private_a" {
  name           = "devops-${var.flow}-private-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.devops.id
  v4_cidr_blocks = ["10.0.2.0/24"]
  route_table_id = yandex_vpc_route_table.route_table.id
}

#создаем публичную подсеть в zone B
resource "yandex_vpc_subnet" "public_b" {
  name           = "devops-${var.flow}-public-b"
  zone           = "ru-central1-b"
  network_id     = yandex_vpc_network.devops.id
  v4_cidr_blocks = ["10.0.3.0/24"]
  route_table_id = yandex_vpc_route_table.route_table.id
}

#создаем приватную подсеть в zone B
resource "yandex_vpc_subnet" "private_b" {
  name           = "devops-${var.flow}-private-b"
  zone           = "ru-central1-b"
  network_id     = yandex_vpc_network.devops.id
  v4_cidr_blocks = ["10.0.4.0/24"]
  route_table_id = yandex_vpc_route_table.route_table.id
}

#создаем публичную подсеть zone в D
resource "yandex_vpc_subnet" "public_d" {
  name           = "devops-${var.flow}-public-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.devops.id
  v4_cidr_blocks = ["10.0.5.0/24"]
  route_table_id = yandex_vpc_route_table.route_table.id
}

#создаем приватную подсеть zone в D
resource "yandex_vpc_subnet" "private_d" {
  name           = "devops-${var.flow}-private-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.devops.id
  v4_cidr_blocks = ["10.0.6.0/24"]
  route_table_id = yandex_vpc_route_table.route_table.id
}