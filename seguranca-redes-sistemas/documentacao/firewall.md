# Firewall - Controle de Tráfego com iptables

## 1. Objetivo

Documentar a configuração do firewall nos roteadores R-01 e R-02 do laboratório de Segurança de Redes e Sistemas, desenvolvido no ambiente de simulação CORE.

O controle de tráfego foi implementado utilizando o iptables, com políticas padrão de bloqueio na cadeia `FORWARD` e regras específicas para permitir a comunicação entre as redes internas e o acesso à Internet.

No R-01, também foi implementado um mecanismo de bloqueio dinâmico integrado ao Snort, permitindo que atividades identificadas como portscan acionem automaticamente uma regra de descarte.

## 2. Topologia e identificação das redes

| Rede | Endereço | Finalidade |
|---|---|---|
| Rede A | 172.27.66.32/29 | Rede interna |
| Rede B | 192.168.66.0/27 | Rede do SERVER-01 |
| Enlace R-01/R-02 | 200.77.77.128/30 | Comunicação entre roteadores |
| Rede PC-04 | 10.0.0.0/24 | Rede de origem do teste |

### 2.1. Interfaces dos roteadores

**R-01**

| Interface | Endereço IP | Conexão |
|---|---|---|
| eth0 | 200.77.77.129/30 | Enlace com R-02 |
| eth1 | 172.27.66.33/29 | Rede A |
| eth2 | 10.0.4.16/24 | Rede de acesso à Internet |
| eth3 | 10.0.0.1/24 | Rede do PC-04 |

**R-02**

| Interface | Endereço IP | Conexão |
|---|---|---|
| eth0 | 200.77.77.130/30 | Enlace com R-01 |
| eth1 | 192.168.66.1/27 | Rede B |

## 3. Políticas do firewall

Nos dois roteadores, a cadeia `FORWARD` utiliza a política padrão:

```bash
iptables -P FORWARD DROP
```

Essa política determina que os pacotes encaminhados pelo roteador sejam descartados quando não corresponderem a uma regra que permita sua passagem.

As cadeias `INPUT` e `OUTPUT` apresentam política padrão `ACCEPT` na configuração verificada.

As regras documentadas neste arquivo correspondem à tabela `filter` do iptables.

A política `DROP` da cadeia `FORWARD` aplica-se ao tráfego que atravessa o roteador. Ela não representa, por si só, uma política de bloqueio das conexões destinadas ao próprio roteador (`INPUT`) ou originadas nele (`OUTPUT`).

## 4. Configuração do R-01

O R-01 atua como roteador da topologia, permitindo o encaminhamento entre as redes internas e o acesso à Internet.

Também concentra o Snort, o monitoramento de portscan e o mecanismo de bloqueio automático.

### 4.1. Regras da cadeia FORWARD

A configuração verificada no R-01 apresenta as seguintes regras:

| Ordem | Interface de entrada | Interface de saída | Origem | Destino | Ação |
|---|---|---|---|---|---|
| 1 | eth3 | Qualquer | 10.0.0.20 | 192.168.66.10 | DROP |
| 2 | Qualquer | Qualquer | Qualquer | Qualquer | ACCEPT (RELATED,ESTABLISHED) |
| 3 | eth1 | eth0 | 172.27.66.32/29 | 192.168.66.0/27 | ACCEPT |
| 4 | eth0 | eth1 | 192.168.66.0/27 | 172.27.66.32/29 | ACCEPT |
| 5 | eth1 | eth2 | 172.27.66.32/29 | Qualquer | ACCEPT |
| 6 | eth0 | eth2 | 192.168.66.0/27 | Qualquer | ACCEPT |

A regra 2 permite pacotes pertencentes a conexões já estabelecidas ou relacionadas, identificadas pelo conntrack por meio dos estados `RELATED` e `ESTABLISHED`.

As regras 3 e 4 permitem novas conexões entre as redes A e B.

As regras 5 e 6 permitem novas conexões originadas nas redes A e B em direção à rede de acesso à Internet.

### 4.2. Bloqueio dinâmico

A primeira regra da cadeia `FORWARD` corresponde ao bloqueio automático aplicado durante o experimento de portscan:

```text
DROP all -- eth3 * 10.0.0.20 192.168.66.10
```

Essa regra descarta o tráfego encaminhado que entra pela interface `eth3`, com origem no PC-04 (`10.0.0.20`) e destino no SERVER-01 (`192.168.66.10`).

O bloqueio não está limitado a uma porta ou protocolo específico.

A regra foi inserida pelo script:

```text
/usr/local/sbin/bloqueia-portscan.sh
```

O script é acionado pelo monitor:

```text
/usr/local/sbin/monitora-portscan.sh
```

