# 🚀 Configuração Docker para ERPNext - Resumo

## 📁 Arquivos Criados

Esta configuração Docker foi criada com sucesso para seu repositório ERPNext. Os seguintes arquivos foram adicionados:

### Arquivos Principais
- **`Dockerfile`** - Imagem Docker personalizada para ERPNext
- **`docker-compose.yml`** - Orquestração completa dos serviços
- **`docker-entrypoint.sh`** - Script de inicialização inteligente
- **`.env`** - Variáveis de ambiente (configurações atuais)
- **`.env.example`** - Exemplo de configurações
- **`.dockerignore`** - Arquivos ignorados no build

### Scripts de Gerenciamento
- **`docker-erpnext.sh`** - Script completo de gerenciamento
- **`quick-start.sh`** - Script de início rápido

### Configurações
- **`config/mariadb.cnf`** - Configuração otimizada do MariaDB
- **`DOCKER_README.md`** - Documentação completa

## 🐳 Serviços Configurados

1. **erpnext** - Aplicação principal ERPNext/Frappe
2. **db** - MariaDB 10.6 otimizado
3. **redis_cache** - Cache Redis
4. **redis_queue** - Fila Redis para jobs
5. **worker_default** - Worker para jobs padrão
6. **worker_short** - Worker para jobs curtos
7. **worker_long** - Worker para jobs longos
8. **scheduler** - Agendador de tarefas

## 🎯 Como Executar

### Método 1: Script de Início Rápido (Recomendado)
```bash
cd /home/pedro/projetos/erpnext/erpnext
./quick-start.sh
```

### Método 2: Script de Gerenciamento
```bash
cd /home/pedro/projetos/erpnext/erpnext
./docker-erpnext.sh start
```

### Método 3: Docker Compose Manual
```bash
cd /home/pedro/projetos/erpnext/erpnext
docker-compose up -d
```

## 🌐 Acesso

Após a inicialização (5-10 minutos):
- **URL**: http://localhost:8000
- **Usuário**: Administrator
- **Senha**: admin123

## 🔧 Comandos Úteis

```bash
# Ver status
./docker-erpnext.sh status

# Ver logs
./docker-erpnext.sh logs

# Parar aplicação
./docker-erpnext.sh stop

# Reiniciar
./docker-erpnext.sh restart

# Shell no contêiner
./docker-erpnext.sh shell

# Fazer backup
./docker-erpnext.sh backup

# Ver ajuda
./docker-erpnext.sh help
```

## ⚙️ Características da Configuração

### 🎨 Recursos Implementados
- ✅ Multi-stage build otimizado
- ✅ Configuração automática do Frappe Bench
- ✅ Instalação automática do ERPNext
- ✅ Workers em background para processamento
- ✅ Scheduler para tarefas agendadas
- ✅ Persistência de dados em volumes
- ✅ Health checks para monitoramento
- ✅ Configuração otimizada do MariaDB
- ✅ Logs centralizados
- ✅ Scripts de gerenciamento
- ✅ Documentação completa

### 🔒 Segurança e Produção
- Usuário não-root no contêiner
- Variáveis de ambiente para senhas
- Volumes para persistência de dados
- Health checks para alta disponibilidade
- Configuração de rede isolada

### 🛠️ Desenvolvimento
- Modo desenvolvedor habilitado por padrão
- Hot reload para mudanças
- Logs detalhados
- Shell interativo para debug

## 📊 Requisitos do Sistema

- **RAM**: Mínimo 4GB, recomendado 8GB+
- **Disco**: Mínimo 10GB livres
- **CPU**: 2+ cores recomendado
- **Docker**: Versão 20.10+
- **Docker Compose**: Versão 2.0+

## 🚨 Primeiros Passos Importantes

1. **Verifique os requisitos do sistema**
2. **Execute o quick-start.sh**
3. **Aguarde 5-10 minutos para inicialização completa**
4. **Acesse http://localhost:8000**
5. **Faça login com Administrator/admin123**

## 🔧 Personalização

### Mudando Senhas
Edite o arquivo `.env`:
```bash
DB_ROOT_PASSWORD=sua_senha_super_secreta
ADMIN_PASSWORD=sua_senha_admin
```

### Mudando Porta
Edite `docker-compose.yml`:
```yaml
ports:
  - "8080:8000"  # Muda para porta 8080
```

### Modo Produção
Edite `.env`:
```bash
DEVELOPER_MODE=0
```

## 🎉 Pronto!

Sua aplicação ERPNext está configurada e pronta para executar com Docker! 

Use o comando `./quick-start.sh` para começar imediatamente.

Para suporte e documentação adicional, consulte o arquivo `DOCKER_README.md`.