# Laboratório 01 — Aplicação PHP do WSL2 para rede local

## 1. Objetivo

Demonstrar a disponibilização de uma aplicação PHP executada no Debian 13 através do WSL2, permitindo seu acesso a partir de outros computadores da rede local.

## 2. Ambiente utilizado

| Componente | Tecnologia |
|---|---|
| Sistema operacional | Windows 10 Pro |
| Subsistema Linux | WSL2 |
| Distribuição | Debian 13 |
| Servidor Web | Apache |
| Linguagem | PHP 8.4 |
| Banco de dados | MariaDB |
| Comunicação | Port Proxy do Windows |
| Segurança | Firewall do Windows |
| Acesso remoto | Tailscale |

## 3. Desenvolvimento

Documentação dos procedimentos, configurações, testes de conectividade e resultados obtidos durante o laboratório.

## 4. Resultados

Consulte o artigo completo publicado no Blog:

[Aplicação PHP do WSL2 para rede local](https://programadorbasic.blogspot.com/2026/12/aplicacao-php-do-wsl2-para-rede-local.html)

## 5. Evidências dos testes
### Visão completa do cenário
![Visao completa do cenario](imagens/Aplicacao-Bidu-completo.jpg)

### Acesso pela rede local

![Acesso pela rede local](imagens/Aplicacao-Bidu.jpg)

### Acesso pelo Tailscale

![Acesso pelo Tailscale](imagens/Aplicacao-Bidu-VPN.jpg)

## 5. Próximas etapas

- Investigar a falha de acesso HTTP pelo computador SMIRNA.
- Aprofundar os testes de acesso pelo Tailscale.
- Automatizar a configuração do Port Proxy.
- Documentar aspectos de segurança e manutenção do ambiente.
