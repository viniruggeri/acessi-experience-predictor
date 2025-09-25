#!/bin/bash

# Script para configurar o Nginx
echo "=== Configurando Nginx ==="

# 1. Copiar configuração do Nginx
sudo cp nginx_config.conf /etc/nginx/sites-available/acessi

# 2. Criar link simbólico para habilitar o site
sudo ln -sf /etc/nginx/sites-available/acessi /etc/nginx/sites-enabled/

# 3. Remover configuração padrão do Nginx
sudo rm -f /etc/nginx/sites-enabled/default

# 4. Testar configuração do Nginx
echo "Testando configuração do Nginx..."
sudo nginx -t

if [ $? -eq 0 ]; then
    echo "Configuração do Nginx válida!"
    
    # 5. Reiniciar Nginx
    sudo systemctl restart nginx
    sudo systemctl enable nginx
    
    echo "Nginx configurado e iniciado com sucesso!"
    echo "Status do Nginx:"
    sudo systemctl status nginx --no-pager -l
else
    echo "ERRO: Configuração do Nginx inválida!"
    exit 1
fi

# 6. Configurar firewall para permitir HTTP/HTTPS
echo "Configurando firewall..."
sudo ufw allow 'Nginx Full'
sudo ufw allow OpenSSH
sudo ufw --force enable

echo "=== Configuração do Nginx concluída ==="