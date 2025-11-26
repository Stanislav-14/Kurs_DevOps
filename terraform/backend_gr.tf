# Создаем и настраиваем группу backend-ов с healthcheck
resource "yandex_alb_backend_group" "backend-group" {
  name = "backend-group"

  http_backend {
    name             = "backend"
    weight           = 1
    port             = 80
    target_group_ids = [yandex_alb_target_group.target.id]
    load_balancing_config {
      panic_threshold = 50
    }
    healthcheck {
      timeout  = "10s"
      interval = "2s"

      http_healthcheck {
        path = "/"
      }
    }

  }
}
