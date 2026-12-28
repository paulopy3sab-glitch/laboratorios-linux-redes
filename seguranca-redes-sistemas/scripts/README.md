# Scripts de Monitoramento e Bloqueio de Port Scan

## 1. Objetivo

Este diretório contém os scripts desenvolvidos para automatizar a identificação e o bloqueio de atividades de varredura de portas (Port Scan) no laboratório de Segurança de Redes e Sistemas.

A solução utiliza o Snort como sistema de detecção de intrusões (IDS) e o iptables como mecanismo de controle e bloqueio do tráfego de rede.

## 2. Scripts disponíveis

### monitora-portscan.sh

Responsável por acompanhar os registros de detecção produzidos pelo Snort, identificando eventos relacionados a atividades de Port Scan.

Ao identificar uma ocorrência relevante, aciona o mecanismo de bloqueio.

### bloqueia-portscan.sh

Responsável por aplicar regras de bloqueio no firewall iptables, impedindo novas tentativas de acesso provenientes do endereço IP identificado como origem da atividade suspeita.

## 3. Funcionamento da solução

O processo de detecção e bloqueio ocorre da seguinte maneira:

1. O Snort monitora o tráfego de rede e identifica atividades suspeitas.
2. Os eventos detectados são registrados nos arquivos de log.
3. O script monitora-portscan.sh acompanha os registros do Snort.
4. Ao identificar uma ocorrência, o mecanismo de bloqueio é acionado.
5. O script bloqueia-portscan.sh acrescenta uma regra ao iptables para impedir o tráfego proveniente da origem identificada.

## 4. Requisitos

Para o funcionamento da solução, são necessários:

- Sistema operacional Linux.
- Snort instalado e configurado.
- Regras de detecção de Port Scan habilitadas.
- iptables instalado e operacional.
- Permissões administrativas para aplicação das regras de firewall.

## 5. Instalação

Os scripts devem ser disponibilizados no diretório `/usr/local/sbin/` do roteador responsável pelo monitoramento.

A instalação pode ser realizada utilizando:

```bash
sudo install -m 750 monitora-portscan.sh /usr/local/sbin/
sudo install -m 750 bloqueia-portscan.sh /usr/local/sbin/
```

Antes da execução, devem ser conferidos os caminhos dos arquivos de log, as configurações de monitoramento e os parâmetros utilizados pelos scripts.

## 6. Testes realizados

A solução foi testada no laboratório virtualizado utilizando o ambiente CORE.

O computador PC-04 foi utilizado para simular uma origem de atividade suspeita, realizando uma varredura de portas contra o servidor interno.

A atividade foi identificada pelo Snort e o mecanismo automatizado aplicou regras de bloqueio no iptables.

Os resultados podem ser consultados no diretório:

`evidencias/portscan/`

## 7. Observações

Esta implementação foi desenvolvida para fins didáticos e experimentais em ambiente virtualizado.

As regras de firewall e os mecanismos de bloqueio devem ser avaliados e adaptados antes de sua utilização em ambientes de produção.

Os scripts devem ser analisados antes da execução, especialmente quanto aos caminhos dos arquivos, interfaces de rede e regras de firewall utilizadas.

## 8. Projeto

Repositório principal:

https://github.com/paulopy3sab-glitch/laboratorios-linux-redes

Laboratório de Segurança de Redes e Sistemas:

https://github.com/paulopy3sab-glitch/laboratorios-linux-redes/tree/main/seguranca-redes-sistemas
