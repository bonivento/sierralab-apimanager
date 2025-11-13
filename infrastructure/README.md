# Infraestructura - SierraLab API Manager

Infraestructura como código (IaC) usando Terraform para desplegar la aplicación en AWS.

## Arquitectura

La infraestructura está diseñada siguiendo las mejores prácticas de AWS:

- **Serverless**: Lambda + API Gateway (pago por uso)
- **Bases de datos**: RDS Aurora Serverless v2 (PostgreSQL) + DynamoDB on-demand
- **Autenticación**: AWS Cognito con MFA
- **Storage**: S3 + CloudFront
- **Seguridad**: VPC, Security Groups, KMS encryption, WAF, Secrets Manager
- **Monitoreo**: CloudWatch Logs, Metrics, X-Ray

## Módulos

### networking
- VPC con subnets públicas y privadas
- NAT Gateway para salida de internet desde subnets privadas
- Security Groups para Lambda y RDS
- VPC Endpoints para DynamoDB y S3 (optimización de costos)

### auth
- Cognito User Pool con política de contraseñas robusta
- MFA opcional
- Identity Pool para acceso a recursos AWS
- User Groups (admin, user, viewer)

### database
- RDS Aurora Serverless v2 (PostgreSQL 15.3)
- Auto-scaling de 0.5 a 2 ACU (configurable)
- Encriptación con KMS
- Backups automáticos
- DynamoDB tables:
  - form_definitions: Definiciones de formularios
  - api_configurations: Configuraciones de APIs
  - data_quality_rules: Reglas de calidad de datos
  - dashboard_configurations: Configuraciones de dashboards

### storage
- S3 bucket para frontend (estático)
- S3 bucket para datos/exportaciones
- CloudFront CDN para frontend
- Lifecycle policies para optimización de costos
- Encriptación KMS

### compute
- Lambda function (Python 3.11)
- API Gateway REST API
- Cognito Authorizer
- WAF con rate limiting y AWS managed rules
- CloudWatch Logs

## Prerequisitos

1. **AWS CLI** configurado con credenciales válidas
   ```bash
   aws configure
   ```

2. **Terraform** >= 1.5.0
   ```bash
   # macOS
   brew install terraform

   # Linux
   wget https://releases.hashicorp.com/terraform/1.5.0/terraform_1.5.0_linux_amd64.zip
   unzip terraform_1.5.0_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   ```

3. **Permisos AWS** necesarios:
   - VPC, EC2, RDS
   - Lambda, API Gateway
   - DynamoDB, S3, CloudFront
   - Cognito, IAM, KMS
   - CloudWatch, WAF
   - Secrets Manager

## Despliegue

### 1. Configurar variables

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Editar terraform.tfvars con tus valores
```

### 2. Inicializar Terraform

```bash
terraform init
```

### 3. Planificar cambios

```bash
terraform plan
```

### 4. Aplicar infraestructura

```bash
terraform apply
```

Esto creará:
- VPC y networking (~5 min)
- Cognito User Pool (~1 min)
- RDS Aurora Serverless (~10 min)
- DynamoDB tables (~1 min)
- S3 buckets (~1 min)
- Lambda + API Gateway (~2 min)
- CloudFront (~15 min)

**Total: ~35 minutos**

### 5. Obtener outputs

```bash
terraform output
```

Guarda estos valores para configurar el backend y frontend.

## Configuración del Backend

Después del despliegue, configura las variables de entorno del backend:

```bash
# Los valores se obtienen de terraform output
export DB_SECRET_ARN="<db_secret_arn>"
export FORM_DEFINITIONS_TABLE="<form_definitions_table>"
export API_CONFIGURATIONS_TABLE="<api_configurations_table>"
export DATA_QUALITY_RULES_TABLE="<data_quality_rules_table>"
export DASHBOARD_CONFIGURATIONS_TABLE="<dashboard_configurations_table>"
export DATA_BUCKET="<data_bucket_name>"
export COGNITO_USER_POOL_ID="<cognito_user_pool_id>"
export COGNITO_CLIENT_ID="<cognito_web_client_id>"
```

## Configuración del Frontend

Crea un archivo `.env` en el frontend:

```bash
VITE_API_URL=<api_gateway_url>
VITE_COGNITO_USER_POOL_ID=<cognito_user_pool_id>
VITE_COGNITO_CLIENT_ID=<cognito_web_client_id>
VITE_COGNITO_IDENTITY_POOL_ID=<cognito_identity_pool_id>
VITE_AWS_REGION=us-east-1
```

## Actualización de Lambda

Para actualizar el código de Lambda:

```bash
# Desde el directorio backend
cd ../../backend
./scripts/deploy-lambda.sh dev
```

## Actualización de Frontend

Para actualizar el frontend en S3:

```bash
# Desde el directorio frontend
cd ../../frontend
npm run build

