#!/bin/bash

# Script para configurar o serviço systemd
echo "=== Configurando serviço systemd ==="

APP_DIR="/opt/acessi"

# 1. Copiar arquivo de serviço
sudo cp acessi.service /etc/systemd/system/

# 2. Recarregar daemon do systemd
sudo systemctl daemon-reload

# 3. Habilitar o serviço para iniciar automaticamente
sudo systemctl enable acessi.service

# 4. Instalar Gunicorn no ambiente virtual se não estiver instalado
echo "Verificando instalação do Gunicorn..."
source $APP_DIR/venv/bin/activate
pip install gunicorn

# 5. Criar script de inicialização da aplicação
cat > $APP_DIR/start_app.sh << 'EOF'
#!/bin/bash
source /opt/acessi/venv/bin/activate
cd /opt/acessi
exec gunicorn --bind 127.0.0.1:5000 --workers 3 --timeout 60 app:app
EOF

chmod +x $APP_DIR/start_app.sh
sudo chown acessi:acessi $APP_DIR/start_app.sh

# 6. Iniciar o serviço
echo "Iniciando serviço..."
sudo systemctl start acessi.service

# 7. Verificar status do serviço
echo "Status do serviço:"
sudo systemctl status acessi.service --no-pager -l

# 8. Verificar se o serviço está rodando
if systemctl is-active --quiet acessi.service; then
    echo "✅ Serviço Acessi está rodando com sucesso!"
    echo "🌐 A aplicação estará disponível em http://SEU_IP_DA_VM"
else
    echo "❌ Erro ao iniciar o serviço Acessi!"
    echo "Verificando logs..."
    sudo journalctl -u acessi.service --no-pager -l
fi

echo "=== Configuração do serviço systemd concluída ==="