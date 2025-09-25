#!/bin/bash

# Script de configuração para deploy na Azure VM Ubuntu
# Este script configura todo o ambiente necessário para rodar o projeto

echo "=== Configurando ambiente na VM Ubuntu ==="

# 1. Atualizar sistema
echo "Atualizando sistema..."
sudo apt update && sudo apt upgrade -y

# 2. Instalar Python 3 e pip
echo "Instalando Python 3 e pip..."
sudo apt install -y python3 python3-pip python3-venv

# 3. Instalar Nginx
echo "Instalando Nginx..."
sudo apt install -y nginx

# 4. Instalar Node.js (caso necessário para ferramentas de build)
echo "Instalando Node.js..."
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# 5. Criar usuário para a aplicação
echo "Criando usuário da aplicação..."
sudo useradd -r -s /bin/bash -m -d /home/acessi acessi

# 6. Criar diretório da aplicação
echo "Criando diretório da aplicação..."
sudo mkdir -p /opt/acessi
sudo chown acessi:acessi /opt/acessi

echo "=== Configuração básica do sistema concluída ==="
echo "Execute o próximo script como usuário 'acessi' para configurar a aplicação"