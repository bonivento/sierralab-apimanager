# SierraLab API Manager

Sistema de gestión de formularios dinámicos con generación automática de APIs, visualización de datos y dashboards personalizables.

## 🚀 Inicio Rápido

¿Quieres probar la aplicación en local? **[Ver QUICKSTART.md](./QUICKSTART.md)**

```bash
# Setup automático
./scripts/start-local.sh

# Terminal 1: Backend
cd backend && source venv/bin/activate && python src/main.py

# Terminal 2: Frontend
cd frontend && npm run dev
```

Abre http://localhost:5173 y usa cualquier email/password para login.

**Documentación completa:**
- 📚 [Desarrollo Local](./DEVELOPMENT.md)
- 🏗️ [Arquitectura](./ARCHITECTURE.md)
- 🚀 [Despliegue AWS](./DEPLOYMENT.md)

---

## 🏗️ Arquitectura

### Stack Tecnológico

- **Frontend**: Vue 3 + Vite + TypeScript
- **Backend**: Python 3.11 + FastAPI
- **Infraestructura**: AWS (Serverless)
- **IaC**: Terraform
- **Bases de datos**:
  - PostgreSQL (RDS) - Datos relacionales
  - DynamoDB - Metadatos y configuraciones
- **Autenticación**: AWS Cognito
- **API**: AWS API Gateway + Lambda

### Características Principales

1. **Constructor de Formularios Dinámicos**
   - Interfaz drag & drop para crear formularios
   - Validaciones personalizadas por campo
   - Múltiples tipos de campos (texto, número, fecha, select, etc.)

2. **Generación Automática de APIs**
   - APIs REST generadas automáticamente para cada formulario
   - Endpoints CRUD completos
   - Documentación OpenAPI automática
   - Autenticación y autorización por formulario

3. **Visualización de Datos**
   - Vista tipo hoja de cálculo (spreadsheet)
   - Edición inline de datos
   - Filtros y búsquedas avanzadas
   - Exportación a CSV/Excel

4. **Sistema de Calidad de Datos**
   - Validaciones por columna y celda
   - Reglas de calidad personalizables
   - Reportes de calidad de datos
   - Alertas y notificaciones

5. **Dashboards Personalizables**
   - Constructor de dashboards drag & drop
   - Múltiples tipos de gráficos (líneas, barras, pie, etc.)
   - Filtros interactivos
   - Actualización en tiempo real

## 📁 Estructura del Proyecto

```
.
├── infrastructure/          # Terraform IaC
│   ├── modules/            # Módulos reutilizables
│   │   ├── networking/     # VPC, Subnets, Security Groups
│   │   ├── database/       # RDS PostgreSQL, DynamoDB
│   │   ├── compute/        # Lambda, API Gateway
│   │   ├── auth/           # Cognito
│   │   └── storage/        # S3
│   └── environments/       # Configuraciones por ambiente
│       ├── dev/
│       └── prod/
├── backend/                # Python Backend
│   ├── src/
│   │   ├── api/           # Endpoints y rutas
│   │   ├── services/      # Lógica de negocio
│   │   ├── models/        # Modelos de datos
│   │   ├── utils/         # Utilidades
│   │   └── middleware/    # Middleware personalizado
│   └── tests/             # Tests unitarios e integración
└── frontend/              # Vue 3 Frontend
    ├── src/
    │   ├── components/    # Componentes reutilizables
    │   ├── views/        # Vistas/páginas
    │   ├── services/     # Servicios API
    │   ├── store/        # Estado global (Pinia)
    │   └── router/       # Rutas
    └── public/           # Assets estáticos
```

## 🚀 Despliegue

### Prerrequisitos

- Node.js 18+
- Python 3.11+
- Terraform 1.5+
- AWS CLI configurado
- Cuenta de AWS

### 1. Infraestructura

```bash
cd infrastructure/environments/dev
terraform init
terraform plan
terraform apply
```

### 2. Backend

```bash
cd backend
pip install -r requirements.txt
# Las variables de entorno se configuran automáticamente desde Terraform outputs
```

### 3. Frontend

```bash
cd frontend
npm install
npm run build
# El deployment se hace automáticamente a S3 + CloudFront
```

## 🔧 Desarrollo Local

### Backend

```bash
cd backend
python -m venv venv
source venv/bin/activate  # En Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn src.main:app --reload
```

### Frontend

```bash
cd frontend
npm install
npm run dev
```

## 🔒 Seguridad

- Autenticación via AWS Cognito con MFA
- Autorización basada en roles (RBAC)
- Encriptación en tránsito (HTTPS/TLS)
- Encriptación en reposo (RDS, DynamoDB, S3)
- WAF configurado en API Gateway
- Secrets Manager para credenciales
- VPC con subnets privadas para bases de datos
- Security Groups con reglas mínimas necesarias

## 💰 Optimización de Costos

- Lambda (pago por uso)
- API Gateway (pago por request)
- RDS Aurora Serverless v2 (auto-scaling)
- DynamoDB on-demand (pago por uso)
- CloudFront con S3 (CDN + storage económico)
- Sin instancias EC2 permanentes
- Auto-scaling en todos los servicios

## 📊 Monitoreo

- CloudWatch Logs y Metrics
- CloudWatch Dashboards automáticos
- Alarmas configuradas para:
  - Errores de Lambda
  - Latencia de API
  - Costos anormales
  - Uso de base de datos

## 🧪 Testing

```bash
# Backend
cd backend
pytest

# Frontend
cd frontend
npm run test
```

## 📝 Licencia

Propietario - SierraLab

## 👥 Contribución

Este es un proyecto privado. Para contribuir, contacta al equipo de desarrollo.
