# Guía de Despliegue - SierraLab API Manager

Esta guía te ayudará a desplegar la aplicación completa en AWS.

## Prerrequisitos

### 1. Herramientas Requeridas

- **AWS CLI** configurado con credenciales válidas
  ```bash
  aws configure
  ```

- **Terraform** >= 1.5.0
  ```bash
  terraform --version
  ```

- **Node.js** >= 18.0.0
  ```bash
  node --version
  npm --version
  ```

- **Python** >= 3.11
  ```bash
  python3 --version
  pip3 --version
  ```

### 2. Permisos AWS

Tu usuario de AWS debe tener permisos para crear:
- VPC, Subnets, Security Groups, NAT Gateway
- RDS Aurora Serverless, DynamoDB
- Lambda, API Gateway, WAF
- S3, CloudFront
- Cognito User Pools
- IAM Roles y Policies
- KMS Keys
- Secrets Manager
- CloudWatch Logs

## Despliegue Paso a Paso

### Opción 1: Despliegue Automático (Recomendado)

```bash
# Hacer ejecutable el script
chmod +x scripts/deploy-all.sh

# Desplegar en desarrollo
./scripts/deploy-all.sh dev

# O en producción
./scripts/deploy-all.sh prod
```

Este script ejecutará automáticamente:
1. Terraform para crear toda la infraestructura
2. Deployment del backend Lambda
3. Build y deployment del frontend en S3/CloudFront

### Opción 2: Despliegue Manual

#### Paso 1: Desplegar Infraestructura

```bash
cd infrastructure/environments/dev

# Copiar y configurar variables
cp terraform.tfvars.example terraform.tfvars
# Editar terraform.tfvars con tus valores

# Inicializar Terraform
terraform init

# Ver plan de ejecución
terraform plan

# Aplicar cambios
terraform apply

# Guardar outputs importantes
terraform output > outputs.txt
```

#### Paso 2: Configurar Backend

```bash
cd ../../../backend

# Crear entorno virtual
python3 -m venv venv
source venv/bin/activate

# Instalar dependencias
pip install -r requirements.txt

# Configurar variables de entorno (obtener de Terraform outputs)
export DB_SECRET_ARN="<valor de terraform output>"
export FORM_DEFINITIONS_TABLE="<valor de terraform output>"
export API_CONFIGURATIONS_TABLE="<valor de terraform output>"
export DATA_QUALITY_RULES_TABLE="<valor de terraform output>"
export DASHBOARD_CONFIGURATIONS_TABLE="<valor de terraform output>"
export DATA_BUCKET="<valor de terraform output>"
export COGNITO_USER_POOL_ID="<valor de terraform output>"
export COGNITO_CLIENT_ID="<valor de terraform output>"
```

#### Paso 3: Desplegar Backend Lambda

```bash
cd ..
./scripts/deploy-backend.sh dev
```

#### Paso 4: Configurar y Desplegar Frontend

```bash
cd frontend

# Copiar y configurar variables de entorno
cp .env.example .env

# Editar .env con los valores de Terraform outputs
# VITE_API_URL=<api_gateway_url>
# VITE_COGNITO_USER_POOL_ID=<cognito_user_pool_id>
# VITE_COGNITO_CLIENT_ID=<cognito_web_client_id>
# VITE_COGNITO_IDENTITY_POOL_ID=<cognito_identity_pool_id>
# VITE_AWS_REGION=us-east-1

# Instalar dependencias
npm install

# Build
npm run build

# Desplegar
cd ..
./scripts/deploy-frontend.sh dev
```

## Verificación del Despliegue

### 1. Verificar Infraestructura

```bash
cd infrastructure/environments/dev
terraform show
```

### 2. Verificar Lambda

```bash
aws lambda get-function --function-name sierralab-apimanager-api-dev
```

### 3. Verificar API Gateway

```bash
# Obtener URL de la API
cd infrastructure/environments/dev
terraform output api_gateway_url

# Probar health check
curl <api_gateway_url>/health
```

### 4. Verificar Frontend

```bash
# Obtener URL de CloudFront
terraform output cloudfront_url

# Abrir en navegador
```

## Crear Primer Usuario

```bash
# Usando AWS CLI
aws cognito-idp admin-create-user \
  --user-pool-id <cognito_user_pool_id> \
  --username admin@example.com \
  --user-attributes Name=email,Value=admin@example.com \
                     Name=name,Value="Admin User" \
                     Name=custom:tenant_id,Value="tenant-1" \
                     Name=custom:role,Value="admin" \
  --temporary-password "TempPassword123!" \
  --message-action SUPPRESS

# El usuario deberá cambiar la contraseña en el primer login
```

## Actualización de la Aplicación

### Actualizar Backend

```bash
# Hacer cambios en el código
cd backend

# Desplegar
cd ..
./scripts/deploy-backend.sh dev
```

### Actualizar Frontend

```bash
# Hacer cambios en el código
cd frontend

# Desplegar
cd ..
./scripts/deploy-frontend.sh dev
```

### Actualizar Infraestructura

```bash
cd infrastructure/environments/dev

# Ver cambios
terraform plan

# Aplicar cambios
terraform apply
```

## Monitoreo

### CloudWatch Logs

```bash
# Logs de Lambda
aws logs tail /aws/lambda/sierralab-apimanager-api-dev --follow

# Logs de API Gateway
aws logs tail /aws/apigateway/sierralab-apimanager-dev --follow
```

### CloudWatch Metrics

Ir a CloudWatch Console:
- Lambda: Invocations, Errors, Duration
- API Gateway: Count, Latency, 4XXError, 5XXError
- RDS: CPUUtilization, DatabaseConnections
- DynamoDB: ConsumedReadCapacityUnits, ConsumedWriteCapacityUnits

## Troubleshooting

### Error: "No credentials found"

```bash
aws configure
# Ingresar Access Key ID y Secret Access Key
```

### Error: "Insufficient permissions"

Verificar que tu usuario IAM tiene los permisos necesarios listados en Prerrequisitos.

### Error: Lambda timeout

Aumentar el timeout en `infrastructure/modules/compute/main.tf`:
```hcl
timeout = 60  # Aumentar de 30 a 60 segundos
```

### Error: Frontend no carga

1. Verificar que el build se completó correctamente
2. Verificar que los archivos se subieron a S3
3. Verificar configuración de CloudFront
4. Esperar a que la invalidación de CloudFront se complete (~5 min)

### Error: Database connection failed

1. Verificar que Lambda está en la VPC correcta
2. Verificar Security Groups
3. Verificar que RDS está activo
4. Verificar credenciales en Secrets Manager

## Costos Estimados

### Desarrollo (uso bajo)
- ~$56-88/mes (según configuración de NAT Gateway)

### Producción (uso medio)
- ~$242/mes

Ver `infrastructure/README.md` para detalles de costos.

## Limpieza

Para eliminar todos los recursos y evitar costos:

```bash
# ⚠️ ADVERTENCIA: Esto eliminará TODOS los datos

cd infrastructure/environments/dev
terraform destroy
```

## Siguientes Pasos

1. Configurar dominio personalizado para CloudFront
2. Configurar certificado SSL/TLS con ACM
3. Configurar alertas de CloudWatch
4. Implementar CI/CD con GitHub Actions
5. Configurar backups automáticos de RDS
6. Implementar monitoring con AWS X-Ray

## Soporte

Para problemas o preguntas:
- Revisar logs en CloudWatch
- Verificar documentación en README.md
- Contactar al equipo de desarrollo
