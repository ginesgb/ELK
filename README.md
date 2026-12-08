# Centralización de Logs con la Pila ELK 9.5.4 (Elasticsearch, Logstash, Kibana)

Entorno de laboratorio desplegado con Docker Compose que incluye **Elastic Stack 9.5.4** (**Elasticsearch** en modo nodo único, **Logstash** para ingesta por Beats y TCP/JSON, y **Kibana** configurado en español).

---

## 📋 Requisitos previos

* Docker Desktop en Windows 11 (con motor **WSL 2**) o Docker Engine en Linux.
* Memoria RAM disponible recomendada: **5 GB libres** (asignados mediante límites de recursos en Compose).
* Puertos libres en el host:
  * `5601/tcp` (Interfaz web de Kibana)
  * `9200/tcp` (API REST de Elasticsearch)
  * `5044/tcp` (Recepción de agentes Elastic Beats: Filebeat, Metricbeat, Winlogbeat)
  * `50000/tcp` y `50000/udp` (Recepción directa de logs JSON / Syslog)

---

## 🚀 Despliegue rápido (Windows 11)

1. Abre una terminal de **PowerShell** en la carpeta del proyecto.
2. Ejecuta el script automatizado (ajusta el parámetro `vm.max_map_count` en WSL 2, crea el pipeline inicial de Logstash y levanta los contenedores):
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy.ps1
   ```

---

## 🌐 Acceso a los servicios

Espera unos **60-90 segundos** tras el primer arranque mientras Elasticsearch y Kibana completan su inicialización:

* **Kibana (Interfaz visual):** `http://localhost:5601` *(acceso directo sin contraseña al tener `xpack.security.enabled=false` para laboratorio)*
* **Elasticsearch (API / Estado del clúster):** `http://localhost:9200/_cluster/health?pretty`

---

## 📁 Estructura del repositorio

* `docker-compose.yml` — Definición de los servicios `elasticsearch`, `logstash` y `kibana` (versión `9.5.4`) con límites de CPU y memoria.
* `deploy.ps1` — Script de preparación de WSL 2, carpetas, pipeline de Logstash, `.gitignore` y arranque.
* `logstash/pipeline/logstash.conf` — Configuración de entrada (`beats` en puerto 5044 y `tcp` en puerto 50000) y salida hacia índices diarios `lab-logs-YYYY.MM.DD`.
* `.gitignore` — Excluye el directorio persistente `es-data/` con los índices de Elasticsearch.

---

## 🛠️ Comandos útiles de mantenimiento

* **Ver el estado de los contenedores:**
  ```bash
  docker compose ps
  ```
* **Verificar la versión exacta desplegada:**
  ```bash
  curl http://localhost:9200
  ```
* **Ver los registros (logs) de Kibana o Logstash:**
  ```bash
  docker compose logs -f kibana
  ```
* **Probar el envío de un log de prueba por TCP desde PowerShell:**
  ```powershell
  \$client = New-Object System.Net.Sockets.TcpClient("localhost", 50000)
  \$writer = New-Object System.IO.StreamWriter(\(client.GetStream())\)writer.WriteLine('{"servicio":"laboratorio","nivel":"info","mensaje":"Prueba de conexion ELK 9.5.4"}')
  \(writer.Flush()\)client.Close()
  ```
* **Detener y eliminar los contenedores (mantiene los índices en `./es-data`):**
  ```bash
  docker compose down
  ```