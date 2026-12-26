# Evidências -- Detecção e bloqueio de Portscan

## 1. Objetivo

Registrar os resultados do teste de detecção de varredura de portas (portscan) e do bloqueio automático implementado no roteador R-01.

O experimento foi realizado no ambiente de simulação CORE, utilizando o PC-04 como origem da atividade e o SERVER-01 como destino.

## 2. Identificação dos equipamentos

| Equipamento | Endereço IP | Função |
|---|---|---|
| PC-04 | 10.0.0.20 | Origem do portscan |
| R-01 | 200.77.77.129 / 10.0.0.1 | Roteador, IDS e firewall |
| R-02 | 200.77.77.130 | Roteador intermediário |
| SERVER-01 | 192.168.66.10 | Servidor de destino |

## 3. Funcionamento do mecanismo

1. O PC-04 executou uma varredura TCP contra o SERVER-01.
2. O Snort, no R-01, identificou a atividade por meio do preprocessor `sfportscan`.
3. O script `monitora-portscan.sh` identificou o evento no log do Snort.
4. O monitor acionou o script `bloqueia-portscan.sh`.
5. O script inseriu uma regra `DROP` na cadeia `FORWARD` do firewall do R-01.
6. Uma nova tentativa de acesso à porta TCP 80 apresentou o estado `filtered` no Nmap.
7. O contador da regra `DROP` registrou dois pacotes descartados durante as tentativas de acesso posteriores à aplicação do bloqueio.

## 4. Arquivos de evidência

| Arquivo | Descrição |
|---|---|
| `01-snort-portscan.log` | Registro da detecção de portscan pelo Snort. |
| `02-monitor-bloqueio.log` | Registro do monitor identificando o evento e acionando o bloqueio. |
| `03-firewall-R-01.txt` | Regras e contadores do firewall R-01 após o bloqueio e a remoção da regra temporária. |
| `04-firewall-R-02.txt` | Regras do firewall R-02 após a remoção da liberação temporária. |
| `05-nmap-pos-bloqueio.txt` | Resultado do teste Nmap realizado após o bloqueio. |
| `relato_iptables.txt` | Registro anterior do firewall R-01, preservado para comparação histórica. |

## 5. Resultado

O teste demonstrou a integração entre o Snort, o script de monitoramento e o script de bloqueio por meio do firewall iptables.

A detecção foi registrada no log do Snort, o monitor identificou o evento e o script inseriu a regra de bloqueio no R-01.

A tentativa posterior de conexão à porta TCP 80 apresentou o estado `filtered`. O contador da regra `DROP` registrou dois pacotes descartados durante as tentativas de acesso posteriores à aplicação do bloqueio.

As regras temporárias utilizadas para permitir a varredura foram removidas ao final do teste.

## 6. Observações

- O experimento foi realizado dentro da topologia simulada no CORE.
- O PC-04 representa a origem da atividade de varredura.
- O bloqueio foi aplicado no R-01, não no R-02.
- Os arquivos desta pasta preservam as saídas coletadas durante o experimento.
- A regra de bloqueio considera os endereços IP de origem e destino, descartando o tráfego independentemente do protocolo ou da porta utilizada.
- A persistência da regra de bloqueio dinâmico após a reinicialização do R-01 não foi validada.
