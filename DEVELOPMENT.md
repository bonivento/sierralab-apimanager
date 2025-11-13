# Guía de Desarrollo Local - SierraLab API Manager

Esta guía te ayudará a ejecutar la aplicación completa en tu entorno local para desarrollo y pruebas.

## Prerrequisitos

### Herramientas Necesarias

- **Docker** y **Docker Compose** (para bases de datos locales)
- **Python** 3.11+
- **Node.js** 18+
- **Git**

### Instalación de Prerrequisitos

#### Docker (Ubuntu/Debian)
```bash
sudo apt update
sudo apt install docker.io docker-compose
sudo usermod -aG docker $USER
```

#### Docker (macOS)
```bash
brew install --cask docker
```

#### Python 3.11
```bash
# Ubuntu/Debian
sudo apt install python3.11 python3.11-venv python3-pip

# macOS
brew install python@3.11
```

#### Node.js 18+
```bash
# Ubuntu/Debian
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# macOS
brew install node
```

## Configuración del Entorno Local

### 1. Crear archivo Docker Compose

Vamos a usar contenedores Docker para PostgreSQL y DynamoDB Local.

```bash
# Crear docker-compose.yml en la raíz del proyecto
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  postgres:
    image: postgres:15-alpine
    container_name: apimanager-postgres
    environment:
      POSTGRES_DB: apimanager
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 5

  dynamodb-local:
    image: amazon/dynamodb-local:latest
    container_name: apimanager-dynamodb
    command: "-jar DynamoDBLocal.jar -sharedDb -dbPath ./data"
    ports:
      - "8000:8000"
    volumes:
      - dynamodb_data:/home/dynamodblocal/data
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8000/ || exit 1"]
      interval: 10s
      timeout: 5s
      retries: 5

  dynamodb-admin:
    image: aaronshaf/dynamodb-admin:latest
    container_name: apimanager-dynamodb-admin
    environment:
      DYNAMO_ENDPOINT: http://dynamodb-local:8000
      AWS_REGION: us-east-1
      AWS_ACCESS_KEY_ID: local
      AWS_SECRET_ACCESS_KEY: local
    ports:
      - "8001:8001"
    depends_on:
      - dynamodb-local

volumes:
  postgres_data:
  dynamodb_data:
EOF
```

### 2. Iniciar Servicios de Base de Datos

```bash
# Iniciar contenedores
docker-compose up -d

# Verificar que estén corriendo
docker-compose ps

# Ver logs (opcional)
docker-compose logs -f
```

**Acceso a las bases de datos:**
- PostgreSQL: `localhost:5432`
- DynamoDB Local: `localhost:8000`
- DynamoDB Admin UI: `http://localhost:8001`

### 3. Crear Tablas de DynamoDB Local

