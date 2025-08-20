variable "mysql_root_password" {
  description = "Senha do usuário root do MySQL."
  type        = string
  sensitive   = true
}

variable "mysql_password" {
  description = "Senha para o usuário 'zabbix' do banco de dados."
  type        = string
  sensitive   = true
}

variable "zabbix_web_port" {
  description = "Porta no host para acessar o frontend do Zabbix."
  type        = number
  default     = 8080
}

variable "grafana_port" {
  description = "Porta no host para acessar o Grafana."
  type        = number
  default     = 3000
}