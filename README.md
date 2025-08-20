# Zabbix e Grafana com Docker e Terraform

Este projeto provisiona um ambiente completo de monitoramento com Zabbix e Grafana, utilizando Docker para os serviços e Terraform para gerenciar a infraestrutura como código.

## Serviços
- Zabbix Server 7.0
- Zabbix Frontend
- Banco de Dados MySQL 8.0
- Grafana (com plugin do Zabbix pré-instalado)

## Pré-requisitos
- Docker
- Terraform

## Como Usar
1. Clone este repositório.
2. Crie um arquivo `terraform.tfvars` a partir do exemplo `terraform.tfvars.example` e preencha com suas senhas.
3. Execute `terraform init` para baixar os providers.
4. Execute `terraform apply` para criar e iniciar os contêineres.

## Acesso
- **Zabbix Frontend:** `http://localhost:8080` (Login: Admin / Senha: zabbix)
- **Grafana:** `http://localhost:3000` (Login: admin / Senha: admin)