# Arquitectura del Sistema - SierraLab API Manager

## Visión General

SierraLab API Manager es una aplicación web de 3 capas diseñada para crear formularios dinámicos, generar APIs automáticamente, gestionar datos con controles de calidad y crear dashboards personalizables.

## Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────────┐
│                         USUARIOS                                 │
└─────────────────┬───────────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────────┐
│                     CAPA DE PRESENTACIÓN                         │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  Vue 3 + Vite Frontend (S3 + CloudFront)                   │ │
│  │  - Form Builder                                             │ │
│  │  - Data Spreadsheet View                                    │ │
│  │  - Dashboard Builder                                        │ │
│  │  - Data Quality Management                                  │ │
│  └────────────────────────────────────────────────────────────┘ │
└─────────────────┬───────────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────────┐
│                  CAPA DE AUTENTICACIÓN                           │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  AWS Cognito                                                │ │
│  │  - User Pools (Authentication)                              │ │
│  │  - Identity Pools (Authorization)                           │ │
│  │  - MFA Support                                              │ │
│  └────────────────────────────────────────────────────────────┘ │
└─────────────────┬───────────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────────┐
│                     CAPA DE APLICACIÓN                           │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  API Gateway + WAF                                          │ │
│  │  - Rate Limiting                                            │ │
│  │  - Request Validation                                       │ │
│  │  - Cognito Authorizer                                       │ │
│  └────────────────────────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  AWS Lambda (Python 3.11 + FastAPI)                        │ │
│  │  ┌──────────────────┐  ┌──────────────────┐               │ │
│  │  │  Forms Service   │  │  Data Service    │               │ │
│  │  │  - CRUD          │  │  - Query         │               │ │
│  │  │  - Validation    │  │  - Export        │               │ │
│  │  └──────────────────┘  └──────────────────┘               │ │
│  │  ┌──────────────────┐  ┌──────────────────┐               │ │
│  │  │  API Generator   │  │  Data Quality    │               │ │
│  │  │  - Dynamic APIs  │  │  - Validation    │               │ │
│  │  │  - Endpoints     │  │  - Scoring       │               │ │
│  │  └──────────────────┘  └──────────────────┘               │ │
│  │  ┌──────────────────┐                                      │ │
│  │  │  Dashboards      │                                      │ │
│  │  │  - Config        │                                      │ │
│  │  │  - Widgets       │                                      │ │
│  │  └──────────────────┘                                      │ │
│  └────────────────────────────────────────────────────────────┘ │
└─────────────────┬───────────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────────┐
│                      CAPA DE DATOS                               │
│  ┌──────────────────────┐  ┌──────────────────────────────────┐ │
│  │  RDS PostgreSQL      │  │  DynamoDB (On-Demand)            │ │
│  │  Aurora Serverless   │  │  - Form Definitions              │ │
│  │  - Form Data         │  │  - API Configurations            │ │
│  │  - Submissions       │  │  - Data Quality Rules            │ │
│  │  - Quality Results   │  │  - Dashboard Configs             │ │
│  └──────────────────────┘  └──────────────────────────────────┘ │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │  S3                                                         │ │
│  │  - Data Exports                                             │ │
│  │  - File Uploads                                             │ │
│  └────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

## Componentes Principales

### 1. Frontend (Vue 3 + Vite)

#### Módulos

- **Form Builder**: Interfaz drag & drop para crear formularios dinámicos
  - Componentes reutilizables de campos
  - Validaciones personalizadas
  - Preview en tiempo real

- **Data Management**: Vista tipo hoja de cálculo
  - AG-Grid para visualización de datos
  - Edición inline
  - Filtros y búsquedas
  - Exportación a CSV/Excel

- **Dashboard Builder**: Constructor de dashboards
  - Widgets arrastrables
  - Chart.js para gráficos
  - Filtros interactivos
  - Actualización en tiempo real

- **Data Quality**: Gestión de calidad de datos
  - Configuración de reglas
  - Visualización de resultados
  - Reportes

#### Tecnologías