```bash
# Crear script para inicializar DynamoDB
cat > scripts/init-dynamodb-local.sh << 'EOF'
#!/bin/bash

AWS_REGION=us-east-1
ENDPOINT=http://localhost:8000

export AWS_ACCESS_KEY_ID=local
export AWS_SECRET_ACCESS_KEY=local

# Form Definitions Table
aws dynamodb create-table \
    --table-name sierralab-form-definitions-local \
    --attribute-definitions \
        AttributeName=form_id,AttributeType=S \
        AttributeName=version,AttributeType=N \
        AttributeName=tenant_id,AttributeType=S \
        AttributeName=created_at,AttributeType=S \
    --key-schema \
        AttributeName=form_id,KeyType=HASH \
        AttributeName=version,KeyType=RANGE \
    --global-secondary-indexes \
        IndexName=tenant-index,KeySchema=[{AttributeName=tenant_id,KeyType=HASH},{AttributeName=created_at,KeyType=RANGE}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --endpoint-url $ENDPOINT \
    --region $AWS_REGION

# API Configurations Table
aws dynamodb create-table \
    --table-name sierralab-api-configurations-local \
    --attribute-definitions \
        AttributeName=api_id,AttributeType=S \
        AttributeName=form_id,AttributeType=S \
        AttributeName=tenant_id,AttributeType=S \
    --key-schema \
        AttributeName=api_id,KeyType=HASH \
    --global-secondary-indexes \
        IndexName=form-index,KeySchema=[{AttributeName=form_id,KeyType=HASH}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
        IndexName=tenant-index,KeySchema=[{AttributeName=tenant_id,KeyType=HASH}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --endpoint-url $ENDPOINT \
    --region $AWS_REGION

# Data Quality Rules Table
aws dynamodb create-table \
    --table-name sierralab-data-quality-rules-local \
    --attribute-definitions \
        AttributeName=rule_id,AttributeType=S \
        AttributeName=form_id,AttributeType=S \
        AttributeName=column_name,AttributeType=S \
    --key-schema \
        AttributeName=rule_id,KeyType=HASH \
    --global-secondary-indexes \
        IndexName=form-index,KeySchema=[{AttributeName=form_id,KeyType=HASH},{AttributeName=column_name,KeyType=RANGE}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --endpoint-url $ENDPOINT \
    --region $AWS_REGION

# Dashboard Configurations Table
aws dynamodb create-table \
    --table-name sierralab-dashboard-configurations-local \
    --attribute-definitions \
        AttributeName=dashboard_id,AttributeType=S \
        AttributeName=user_id,AttributeType=S \
        AttributeName=tenant_id,AttributeType=S \
    --key-schema \
        AttributeName=dashboard_id,KeyType=HASH \
    --global-secondary-indexes \
        IndexName=user-index,KeySchema=[{AttributeName=user_id,KeyType=HASH}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
        IndexName=tenant-index,KeySchema=[{AttributeName=tenant_id,KeyType=HASH}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --endpoint-url $ENDPOINT \
    --region $AWS_REGION

echo "✅ DynamoDB tables created successfully!"
echo "📊 View tables at http://localhost:8001"
EOF

chmod +x scripts/init-dynamodb-local.sh

# Ejecutar script
./scripts/init-dynamodb-local.sh
```

## Configuración del Backend

### 1. Crear archivo de variables de entorno

```bash
cat > backend/.env << 'EOF'
# Environment
ENVIRONMENT=local

# AWS Configuration (for local DynamoDB)
AWS_REGION=us-east-1
AWS_ACCESS_KEY_ID=local
AWS_SECRET_ACCESS_KEY=local

# Database (no se usa DB_SECRET_ARN en local)
DB_HOST=localhost
DB_PORT=5432
DB_NAME=apimanager
DB_USER=postgres
DB_PASSWORD=postgres

# DynamoDB Tables (local)
FORM_DEFINITIONS_TABLE=sierralab-form-definitions-local
API_CONFIGURATIONS_TABLE=sierralab-api-configurations-local
DATA_QUALITY_RULES_TABLE=sierralab-data-quality-rules-local
DASHBOARD_CONFIGURATIONS_TABLE=sierralab-dashboard-configurations-local

# DynamoDB Endpoint (local)
DYNAMODB_ENDPOINT=http://localhost:8000

# S3 (no requerido para desarrollo básico)
DATA_BUCKET=local-data-bucket

# Cognito (simulado - no requerido para desarrollo básico)
COGNITO_USER_POOL_ID=local
COGNITO_CLIENT_ID=local

# CORS
ALLOWED_ORIGINS=http://localhost:5173,http://localhost:3000

# Security
JWT_SECRET_KEY=dev-secret-key-change-in-production

# Logging
LOG_LEVEL=DEBUG
EOF
```

### 2. Actualizar código para soporte local

Necesitamos modificar `backend/src/utils/database.py` para soportar modo local:

