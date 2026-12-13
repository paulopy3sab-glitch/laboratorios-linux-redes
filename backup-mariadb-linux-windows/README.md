# Laboratório 02 — Backup automatizado do MariaDB entre Linux e Windows

## 1. Objetivo

Implementar e documentar uma rotina de backup do banco de dados MariaDB executado em um servidor Debian 13, com armazenamento local e cópia automática para um computador Windows 10 por meio de SSH e SCP.

O laboratório registra uma solução desenvolvida e testada no ambiente PERGAMO (servidor Linux) e TOBI (computador Windows). Os nomes identificam os equipamentos do ambiente original; endereços de rede e credenciais foram omitidos para permitir a publicação segura.

## 2. Arquitetura do ambiente

| Função | Sistema / tecnologia |
|---|---|
| Servidor de banco de dados | Debian 13 |
| Banco de dados | MariaDB 11.8 |
| Cliente de backup | `mysqldump` |
| Automação | Bash |
| Agendamento | cron |
| Transferência | OpenSSH / SCP |
| Destino da cópia | Windows 10 com OpenSSH Server |
| Autenticação remota | Chave pública Ed25519 |

### Fluxo do backup

1. O cron inicia o script no servidor Debian.
2. O `mysqldump` exporta o banco de dados.
3. O arquivo SQL é compactado em formato TAR.GZ.
4. O conteúdo do arquivo compactado é verificado com `tar -tzf`.
5. O arquivo SQL temporário é removido após a compactação validada.
6. O arquivo TAR.GZ é enviado ao Windows por SCP.
7. Somente após a transferência bem-sucedida, são removidos os arquivos locais que ultrapassam o período de retenção configurado.

Se o dump, a compactação ou a transferência falhar, o script registra o erro e interrompe o processo. Se a transferência falhar, o arquivo compactado permanece no servidor Linux.

## 3. Preparação das credenciais MariaDB

Para não manter a senha do banco diretamente no script, foi utilizado um arquivo de opções do cliente MariaDB no diretório pessoal do usuário que executa o cron.

Exemplo de `~/.my.cnf`:

```ini
[client]
user=USUARIO_DO_BANCO
password="SENHA_DO_BANCO"
host=localhost
```

As aspas duplas foram necessárias no ambiente original porque a senha continha caractere especial. A sintaxe deve ser ajustada caso a senha contenha aspas ou barras invertidas.

Restringir o acesso ao arquivo:

```bash
chmod 600 ~/.my.cnf
```

O proprietário deve ser o próprio usuário que executa o backup. O arquivo não deve ser incluído no Git.

Teste de autenticação:

```bash
mysql --defaults-extra-file=/home/USUARIO/.my.cnf \
  -e "SELECT USER(), CURRENT_USER();"
```

Teste de exportação:

```bash
mysqldump --defaults-extra-file=/home/USUARIO/.my.cnf NOME_DO_BANCO \
  > /tmp/teste_backup.sql
```

Após conferir o resultado, remover o arquivo temporário:

```bash
rm /tmp/teste_backup.sql
```

## 4. Configuração do SSH entre Linux e Windows

A transferência automática utiliza autenticação por chave pública, evitando a necessidade de digitar a senha do Windows a cada execução.

### 4.1. Chave do cliente Linux

No servidor Debian, verificar se já existe uma chave Ed25519:

```bash
ls -la ~/.ssh/
```

Se ainda não existir, criar uma:

```bash
ssh-keygen -t ed25519
```

A chave privada permanece no servidor Linux. Somente a chave pública (`id_ed25519.pub`) deve ser instalada no Windows.

### 4.2. Arquivo de chaves para administradores do Windows

Quando o usuário remoto pertence ao grupo de administradores e o arquivo `sshd_config` contém a regra:

```text
Match Group administrators
    AuthorizedKeysFile __PROGRAMDATA__/ssh/administrators_authorized_keys
```

o OpenSSH utiliza o arquivo:

```text
C:\ProgramData\ssh\administrators_authorized_keys
```

Nesse cenário, a chave pública do Linux deve ser colocada nesse arquivo, uma linha por chave.

No PowerShell executado como Administrador, ajustar as permissões:

```powershell
icacls C:\ProgramData\ssh\administrators_authorized_keys /inheritance:r
icacls C:\ProgramData\ssh\administrators_authorized_keys /grant "*S-1-5-32-544:F"
icacls C:\ProgramData\ssh\administrators_authorized_keys /grant "*S-1-5-18:F"

Restart-Service sshd
```

Os SIDs representam o grupo Administradores e a conta SYSTEM, respectivamente. O uso dos SIDs evita dependência do idioma do Windows.

### 4.3. Verificação da identidade do servidor

Na primeira conexão, o SSH apresenta a identificação (fingerprint) do servidor remoto. Antes de aceitá-la, conferir o fingerprint diretamente no Windows:

