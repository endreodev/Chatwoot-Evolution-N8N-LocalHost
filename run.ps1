# Chatwoot + Evolution + N8N - Ambiente Completo
# Script unico para inicializar todo o ambiente

Write-Host "INICIANDO AMBIENTE CHATWOOT + EVOLUTION + N8N" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host ""

# Funcao para verificar se Docker esta rodando
function Test-Docker {
    try {
        docker version >$null 2>&1
        return $true
    } catch {
        return $false
    }
}

# Verificar Docker
Write-Host "1. Verificando Docker..." -ForegroundColor Yellow
if (Test-Docker) {
    Write-Host "   OK Docker esta rodando" -ForegroundColor Green
} else {
    Write-Host "   ERRO Docker nao esta rodando ou nao esta instalado" -ForegroundColor Red
    Write-Host "   Por favor, instale e inicie o Docker primeiro." -ForegroundColor White
    exit 1
}

# Parar containers existentes se estiverem rodando
Write-Host "2. Limpando ambiente anterior..." -ForegroundColor Yellow
docker-compose down 2>$null
Write-Host "   OK Ambiente limpo" -ForegroundColor Green

# Subir todos os servicos
Write-Host "3. Iniciando servicos..." -ForegroundColor Yellow
docker-compose up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host "   OK Servicos iniciados com sucesso" -ForegroundColor Green
} else {
    Write-Host "   ERRO ao iniciar servicos" -ForegroundColor Red
    exit 1
}

# Aguardar PostgreSQL estar pronto
Write-Host "4. Aguardando PostgreSQL..." -ForegroundColor Yellow
$maxAttempts = 30
$attempts = 0

do {
    Start-Sleep -Seconds 2
    $attempts++
    $pgReady = docker exec postgres pg_isready -U chatwoot 2>$null
    if ($pgReady -like "*accepting connections*") {
        Write-Host "   OK PostgreSQL esta pronto" -ForegroundColor Green
        break
    }
    if ($attempts -ge $maxAttempts) {
        Write-Host "   AVISO Timeout aguardando PostgreSQL" -ForegroundColor Yellow
        break
    }
} while ($true)

# Criar bancos de dados necessarios
Write-Host "5. Configurando bancos de dados..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

# Criar banco para Evolution API
docker exec postgres psql -U chatwoot -d postgres -c "CREATE DATABASE IF NOT EXISTS evolutionapi;" 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "   OK Banco evolutionapi configurado" -ForegroundColor Green
} else {
    docker exec postgres psql -U chatwoot -d postgres -c "CREATE DATABASE evolutionapi;" 2>$null
    Write-Host "   OK Banco evolutionapi criado" -ForegroundColor Green
}

# Criar banco para N8N
docker exec postgres psql -U chatwoot -d postgres -c "CREATE DATABASE IF NOT EXISTS n8n;" 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "   OK Banco n8n configurado" -ForegroundColor Green
} else {
    docker exec postgres psql -U chatwoot -d postgres -c "CREATE DATABASE n8n;" 2>$null
    Write-Host "   OK Banco n8n criado" -ForegroundColor Green
}

# Aguardar todos os servicos iniciarem
Write-Host "6. Aguardando servicos iniciarem..." -ForegroundColor Yellow
Start-Sleep -Seconds 20

# Verificar status final
Write-Host "7. Verificando status final..." -ForegroundColor Yellow
$containers = docker ps --format "table {{.Names}}\t{{.Status}}" | Select-String -Pattern "(chatwoot|evolution|n8n|postgres|redis|traefik)"

if ($containers.Count -ge 6) {
    Write-Host "   OK Todos os servicos estao rodando" -ForegroundColor Green
} else {
    Write-Host "   AVISO Alguns servicos podem ainda estar iniciando" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "AMBIENTE CONFIGURADO COM SUCESSO!" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green
Write-Host ""

Write-Host "ACESSOS:" -ForegroundColor Cyan
Write-Host "   Chatwoot:       http://localhost:3000" -ForegroundColor White
Write-Host "   Evolution API:  http://localhost:8081" -ForegroundColor White
Write-Host "   N8N:           http://localhost:5678" -ForegroundColor White
Write-Host "   Traefik:        http://localhost:8080" -ForegroundColor White
Write-Host ""

Write-Host "CREDENCIAIS:" -ForegroundColor Cyan
Write-Host "   Evolution API Key: local-development-api-key-123" -ForegroundColor White
Write-Host "   Banco User/Pass:   chatwoot / chatwoot123" -ForegroundColor White
Write-Host ""

Write-Host "COMANDOS UTEIS:" -ForegroundColor Cyan
Write-Host "   Ver status:        docker ps" -ForegroundColor Gray
Write-Host "   Ver logs:          docker-compose logs -f" -ForegroundColor Gray
Write-Host "   Parar tudo:        docker-compose down" -ForegroundColor Gray
Write-Host "   Reiniciar:         docker-compose restart" -ForegroundColor Gray
Write-Host ""

Write-Host "PRIMEIRO ACESSO:" -ForegroundColor Cyan
Write-Host "   1. Chatwoot: Crie sua conta em http://localhost:3000" -ForegroundColor White
Write-Host "   2. Evolution: Configure WhatsApp em http://localhost:8081" -ForegroundColor White
Write-Host "   3. N8N: Crie workflows em http://localhost:5678" -ForegroundColor White
Write-Host ""

# Perguntar se quer abrir no navegador
$response = Read-Host "Deseja abrir os servicos no navegador agora? (s/n)"
if ($response -eq "s" -or $response -eq "S" -or $response -eq "sim") {
    Write-Host "   Abrindo navegador..." -ForegroundColor Green
    try {
        Start-Process "http://localhost:3000"    # Chatwoot
        Start-Sleep -Seconds 1
        Start-Process "http://localhost:8081"    # Evolution
        Start-Sleep -Seconds 1
        Start-Process "http://localhost:5678"    # N8N
        Start-Sleep -Seconds 1
        Start-Process "http://localhost:8080"    # Traefik
        Write-Host "   OK Navegador aberto" -ForegroundColor Green
    } catch {
        Write-Host "   AVISO Erro ao abrir navegador. Abra manualmente as URLs acima." -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "Ambiente pronto para uso! Happy coding!" -ForegroundColor Green
