#!/bin/bash

# Quick Start Script for ERPNext Docker
# This script helps you get ERPNext running quickly

echo "🚀 ERPNext Docker Quick Start"
echo "=============================="
echo ""

# Check if Docker is running
if ! docker info >/dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

echo "✅ Docker is running"

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "❌ Docker Compose is not available. Please install Docker Compose."
    exit 1
fi

echo "✅ Docker Compose is available"

# Create necessary directories
echo "📁 Creating necessary directories..."
mkdir -p sites logs backups

# Copy example env file if .env doesn't exist
if [ ! -f .env ]; then
    echo "📝 Creating .env file from example..."
    cp .env.example .env
    echo "✅ Created .env file. You can edit it to customize settings."
else
    echo "✅ .env file already exists"
fi

echo ""
echo "🔧 Starting ERPNext..."
echo "This may take several minutes on first run as it needs to:"
echo "  - Download Docker images"
echo "  - Install Frappe Framework"
echo "  - Setup database"
echo "  - Create initial site"
echo ""

# Start the application
docker-compose up -d

echo ""
echo "⏳ Waiting for services to start..."
sleep 5

# Check if services are running
echo "📊 Checking service status..."
docker-compose ps

echo ""
echo "🎉 ERPNext is starting up!"
echo ""
echo "📍 Access Information:"
echo "   URL: http://localhost:8000"
echo "   Username: Administrator"
echo "   Password: admin123"
echo ""
echo "📋 Useful Commands:"
echo "   Check logs: ./docker-erpnext.sh logs"
echo "   Stop application: ./docker-erpnext.sh stop"
echo "   Restart application: ./docker-erpnext.sh restart"
echo "   Get help: ./docker-erpnext.sh help"
echo ""
echo "⚠️  Note: It may take 5-10 minutes for the application to be fully ready"
echo "   You can monitor the progress with: ./docker-erpnext.sh logs erpnext"
echo ""
echo "🏥 If you encounter any issues, check:"
echo "   1. System has at least 4GB RAM available"
echo "   2. Ports 8000 and 3306 are not in use"
echo "   3. Docker has sufficient disk space (10GB+)"