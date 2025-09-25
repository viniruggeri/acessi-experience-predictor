#!/bin/bash

# Script mestre para deploy completo
echo "=== Deploy Automático do Projeto Acessi na Azure VM Ubuntu ==="

# Verificar se está rodando como root
if [[ $EUID -eq 0 ]]; then
   echo "Este script não deve ser executado como root"
   exit 1
fi

# Configurações
APP_DIR="/opt/acessi"
VENV_DIR="$APP_DIR/venv"

echo "🚀 Iniciando processo de deploy..."

# Passo 1: Configurar sistema
echo "📦 Passo 1/5: Configurando sistema..."
chmod +x setup_system.sh
sudo ./setup_system.sh

if [ $? -ne 0 ]; then
    echo "❌ Erro na configuração do sistema!"
    exit 1
fi

# Passo 2: Configurar aplicação
echo "🐍 Passo 2/5: Configurando aplicação Python..."
sudo su - acessi -c "cd /opt/acessi && chmod +x setup_app.sh && ./setup_app.sh"

if [ $? -ne 0 ]; then
    echo "❌ Erro na configuração da aplicação!"
    exit 1
fi

# Passo 3: Configurar Nginx
echo "🌐 Passo 3/5: Configurando Nginx..."
chmod +x setup_nginx.sh
sudo ./setup_nginx.sh

if [ $? -ne 0 ]; then
    echo "❌ Erro na configuração do Nginx!"
    exit 1
fi

# Passo 4: Configurar serviço systemd
echo "⚙️ Passo 4/5: Configurando serviço systemd..."
chmod +x setup_service.sh
sudo ./setup_service.sh

if [ $? -ne 0 ]; then
    echo "❌ Erro na configuração do serviço!"
    exit 1
fi

# Passo 5: Testes finais
echo "🧪 Passo 5/5: Executando testes finais..."

# Aguardar serviços iniciarem
sleep 5

# Verificar se serviços estão rodando
if systemctl is-active --quiet acessi.service && systemctl is-active --quiet nginx; then
    echo "✅ Deploy concluído com sucesso!"
    echo ""
    echo "🎉 Sua aplicação está disponível em:"
    echo "   Frontend: http://$(curl -s ifconfig.me)/"
    echo "   API: http://$(curl -s ifconfig.me)/predict"
    echo ""
    echo "📊 Status dos serviços:"
    sudo systemctl status acessi.service --no-pager -l
    echo ""
    sudo systemctl status nginx --no-pager -l
else
    echo "❌ Algum serviço não está funcionando corretamente!"
    echo "Verificando logs..."
    sudo journalctl -u acessi.service --no-pager -l | tail -20
    exit 1
fi

echo ""
echo "📚 Para mais informações, consulte o arquivo DEPLOY_GUIDE.md"
echo "🔧 Para monitoramento, use: sudo journalctl -u acessi.service -f"