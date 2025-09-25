#!/bin/bash

# Script para transferir arquivos do projeto para a VM
# Execute este script na sua máquina local

VM_IP="SEU_IP_DA_VM"  # Substitua pelo IP real da sua VM
VM_USER="acessi"       # Usuário na VM
APP_DIR="/opt/acessi"

echo "=== Transferindo arquivos para a VM ==="

# Criar arquivo temporário com estrutura necessária
echo "Compactando projeto..."
tar -czf projeto_acessi.tar.gz \
    app.py \
    requirements.txt \
    src/ \
    models/ \
    data/ \
    web/

# Transferir arquivo para VM
echo "Transferindo para VM..."
scp projeto_acessi.tar.gz $VM_USER@$VM_IP:~

# Conectar na VM e extrair arquivos
ssh $VM_USER@$VM_IP << 'ENDSSH'
# Extrair arquivos no diretório correto
sudo tar -xzf ~/projeto_acessi.tar.gz -C /opt/acessi/
sudo chown -R acessi:acessi /opt/acessi/

# Remover arquivo temporário
rm ~/projeto_acessi.tar.gz

echo "Arquivos extraídos em /opt/acessi/"
ENDSSH

# Remover arquivo local
rm projeto_acessi.tar.gz

echo "=== Transferência concluída ==="