A integração entre Snort, monitoramento e firewall está descrita no documento `snort.md`.

## 5. Configuração do R-02

O R-02 também utiliza a política padrão `DROP` na cadeia `FORWARD`.

Sua configuração permite o encaminhamento entre as redes A e B e o acesso da Rede B em direção à rede externa por meio do R-01.

### 5.1. Regras da cadeia FORWARD

A configuração verificada apresenta:

| Ordem | Interface de entrada | Interface de saída | Origem | Destino | Ação |
|---|---|---|---|---|---|
| 1 | Qualquer | Qualquer | Qualquer | Qualquer | ACCEPT |
| 2 | eth1 | eth0 | 192.168.66.0/27 | 172.27.66.32/29 | ACCEPT (RELATED,ESTABLISHED) |
| 3 | eth0 | eth1 | 172.27.66.32/29 | 192.168.66.0/27 | ACCEPT |
| 4 | eth1 | eth0 | 192.168.66.0/27 | Qualquer | ACCEPT |

A regra 1 permite pacotes pertencentes a conexões estabelecidas ou relacionadas.

As regras 2 e 3 permitem novas conexões entre as redes A e B.

A regra 4 permite novas conexões originadas na Rede B em direção ao R-01, para acesso à rede externa.

O R-02 não possui o mecanismo de bloqueio dinâmico implementado no R-01.

## 6. Integração com o Snort

No R-01, o firewall foi integrado ao sistema de detecção de intrusão Snort.

O funcionamento implementado segue esta sequência:

1. O PC-04 executa uma varredura de portas contra o SERVER-01.
2. O Snort identifica a atividade por meio do preprocessor `sfportscan`.
3. O evento é registrado em `/var/log/snort/portscan.log`.
4. O script `monitora-portscan.sh` identifica o evento.
5. O monitor aciona `bloqueia-portscan.sh`.
6. O script insere uma regra `DROP` na primeira posição da cadeia `FORWARD` do R-01.

A inserção na primeira posição garante que o bloqueio seja avaliado antes das regras gerais de permissão.

## 7. Teste e validação do bloqueio

O teste foi realizado utilizando o PC-04 como origem e o SERVER-01 como destino.

A varredura TCP foi executada com:

```bash
nmap -sS -Pn -p 1-100 192.168.66.10
```

Após a detecção pelo Snort, o mecanismo automático inseriu a regra de bloqueio no R-01.

Em seguida, foi realizada uma nova tentativa de acesso à porta TCP 80:

```bash
nmap -sS -Pn -p 80 192.168.66.10
```

O resultado apresentou:

```text
80/tcp filtered http
```

O estado `filtered` indica que o Nmap não conseguiu determinar se a porta estava aberta ou fechada, pois a filtragem impediu uma resposta conclusiva.

A verificação dos contadores do firewall R-01 confirmou dois pacotes descartados pela regra `DROP`.

As regras temporárias utilizadas para permitir a varredura durante o experimento foram removidas ao final do teste.

## 8. Evidências

Os registros utilizados para comprovar a configuração e os resultados estão disponíveis em:

```text
evidencias/portscan/
```

Entre os arquivos estão:

| Arquivo | Evidência |
|---|---|
| `01-snort-portscan.log` | Detecção do portscan pelo Snort. |
| `02-monitor-bloqueio.log` | Acionamento do script de bloqueio. |
| `03-firewall-R-01.txt` | Regras e contadores do firewall R-01. |
| `04-firewall-R-02.txt` | Regras do firewall R-02. |
| `05-nmap-pos-bloqueio.txt` | Resultado da tentativa de conexão após o bloqueio. |
| `relato_iptables.txt` | Registro histórico anterior das regras do firewall R-01. |

## 9. Observações técnicas

- As regras apresentadas representam o estado verificado durante a documentação do laboratório.
- O bloqueio dinâmico foi aplicado no R-01.
- A regra dinâmica descarta todo o tráfego entre o IP de origem e o IP de destino especificados, independentemente de protocolo ou porta.
- As regras temporárias utilizadas durante o teste foram removidas.
- A documentação das regras NAT não faz parte deste levantamento.
- A regra de bloqueio dinâmico foi inserida em tempo de execução e sua persistência após reinicialização não foi validada.

## 10. Considerações finais

O laboratório demonstrou a utilização do iptables para controlar o tráfego entre redes, aplicando uma política padrão de bloqueio e permissões específicas de encaminhamento.

Também foi demonstrada a integração entre o Snort e o firewall do R-01, permitindo que uma atividade de portscan identificada pelo IDS desencadeasse automaticamente uma ação de bloqueio.

O experimento comprovou, por meio dos registros do Snort, dos scripts e dos contadores do firewall, o funcionamento do mecanismo de detecção e bloqueio implementado.
