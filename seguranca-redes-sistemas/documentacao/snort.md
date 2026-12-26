# Snort - Sistema de Detecção de Intrusão (IDS)

## 1. Objetivo

Documentar a instalação, configuração e utilização do Snort no roteador R-01, dentro do laboratório de Segurança de Redes e Sistemas desenvolvido no ambiente de simulação CORE.

O Snort foi utilizado como IDS (Intrusion Detection System), com a finalidade de identificar atividades suspeitas de varredura de portas (portscan) direcionadas ao servidor SERVER-01.

Neste laboratório, sua detecção foi integrada a scripts de monitoramento e bloqueio automático, utilizando o firewall iptables do R-01.

## 2. Ambiente de execução

| Item | Configuração |
|---|---|
| Equipamento | R-01 |
| Sistema operacional do laboratório | Ubuntu Server 22.04 |
| Snort | 2.9.15.1 |
| Interface monitorada | eth3 |
| Rede interna protegida (HOME_NET) | 172.27.66.32/29 e 192.168.66.0/27 |
| Servidor de destino | SERVER-01 |
| IP do servidor | 192.168.66.10 |

A interface `eth3` conecta o R-01 à rede do PC-04, de onde foi originado o teste de varredura.

## 3. Configuração do Snort

Arquivo principal de configuração:

```text
/etc/snort/snort.conf
```

### 3.1. Definição das redes

Foi configurada a variável `HOME_NET` para identificar as redes internas relevantes para o monitoramento:

```text
ipvar HOME_NET [172.27.66.32/29,192.168.66.0/27]
ipvar EXTERNAL_NET any
```

A variável `HOME_NET` inclui as redes A e B da topologia.

### 3.2. Detecção de portscan

Foi habilitado o preprocessor `sfportscan`, responsável pela identificação de atividades de varredura de portas:

```text
preprocessor sfportscan: proto { all } memcap { 10000000 } sense_level { medium } logfile { /var/log/snort/portscan.log }
```

O nível de sensibilidade configurado foi `medium`.

Os eventos identificados são registrados em:

```text
/var/log/snort/portscan.log
```

### 3.3. Regras locais

O arquivo de regras locais utilizado foi:

```text
/etc/snort/rules/local.rules
```

Foi adicionada uma regra para identificar tentativas de conexão TCP à porta 80 do SERVER-01, originadas no PC-04:

```text
# Trabalho final
alert tcp 10.0.0.20 any -> 192.168.66.10 80 (msg:"INTRUSO - Tentativa HTTP ao SERVER-01"; sid:1000001; rev:1;)
```

A regra gera um alerta quando o tráfego corresponde às condições especificadas.

O preprocessor `sfportscan` atua separadamente na identificação de padrões de varredura de portas.

Vamos deixar ainda mais clara a diferença entre os dois mecanismos:
- `sfportscan`: identifica padrões de varredura de portas.
- `local.rules`: identifica tentativas de conexão TCP à porta 80 do SERVER-01, conforme a regra criada.

## 4. Validação e inicialização

Antes da execução, a configuração foi validada com:

```bash
snort -T -c /etc/snort/snort.conf -i eth3 -u snort -g snort -l /var/log/snort
```

A validação foi concluída com sucesso.

A inicialização do Snort no ambiente CORE foi realizada manualmente, em segundo plano:

```bash
snort -D -c /etc/snort/snort.conf -i eth3 -u snort -g snort -l /var/log/snort -A fast
```

A execução foi verificada com:

```bash
pgrep -a snort
```

**Observação:** nos nós do CORE utilizados neste laboratório, o `systemd` não está disponível como gerenciador de serviços. Portanto, a inicialização documentada corresponde ao procedimento manual testado. A inicialização automática após reinicialização não foi validada.

## 5. Registros e arquivos de log

Os registros do Snort são armazenados em:

```text
/var/log/snort/
```

Entre os arquivos utilizados no laboratório estão:

| Arquivo | Finalidade |
|---|---|
| `portscan.log` | Registro dos eventos identificados pelo `sfportscan`. |
| `alert` | Registro de alertas do Snort. |
| `snort.alert.fast` | Saída de alertas no formato rápido. |

O arquivo `portscan.log` foi utilizado pelo script de monitoramento para identificar os eventos de varredura.

## 6. Integração com o monitoramento e o firewall

A detecção de portscan foi integrada a dois scripts executados no R-01:

- `monitora-portscan.sh`: acompanha os registros do Snort e identifica eventos de portscan.
- `bloqueia-portscan.sh`: recebe os endereços IP de origem e destino e insere uma regra `DROP` na cadeia `FORWARD` do iptables.

O fluxo implementado foi:

1. O Snort identifica a atividade de portscan.
2. O evento é registrado em `portscan.log`.
3. O script de monitoramento acompanha o arquivo e identifica o evento.
4. O monitor aciona o script de bloqueio.
5. O script insere uma regra de descarte no firewall do R-01.

**Importante:** a regra `DROP` aplicada pelo script bloqueia todo o tráfego encaminhado pela interface `eth3` que tenha como origem o IP identificado e como destino o IP informado. Portanto, o bloqueio não se restringe à porta 80 nem ao protocolo TCP.
A implementação do firewall e dos scripts de bloqueio é detalhada no documento `firewall.md`.

## 7. Resultado do teste

Durante o experimento, o PC-04 (`10.0.0.20`) executou uma varredura TCP contra o SERVER-01 (`192.168.66.10`).

O Snort identificou a atividade por meio do preprocessor `sfportscan`, registrando o evento em `portscan.log`.

O monitoramento identificou o registro e acionou o script de bloqueio, que inseriu uma regra `DROP` no firewall do R-01.

Uma tentativa posterior de acesso à porta TCP 80 apresentou o estado `filtered` no Nmap. O contador da regra de bloqueio registrou dois pacotes descartados.

Os registros e saídas utilizados para comprovar o experimento estão disponíveis em:

```text
evidencias/portscan/
```

## 8. Considerações finais

O experimento demonstrou a utilização do Snort para detecção de atividades de varredura de portas em uma topologia de rede simulada.

Também foi demonstrada sua integração com scripts em Bash e com o firewall iptables, permitindo que um evento identificado pelo IDS desencadeasse uma ação automática de bloqueio no roteador R-01.

A documentação registra as configurações e os procedimentos efetivamente testados no laboratório.
