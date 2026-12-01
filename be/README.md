# GestiÃ³n AcadÃ©mica â€” Backend
**ruby08 Â· Spring Boot 4.1.1 Â· Java 25 Â· SQL Server Â· Docker Â· AWS EC2**

---

## TecnologÃ­as

| Capa | TecnologÃ­a |
|------|-----------|
| Backend | Spring Boot 4.1.1, Java 25, Spring Data JPA |
| Base de datos | SQL Server 2022 (Docker) |
| DocumentaciÃ³n | Springdoc OpenAPI / Swagger UI |
| Contenedores | Docker |
| Infraestructura | AWS EC2 (Ubuntu 22.04) |
| Imagen DB | `ruby08/sql-server:2022` |
| Imagen BE | `ruby08/estudiante-sqlserver:latest` |

---

## Estructura

```
src/main/java/pe/edu/vallegrande/crud/
â”œâ”€â”€ CrudApplication.java
â”œâ”€â”€ model/          â†’ Entidades JPA
â”œâ”€â”€ repository/     â†’ Interfaces JpaRepository
â”œâ”€â”€ service/        â†’ Interfaces + implementaciones
â””â”€â”€ rest/           â†’ Controllers REST
src/main/resources/sql/
â”œâ”€â”€ db.sql              â†’ DDL: creaciÃ³n de tablas
â””â”€â”€ reset-and-seed.sql  â†’ Limpieza e inserciÃ³n de datos de prueba
```

---

## Endpoints

| MÃ³dulo | Base URL |
|--------|----------|
| Estudiantes | `/api/estudiantes` |
| Profesores | `/api/profesores` |
| Grados | `/api/grados` |
| Secciones | `/api/secciones` |
| Periodos | `/api/periodos` |
| Cursos | `/api/cursos` |
| Competencias | `/api/competencias` |
| MatrÃ­culas | `/api/matriculas` |
| Notas | `/api/notas` |
| Usuarios | `/api/usuarios` |
| AuditorÃ­a | `/api/audit-log` |

### PatrÃ³n comÃºn
```
GET    /api/{recurso}                 â†’ Listar activos
GET    /api/{recurso}/{id}            â†’ Buscar por ID
POST   /api/{recurso}                 â†’ Crear
PUT    /api/{recurso}/{id}            â†’ Actualizar
DELETE /api/{recurso}/{id}            â†’ EliminaciÃ³n lÃ³gica
PATCH  /api/{recurso}/{id}/restaurar  â†’ Restaurar
```

### Endpoints especiales
```
POST  /api/usuarios/login           â†’ { username, password }
PATCH /api/periodos/{id}/activar    â†’ Activa el periodo
POST  /api/notas/lote               â†’ InserciÃ³n masiva de notas
GET   /api/competencias?cursoId=&nivel=
GET   /api/matriculas?periodoId=&estudianteId=
GET   /api/notas?matriculaId=&cursoId=&periodoId=
```

Swagger UI â†’ `http://localhost:8085/swagger-ui.html`

---

## EjecuciÃ³n local

```bash
# 1. Crear la red Docker
docker network create my-network

# 2. Levantar SQL Server
docker compose -f docker-compose-ruby/docker-compose-db.yml up -d

# 3. Ejecutar db.sql en SSMS (localhost:1433, usuario: sa, contraseña: <SA_PASSWORD>)
# 4. Opcional: ejecutar reset-and-seed.sql para datos de prueba

# 5. Levantar el backend
docker compose -f docker-compose-ruby/docker-compose-be.yml up -d

# 6. Verificar
docker ps
curl http://localhost:8085/api/grados
```

---

## Despliegue en AWS EC2 â€” 3 instancias

### Arquitectura

```
Internet
   â”‚
   â”œâ”€â–º EC2-Frontend   puerto 80     172.31.23.221  (IP privada)
   â”‚        Nginx â†’ proxy â†’ 172.31.28.88:8080
   â”‚
   â”œâ”€â–º EC2-Backend    puerto 8080   172.31.28.88   (IP privada)
   â”‚        Spring Boot â†’ 172.31.17.7:1433
   â”‚
   â””â”€â–º EC2-Database   puerto 1433   172.31.17.7    (IP privada)
              solo acepta conexiones desde 172.31.28.88
```

### IPs de las instancias

| Instancia | IP privada | Uso |
|-----------|-----------|-----|
| EC2-Database | `172.31.17.7` | SQL Server |
| EC2-Backend | `172.31.28.88` | Spring Boot |
| EC2-Frontend | `172.31.23.221` | Angular + Nginx |

> Las IP pÃºblicas cambian cada vez que reinicies la instancia.
> Reemplaza `<IP_PUBLICA_BE>` y `<IP_PUBLICA_FE>` con las actuales de tu consola AWS.

---

