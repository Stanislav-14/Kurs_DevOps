# Создаем сертификат с проверкой CNAME, делаем его защищенным от удаления
resource "yandex_cm_certificate" "certificate" {
  name = "my-site-cert"
  domains = ["kurs.ksdnet.ru"]
  deletion_protection = true
  managed {
    challenge_type = "DNS_CNAME"
  }
}