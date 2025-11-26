# Создаем балансировщик в двух зонах с веб-серверами, блок http listener оставлен как пример, как работало до создания сертификата
resource "yandex_alb_load_balancer" "balancer" {
  name       = "balancer"
  network_id = yandex_vpc_network.devops.id
  security_group_ids = [yandex_vpc_security_group.alb.id]

  allocation_policy {
    location {
      zone_id   = "ru-central1-a"
      subnet_id = yandex_vpc_subnet.public_a.id
    }
    location {
      zone_id   = "ru-central1-b"
      subnet_id = yandex_vpc_subnet.public_b.id
    }
  }

  # # HTTP listener
  # listener {
  #   name = "http-listener"
  #   endpoint {
  #     address {
  #       external_ipv4_address {
  #       }
  #     }
  #     ports = [80]
  #   }
  #   http {
  #     handler {
  #       http_router_id = yandex_alb_http_router.tf-router.id
  #     }
  #   }
  # }
    
  # HTTPS listener
  listener {
    name ="tls-listener"
    endpoint {
      address {
        external_ipv4_address {
        }
      }
      ports = [443]
    }
    tls {
      default_handler {
        certificate_ids = [yandex_cm_certificate.certificate.id]
        http_handler {
          http_router_id = yandex_alb_http_router.tf-router.id
        }
      }
    }
  }
}
