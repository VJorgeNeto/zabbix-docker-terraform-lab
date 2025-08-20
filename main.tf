# Bloco de configuração do Terraform e do provider Docker
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

provider "docker" {}

# 1. Rede Virtual para os contêineres se comunicarem
resource "docker_network" "zabbix_net" {
  name = "zabbix-net"
}

# 2. Volumes para persistência de dados
resource "docker_volume" "mysql_data" {
  name = "zabbix-mysql-data"
}

resource "docker_volume" "grafana_data" {
  name = "grafana-data"
}

# 3. Contêiner do Banco de Dados MySQL
resource "docker_container" "mysql_server" {
  name  = "mysql-server"
  image = "mysql:8.0"
  restart = "always"
  networks_advanced {
    name = docker_network.zabbix_net.name
  }
  
  env = [
    "MYSQL_ROOT_PASSWORD=${var.mysql_root_password}",
    "MYSQL_DATABASE=zabbix",
    "MYSQL_USER=zabbix",
    "MYSQL_PASSWORD=${var.mysql_password}",
  ]
  
  volumes {
    volume_name = docker_volume.mysql_data.name
    container_path = "/var/lib/mysql"
  }
}

# 4. Contêiner do Zabbix Server
resource "docker_container" "zabbix_server" {
  name  = "zabbix-server"
  # CORREÇÃO FINAL: Usando a tag 'latest', a mais estável e recomendada.
  image = "zabbix/zabbix-server-mysql:latest"
  restart = "always"
  networks_advanced {
    name = docker_network.zabbix_net.name
  }
  
  depends_on = [docker_container.mysql_server]
  
  env = [
    "ZBX_DB_SERVER_HOST=mysql-server",
    "MYSQL_DATABASE=zabbix",
    "MYSQL_USER=zabbix",
    "MYSQL_PASSWORD=${var.mysql_password}",
  ]
  
  ports {
    internal = 10051
    external = 10051
  }
}

# 5. Contêiner do Zabbix Frontend (Web)
resource "docker_container" "zabbix_web" {
  name  = "zabbix-web"
  # CORREÇÃO FINAL: Usando a tag 'latest' correspondente.
  image = "zabbix/zabbix-web-apache-mysql:latest"
  restart = "always"
  networks_advanced {
    name = docker_network.zabbix_net.name
  }
  
  depends_on = [docker_container.zabbix_server]
  
  env = [
    "ZBX_SERVER_HOST=zabbix-server",
    "ZBX_DB_SERVER_HOST=mysql-server",
    "MYSQL_DATABASE=zabbix",
    "MYSQL_USER=zabbix",
    "MYSQL_PASSWORD=${var.mysql_password}",
    "PHP_TZ=America/Sao_Paulo",
  ]
  
  ports {
    internal = 8080
    external = var.zabbix_web_port
  }
}

# 6. Contêiner do Grafana
resource "docker_container" "grafana" {
  name  = "grafana"
  image = "grafana/grafana:latest"
  restart = "always"
  networks_advanced {
    name = docker_network.zabbix_net.name
  }
  
  depends_on = [docker_container.zabbix_web]

  volumes {
    volume_name    = docker_volume.grafana_data.name
    container_path = "/var/lib/grafana"
  }
  
  ports {
    internal = 3000
    external = var.grafana_port
  }

  env = [
    "GF_INSTALL_PLUGINS=alexanderzobnin-zabbix-app"
  ]
}