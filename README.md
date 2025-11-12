# N8N Docker Development Environment

Um ambiente de desenvolvimento flexível em Docker Compose para o n8n com serviços opcionais.

## 🚀 Serviços Disponíveis

### Serviços Principais

- **n8n**: Plataforma de automação de workflows (porta 5678) - **SEMPRE ATIVADO**

### Serviços Opcionais (configure conforme necessário)

- **PostgreSQL**: Banco adicional para workflows (porta 5432)
- **Redis**: Cache para melhor performance (porta 6379)
- **EvolutionAPI**: API para WhatsApp Business (porta 8080)

> **💡 Dica**: n8n usa SQLite como banco principal (configurações + workflows). PostgreSQL fica disponível como fonte adicional para seus workflows.

## 📋 Pré-requisitos

- Docker >= 20.10
- Docker Compose >= 2.0
- 2GB de RAM disponível
- 5GB de espaço em disco livre

## 🛠️ Instalação Rápida

1. **Torne o script executável**

   ```bash
   chmod +x setup.sh
   ```

2. **Inicie os serviços** (setup automático se necessário!)

   ```bash
   ./setup.sh start
   ```

3. **Acesse o n8n**
   - URL: http://localhost:5678
   - Usuário: `admin`
   - Senha: `admin123`

> **✨ Melhoria:** O comando `start` agora executa o setup automaticamente se detectar que o projeto não foi inicializado!

## ⚙️ Configurar Serviços Opcionais

### Ver Status Atual

```bash
./setup.sh config
```

### Ativar Serviços

```bash
# Ativar PostgreSQL (fonte adicional para workflows)
./setup.sh config enable postgres

# Ativar Redis (melhora performance)
./setup.sh config enable redis

# Ativar EvolutionAPI (para WhatsApp)
./setup.sh config enable evolutionapi

# Ativar todos de uma vez
./setup.sh config enable postgres
./setup.sh config enable redis
./setup.sh config enable evolutionapi
```

### Desativar Serviços

```bash
# Desativar PostgreSQL (remove serviço adicional)
./setup.sh config disable postgres

# Desativar Redis
./setup.sh config disable redis

# Desativar EvolutionAPI
./setup.sh config disable evolutionapi
```

### Ver Detalhes de um Serviço

```bash
./setup.sh config postgres
./setup.sh config redis
./setup.sh config evolutionapi
```

## 🗄️ Configuração Híbrida de Banco de Dados

### SQLite (Banco Principal - Sempre Ativo)

- **Usado para**: Configurações do n8n, metadados dos workflows, usuários, credenciais
- **Localização**: Armazenado no volume Docker interno
- **Status**: **SEMPRE ATIVO** - não pode ser desativado

### PostgreSQL (Fonte Adicional - Opcional)

- **Usado para**: Dados de aplicação em seus workflows
- **Disponibilidade**: Ativável via `./setup.sh config enable postgres`
- **Acesso**: PostgreSQL fica disponível como `postgres:5432` para seus nodes
- **Configuração**: Use connection string `postgresql://n8n:test_password_123@postgres:5432/n8n` nos workflows

### Como Usar PostgreSQL nos Workflows

1. **Ative o serviço**:

   ```bash
   ./setup.sh config enable postgres
   ./setup.sh restart
   ```

2. **No n8n, crie uma conexão PostgreSQL**:

   - Host: `postgres`
   - Port: `5432`
   - Database: `n8n`
   - User: `postgres`
   - Password: `admin123`

3. **Use em nodes PostgreSQL** dentro dos seus workflows

> **⚠️ Importante**: PostgreSQL não substitui o SQLite - ele é um **serviço adicional** disponível para seus workflows!

## 📖 Comandos Essenciais

```bash
# Ver todos os comandos
./setup.sh help

# Gerenciamento básico
./setup.sh start           # Iniciar serviços
./setup.sh stop            # Parar serviços
./setup.sh restart         # Reiniciar serviços
./setup.sh status          # Ver status
./setup.sh logs            # Ver logs
./setup.sh logs n8n        # Ver logs do n8n

# Gerenciamento de serviços opcionais
./setup.sh config          # Ver status de todos os serviços
./setup.sh config postgres # Ver detalhes do PostgreSQL
./setup.sh config enable redis # Ativar Redis
./setup.sh config disable postgres # Desativar PostgreSQL

# Gerenciamento avançado
./setup.sh health          # Verificar saúde dos serviços
./setup.sh backup          # Criar backup
./setup.sh restore         # Restaurar backup
./setup.sh update          # Atualizar imagens
./setup.sh clean           # Limpeza geral
./setup.sh reset           # Reset completo (PERIGO!)

# Acessar containers
./setup.sh shell n8n       # Shell do n8n
./setup.sh shell postgres  # PostgreSQL
./setup.sh shell redis     # Redis
```

## 🌐 URLs de Acesso

- **n8n**: http://localhost:5678
- **PostgreSQL**: localhost:5432
- **Redis**: localhost:6379
- **EvolutionAPI**: http://localhost:8080
- **EvolutionAPI Docs**: http://localhost:8080/docs

## 🔧 Configuração Básica

As configurações estão no arquivo `.env`. Para testes, as configurações padrão funcionam bem, mas você pode personalizar:

```bash
# Editar configurações
nano .env

# Principais variáveis:
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=admin123
POSTGRES_PASSWORD=admin123
REDIS_PASSWORD=test_redis_123
N8N_ENCRYPTION_KEY=test-encryption-key-12345
```

