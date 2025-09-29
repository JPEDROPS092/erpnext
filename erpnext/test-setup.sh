#!/bin/bash

# Script de teste da configuração Docker ERPNext
echo "🧪 Testando configuração Docker do ERPNext..."

# Verificar se estamos no diretório correto
if [ ! -f "docker-compose.yml" ]; then
    echo "❌ Erro: Execute este script no diretório que contém docker-compose.yml"
    exit 1
fi

# Função para verificar se um comando existe
check_command() {
    if ! command -v $1 &> /dev/null; then
        echo "❌ $1 não está instalado"
        return 1
    else
        echo "✅ $1 está disponível"
        return 0
    fi
}

echo ""
echo "📋 Verificando pré-requisitos..."

# Verificar Docker
check_command docker
docker_ok=$?

# Verificar Docker Compose
if check_command docker-compose || docker compose version &> /dev/null; then
    echo "✅ Docker Compose está disponível"
    compose_ok=0
else
    echo "❌ Docker Compose não está disponível"
    compose_ok=1
fi

# Verificar se Docker está rodando
if docker info >/dev/null 2>&1; then
    echo "✅ Docker daemon está rodando"
    daemon_ok=0
else
    echo "❌ Docker daemon não está rodando"
    daemon_ok=1
fi

echo ""
echo "🔍 Verificando arquivos de configuração..."

# Lista de arquivos necessários
required_files=(
    "Dockerfile"
    "docker-compose.yml"
    "docker-entrypoint.sh"
    ".env.example"
    "config/mariadb.cnf"
)

files_ok=0
for file in "${required_files[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file existe"
    else
        echo "❌ $file não encontrado"
        files_ok=1
    fi
done

echo ""
echo "🧪 Testando sintaxe do docker-compose..."
if docker-compose config --quiet; then
    echo "✅ docker-compose.yml está válido"
    syntax_ok=0
else
    echo "❌ Erro na sintaxe do docker-compose.yml"
    syntax_ok=1
fi

echo ""
echo "🎯 Verificando variáveis de ambiente..."
if [ -f ".env" ]; then
    echo "✅ Arquivo .env existe"
    source .env
    echo "   - SITE_NAME: ${SITE_NAME:-localhost}"
    echo "   - DEVELOPER_MODE: ${DEVELOPER_MODE:-1}"
    echo "   - DB_NAME: ${DB_NAME:-erpnext}"
else
    echo "⚠️  Arquivo .env não existe, será usado .env.example"
fi

echo ""
echo "🔍 Verificando portas..."

# Verificar porta 8000
if netstat -tuln 2>/dev/null | grep -q ":8000 "; then
    echo "⚠️  Porta 8000 já está em uso"
    port_warning=1
else
    echo "✅ Porta 8000 está disponível"
    port_warning=0
fi

# Verificar porta 3306
if netstat -tuln 2>/dev/null | grep -q ":3306 "; then
    echo "⚠️  Porta 3306 já está em uso (isso pode ser normal se você já tem MySQL/MariaDB)"
    port_warning=1
else
    echo "✅ Porta 3306 está disponível"
fi

echo ""
echo "💾 Verificando espaço em disco..."
available_space=$(df . | awk 'NR==2 {print $4}')
if [ "$available_space" -gt 10485760 ]; then  # 10GB em KB
    echo "✅ Espaço em disco suficiente ($(( available_space / 1024 / 1024 ))GB disponível)"
else
    echo "⚠️  Espaço em disco pode ser insuficiente ($(( available_space / 1024 / 1024 ))GB disponível, recomendado 10GB+)"
fi

echo ""
echo "📊 Resumo da verificação:"
echo "========================"

overall_status=0

if [ $docker_ok -eq 0 ] && [ $compose_ok -eq 0 ] && [ $daemon_ok -eq 0 ]; then
    echo "✅ Pré-requisitos: OK"
else
    echo "❌ Pré-requisitos: FALHA"
    overall_status=1
fi

if [ $files_ok -eq 0 ] && [ $syntax_ok -eq 0 ]; then
    echo "✅ Configuração: OK"
else
    echo "❌ Configuração: FALHA" 
    overall_status=1
fi

if [ $port_warning -eq 0 ]; then
    echo "✅ Portas: OK"
else
    echo "⚠️  Portas: AVISOS"
fi

echo ""
if [ $overall_status -eq 0 ]; then
    echo "🎉 Configuração está pronta!"
    echo ""
    echo "🚀 Para iniciar o ERPNext:"
    echo "   ./quick-start.sh"
    echo ""
    echo "📚 Para ver todas as opções:"
    echo "   ./docker-erpnext.sh help"
    echo ""
    echo "📖 Para documentação completa:"
    echo "   cat DOCKER_README.md"
else
    echo "❌ Existem problemas que precisam ser resolvidos antes de continuar."
fi

exit $overall_status