# 🚀 Inicio Rápido - Desarrollo Local

Esta guía te ayudará a ejecutar la aplicación en tu máquina local en **menos de 5 minutos**.

## Prerrequisitos

Asegúrate de tener instalado:

- ✅ **Docker** (para PostgreSQL y DynamoDB)
- ✅ **Python 3.11+**
- ✅ **Node.js 18+**

## Opción 1: Script Automatizado (Recomendado) ⚡

```bash
# 1. Ejecutar script de configuración automática
./scripts/start-local.sh

# 2. En una nueva terminal, iniciar el backend
cd backend
source venv/bin/activate
python src/main.py

# 3. En otra terminal, iniciar el frontend
cd frontend
npm run dev
```

¡Listo! Abre http://localhost:5173 en tu navegador.

## Opción 2: Paso a Paso Manual 🔧

### 1. Iniciar Bases de Datos

```bash
# Iniciar PostgreSQL y DynamoDB con Docker
docker-compose up -d

# Esperar 5 segundos para que inicien
sleep 5

# Crear tablas de DynamoDB
./scripts/init-dynamodb-local.sh
```

### 2. Configurar Backend

```bash
cd backend

# Copiar variables de entorno
cp .env.example .env

# Crear entorno virtual
python3 -m venv venv

# Activar entorno virtual
source venv/bin/activate  # En Windows: venv\Scripts\activate

# Instalar dependencias
pip install -r requirements.txt
```

### 3. Configurar Frontend

```bash
cd frontend

# Copiar variables de entorno
cp .env.local.example .env.local

# Configurar autenticación local (sin AWS Cognito)
cd src/store
cp auth.js auth.cognito.js  # Backup
cp auth.local.js auth.js    # Usar auth local
cd ../..

# Instalar dependencias
npm install
```

### 4. Ejecutar Aplicación

**Terminal 1 - Backend:**
```bash
cd backend
source venv/bin/activate
python src/main.py
```

**Terminal 2 - Frontend:**
```bash
cd frontend
npm run dev
```

## 🌐 Acceso a la Aplicación

Una vez iniciado todo:

- **Frontend**: http://localhost:5173
- **Backend API**: http://localhost:8000
- **API Docs (Swagger)**: http://localhost:8000/docs
- **Health Check**: http://localhost:8000/health

### Admin UIs de Bases de Datos

- **DynamoDB Admin**: http://localhost:8001
- **PostgreSQL**: Conectar con cualquier cliente SQL a:
  - Host: `localhost`
  - Port: `5432`
  - Usuario: `postgres`
  - Password: `postgres`
  - Base de datos: `apimanager`

## 🔑 Login en Modo Local

En desarrollo local, la autenticación está simulada (no requiere AWS Cognito):

- **Email**: Cualquier email (ejemplo: `admin@local.com`)
- **Password**: Cualquier contraseña

El sistema aceptará cualquier credencial y te dará acceso como administrador.

## ✅ Verificar que Todo Funciona

### Test 1: Backend Health Check

```bash
curl http://localhost:8000/health
```

Deberías ver:
```json
{
  "status": "healthy",
  "service": "sierralab-apimanager",
  "version": "1.0.0"
}
```

### Test 2: Crear un Formulario

```bash
curl -X POST http://localhost:8000/api/v1/forms \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Form",
    "description": "My first form",
    "fields": [
      {
        "field_name": "name",
        "field_label": "Name",
        "field_type": "text",
        "is_required": true,
        "column_name": "name",
        "order": 0
      }
    ]
  }'
```

### Test 3: Frontend Login

1. Abre http://localhost:5173
2. Usa cualquier email y password
3. Deberías ver el dashboard principal

## 🔄 Comandos Útiles

### Ver logs del backend
```bash
# Los logs aparecen en la consola donde ejecutaste python src/main.py
```

### Ver logs de bases de datos
```bash
docker-compose logs -f postgres
docker-compose logs -f dynamodb-local
```

### Reiniciar bases de datos
```bash
docker-compose restart
```

### Limpiar todo y empezar de cero
```bash
# Detener servicios
./scripts/stop-local.sh

# Eliminar todos los datos
docker-compose down -v

# Volver a iniciar
./scripts/start-local.sh
```

## 🐛 Problemas Comunes

### Error: "Cannot connect to PostgreSQL"

```bash
# Verificar que Docker está corriendo
docker ps

# Si no hay contenedores, iniciar de nuevo
docker-compose up -d
```

### Error: "Port 5432 already in use"

Tienes PostgreSQL corriendo localmente. Opciones:

1. Detener tu PostgreSQL local: `sudo service postgresql stop`
2. Cambiar el puerto en `docker-compose.yml`:
   ```yaml
   ports:
     - "5433:5432"  # Cambiar de 5432 a 5433
   ```

### Error: "Module not found" en Python

```bash
# Asegúrate de estar en el entorno virtual
cd backend
source venv/bin/activate
pip install -r requirements.txt
```

### Error: "Cannot find module" en Node

```bash
cd frontend
npm install
```

### Frontend muestra "Network Error"

- Verifica que el backend esté corriendo en http://localhost:8000
- Verifica que `frontend/.env.local` tenga `VITE_API_URL=http://localhost:8000`

## 📝 Datos de Prueba

### Poblar con datos de ejemplo

```bash
# Crear un formulario de contacto
curl -X POST http://localhost:8000/api/v1/forms \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Contact Form",
    "description": "Customer contact information",
    "fields": [
      {
        "field_name": "full_name",
        "field_label": "Full Name",
        "field_type": "text",
        "is_required": true,
        "column_name": "full_name",
        "order": 0
      },
      {
        "field_name": "email",
        "field_label": "Email Address",
        "field_type": "email",
        "is_required": true,
        "column_name": "email",
        "order": 1
      },
      {
        "field_name": "phone",
        "field_label": "Phone Number",
        "field_type": "text",
        "is_required": false,
        "column_name": "phone",
        "order": 2
      },
      {
        "field_name": "message",
        "field_label": "Message",
        "field_type": "textarea",
        "is_required": false,
        "column_name": "message",
        "order": 3
      }
    ]
  }'
```

## 🎯 Siguiente Paso

Una vez que todo funcione localmente:

1. Lee [`DEVELOPMENT.md`](./DEVELOPMENT.md) para detalles de desarrollo
2. Lee [`ARCHITECTURE.md`](./ARCHITECTURE.md) para entender la arquitectura
3. Lee [`DEPLOYMENT.md`](./DEPLOYMENT.md) para desplegar en AWS

## 💡 Tips de Desarrollo

1. **Hot Reload**: Frontend y backend se recargan automáticamente al hacer cambios
2. **API Docs**: Usa http://localhost:8000/docs para probar endpoints interactivamente
3. **DynamoDB Admin**: Visualiza y edita datos de DynamoDB en http://localhost:8001
4. **Logs SQL**: En modo local, las queries SQL se muestran en la consola del backend

## 🛑 Detener Todo

```bash
# Opción 1: Script
./scripts/stop-local.sh

# Opción 2: Manual
# Ctrl+C en las terminales del backend y frontend
docker-compose down
```

¿Necesitas ayuda? Revisa [`DEVELOPMENT.md`](./DEVELOPMENT.md) para más detalles.
