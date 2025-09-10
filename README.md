# 🚀 Chatwoot + Evolution + N8N - Ambiente Local

Ambiente completo de chat, WhatsApp e automação em um único comando.

## ⚡ Início Rápido

```powershell
.\run.ps1
```

## 📦 O que inclui

- **💬 Chatwoot** - Interface de atendimento (http://localhost:3000)
- **📱 Evolution API** - WhatsApp integration (http://localhost:8081)
- **🔄 N8N** - Automação de workflows (http://localhost:5678)
- **🔀 Traefik** - Proxy reverso (http://localhost:8080)
- **🗄️ PostgreSQL** - Banco de dados
- **🔴 Redis** - Cache

## 🔧 Pré-requisitos

- Docker instalado e rodando
- Portas 80, 3000, 5678, 8080, 8081 disponíveis

## 🎯 Primeiro Uso

1. **Execute**: `.\run.ps1`
2. **Chatwoot**: Acesse http://localhost:3000 e crie sua conta
3. **Evolution**: Configure WhatsApp em http://localhost:8081
4. **N8N**: Crie workflows em http://localhost:5678

## 🔑 Credenciais

- **Evolution API Key**: `local-development-api-key-123`
- **Banco**: `chatwoot` / `chatwoot123`

## 📋 Comandos

```powershell
# Iniciar tudo
.\run.ps1

# Ver status
docker ps

# Ver logs
docker-compose logs -f

# Parar tudo
docker-compose down

# Reiniciar
docker-compose restart
```

## 📁 Arquivos

- `docker-compose.yaml` - Configuração dos serviços
- `run.ps1` - Script principal
- `README.md` - Esta documentação

---

**🎉 Pronto! Ambiente completo em minutos!**