### Security Groups (configurar en consola AWS)

| Security Group | Puerto | Origen |
|----------------|--------|--------|
| `sg-database` | 1433 | `172.31.28.88/32` (solo el backend) |
| `sg-database` | 22 | Tu IP |
| `sg-backend` | 8080 | `0.0.0.0/0` |
| `sg-backend` | 22 | Tu IP |
| `sg-frontend` | 80 | `0.0.0.0/0` |
| `sg-frontend` | 22 | Tu IP |

---

### PASO 1 â€” Instalar Docker en cada EC2 (Ubuntu 22.04)

> Ejecutar en las **3 instancias** por separado.

```bash
sudo apt-get update -y
sudo apt-get install -y ca-certificates curl gnupg lsb-release

sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg --yes
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update -y
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker ubuntu

# Verificar
sudo docker --version
sudo docker compose version
```

---

### PASO 2 â€” EC2-Database: levantar SQL Server

```bash
ssh -i "C:\Users\Usuario3\Downloads\ng.pem" ubuntu@<IP_PUBLICA_DB>
```

```bash
# Descargar imagen
sudo docker pull ruby08/sql-server:2022

# Levantar contenedor
sudo docker run -d \
  --name sqlserver \
  --restart unless-stopped \
  -e ACCEPT_EULA=Y \
  -e MSSQL_PID=Express \
  -e SA_PASSWORD=<SA_PASSWORD> \
  -p 1433:1433 \
  ruby08/sql-server:2022

# Esperar 30 segundos y verificar
sudo docker ps
sudo docker logs sqlserver --tail 20

# Probar conexiÃ³n
sudo docker exec -it sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "<SA_PASSWORD>" -C \
  -Q "SELECT @@VERSION"
```

#### Crear base de datos y cargar tablas

**Desde tu PC (PowerShell)** â€” copiar los scripts SQL:

```powershell
scp -i "C:\Users\Usuario3\Downloads\ng.pem" `
  "C:\Users\Usuario3\Desktop\ASE252S3_T03-be\src\main\resources\sql\db.sql" `
  ubuntu@<IP_PUBLICA_DB>:~/

scp -i "C:\Users\Usuario3\Downloads\ng.pem" `
  "C:\Users\Usuario3\Desktop\ASE252S3_T03-be\src\main\resources\sql\reset-and-seed.sql" `
  ubuntu@<IP_PUBLICA_DB>:~/
```

**De vuelta en la EC2-Database:**

```bash
# Crear base de datos
sudo docker exec -it sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "<SA_PASSWORD>" -C \
  -Q "CREATE DATABASE BD_Gestion_Academica"

# Cargar tablas
sudo docker cp ~/db.sql sqlserver:/tmp/db.sql
sudo docker exec sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "<SA_PASSWORD>" -C \
  -i /tmp/db.sql

# Cargar datos de prueba
sudo docker cp ~/reset-and-seed.sql sqlserver:/tmp/reset-and-seed.sql
sudo docker exec sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "<SA_PASSWORD>" -C \
  -i /tmp/reset-and-seed.sql

# Verificar tablas
sudo docker exec sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "<SA_PASSWORD>" -C \
  -Q "USE BD_Gestion_Academica; SELECT name FROM sys.tables ORDER BY name"

# Verificar datos
sudo docker exec sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "<SA_PASSWORD>" -C \
  -Q "USE BD_Gestion_Academica; SELECT COUNT(*) AS estudiantes FROM estudiante; SELECT COUNT(*) AS matriculas FROM matricula;"
```

âœ… Esperado: **15 tablas**, **10 estudiantes**, **10 matrÃ­culas**

---

### PASO 3 â€” EC2-Backend: levantar Spring Boot

```bash
ssh -i "C:\Users\Usuario3\Downloads\ng.pem" ubuntu@<IP_PUBLICA_BE>
```

```bash
# Descargar imagen
sudo docker pull ruby08/estudiante-sqlserver:latest

# Crear carpeta y compose
mkdir -p ~/app && cd ~/app

cat > docker-compose.yml << 'EOF'
services:
  backend:
    image: ruby08/estudiante-sqlserver:latest
    container_name: estudiante-sqlserver
    restart: unless-stopped
    ports:
      - "8080:8085"
    environment:
      PORT: "8085"
      SERVER_URL: "http://<IP_PUBLICA_BE>:8080"
      DATABASE_URL: "jdbc:sqlserver://172.31.17.7:1433;databaseName=BD_Gestion_Academica;encrypt=true;trustServerCertificate=true"
      DATABASE_USERNAME: "sa"
      DATABASE_PASSWORD: "<SA_PASSWORD>"
      DATABASE_DRIVER: "com.microsoft.sqlserver.jdbc.SQLServerDriver"
EOF

sudo docker compose up -d
```