## 🗃️ Estrutura do Projeto

```
n8n-docker-dev/
├── docker-compose.yml      # Serviços Docker
├── .env                    # Configurações
├── .env.example           # Template de configuração
├── setup.sh               # Script de gerenciamento
├── .gitignore             # Arquivos ignorados
├── .dockerignore          # Docker ignore
├── custom-nodes/          # Nodes customizados
├── backups/               # Backups automáticos
└── docker/
    └── postgres/
        └── init.sql       # Inicialização do DB
```

## 🧪 Testes Rápidos

### 1. Verificar se tudo está funcionando

```bash
./setup.sh health
```

### 2. Testar conexão com PostgreSQL

```bash
./setup.sh shell postgres
# Dentro do container:
\dt
\q
```

### 3. Testar Redis

```bash
./setup.sh shell redis
# Dentro do container:
redis-cli ping
exit
```

### 4. Testar EvolutionAPI

```bash
curl http://localhost:8080/health
```

### 5. Criar um workflow simples no n8n

1. Acesse http://localhost:5678
2. Faça login com admin/admin123
3. Crie um novo workflow
4. Adicione um trigger HTTP
5. Teste o webhook

## 🔄 Gerenciamento de Dados

### Backup

```bash
# Criar backup manual
./setup.sh backup

# Backups ficam em: backups/YYYYMMDD_HHMMSS/
ls backups/
```

### Restore

```bash
# Restaurar backup (cuidado com dados atuais)
./setup.sh restore
```

### Reset Completo

```bash
# ⚠️ APAGA TUDO - para recomeçar do zero
./setup.sh reset
```

## 🐛 Troubleshooting

### n8n não inicia

```bash
# Verificar logs
./setup.sh logs n8n

# Verificar se .env existe
ls -la .env

# Reiniciar apenas o n8n
docker-compose restart n8n
```

### PostgreSQL não conecta

```bash
# Verificar status
./setup.sh status

# Verificar logs do PostgreSQL
./setup.sh logs postgres

# Testar conexão
./setup.sh shell postgres
```

### Redis não responde

```bash
# Testar conexão Redis
./setup.sh shell redis
redis-cli ping
```

### EvolutionAPI não funciona

```bash
# Verificar logs
./setup.sh logs evolutionapi

# Testar endpoint
curl http://localhost:8080/health
```

## 📊 Monitoramento

### Ver recursos em uso

```bash
# Status dos containers
./setup.sh status

# Uso de recursos em tempo real
docker stats

# Ver logs em tempo real
./setup.sh logs -f
```

### Verificar saúde dos serviços

```bash
# Comando de verificação completa
./setup.sh health
```

## 🔧 Customização para Testes

### Adicionar custom nodes

```bash
# Copiar nodes para o diretório
cp -r seu-node custom-nodes/
# Reiniciar n8n
./setup.sh restart n8n
```

### Modificar configurações

```bash
# Editar .env
nano .env

# Aplicar mudanças
./setup.sh restart
```

### Adicionar variáveis de ambiente extras

```bash
# No .env, adicionar:
N8N_LOG_LEVEL=debug
N8N_METRICS=true
N8N_DIAGNOSTICS_ENABLED=true
```

## 🌟 Dicas para Testes

1. **Use senhas simples** para testes (já configuradas)
2. **Monitore os logs** durante os testes: `./setup.sh logs -f`
3. **Faça backups regulares** antes de testar mudanças: `./setup.sh backup`
4. **Use o health check** para verificar status: `./setup.sh health`
5. **Teste cada serviço individualmente** usando os comandos de shell

## 🔍 Debugging

### Ver todos os logs

```bash
./setup.sh logs > debug.log 2>&1
cat debug.log
```

### Ver configuração do docker-compose

```bash
docker-compose config
```

### Inspect container específico

```bash
docker inspect n8n
```

### Ver arquivos no container

```bash
docker exec -it n8n ls -la /home/node/.n8n
```

## 📞 Recursos Úteis

- **n8n Docs**: https://docs.n8n.io/
- **EvolutionAPI**: http://localhost:8080/docs
- **PostgreSQL**: localhost:5432
- **Redis**: localhost:6379

## ⚠️ IMPORTANTE - Para Testes

- Este é um ambiente de **DESENVOLVIMENTO apenas**
- Senhas são **padrões e simples**
- Configurações são **básicas**
- Para **produção**, configure:
  - Senhas seguras
  - SSL/HTTPS
  - Firewall
  - Backups automatizados
  - Monitoramento

## 🎯 Exemplos de Uso

### Testar Webhook no n8n

```bash
# Criar um workflow com HTTP Trigger
# URL do webhook será algo como:
# http://localhost:5678/webhook/test

# Testar via curl:
curl -X POST http://localhost:5678/webhook/test \
  -H "Content-Type: application/json" \
  -d '{"message": "teste"}'
```

### Testar EvolutionAPI

```bash
# Criar instância WhatsApp
curl -X POST http://localhost:8080/instance/create \
  -H "Content-Type: application/json" \
  -d '{"instanceName": "teste"}'
```

### Conectar n8n com EvolutionAPI

1. No n8n, adicione o EvolutionAPI como credential
2. Configure a URL: `http://evolutionapi:8080`
3. Teste a conexão
4. Use os nodes disponíveis para WhatsApp

---

**🎉 Pronto para testar automações com n8n!**