```powershell
ssh-keygen -lf C:\ProgramData\ssh\ssh_host_ed25519_key.pub
```

Se o servidor for reinstalado ou suas chaves de host forem renovadas, o cliente Linux poderá avisar que a identificação mudou. Depois de confirmar o novo fingerprint por um canal confiável, remover apenas o registro antigo correspondente:

```bash
ssh-keygen -f ~/.ssh/known_hosts -R NOME_OU_IP_DO_WINDOWS
```

Reconectar e aceitar a nova identificação somente após a conferência.

### 4.4. Testes de conexão e transferência

Testar a conexão sem senha:

```bash
ssh USUARIO_WINDOWS@HOST_WINDOWS
```

Testar o envio de um arquivo:

```bash
echo "Teste de transferencia" > /tmp/teste_ssh.txt
scp /tmp/teste_ssh.txt USUARIO_WINDOWS@HOST_WINDOWS:"E:/backup/diretorio/"
```

No Windows, verificar o conteúdo do arquivo recebido:

```powershell
Get-Content E:\backup\diretorio\teste_ssh.txt
```

A sintaxe do caminho remoto deve ser confirmada no ambiente Windows utilizado.

## 5. Script de backup

O script utilizado neste laboratório foi desenvolvido em Bash e instalado no servidor PERGAMO no seguinte caminho:

```text
/usr/local/sbin/backup_getarsab.sh
```

Para publicação no GitHub, foi disponibilizado um modelo genérico, sem credenciais ou informações particulares do ambiente:

[`scripts/backup_mariadb.sh.example`](scripts/backup_mariadb.sh.example)

O arquivo publicado é um exemplo de referência. Ele utiliza valores fictícios que devem ser substituídos antes de qualquer utilização. Não é uma cópia necessariamente idêntica ao script instalado no servidor de produção.

Principais etapas da rotina:

1. Geração do dump do banco MariaDB com `mysqldump`.
2. Compactação do arquivo SQL no formato TAR.GZ.
3. Verificação da estrutura do arquivo compactado com `tar -tzf`.
4. Remoção do arquivo SQL temporário após a compactação validada.
5. Transferência do arquivo compactado para o Windows por SCP.
6. Preservação do backup local caso a transferência falhe.
7. Remoção dos backups locais com mais de 15 dias, somente após uma transferência bem-sucedida.

O script registra as etapas executadas e as falhas encontradas em seu arquivo de log.

**Observação:** a verificação com `tar -tzf` confirma que o arquivo compactado pode ser lido e que sua estrutura TAR é válida. Ela não comprova, por si só, que o banco de dados poderá ser restaurado. Para isso, são necessários testes específicos de restauração.
 
## 6. Agendamento com cron

No PERGAMO, o agendamento foi configurado no `crontab` do usuário `pregis`, responsável pela execução da rotina de backup.

A entrada utilizada executa o script no início de cada hora:

```cron
0 * * * * /usr/local/sbin/backup_getarsab.sh >> /home/pregis/backup/backup.log 2>&1
```

O redirecionamento `>>` acrescenta as mensagens ao arquivo de log, preservando os registros anteriores. O trecho `2>&1` envia também as mensagens de erro para o mesmo arquivo.

Para consultar os agendamentos do usuário:

```bash
crontab -l
```

O script também realiza a limpeza dos backups locais com mais de 15 dias, mas somente após uma transferência bem-sucedida para o Windows.

**Importante:** essa política de retenção é aplicada no PERGAMO. Os arquivos transferidos para o Windows permanecem armazenados no destino, sem uma rotina automática de exclusão configurada neste laboratório.

## 7. Testes realizados e problemas encontrados

Durante a implantação, foram realizados testes para verificar a geração dos backups, a comunicação entre Linux e Windows e o funcionamento da transferência por SSH/SCP.

### 7.1. Testes realizados

| Teste | Resultado |
|---|---|
| Geração do dump do MariaDB | Executado |
| Compactação no formato TAR.GZ | Executada |
| Verificação da estrutura do arquivo compactado com `tar -tzf` | Executada |
| Preservação do backup local após falha na transferência | Confirmada |
| Instalação do OpenSSH Server no Windows | Confirmada |
| Configuração do serviço `sshd` para inicialização automática | Realizada |
| Conexão SSH do PERGAMO para o TOBI por hostname e IP | Testada com autenticação por chave pública, sem solicitação de senha. |
| Transferência de arquivo de teste por SCP | Concluída |
| Verificação do arquivo recebido no Windows | Confirmada |

### 7.2. Problemas encontrados

**Problema 1 — Conexão recusada**

Inicialmente, as tentativas de conexão apresentaram a mensagem:

```text
Connection refused
```

O serviço OpenSSH Server (sshd) no Windows não estava em execução quando foi verificado. Ele foi iniciado e configurado para inicialização automática, restabelecendo a disponibilidade do serviço.

