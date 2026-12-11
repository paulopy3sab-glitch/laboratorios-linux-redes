
# Configuração do ambiente — WSL2 e rede local

## 1. Arquitetura do ambiente

O laboratório utiliza um computador Windows 10 Pro como sistema hospedeiro, executando o Debian 13 através do WSL2.

Dentro do Debian estão instalados os serviços necessários para executar a aplicação GETAR.

| Componente | Tecnologia |
|---|---|
| Sistema hospedeiro | Windows 10 Pro |
| Subsistema Linux | WSL2 |
| Distribuição | Debian 13 |
| Servidor Web | Apache 2.4.71 |
| Linguagem | PHP 8.4.27 |
| Banco de dados | MariaDB 11.8.6 |
| Aplicação | GETAR |
| Acesso remoto | Tailscale |

O Apache atende às solicitações HTTP na porta 80 dentro do Debian.

Para permitir o acesso externo, foi utilizado o recurso Port Proxy do Windows, disponibilizando a porta 8080 do computador hospedeiro.

## 2. Configuração do Port Proxy

O encaminhamento de portas foi realizado através do comando `netsh interface portproxy`.

Comando utilizado como modelo:

```powershell
netsh interface portproxy add v4tov4 listenaddress=0.0.0.0 listenport=8080 connectaddress=IP_DO_WSL2 connectport=80
```

### Parâmetros utilizados

| Parâmetro | Configuração |
|---|---|
| listenaddress | 0.0.0.0 |
| listenport | 8080 |
| connectaddress | Endereço IPv4 do Debian WSL2 |
| connectport | 80 |

O endereço `0.0.0.0` permite que o encaminhamento escute em todas as interfaces IPv4 do Windows.

**Importante:** o endereço IP do WSL2 pode mudar após reinicializações. A atualização automática do Port Proxy será tratada em uma próxima etapa do projeto.

### Consultar a configuração

Para visualizar as regras existentes:

```powershell
netsh interface portproxy show all
```

## 3. Configuração do Firewall do Windows

Foi criada uma regra de entrada para permitir conexões TCP na porta 8080, provenientes da rede local.

Comando utilizado:

```powershell
New-NetFirewallRule -DisplayName "GETAR - WSL2 HTTP 8080" -Direction Inbound -Protocol TCP -LocalPort 8080 -RemoteAddress 10.1.3.0/24 -Action Allow -Profile Private
```

### Características da regra

| Propriedade | Valor |
|---|---|
| Enabled | True |
| Direction | Inbound |
| Action | Allow |
| Profile | Private |
| Protocol | TCP |
| LocalPort | 8080 |
| RemoteAddress | 10.1.3.0/24 |

O objetivo foi limitar o acesso permitido por essa regra à rede doméstica utilizada nos testes.

**Observação de segurança:** o Port Proxy realiza o encaminhamento das conexões, mas não substitui o controle de acesso. As restrições de origem são aplicadas pelas regras do Firewall do Windows.

## 4. Testes de acesso pela rede local

Foram utilizados dois computadores para validar a publicação do serviço.

### 4.1 Acesso pelo próprio TOBI

Foi realizado um teste de acesso ao Apache utilizando o endereço disponibilizado pelo Windows através do Port Proxy.

O resultado confirmou que o encaminhamento de solicitações para o Debian WSL2 estava funcionando.

### 4.2 Acesso pelo notebook BIDU

O segundo teste foi realizado a partir do notebook BIDU, conectado à mesma rede local.

Endereço utilizado:

```text
http://10.1.3.4:8080/getarsab/
```

Comando executado:

```powershell
curl.exe -I http://10.1.3.4:8080/getarsab/
```

Resultado obtido:

```text
HTTP/1.1 200 OK
Server: Apache/2.4.71 (Debian)
Content-Type: text/html; charset=UTF-8
```

O navegador também apresentou corretamente a página de autenticação do GETAR.

O teste confirmou a comunicação entre computadores distintos da rede local.

## 5. Acesso remoto utilizando Tailscale

Foi realizado um teste de acesso ao servidor utilizando a VPN privada Tailscale.

O teste partiu do notebook BIDU, utilizando o endereço Tailscale do computador TOBI.

Comando utilizado:

```powershell
curl.exe -I http://IP_TAILSCALE_DO_TOBI:8080
```

O endereço acima é um modelo. Deve ser substituído pelo endereço Tailscale efetivamente utilizado.

Resultado obtido:

```text
HTTP/1.1 200 OK
Server: Apache/2.4.71 (Debian)
Content-Type: text/html
```

O resultado confirmou que o serviço Apache hospedado no Debian WSL2 estava acessível pelo endereço Tailscale do Windows.

**Observação:** este teste validou a raiz do Apache. A validação específica da aplicação GETAR pela VPN permanece pendente.

## 6. Evidências dos testes

As capturas de tela dos experimentos estão disponíveis na pasta `imagens/`.

### Acesso pela rede local

![Acesso pela rede local](imagens/Aplicacao-Bidu.jpg)

### Acesso pelo Tailscale

![Acesso pelo Tailscale](imagens/Aplicacao-Bidu-VPN.jpg)

## 7. Referência

Artigo original publicado no Blog:

[Aplicação PHP do WSL2 para rede local](https://programadorbasic.blogspot.com/2026/12/aplicacao-php-do-wsl2-para-rede-local.html)
## 8. Resultados alcançados

Os experimentos permitiram validar diferentes aspectos da comunicação entre o Windows, o Debian WSL2 e outros computadores.

| Experimento | Resultado |
|---|---|
| Apache no Debian WSL2 | Funcionando |
| Port Proxy do Windows | Funcionando |
| Acesso pelo TOBI | Validado |
| Acesso pelo BIDU na rede local | Validado |
| Acesso pelo Tailscale à raiz do Apache | Validado |
| Acesso HTTP pelo SMIRNA | Pendente |
| Acesso à aplicação GETAR pelo Tailscale | Pendente |

O laboratório demonstrou a possibilidade de disponibilizar serviços executados no WSL2 para outros computadores, utilizando recursos nativos do Windows e uma VPN privada.

## 9. Conclusão

A experiência permitiu aprofundar conhecimentos sobre virtualização leve com WSL2, serviços Linux, encaminhamento de portas, firewall e conectividade entre computadores.

Além da configuração técnica, os testes demonstraram a importância de analisar separadamente as diferentes camadas de comunicação, evitando concluir que uma conexão TCP bem-sucedida representa necessariamente o funcionamento completo de uma aplicação HTTP.

Os resultados obtidos servirão de base para novos experimentos relacionados à administração de infraestrutura Linux e redes.

## 10. Próximas etapas

- Investigar a falha de comunicação HTTP no SMIRNA.
- Validar o acesso completo à aplicação GETAR pelo Tailscale.
- Automatizar a atualização do endereço IP do WSL2 no Port Proxy.
- Investigar a persistência das configurações após reinicializações.
- Aprofundar os controles de segurança do ambiente.