- Vue 3 (Composition API)
- Vite (Build tool)
- Vue Router (Routing)
- Pinia (State management)
- AWS Amplify (Auth integration)
- AG-Grid (Data tables)
- Chart.js (Visualization)
- Axios (HTTP client)

### 2. Backend (Python + FastAPI)

#### Servicios

**Forms Service**
- Crear/editar/eliminar formularios
- Gestión de campos y validaciones
- Versionado de esquemas

**Data Service**
- Consulta de datos con filtros
- Agregaciones
- Exportación (CSV, Excel, JSON)

**API Generator Service**
- Generación dinámica de endpoints
- Validación automática
- Rate limiting por API
- Webhooks

**Data Quality Service**
- Ejecución de reglas de calidad
- Scoring de datos
- Detección de anomalías

**Dashboard Service**
- Gestión de dashboards
- Configuración de widgets
- Queries de datos

#### Tecnologías

- Python 3.11
- FastAPI (Web framework)
- SQLAlchemy (ORM)
- Alembic (Migrations)
- Boto3 (AWS SDK)
- Mangum (Lambda adapter)
- Pydantic (Validation)

### 3. Infraestructura (AWS + Terraform)

#### Red (VPC)

```
VPC (10.0.0.0/16)
├── Public Subnets (2 AZs)
│   ├── 10.0.0.0/24 (us-east-1a)
│   └── 10.0.1.0/24 (us-east-1b)
├── Private Subnets (2 AZs)
│   ├── 10.0.10.0/24 (us-east-1a)
│   └── 10.0.11.0/24 (us-east-1b)
├── Internet Gateway
├── NAT Gateways (2)
└── VPC Endpoints
    ├── DynamoDB
    └── S3
```

#### Compute

- **Lambda Functions**
  - Runtime: Python 3.11
  - Memory: 512MB
  - Timeout: 30s
  - VPC: Private subnets
  - Auto-scaling

- **API Gateway**
  - Type: REST API
  - Authorizer: Cognito
  - Throttling: 10k req/sec
  - WAF: Enabled

#### Bases de Datos

**RDS Aurora Serverless v2 (PostgreSQL)**
- Engine: PostgreSQL 15.3
- Capacity: 0.5-2 ACU (auto-scaling)
- Multi-AZ: Yes (prod)
- Backup: 30 days (prod), 7 days (dev)
- Encryption: KMS

**DynamoDB**
- Billing: On-demand
- Tables:
  - form_definitions (GSI: tenant-index)
  - api_configurations (GSI: form-index, tenant-index)
  - data_quality_rules (GSI: form-index)
  - dashboard_configurations (GSI: user-index, tenant-index)
- Encryption: KMS
- Point-in-time recovery: Enabled (prod)

#### Almacenamiento

**S3**
- Frontend bucket: Static website hosting
- Data bucket: Application data
- Versioning: Enabled
- Encryption: KMS
- Lifecycle: 30d → IA, 90d → Glacier

**CloudFront**
- Origin: S3 frontend bucket
- SSL/TLS: TLS 1.2+
- Caching: Aggressive for static assets
- Compression: Enabled

#### Seguridad

**Cognito**
- User Pool: Email/Password auth
- MFA: Optional
- Password policy: 12+ chars, complexity
- Custom attributes: tenant_id, role
- Groups: admin, user, viewer

**IAM**
- Lambda execution role
- Authenticated user role
- Service roles with least privilege

**Secrets Manager**
- Database credentials
- API keys
- Rotating secrets

**KMS**
- Separate keys for: RDS, DynamoDB, S3
- Auto-rotation: Enabled

**WAF**
- Rate limiting: 2000 req/5min
- AWS managed rules: Core, Known Bad Inputs
- Geo-blocking: Optional

## Flujos de Datos

### 1. Creación de Formulario

```
User → CloudFront → API Gateway → Lambda → PostgreSQL
                                         ↓
                                    DynamoDB (metadata)
```

### 2. Envío de Datos

```
User → API Gateway → Lambda → Validate → PostgreSQL (store)
                             ↓
                        Data Quality Check
                             ↓
                        Update Quality Score
```

