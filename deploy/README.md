# Deploy do Projeto Acessi na Azure

Este projeto contém todos os scripts necessários para fazer deploy da aplicação Acessi em uma VM Ubuntu na Azure.

## 📋 Estrutura dos Arquivos de Deploy

```
deploy/
├── DEPLOY_GUIDE.md          # Guia completo passo-a-passo
├── deploy_complete.sh       # Script mestre para deploy automático
├── setup_system.sh          # Configuração inicial do sistema Ubuntu
├── setup_app.sh            # Configuração do ambiente Python
├── setup_nginx.sh          # Configuração do servidor web Nginx
├── setup_service.sh        # Configuração do serviço systemd
├── transfer_files.sh       # Script para transferir arquivos
├── nginx_config.conf       # Configuração do Nginx
├── acessi.service          # Arquivo de serviço systemd
└── gunicorn_config.py      # Configuração do Gunicorn
```

## 🚀 Deploy Rápido

### Pré-requisitos
- VM Ubuntu 22.04 LTS na Azure
- Acesso SSH à VM
- Projeto Acessi com modelo treinado

### Opção 1: Deploy Automático
```bash
# Na VM Ubuntu
git clone <seu-repositorio>
cd projeto/deploy
chmod +x deploy_complete.sh
./deploy_complete.sh
```

### Opção 2: Deploy Manual
Siga o guia completo em `DEPLOY_GUIDE.md`

## 🔧 Configuração da VM Azure

### Especificações Mínimas Recomendadas:
- **Tamanho**: Standard B2s (2 vCPUs, 4 GB RAM)
- **OS**: Ubuntu Server 22.04 LTS
- **Armazenamento**: 30 GB SSD Premium
- **Rede**: Portas 22 (SSH), 80 (HTTP), 443 (HTTPS)

### Grupos de Segurança de Rede (NSG):
```
Regra    | Porta | Protocolo | Origem
SSH      | 22    | TCP       | Seu IP
HTTP     | 80    | TCP       | *
HTTPS    | 443   | TCP       | *
```

## 🏗️ Arquitetura da Aplicação

```
Internet → Azure Load Balancer → VM Ubuntu
                                     ↓
                                 Nginx (Port 80)
                                     ↓
                              Gunicorn + Flask (Port 5000)
                                     ↓
                              ML Model + Python App
```

### Fluxo de Requisições:
1. **Frontend**: Nginx serve arquivos estáticos (`/web`)
2. **API**: Nginx faz proxy reverso para Flask (`/predict`)
3. **Backend**: Flask processa com modelo ML e retorna JSON

## 📊 Monitoramento

### Logs Importantes:
```bash
# Aplicação Python
sudo journalctl -u acessi.service -f

# Nginx Access/Error
sudo tail -f /var/log/nginx/acessi_access.log
sudo tail -f /var/log/nginx/acessi_error.log

# Aplicação (Gunicorn)
sudo tail -f /var/log/acessi/error.log
```

### Comandos de Status:
```bash
# Status dos serviços
sudo systemctl status acessi.service
sudo systemctl status nginx

# Uso de recursos
htop
df -h
free -m
```

## 🔒 Segurança

### Implementado:
- Firewall UFW configurado
- Usuário dedicado para aplicação
- Isolamento de processos (systemd)
- Logs centralizados

### Recomendações Adicionais:
- SSL/TLS com Let's Encrypt
- Backup automático
- Monitoramento com Azure Monitor
- Updates automáticos de segurança

## 🛠️ Manutenção

### Comandos Úteis:
```bash
# Reiniciar aplicação
sudo systemctl restart acessi.service

# Reiniciar Nginx
sudo systemctl restart nginx

# Ver logs em tempo real
sudo journalctl -u acessi.service -f

# Backup da aplicação
sudo tar -czf backup-$(date +%Y%m%d).tar.gz /opt/acessi/
```

### Atualizações:
```bash
# Parar serviços
sudo systemctl stop acessi.service

# Atualizar código
cd /opt/acessi
sudo -u acessi git pull

# Reinstalar dependências se necessário
sudo -u acessi /opt/acessi/venv/bin/pip install -r requirements.txt

# Reiniciar serviços
sudo systemctl start acessi.service
```

## 💰 Estimativa de Custos

### VM Standard B2s (East US):
- **Base**: ~$31/mês
- **IP Estático**: +$5/mês
- **Backup**: +$10-20/mês
- **Monitoramento**: +$10/mês
- **Total**: ~$56-66/mês

## 🆘 Solução de Problemas

| Problema | Comando | Solução |
|----------|---------|---------|
| Serviço não inicia | `sudo systemctl status acessi.service` | Verificar logs e permissões |
| 502 Bad Gateway | `sudo netstat -tlnp \| grep :5000` | Verificar se Flask está rodando |
| Erro de modelo | `ls -la /opt/acessi/models/` | Verificar se modelo existe |
| SSL não funciona | `sudo certbot --nginx` | Renovar certificados |

## 📞 Suporte

Se encontrar problemas:

1. Consulte os logs conforme documentado
2. Verifique o arquivo `DEPLOY_GUIDE.md` para instruções detalhadas
3. Confirme se todas as portas estão abertas no NSG da Azure
4. Verifique se o modelo ML está no local correto