#создаем группы безопасности(firewall)

# Группа безопасности бастиона, открыты снаружи только 2 порта, для ssh и nginx-proxy для проброса на 2 ВМ с grafana и kibana
resource "yandex_vpc_security_group" "bastion" {
  name       = "bastion-sg-${var.flow}"
  network_id = yandex_vpc_network.devops.id
  ingress {
    description    = "Allow 0.0.0.0/0"
    protocol       = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }
  # ingress {
  #   description    = "Allow port for grafana"
  #   protocol       = "TCP"
  #   v4_cidr_blocks = ["0.0.0.0/0"]
  #   port           = 3000 
  # }
  # ingress {
  #   description    = "Allow port for kibana"
  #   protocol       = "TCP"
  #   v4_cidr_blocks = ["0.0.0.0/0"]
  #   port           = 5601 
  # }
  ingress {
    description    = "Allow 0.0.0.0/0"
    protocol       = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }
  egress {
    description    = "Allow ANY"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}

# Для веб-серверов открыты порты для ssh с бастиона, 80 для веб-сервера, 9100 для Nginx Log Exporter, 4040 для Nginx Log Exporter
resource "yandex_vpc_security_group" "web_sg" {
  name       = "web-sg-${var.flow}"
  network_id = yandex_vpc_network.devops.id
  ingress {
    description = "SSH from bastion"
    protocol = "TCP"
    port = 22
    security_group_id = yandex_vpc_security_group.bastion.id
  }
  # ingress {
  #   description    = "Allow HTTPS"
  #   protocol       = "TCP"
  #   port           = 443
  #   security_group_id = yandex_vpc_security_group.alb.id
  # }
  ingress {
    description    = "Allow HTTP"
    protocol       = "TCP"
    port           = 80
    security_group_id = yandex_vpc_security_group.alb.id
  }
  ingress {
    description    = "Allow Node-exporter"
    protocol       = "TCP"
    port           = 9100
    v4_cidr_blocks = ["10.0.6.0/24"]
  }
  ingress {
    description    = "Allow Nginx Log Exporter"
    protocol       = "TCP"
    port           = 4040
    v4_cidr_blocks = ["10.0.6.0/24"]
  }
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Для балансировщика снаружи открыты порты 443 и 80 для HTTPS и HTTP соответственно, а также для healthcheck от яндекса
resource "yandex_vpc_security_group" "alb" {
  description = "Группа безопасности балансировщика"
  name        = "alb-${var.flow}"
  network_id = yandex_vpc_network.devops.id
  ingress {
    description    = "Allow HTTPS from internet"
    protocol       = "TCP"
    port           = 443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description    = "Allow HTTP from internet"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description    = "Health check from Yandex"
    protocol       = "TCP"
    port           = 30080
    v4_cidr_blocks = ["0.0.0.0/0", "198.18.235.0/24", "198.18.248.0/24"]
  }
  egress {
    description       = "HTTP to backend VMs"
    protocol          = "TCP"
    port              = 80
    v4_cidr_blocks = ["10.0.0.0/16"]
    
  }
  # egress {
  #   description       = "HTTPS to backend VMs"
  #   protocol          = "TCP"
  #   port              = 443
  #   v4_cidr_blocks = ["10.0.0.0/16"]
  # }
}

# Для Prometheus открыты порты для ssh с бастиона, 9100 для веб-серверов с конкретного пула их адресов, 9090 для Grafana, 9093 для ALertmanager
resource "yandex_vpc_security_group" "prom_sg" {
  name       = "prom-sg-${var.flow}"
  network_id = yandex_vpc_network.devops.id
  ingress {
    description = "SSH from bastion"
    protocol = "TCP"
    port = 22
    security_group_id = yandex_vpc_security_group.bastion.id
  }
  ingress {
    description    = "Allow Node-exporter"
    protocol       = "TCP"
    port           = 9100
    v4_cidr_blocks = ["10.0.2.0/24"]
  }
  ingress {
    description    = "Allow Node-exporter"
    protocol       = "TCP"
    port           = 9100
    v4_cidr_blocks = ["10.0.4.0/24"]
  }
  ingress {
    description    = "Allow Grafana"
    protocol       = "TCP"
    port           = 9090
    v4_cidr_blocks = ["10.0.5.0/24"]
  }
  ingress {
    description    = "Allow ALertmanager"
    protocol       = "TCP"
    port           = 9093
    v4_cidr_blocks = ["10.0.6.0/24"]
  }
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Для Elasticsearch + Logstash открыты порты для ssh с бастиона, 9200 для filebeat от веб-серверов, kibana, grafana, prometheus
resource "yandex_vpc_security_group" "elk_sg" {
  name       = "elk-sg-${var.flow}"
  network_id = yandex_vpc_network.devops.id
  ingress {
    description = "SSH from bastion"
    protocol = "TCP"
    port = 22
    security_group_id = yandex_vpc_security_group.bastion.id
  }
  ingress {
    description    = "Allow filebeat from web-servers"
    protocol       = "TCP"
    port           = 9200
    security_group_id = yandex_vpc_security_group.web_sg.id
  }
  ingress {
    description    = "Allow filebeat from kibana and grafana"
    protocol       = "TCP"
    port           = 9200
    v4_cidr_blocks = ["10.0.5.0/24"]
  }
  ingress {
    description    = "Allow filebeat from prometheus"
    protocol       = "TCP"
    port           = 9200
    v4_cidr_blocks = ["10.0.6.0/24"]
  }
  ingress {
    description    = "Allow filebeat from web-servers"
    protocol       = "TCP"
    port           = 5044
    security_group_id = yandex_vpc_security_group.web_sg.id
  }
  ingress {
    description    = "Allow filebeat from kibana and grafana"
    protocol       = "TCP"
    port           = 5044
    v4_cidr_blocks = ["10.0.5.0/24"]
  }
  ingress {
    description    = "Allow filebeat from prometheus"
    protocol       = "TCP"
    port           = 5044
    v4_cidr_blocks = ["10.0.6.0/24"]
  }
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Для Grafana открыты порты для ssh с бастиона, 3000 для доступа к самой Grafana, 9090 для Prometheus
resource "yandex_vpc_security_group" "graf_sg" {
  name       = "graf-sg-${var.flow}"
  network_id = yandex_vpc_network.devops.id
  ingress {
    description = "SSH from bastion"
    protocol = "TCP"
    port = 22
    security_group_id = yandex_vpc_security_group.bastion.id
  }
  ingress {
    description    = "Allow access people to Grafana"
    protocol       = "TCP"
    port           = 3000
    security_group_id = yandex_vpc_security_group.bastion.id
  }
  egress {
    description = "Allow Grafana to Prometheus"
    protocol = "TCP"
    port = 9090
    v4_cidr_blocks = ["10.0.6.0/24"]
  }
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# Для Kibana открыты порты для ssh с бастиона, 5601 для доступа к самой Kibana, 9200 для Elasticsearch
resource "yandex_vpc_security_group" "kib_sg" {
  name       = "kib-sg-${var.flow}"
  network_id = yandex_vpc_network.devops.id
  ingress {
    description = "SSH from bastion"
    protocol = "TCP"
    port = 22
    security_group_id = yandex_vpc_security_group.bastion.id
  }
  ingress {
    description    = "Allow access people to kibana"
    protocol       = "TCP"
    port           = 5601
    security_group_id = yandex_vpc_security_group.bastion.id
  }
  ingress {
    description    = "Allow Elasticsearch"
    protocol       = "TCP"
    port           = 9200
    v4_cidr_blocks = ["10.0.6.0/24"]
  }
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}