# ERPNext Docker Setup

Este diretório contém a configuração Docker para executar o ERPNext em contêineres.

## 🚀 Início Rápido

### Pré-requisitos

- Docker (versão 20.10+)
- Docker Compose (versão 2.0+)
- Git
- 4GB+ de RAM disponível
- 10GB+ de espaço em disco

### Instalação e Execução

1. **Clone e navegue para o diretório:**
   ```bash
   cd /home/pedro/projetos/erpnext/erpnext
   ```

2. **Configure as variáveis de ambiente (opcional):**
   ```bash
   cp .env.example .env
   # Edite o arquivo .env conforme necessário
   ```

3. **Inicie a aplicação:**
   ```bash
   ./docker-erpnext.sh start
   ```

4. **Acesse a aplicação:**
   - URL: http://localhost:8000
   - Usuário: Administrator
   - Senha: admin123 (ou a configurada em ADMIN_PASSWORD)

## 📋 Comandos Disponíveis

Use o script `docker-erpnext.sh` para gerenciar a aplicação:

```bash
# Iniciar a aplicação
./docker-erpnext.sh start

# Parar a aplicação
./docker-erpnext.sh stop

# Reiniciar a aplicação
./docker-erpnext.sh restart

# Ver status dos contêineres
./docker-erpnext.sh status

# Ver logs
./docker-erpnext.sh logs

# Ver logs de um serviço específico
./docker-erpnext.sh logs erpnext

# Abrir shell no contêiner
./docker-erpnext.sh shell

# Fazer backup
./docker-erpnext.sh backup

# Rebuild das imagens
./docker-erpnext.sh build

# Limpar tudo (CUIDADO: Remove todos os dados)
./docker-erpnext.sh cleanup
```

## 🐳 Estrutura dos Serviços

A configuração Docker inclui os seguintes serviços:

- **erpnext**: Aplicação principal ERPNext
- **db**: Banco de dados MariaDB
- **redis_cache**: Cache Redis
- **redis_queue**: Fila Redis para jobs
- **worker_default**: Worker para jobs padrão
- **worker_short**: Worker para jobs curtos
- **worker_long**: Worker para jobs longos
- **scheduler**: Agendador de tarefas

## ⚙️ Configuração

### Variáveis de Ambiente

Edite o arquivo `.env` para personalizar:

```bash
# Database Configuration
DB_ROOT_PASSWORD=admin123
DB_NAME=erpnext
DB_USER=erpnext
DB_PASSWORD=erpnext123

# Site Configuration
SITE_NAME=localhost
ADMIN_PASSWORD=admin123

# Development Configuration
DEVELOPER_MODE=1
```

### Portas

- **8000**: ERPNext web interface
- **3306**: MariaDB (para acesso externo, se necessário)

## 📁 Volumes e Dados

Os seguintes diretórios são criados para persistência de dados:

- `./sites/`: Sites do Frappe/ERPNext
- `./logs/`: Logs da aplicação
- `db_data`: Dados do MariaDB
- `redis_cache_data`: Dados do Redis Cache
- `redis_queue_data`: Dados do Redis Queue

## 🔧 Desenvolvimento

### Modo de Desenvolvimento

Por padrão, a aplicação roda em modo de desenvolvimento (`DEVELOPER_MODE=1`). Para produção, altere para `0`.

### Customizações

1. **Apps Customizados**: Adicione seus apps no diretório `apps/`
2. **Configurações**: Modifique os arquivos em `config/`
3. **Scripts**: Use o `docker-erpnext.sh` como base para seus próprios scripts

### Debugging

```bash
# Ver logs em tempo real
./docker-erpnext.sh logs

# Entrar no contêiner para debug
./docker-erpnext.sh shell erpnext

# Verificar status dos serviços
./docker-erpnext.sh status
```

## 🛠️ Solução de Problemas

### Problemas Comuns

1. **Porta 8000 já está em uso:**
   ```bash
   # Altere a porta no docker-compose.yml
   ports:
     - "8080:8000"  # Use 8080 em vez de 8000
   ```

2. **Banco de dados não inicializa:**
   ```bash
   # Verifique os logs do banco
   ./docker-erpnext.sh logs db
   
   # Se necessário, remova o volume e reinicie
   docker-compose down -v
   ./docker-erpnext.sh start
   ```

3. **Aplicação não responde:**
   ```bash
   # Reinicie os serviços
   ./docker-erpnext.sh restart
   
   # Verifique recursos do sistema
   docker stats
   ```

4. **Erro de memória:**
   ```bash
   # Aumente a memória disponível para o Docker
   # Ou reduza o número de workers no docker-compose.yml
   ```

### Logs Úteis

```bash
# Todos os logs
./docker-erpnext.sh logs

# Log específico do ERPNext
./docker-erpnext.sh logs erpnext

# Log do banco de dados
./docker-erpnext.sh logs db

# Logs dos workers
./docker-erpnext.sh logs worker_default
```

## 🔒 Segurança

### Para Produção

1. **Altere as senhas padrão**
2. **Configure SSL/TLS**
3. **Use secrets do Docker para senhas**
4. **Configure firewall adequado**
5. **Faça backups regulares**

### Backup e Restore

```bash
# Criar backup
./docker-erpnext.sh backup

# Os backups ficam em ./backups/
ls -la backups/
```

## 📚 Recursos Adicionais

- [Documentação oficial do ERPNext](https://docs.erpnext.com/)
- [Frappe Framework Docs](https://frappeframework.com/docs)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [ERPNext Docker Hub](https://hub.docker.com/r/frappe/erpnext-worker)

## 🤝 Contribuições

Para contribuir com melhorias nesta configuração Docker:

1. Faça um fork do repositório
2. Crie uma branch para sua feature
3. Faça commit das suas mudanças
4. Abra um Pull Request

## 📄 Licença

Este projeto segue a mesma licença do ERPNext (GPL v3).