### 3. Generación de API

```
User → Create API Config → DynamoDB
                         ↓
                    Generate Endpoint
                         ↓
                    API Gateway (dynamic route)
```

### 4. Dashboard Query

```
User → Dashboard View → Lambda → Query Data (PostgreSQL)
                              ↓
                         Aggregate
                              ↓
                         Return JSON
                              ↓
                    Chart.js Render
```

## Estrategia de Escalabilidad

### Horizontal

- Lambda: Auto-scaling automático (hasta 1000 concurrent)
- API Gateway: Sin límite de requests
- DynamoDB: On-demand auto-scaling
- CloudFront: Global CDN

### Vertical

- RDS Aurora: Auto-scaling 0.5-16 ACU
- Lambda: Configurable memory (128MB-10GB)

### Caché

- CloudFront: Static assets (1 año)
- API Gateway: Response caching (opcional)
- Lambda: Connection pooling para DB

## Estrategia de Seguridad

### Capas de Seguridad

1. **Perimetro**: WAF + CloudFront
2. **Autenticación**: Cognito + MFA
3. **Autorización**: API Gateway Authorizer
4. **Red**: VPC + Security Groups
5. **Datos**: KMS encryption at rest/transit

### Compliance

- Datos en reposo: KMS encryption
- Datos en tránsito: TLS 1.2+
- Logs: CloudWatch (retention 30d)
- Auditing: CloudTrail
- Secrets: Secrets Manager con rotation

## Monitoreo y Observabilidad

### Métricas (CloudWatch)

- Lambda: Invocations, Errors, Duration, Throttles
- API Gateway: Requests, Latency, Errors (4XX, 5XX)
- RDS: CPU, Connections, IOPS, Latency
- DynamoDB: Capacity, Throttles, Latency

### Logs (CloudWatch Logs)

- Lambda: Structured JSON logs
- API Gateway: Access logs
- RDS: Query logs (slow queries)
- VPC Flow Logs: Network traffic

### Tracing (X-Ray)

- Request tracing end-to-end
- Performance bottleneck detection
- Error analysis

### Alarmas

- Lambda errors > 5%
- API Gateway latency > 1s
- RDS CPU > 80%
- DynamoDB throttles > 0
- Estimated costs > threshold

## Disaster Recovery

### Backup Strategy

- **RDS**: Automated backups (30 days) + Snapshots
- **DynamoDB**: Point-in-time recovery (35 days)
- **S3**: Versioning + Cross-region replication (optional)

### RTO/RPO

- RTO (Recovery Time Objective): < 4 hours
- RPO (Recovery Point Objective): < 1 hour

### Estrategia

1. **Daily**: Automated RDS snapshots
2. **Weekly**: Manual verification of backups
3. **Monthly**: Disaster recovery drill

## Optimización de Costos

### Implementado

- Lambda: Pay per use
- DynamoDB: On-demand pricing
- RDS: Aurora Serverless v2 (auto-scaling)
- S3: Lifecycle policies
- CloudFront: PriceClass_100 (dev)
- VPC Endpoints: Evitar NAT Gateway charges

### Recomendaciones

- Reserved capacity para producción estable
- Savings Plans para Lambda
- S3 Intelligent-Tiering
- CloudFront Reserved Capacity

## Limitaciones y Consideraciones

### Lambda

- Max timeout: 15 minutos
- Max memory: 10GB
- Cold start: ~1-2s primera invocación

### API Gateway

- Max payload: 10MB
- Max timeout: 29s

### DynamoDB

- Item size: Max 400KB
- Query result: Max 1MB

### PostgreSQL

- Max connections: Depende de ACU
- Max DB size: 128TB

## Próximas Mejoras

1. **Caching**: Redis/ElastiCache para sesiones y queries
2. **Search**: OpenSearch para búsquedas avanzadas
3. **Analytics**: Athena para análisis de datos históricos
4. **ML**: SageMaker para data quality predictions
5. **Real-time**: WebSockets para dashboards en tiempo real
6. **Multi-región**: Replicación geográfica
