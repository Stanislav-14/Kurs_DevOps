# Задаем переменные для перебора дисков
locals {
  instances = [
    yandex_compute_instance.bastion,
    yandex_compute_instance.vm_nginx_1,
    yandex_compute_instance.vm_nginx_2,
    yandex_compute_instance.vm_prometheus,
    yandex_compute_instance.vm_grafana,
    yandex_compute_instance.vm_elasticsearch,
    yandex_compute_instance.vm_kibana,
  ]
}

# Создаем правила snapshot-ов для дисков
resource "yandex_compute_snapshot_schedule" "disk_schedule" {
  name = "daily-snapshots"

  folder_id = var.folder_id

  schedule_policy {
    expression = "0 3 * * *"
  }

  retention_period = "168h"  

  snapshot_spec {
    description = "Daily snapshot"
    labels = {
      type = "daily"
    }
  }

  disk_ids = [ for inst in local.instances : inst.boot_disk[0].disk_id ]
}
