# N8N Docker Test - Guia Rápido

## ⚡ Comandos Essenciais

```bash
# 1. Iniciar serviços (setup automático se necessário!)
./setup.sh start

# 2. Verificar status
./setup.sh status

# 3. Acessar n8n
# URL: http://localhost:5678
# Login: admin / admin123

# 4. Ver logs
./setup.sh logs

# 5. Parar serviços
./setup.sh stop
```

**✨ Novo:** O comando `start` agora executa setup automaticamente se necessário!

## ⚙️ Configurar Serviços Opcionais

```bash
# Ver status atual dos serviços
./setup.sh config

# Ativar PostgreSQL (fonte adicional para workflows)
./setup.sh config enable postgres

# Ativar Redis (melhora performance)
./setup.sh config enable redis

# Ativar EvolutionAPI (WhatsApp)
./setup.sh config enable evolutionapi

# Reiniciar após habilitar serviços
./setup.sh restart
```

## 🗄️ Configuração Híbrida

> **Importante**: n8n usa **SQLite** como banco principal (nunca muda).  
> PostgreSQL é um **serviço adicional** que seus workflows podem usar para acessar dados.

### Como usar PostgreSQL nos workflows:

1. Ative: `./setup.sh config enable postgres && ./setup.sh restart`
2. No n8n, crie conexão PostgreSQL:
   - Host: `postgres`
   - Database: `n8n`
   - User: `n8n`
   - Password: `test_password_123`

## 🧪 Testes Rápidos

```bash
# Verificar se tudo está funcionando
./setup.sh health

# Testar PostgreSQL
./setup.sh shell postgres
# Dentro: \dt (listar tabelas)

# Testar Redis
./setup.sh shell redis
# Dentro: redis-cli ping

# Testar EvolutionAPI
curl http://localhost:8080/health
```

## 🎯 URLs Úteis

- **n8n**: http://localhost:5678
- **EvolutionAPI**: http://localhost:8080
- **EvolutionAPI Docs**: http://localhost:8080/docs

## 🔧 Comandos de Desenvolvimento

```bash
# Ver todos os comandos
./setup.sh help

# Configuração de serviços
./setup.sh config list              # Listar todos os serviços
./setup.sh config postgres          # Ver detalhes do PostgreSQL
./setup.sh config enable redis      # Ativar Redis
./setup.sh config disable postgres  # Desativar PostgreSQL

# Logs em tempo real
./setup.sh logs -f

# Reiniciar apenas n8n
docker-compose restart n8n

# Backup/restore
./setup.sh backup
./setup.sh restore

# Limpeza geral
./setup.sh clean
```

## ⚠️ Importante

- Este é um ambiente de **DESENVOLVIMENTO**
- Senhas são simples para facilitar testes
- Para produção, configure senhas seguras
- Faça backups antes de mudanças importantes

## 🎉 Pronto!

Agora você pode testar o n8n com todos os serviços integrados!
