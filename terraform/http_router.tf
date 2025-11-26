# Создаем http-router настроенный на группу backend
resource "yandex_alb_http_router" "tf-router" {
  name = "router"
}

resource "yandex_alb_virtual_host" "my-virtual-host" {
  name           = "virtual"
  http_router_id = yandex_alb_http_router.tf-router.id

  route {
    name = "my-route"

    http_route {
      http_match {
        path {
          exact = "/"
        }
      }

      http_route_action {
        backend_group_id = yandex_alb_backend_group.backend-group.id
      }
    }
  }
}