> Reemplaza `<IP_PUBLICA_BE>` con la IP pÃºblica actual de la EC2-Backend.

```bash
# Verificar que arrancÃ³ sin errores
sudo docker ps
sudo docker logs estudiante-sqlserver --tail 40

# Probar localmente
curl http://localhost:8080/api/grados
```

#### Probar desde Postman (tu PC)

```
GET http://<IP_PUBLICA_BE>:8080/api/grados
GET http://<IP_PUBLICA_BE>:8080/api/estudiantes
GET http://<IP_PUBLICA_BE>:8080/api/matriculas
```

Swagger â†’ `http://34.204.0.1:8080/swagger-ui.html`

---

### PASO 4 â€” EC2-Frontend: levantar Angular + Nginx

```bash
ssh -i "C:\Users\Usuario3\Downloads\ng.pem" ubuntu@<IP_PUBLICA_FE>
```

```bash
mkdir -p ~/frontend && cd ~/frontend

# Crear configuraciÃ³n de Nginx
cat > nginx.conf << 'EOF'
server {
    listen 80;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    location /api/ {
        proxy_pass http://172.31.28.88:8080/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location / {
        try_files $uri $uri/ /index.html;
    }
}
EOF

# Crear docker-compose del frontend
cat > docker-compose.yml << 'EOF'
services:
  frontend:
    image: <IMAGEN_FRONTEND>
    container_name: frontend-prod
    restart: unless-stopped
    ports:
      - "80:80"
    volumes:
      - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro
EOF
```

> Reemplaza `<IMAGEN_FRONTEND>` con la imagen Angular de Docker Hub (ej. `ruby08/gestion-academica-fe:latest`).

```bash
sudo docker compose up -d

# Verificar
sudo docker ps
sudo docker logs frontend-prod --tail 20
curl -I http://localhost
curl http://localhost/api/grados
```

Abrir en navegador â†’ `http://<IP_PUBLICA_FE>`

---

### PASO 5 â€” VerificaciÃ³n completa

#### EC2-Database
```bash
sudo docker ps | grep sqlserver
sudo docker exec sqlserver /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "<SA_PASSWORD>" -C \
  -Q "USE BD_Gestion_Academica; SELECT COUNT(*) AS grados FROM grado; SELECT COUNT(*) AS estudiantes FROM estudiante; SELECT COUNT(*) AS matriculas FROM matricula; SELECT COUNT(*) AS notas FROM nota;"
```
âœ… 14 grados Â· 10 estudiantes Â· 10 matrÃ­culas Â· 10 notas

#### EC2-Backend
```bash
sudo docker ps | grep estudiante-sqlserver
sudo docker logs estudiante-sqlserver --tail 30
curl -s http://localhost:8080/api/grados | python3 -m json.tool | head -20
```

#### EC2-Frontend
```bash
sudo docker ps | grep frontend-prod
curl -I http://localhost
curl http://localhost/api/grados | head -c 200
```

---

### PASO 6 â€” Mantenimiento

```bash
# Ver logs en tiempo real
sudo docker logs -f estudiante-sqlserver
sudo docker logs -f sqlserver
sudo docker logs -f frontend-prod

# Reiniciar
sudo docker compose restart

# Detener
sudo docker compose down

# Actualizar imagen del backend
sudo docker pull ruby08/estudiante-sqlserver:latest
cd ~/app
sudo docker compose down
sudo docker compose up -d

# Uso de recursos
sudo docker stats --no-stream
```

---

### Resumen

| Servicio | Imagen | Acceso externo | Puerto |
|----------|--------|---------------|--------|
| SQL Server | `ruby08/sql-server:2022` | Solo desde `172.31.28.88` | 1433 |
| Backend | `ruby08/estudiante-sqlserver:latest` | `http://<IP_PUBLICA_BE>:8080` | 8080 |
| Swagger UI | â€” | `http://<IP_PUBLICA_BE>:8080/swagger-ui.html` | 8080 |
| Frontend | tu imagen Angular | `http://<IP_PUBLICA_FE>` | 80 |

---

## Variables de entorno

| Variable | Valor | DescripciÃ³n |
|----------|-------|-------------|
| `PORT` | `8085` | Puerto interno Spring Boot |
| `SERVER_URL` | `http://<IP_PUBLICA_BE>:8080` | URL pÃºblica |
| `DATABASE_URL` | `jdbc:sqlserver://172.31.17.7:1433;databaseName=BD_Gestion_Academica;...` | Cadena JDBC |
| `DATABASE_USERNAME` | `sa` | Usuario SQL Server |
| `DATABASE_PASSWORD` | `<SA_PASSWORD>` | ContraseÃ±a SA |
| `DATABASE_DRIVER` | `com.microsoft.sqlserver.jdbc.SQLServerDriver` | Driver JDBC |