# Deploy to S3
aws s3 sync dist/ s3://<frontend_bucket_name>/ --delete

# Invalidate CloudFront cache
aws cloudfront create-invalidation --distribution-id <cloudfront_distribution_id> --paths "/*"
```

## Costos Estimados (Desarrollo)

Con uso bajo/medio:

- **Lambda**: ~$0.20/mes (1M requests, 512MB, 1s avg)
- **API Gateway**: ~$3.50/mes (1M requests)
- **RDS Aurora Serverless v2**: ~$45/mes (0.5 ACU promedio, ~360 horas/mes)
- **DynamoDB**: ~$1/mes (on-demand, bajo uso)
- **S3**: ~$0.50/mes (10GB)
- **CloudFront**: ~$1/mes (10GB transferencia)
- **NAT Gateway**: ~$32/mes (si está habilitado)
- **Otros**: ~$5/mes (CloudWatch, KMS, etc.)

**Total: ~$88/mes** (puede reducirse deshabilitando NAT Gateway en dev: ~$56/mes)

## Costos Estimados (Producción)

Con uso medio (10K usuarios/mes):

- **Lambda**: ~$20/mes
- **API Gateway**: ~$35/mes
- **RDS Aurora Serverless v2**: ~$90/mes
- **DynamoDB**: ~$25/mes
- **S3**: ~$5/mes
- **CloudFront**: ~$15/mes
- **NAT Gateway**: ~$32/mes
- **WAF**: ~$5/mes
- **Otros**: ~$15/mes

**Total: ~$242/mes**

## Optimización de Costos

1. **Desarrollo**:
   - Desactivar NAT Gateway si no es necesario
   - Usar menor capacidad de RDS (0.5 ACU min)
   - Configurar auto-shutdown de RDS fuera de horario

2. **Producción**:
   - Ajustar capacidad de RDS según métricas
   - Usar CloudFront cache agresivo
   - Implementar DynamoDB auto-scaling si se necesita capacidad provisionada
   - Configurar S3 Lifecycle policies

## Seguridad

### Implementada

- ✅ VPC con subnets privadas para bases de datos
- ✅ Security Groups con reglas mínimas
- ✅ Encriptación en reposo (RDS, DynamoDB, S3) con KMS
- ✅ Encriptación en tránsito (HTTPS/TLS)
- ✅ Secrets Manager para credenciales
- ✅ WAF con rate limiting
- ✅ Cognito con MFA
- ✅ IAM roles con permisos mínimos
- ✅ CloudWatch Logs habilitado

### Recomendaciones adicionales

- [ ] Configurar AWS Config para compliance
- [ ] Implementar AWS GuardDuty para detección de amenazas
- [ ] Configurar AWS Security Hub
- [ ] Implementar rotation automática de secrets
- [ ] Configurar alertas de CloudWatch para métricas críticas

## Troubleshooting

### Error: "Error creating DB Subnet Group"
- Verifica que las subnets estén en diferentes AZs
- Verifica que las subnets sean privadas

### Error: "Error creating Lambda function"
- Verifica que el archivo lambda-function.zip exista
- Verifica permisos IAM

### Error: "Error creating CloudFront distribution"
- CloudFront puede tardar hasta 15 minutos
- Si falla, verificar configuración de S3 bucket

## Limpieza

Para destruir toda la infraestructura:

```bash
terraform destroy
```

**⚠️ ADVERTENCIA**: Esto eliminará todos los recursos y datos. Asegúrate de tener backups.

## Soporte

Para problemas o preguntas, contacta al equipo de DevOps.
