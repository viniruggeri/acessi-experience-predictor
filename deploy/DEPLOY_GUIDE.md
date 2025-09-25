# Guia Completo de Deploy na Azure VM Ubuntu

## 📋 Pré-requisitos

- Conta na Azure
- Chaves SSH configuradas
- Projeto Acessi local

## 🚀 Passo 1: Criar VM Ubuntu na Azure

### 1.1 Portal Azure
1. Acesse o [Portal Azure](https://portal.azure.com)
2. Clique em "Criar um recurso" > "Máquina Virtual"
3. Configure a VM:
   - **Assinatura**: Sua assinatura Azure
   - **Grupo de recursos**: Crie ou selecione um grupo
   - **Nome da VM**: `vm-acessi-production`
   - **Região**: Escolha a mais próxima dos usuários
   - **Imagem**: Ubuntu Server 22.04 LTS
   - **Tamanho**: Standard B2s (2 vCPUs, 4 GB RAM) - mínimo recomendado
   - **Autenticação**: Chave pública SSH
   - **Portas**: SSH (22), HTTP (80), HTTPS (443)

### 1.2 Configurações de Rede
```bash
# Grupos de segurança de rede (NSG)
- SSH (porta 22): Permitir do seu IP
- HTTP (porta 80): Permitir de qualquer lugar
- HTTPS (porta 443): Permitir de qualquer lugar
```

### 1.3 Finalizar criação
- Revisar configurações
- Criar a VM (pode levar 3-5 minutos)
- Anotar o **IP público** da VM

## 🔧 Passo 2: Configurar a VM

### 2.1 Conectar via SSH
```bash
ssh azureuser@SEU_IP_DA_VM
```

### 2.2 Executar scripts de configuração

**Na VM, execute os comandos:**

```bash
# Baixar os arquivos de deploy (substitua pela sua localização)
wget https://raw.githubusercontent.com/seu-repo/deploy/setup_system.sh
wget https://raw.githubusercontent.com/seu-repo/deploy/setup_app.sh
wget https://raw.githubusercontent.com/seu-repo/deploy/setup_nginx.sh
wget https://raw.githubusercontent.com/seu-repo/deploy/setup_service.sh
wget https://raw.githubusercontent.com/seu-repo/deploy/nginx_config.conf
wget https://raw.githubusercontent.com/seu-repo/deploy/acessi.service
wget https://raw.githubusercontent.com/seu-repo/deploy/gunicorn_config.py

# Dar permissões de execução
chmod +x *.sh

# 1. Configurar sistema
sudo ./setup_system.sh

# 2. Trocar para usuário acessi
sudo su - acessi

# 3. Configurar aplicação
./setup_app.sh
```

## 📁 Passo 3: Transferir Arquivos do Projeto

### 3.1 Da sua máquina local:

```bash
# Método 1: Usando SCP (mais simples)
scp -r . azureuser@SEU_IP_DA_VM:~/projeto_acessi/

# Método 2: Usando o script fornecido
chmod +x deploy/transfer_files.sh
# Editar o arquivo e substituir SEU_IP_DA_VM pelo IP real
./deploy/transfer_files.sh
```

### 3.2 Na VM, mover arquivos para local correto:
```bash
sudo cp -r ~/projeto_acessi/* /opt/acessi/
sudo chown -R acessi:acessi /opt/acessi/
```

## ⚙️ Passo 4: Configurar Serviços

### 4.1 Na VM (como usuário azureuser):

```bash
cd ~/
# Configurar Nginx
sudo ./setup_nginx.sh

# Configurar serviço systemd
sudo ./setup_service.sh

# Criar diretórios de log
sudo mkdir -p /var/log/acessi
sudo chown acessi:acessi /var/log/acessi
```

### 4.2 Instalar dependências Python:
```bash
sudo su - acessi
cd /opt/acessi
source venv/bin/activate
pip install -r requirements.txt
```

## 🧪 Passo 5: Testar a Aplicação

### 5.1 Verificar serviços:
```bash
# Status do serviço Python
sudo systemctl status acessi.service

# Status do Nginx
sudo systemctl status nginx

# Verificar se as portas estão abertas
sudo netstat -tlnp | grep :80
sudo netstat -tlnp | grep :5000
```

### 5.2 Testar API:
```bash
# Teste interno na VM
curl -X POST http://localhost:5000/predict \
  -H "Content-Type: application/json" \
  -d '{"test": "data"}'

# Teste externo (do seu navegador)
http://SEU_IP_DA_VM/
```

## 🔒 Passo 6: Configurações de Segurança

### 6.1 Configurar SSL/HTTPS (Opcional mas recomendado):
```bash
# Instalar Certbot
sudo apt install certbot python3-certbot-nginx

# Obter certificado SSL (substitua seu-dominio.com)
sudo certbot --nginx -d seu-dominio.com
```

### 6.2 Configurar firewall:
```bash
# Verificar status do firewall
sudo ufw status

# Permitir apenas portas necessárias
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw enable
```

### 6.3 Configurar backup automático:
```bash
# Criar script de backup
sudo crontab -e

# Adicionar linha para backup diário às 2h da madrugada:
0 2 * * * tar -czf /home/azureuser/backup-$(date +\%Y\%m\%d).tar.gz /opt/acessi/
```

## 📊 Passo 7: Monitoramento

### 7.1 Logs da aplicação:
```bash
# Logs do serviço Python
sudo journalctl -u acessi.service -f

# Logs do Nginx
sudo tail -f /var/log/nginx/acessi_access.log
sudo tail -f /var/log/nginx/acessi_error.log

# Logs da aplicação
sudo tail -f /var/log/acessi/error.log
sudo tail -f /var/log/acessi/access.log
```

### 7.2 Comandos úteis de manutenção:
```bash
# Reiniciar aplicação
sudo systemctl restart acessi.service

# Reiniciar Nginx
sudo systemctl restart nginx

# Ver status da VM
htop
df -h
free -m
```

## 🎯 Resumo dos Endpoints

Após o deploy completo, sua aplicação estará disponível em:

- **Frontend**: `http://SEU_IP_DA_VM/`
- **API de Previsão**: `http://SEU_IP_DA_VM/predict`

## ❗ Solução de Problemas

### Problema: Serviço não inicia
```bash
# Verificar logs
sudo journalctl -u acessi.service --no-pager -l

# Verificar permissões
ls -la /opt/acessi/
sudo chown -R acessi:acessi /opt/acessi/
```

### Problema: Nginx retorna 502
```bash
# Verificar se o serviço Python está rodando
sudo systemctl status acessi.service

# Verificar se a porta 5000 está aberta
sudo netstat -tlnp | grep :5000
```

### Problema: Modelo não carrega
```bash
# Verificar se o arquivo existe
ls -la /opt/acessi/models/melhor_modelo.pkl

# Verificar logs da aplicação
sudo journalctl -u acessi.service -f
```

## 💰 Estimativa de Custos Azure

Para uma VM Standard B2s na região East US:
- **Custo mensal**: ~$30-50 USD
- **Custo com IP estático**: +$5 USD/mês
- **Custo com backup**: +$10-20 USD/mês

## 📞 Suporte

Se encontrar problemas:

1. Verifique os logs conforme indicado acima
2. Confirme se todos os arquivos estão no lugar correto
3. Verifique se as portas estão abertas no NSG da Azure
4. Confirme se o modelo `.pkl` existe e está acessível

## 🎉 Próximos Passos

Após o deploy bem-sucedido:

1. Configure um domínio personalizado
2. Implemente SSL/HTTPS
3. Configure monitoramento com Azure Monitor
4. Implemente backup automático
5. Configure CI/CD para deploys automáticos