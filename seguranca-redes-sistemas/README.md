# Laboratório de Segurança de Redes e Sistemas

## 1. Apresentação

Este projeto apresenta a implementação de um laboratório de Segurança de Redes e Sistemas, desenvolvido com o simulador **CORE (Common Open Research Emulator)**.

O ambiente foi desenvolvido com o objetivo de estudar e demonstrar conceitos de segurança de redes, monitoramento de tráfego, detecção de atividades suspeitas e controle de acesso por meio de regras de firewall.

A topologia utiliza roteadores, estações de trabalho e um servidor, permitindo realizar testes controlados de comunicação e segurança.

## 2. Objetivos

- Construir uma topologia de rede segmentada utilizando o CORE.
- Configurar roteadores Linux para encaminhamento de pacotes.
- Implementar regras de filtragem com iptables.
- Instalar e configurar o Snort como sistema de detecção de intrusão (IDS).
- Identificar atividades de varredura de portas (portscan).
- Automatizar o bloqueio de tráfego suspeito por meio de scripts Bash.
- Registrar os resultados dos experimentos e preservar evidências técnicas.

## 3. Ambiente utilizado

| Componente | Tecnologia |
|---|---|
| Sistema operacional da VM | Ubuntu Server 22.04.5 |
| Simulador de redes | CORE 9.2.1 |
| Sistema de detecção de intrusão | Snort 2.9.15.1 |
| Firewall | iptables |
| Linguagem dos scripts | Bash |
| Ferramenta de análise de portas | Nmap |
| Virtualização | Oracle VirtualBox |

## 4. Topologia de rede

A topologia é composta por dois roteadores Linux, uma estação de origem para os testes de segurança e um servidor de destino.

![Topologia do laboratório](imagens/topologia-laboratorio.png)

| Equipamento | Endereço IP | Função |
|---|---|---|
| PC-04 | 10.0.0.20 | Estação de origem dos testes |
| R-01 | 10.0.0.1 / 200.77.77.129 | Roteador, IDS e firewall |
| R-02 | 200.77.77.130 | Roteador intermediário |
| SERVER-01 | 192.168.66.10 | Servidor de destino |

As redes utilizadas no laboratório são:

- Rede do PC-04: `10.0.0.0/24`.
- Rede A: `172.27.66.32/29`.
- Enlace entre R-01 e R-02: `200.77.77.128/30`.
- Rede B: `192.168.66.0/27`.

O R-01 realiza a inspeção do tráfego por meio do Snort e aplica regras de filtragem com iptables.

O R-02 participa do encaminhamento do tráfego entre as redes internas.

## 5. Experimento: detecção e bloqueio de portscan

Foi implementado um mecanismo de detecção e resposta automática a atividades de varredura de portas.

O funcionamento ocorre da seguinte forma:

1. O PC-04 executa uma varredura TCP contra o SERVER-01.
2. O Snort identifica a atividade suspeita por meio do preprocessor `sfportscan`.
3. O script `monitora-portscan.sh` acompanha o log de detecção.
4. Ao identificar um evento de portscan, o monitor aciona o script `bloqueia-portscan.sh`.
5. O script insere uma regra `DROP` na cadeia `FORWARD` do firewall do R-01.
6. Uma nova tentativa de acesso permite validar o efeito do bloqueio por meio do Nmap.

O teste demonstrou a integração entre o IDS, os scripts de monitoramento e o firewall.

Após a aplicação do bloqueio, uma nova tentativa de acesso à porta TCP 80 do SERVER-01 apresentou o estado `filtered` no Nmap. O resultado confirmou a atuação da regra de filtragem no R-01.

## 6. Documentação

A documentação técnica e os registros dos experimentos estão organizados nas seguintes pastas:

### Documentação técnica

- [Snort — configuração e funcionamento](documentacao/snort.md)
- [Firewall — regras de filtragem com iptables](documentacao/firewall.md)

### Evidências do experimento

- [Detecção e bloqueio de Portscan](evidencias/portscan/)

## 7. Considerações finais

O laboratório permitiu aplicar conceitos de segurança de redes em um ambiente controlado, integrando ferramentas de monitoramento, detecção de intrusão e filtragem de pacotes.

A atividade demonstrou como ferramentas nativas do Linux e scripts Bash podem trabalhar em conjunto para identificar e bloquear tráfego considerado suspeito.

O projeto também serviu como exercício prático de administração Linux, redes de computadores, firewall e segurança de sistemas.

## 8. Aviso

Este laboratório foi desenvolvido exclusivamente para fins educacionais, em ambiente de simulação isolado.

Os testes de varredura e bloqueio foram realizados em equipamentos virtuais pertencentes à topologia do laboratório.