```bash
cat > backend/src/utils/database_local.patch << 'EOF'
--- a/backend/src/utils/database.py
+++ b/backend/src/utils/database.py
@@ -44,8 +44,17 @@ async def get_database_url() -> str:
     Returns:
         PostgreSQL connection URL
     """
-    if settings.ENVIRONMENT == "local":
-        # For local development
+    # Check if we're in local mode
+    if os.getenv("ENVIRONMENT") == "local":
+        db_host = os.getenv("DB_HOST", "localhost")
+        db_port = os.getenv("DB_PORT", "5432")
+        db_name = os.getenv("DB_NAME", "apimanager")
+        db_user = os.getenv("DB_USER", "postgres")
+        db_password = os.getenv("DB_PASSWORD", "postgres")
+
+        return (
+            f"postgresql+asyncpg://{db_user}:{db_password}"
+            f"@{db_host}:{db_port}/{db_name}"
+        )
-        return "postgresql+asyncpg://postgres:postgres@localhost:5432/apimanager"

     credentials = await get_db_credentials()
EOF
```

### 3. Instalar dependencias y ejecutar backend

```bash
cd backend

# Crear entorno virtual
python3 -m venv venv

# Activar entorno virtual
source venv/bin/activate  # En Windows: venv\Scripts\activate

# Instalar dependencias
pip install -r requirements.txt

# Ejecutar servidor de desarrollo
python src/main.py
```

El backend estará disponible en: **http://localhost:8000**

- API Docs: http://localhost:8000/docs
- Health Check: http://localhost:8000/health

## Configuración del Frontend

### 1. Crear archivo de variables de entorno

```bash
cat > frontend/.env.local << 'EOF'
# API Configuration
VITE_API_URL=http://localhost:8000

# AWS Cognito Configuration (modo local - sin autenticación real)
VITE_COGNITO_USER_POOL_ID=local
VITE_COGNITO_CLIENT_ID=local
VITE_COGNITO_IDENTITY_POOL_ID=local
VITE_COGNITO_DOMAIN=local
VITE_AWS_REGION=us-east-1

# Feature Flags
VITE_DISABLE_AUTH=true
EOF
```

### 2. Modificar código para desarrollo local sin Cognito

Para desarrollo local sin AWS Cognito, necesitamos un modo de autenticación simulada:

```bash
cat > frontend/src/store/auth-local.js << 'EOF'
import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export const useAuthStore = defineStore('auth', () => {
  const user = ref(null)
  const loading = ref(false)
  const error = ref(null)

  const isAuthenticated = computed(() => !!user.value)

  // Mock authentication for local development
  async function checkAuth() {
    const savedUser = localStorage.getItem('local_user')
    if (savedUser) {
      user.value = JSON.parse(savedUser)
      return true
    }
    return false
  }

  async function login(username, password) {
    try {
      loading.value = true
      error.value = null

      // Mock login - acepta cualquier credencial
      const mockUser = {
        username: username,
        email: username,
        attributes: {
          email: username,
          name: 'Local User',
          'custom:tenant_id': 'tenant-local',
          'custom:role': 'admin'
        }
      }

      user.value = mockUser
      localStorage.setItem('local_user', JSON.stringify(mockUser))

      return true
    } catch (err) {
      error.value = err.message
      throw err
    } finally {
      loading.value = false
    }
  }

  async function logout() {
    user.value = null
    localStorage.removeItem('local_user')
  }

  return {
    user,
    loading,
    error,
    isAuthenticated,
    checkAuth,
    login,
    logout
  }
})
EOF
```

### 3. Instalar dependencias y ejecutar frontend

```bash
cd frontend

# Instalar dependencias
npm install

# Ejecutar servidor de desarrollo
npm run dev
```

El frontend estará disponible en: **http://localhost:5173**

## 🧪 Probando la Aplicación

### 1. Acceder al Frontend

Abre tu navegador en `http://localhost:5173`

### 2. Login (modo local)

En modo local, puedes usar cualquier credencial:
- **Email**: admin@local.com
- **Password**: cualquier contraseña

### 3. Probar la API directamente

