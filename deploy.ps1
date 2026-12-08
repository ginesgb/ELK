$ErrorActionPreference = "Stop"

Write-Host "1. Ajustando vm.max_map_count en WSL 2 (requisito de Elasticsearch)..." -ForegroundColor Cyan
wsl -d docker-desktop -u root sysctl -w vm.max_map_count=262144 | Out-Null

Write-Host "2. Creando estructura de directorios..." -ForegroundColor Cyan
$carpetas = @(
    "es-data",
    "logstash\pipeline"
)
foreach ($carpeta in $carpetas) {
    if (-not (Test-Path $carpeta)) {
        New-Item -ItemType Directory -Path $carpeta | Out-Null
    }
}

Write-Host "3. Creando pipeline inicial de Logstash..." -ForegroundColor Cyan
$pipelinePath = "logstash\pipeline\logstash.conf"
if (-not (Test-Path $pipelinePath)) {
    @"
input {
  beats {
    port => 5044
  }
  tcp {
    port => 50000
    codec => json_lines
  }
}

output {
  elasticsearch {
    hosts => ["http://elasticsearch:9200"]
    index => "lab-logs-%{+YYYY.MM.dd}"
  }
}
"@ | Out-File -FilePath $pipelinePath -Encoding ascii
}

Write-Host "4. Creando .gitignore para proteger datos dinamicos..." -ForegroundColor Cyan
if (-not (Test-Path ".gitignore")) {
    "es-data/" | Out-File -FilePath ".gitignore" -Encoding ascii
}

Write-Host "5. Levantando la pila ELK (Elasticsearch, Logstash, Kibana)..." -ForegroundColor Cyan
docker compose up -d

Write-Host "[LISTO] Kibana estara disponible en 1-2 minutos en http://localhost:5601" -ForegroundColor Green