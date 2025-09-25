#!/bin/bash

# Script para configurar a aplicação
# Execute este script como usuário 'acessi' ou substitua por seu usuário

APP_DIR="/opt/acessi"
VENV_DIR="$APP_DIR/venv"

echo "=== Configurando aplicação Python ==="

# 1. Navegar para diretório da aplicação
cd $APP_DIR

# 2. Criar ambiente virtual Python
echo "Criando ambiente virtual..."
python3 -m venv $VENV_DIR
source $VENV_DIR/bin/activate

# 3. Instalar dependências Python
echo "Instalando dependências Python..."
pip install --upgrade pip
pip install flask flask-cors pandas scikit-learn xgboost numpy shap gunicorn

# 4. Configurar variáveis de ambiente
echo "Configurando variáveis de ambiente..."
cat > $APP_DIR/.env << EOF
FLASK_ENV=production
FLASK_APP=app.py
PORT=5000
HOST=0.0.0.0
EOF

echo "=== Configuração da aplicação concluída ==="
echo "Copie os arquivos do projeto para $APP_DIR"
echo "Certifique-se de que o modelo está em $APP_DIR/models/melhor_modelo.pkl"