```bash
# Health check
curl http://localhost:8000/health

# Listar formularios (sin auth en local)
curl http://localhost:8000/api/v1/forms

# Ver documentación interactiva
# Abre en navegador: http://localhost:8000/docs
```

### 4. Ver base de datos

**PostgreSQL:**
```bash
# Conectar con psql
docker exec -it apimanager-postgres psql -U postgres -d apimanager

# Ver tablas
\dt

# Consultar formularios
SELECT * FROM forms;
```

**DynamoDB:**
- Abrir en navegador: http://localhost:8001
- Puedes ver y editar todas las tablas

## 🔄 Comandos Útiles

### Backend

```bash
# Ejecutar tests
cd backend
pytest

# Ver logs en tiempo real
tail -f logs/app.log

# Recrear base de datos
docker-compose down -v
docker-compose up -d
./scripts/init-dynamodb-local.sh
```

### Frontend

```bash
# Linting
npm run lint

# Build para producción
npm run build

# Preview build
npm run preview
```

### Docker

```bash
# Ver logs
docker-compose logs -f

# Reiniciar servicios
docker-compose restart

# Parar servicios
docker-compose down

# Parar y eliminar volúmenes (limpieza completa)
docker-compose down -v
```

## 🐛 Troubleshooting

### Error: "Cannot connect to PostgreSQL"

```bash
# Verificar que el contenedor está corriendo
docker-compose ps

# Ver logs de PostgreSQL
docker-compose logs postgres

# Reiniciar contenedor
docker-compose restart postgres
```

### Error: "DynamoDB table not found"

```bash
# Recrear tablas
./scripts/init-dynamodb-local.sh

# Verificar tablas existentes
aws dynamodb list-tables --endpoint-url http://localhost:8000 --region us-east-1
```

### Error: "Port already in use"

```bash
# Para PostgreSQL (puerto 5432)
sudo lsof -i :5432
kill -9 <PID>

# Para DynamoDB (puerto 8000)
sudo lsof -i :8000
kill -9 <PID>

# Para backend (puerto 8000 si coincide)
sudo lsof -i :8000
kill -9 <PID>

# Para frontend (puerto 5173)
sudo lsof -i :5173
kill -9 <PID>
```

### Error de CORS en el navegador

Verificar que `ALLOWED_ORIGINS` en `backend/.env` incluya `http://localhost:5173`

## 📊 Datos de Prueba

### Crear un formulario de ejemplo

```bash
curl -X POST http://localhost:8000/api/v1/forms \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Contact Form",
    "description": "Simple contact form",
    "fields": [
      {
        "field_name": "name",
        "field_label": "Name",
        "field_type": "text",
        "is_required": true,
        "column_name": "name",
        "order": 0
      },
      {
        "field_name": "email",
        "field_label": "Email",
        "field_type": "email",
        "is_required": true,
        "column_name": "email",
        "order": 1
      },
      {
        "field_name": "message",
        "field_label": "Message",
        "field_type": "textarea",
        "is_required": false,
        "column_name": "message",
        "order": 2
      }
    ]
  }'
```

## 🚀 Workflow de Desarrollo Recomendado

1. **Iniciar servicios de base de datos:**
   ```bash
   docker-compose up -d
   ```

2. **Terminal 1 - Backend:**
   ```bash
   cd backend
   source venv/bin/activate
   python src/main.py
   ```

3. **Terminal 2 - Frontend:**
   ```bash
   cd frontend
   npm run dev
   ```

4. **Hacer cambios en el código**

5. **Ver cambios en tiempo real** (hot reload está habilitado)

6. **Al terminar:**
   ```bash
   # Ctrl+C en ambas terminales
   docker-compose down
   ```

## 🎯 Próximos Pasos

1. Implementar autenticación mock más robusta
2. Agregar seed data automático
3. Configurar tests automatizados
4. Agregar hot reload para cambios en modelos
5. Implementar mock de S3 con MinIO

¿Necesitas ayuda con algún paso específico?