**Problema 2 — Falha na verificação da identidade do servidor**

Após iniciar o serviço, as tentativas de transferência passaram a apresentar:

```text
Host key verification failed
```

O PERGAMO ainda não possuía o registro correspondente ao endereço IP `IP_DO_WINDOWS` no arquivo `known_hosts`.

Antes de aceitar a nova identificação, foi comparada a impressão digital (fingerprint) da chave ED25519 apresentada pelo Windows com a obtida diretamente no servidor.

Após confirmar que eram iguais, a identidade do TOBI foi aceita e registrada.

**Problema 3 — Validação da transferência**

Com a conexão SSH estabelecida, foi realizado um teste independente utilizando SCP para transferir o arquivo `/etc/hostname` do PERGAMO para o diretório de backup do Windows.

O arquivo foi recebido corretamente, confirmando a comunicação e a permissão de gravação no destino.

### 7.3. Comportamento em caso de falha

Durante o período em que a transferência não estava funcionando, os backups continuaram sendo gerados e preservados no armazenamento local do PERGAMO.

Esse comportamento é importante porque impede que uma indisponibilidade temporária do Windows ou da conexão SSH provoque a perda imediata das cópias locais.

A transferência foi testada separadamente após a correção da conexão. A validação completa da rotina periódica após essa correção deve ser acompanhada pelos registros de execução do cron.

## 8. Segurança e limitações

A rotina foi desenvolvida considerando alguns cuidados para proteger as credenciais, os arquivos de backup e a comunicação entre os equipamentos.

### 8.1. Cuidados de segurança

- Não publicar arquivos `.my.cnf`, senhas, chaves privadas, dumps SQL ou arquivos de backup no GitHub.
- Proteger o arquivo de credenciais MariaDB com permissão `600`, restringindo seu acesso ao usuário responsável pela execução.
- Manter a chave privada SSH exclusivamente no servidor Linux. Somente a chave pública deve ser instalada no Windows.
- Não desativar a verificação da identidade do servidor SSH para contornar problemas de autenticação.
- Manter cópias de backup em local distinto do servidor de produção.

### 8.2. Limitações da solução

- A transferência SCP confirma que o comando de cópia foi concluído, mas não garante, isoladamente, a integridade do conteúdo recebido.
- A rotina ainda não realiza comparação de checksums entre o arquivo local e a cópia no Windows.
- A verificação com `tar -tzf` confirma a legibilidade e a estrutura do arquivo compactado, mas não comprova que o banco de dados poderá ser restaurado.
- Ainda não foram realizados testes de restauração em ambiente separado.
- A retenção automática está configurada somente no armazenamento local do PERGAMO. O Windows não possui uma política automática de exclusão dos backups antigos neste laboratório.

## 9. Melhorias futuras

Embora a rotina de backup esteja automatizada, existem melhorias que podem ampliar a segurança, a capacidade de diagnóstico e a confiabilidade do processo.

As próximas evoluções planejadas são:

1. **Verificação de integridade com SHA-256:** calcular o checksum do arquivo no PERGAMO e compará-lo com o arquivo recebido no Windows.
2. **Notificação de falhas:** implementar um mecanismo de alerta quando ocorrerem erros na geração, compactação ou transferência dos backups.
3. **Testes periódicos de restauração:** realizar a recuperação do banco em ambiente separado, verificando se os arquivos permitem reconstruir os dados.
4. **Cópia adicional:** avaliar o armazenamento de uma segunda cópia em outro equipamento ou local físico.

**Status:** as melhorias acima ainda não foram implementadas nesta versão do laboratório. O SHA-256 e os testes de restauração permanecem como atividades futuras.

## 10. Conclusão

Este laboratório resultou no desenvolvimento e na implantação de uma rotina automatizada de backup do MariaDB, executada em um servidor Debian 13, com armazenamento local e transferência de cópias para um computador Windows 10.

A solução utiliza Bash, `mysqldump`, TAR.GZ, cron, OpenSSH e SCP, com autenticação por chave pública Ed25519.

Além da automação, o desenvolvimento permitiu praticar conceitos importantes de administração de infraestrutura Linux e integração entre sistemas operacionais, incluindo:

- Gerenciamento de permissões e credenciais.
- Administração de banco de dados MariaDB.
- Desenvolvimento de scripts Bash.
- Agendamento de tarefas com cron.
- Configuração de SSH e autenticação por chave pública.
- Transferência segura de arquivos entre Linux e Windows.
- Diagnóstico de falhas de conexão e autenticação.
- Organização e documentação de procedimentos técnicos.

O laboratório também evidenciou a importância de preservar cópias locais em caso de falha na transferência e de complementar a verificação dos arquivos com testes de integridade e restauração.

A experiência serviu como exercício prático de administração de sistemas e infraestrutura, além de produzir uma solução que pode ser aprimorada continuamente.
