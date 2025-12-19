# 🚀 Terraform con Data Sources y GitHub Actions - Guía Completa

## 📋 Tabla de Contenidos
- [Pre-requisitos](#pre-requisitos)
- [Parte 1: Configuración Inicial](#parte-1-configuración-inicial)
- [Parte 2: Ejecución Local](#parte-2-ejecución-local)
- [Parte 3: GitHub Actions](#parte-3-github-actions)
- [Evidencias](#evidencias)

---

## Pre-requisitos

### 1️⃣ Instalar Terraform en Windows
```powershell
# Opción 1: Con Chocolatey
choco install terraform

# Opción 2: Con Scoop
scoop install terraform

# Opción 3: Manual desde https://www.terraform.io/downloads
# Descargar, extraer y agregar al PATH
```

### 2️⃣ Verificar instalación
```powershell
terraform --version
```

### 3️⃣ Instalar AWS CLI
```powershell
# Descargar desde: https://awscli.amazonaws.com/AWSCLIV2.msi
# O con Chocolatey:
choco install awscli
```

### 4️⃣ Verificar AWS CLI
```powershell
aws --version
```

---

## Parte 1: Configuración Inicial

### Paso 1: Configurar AWS Credentials

```powershell
# Configurar credenciales de AWS
aws configure
```

Te pedirá:
- **AWS Access Key ID**: Tu access key de AWS
- **AWS Secret Access Key**: Tu secret key
- **Default region**: `us-east-1`
- **Default output format**: `json`

**Alternativa manual:**
```powershell
# Crear archivo de credenciales manualmente
notepad $HOME\.aws\credentials
```

Contenido del archivo:
```ini
[default]
aws_access_key_id = TU_ACCESS_KEY
aws_secret_access_key = TU_SECRET_KEY
```

### Paso 2: Verificar VPC Existente

```powershell
# Listar VPCs disponibles
aws ec2 describe-vpcs --region us-east-1
```

**IMPORTANTE:** Si no tienes una VPC con el tag `main-vpc`, usa la VPC por defecto:

```powershell
# Obtener VPC por defecto
aws ec2 describe-vpcs --filters "Name=is-default,Values=true" --region us-east-1
```

Modifica [main.tf](main.tf) línea 3-7 para usar la VPC por defecto:
```terraform
data "aws_vpc" "selected" {
  default = true  # Cambiar a VPC por defecto
}
```

---

## Parte 2: Ejecución Local

### Paso 1: Navegar al proyecto
```powershell
cd "c:\Users\Fabian\Desktop\UPB\3er año\6to Semestre\Devops\3erParcial\TerraformDataSourceGithubActions"
```

### Paso 2: Inicializar Terraform
```powershell
# Inicializa el proyecto y descarga providers
terraform init
```

**✅ Salida esperada:**
```
Initializing the backend...
Initializing provider plugins...
Terraform has been successfully initialized!
```

### Paso 3: Formatear código
```powershell
# Formatea archivos .tf
terraform fmt
```

### Paso 4: Validar configuración
```powershell
# Valida sintaxis
terraform validate
```

**✅ Salida esperada:**
```
Success! The configuration is valid.
```

### Paso 5: Ver plan de ejecución
```powershell
# Muestra qué recursos se crearán
terraform plan
```

**📸 TOMAR CAPTURA:** Este es el "plan" de lo que Terraform hará.

### Paso 6: Aplicar cambios
```powershell
# Crear recursos en AWS (pedirá confirmación)
terraform apply
```

Escribe `yes` cuando te pregunte.

**✅ Salida esperada:**
```
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:
ec2_public_ip = "54.XXX.XXX.XXX"
```

### Paso 7: Verificar recursos
```powershell
# Ver outputs
terraform output

# Ver estado
terraform show
```

### Paso 8: Probar el servidor web
```powershell
# Obtener IP pública
$IP = terraform output -raw ec2_public_ip

# Probar con curl (esperar 2-3 minutos para que inicie)
curl http://$IP
```

### Paso 9: Destruir recursos (al final)
```powershell
# IMPORTANTE: Destruir para no generar costos
terraform destroy
```

---

## Parte 3: GitHub Actions

### Paso 1: Crear repositorio en GitHub

```powershell
# Inicializar Git
git init
git add .
git commit -m "Initial commit: Terraform with Data Sources"

# Crear repo en GitHub y conectar
git branch -M main
git remote add origin https://github.com/TU_USUARIO/TU_REPO.git
git push -u origin main
```

### Paso 2: Configurar Secrets en GitHub

1. Ve a tu repositorio en GitHub
2. **Settings** → **Secrets and variables** → **Actions**
3. Click **New repository secret**
4. Agrega estos secrets:

| Name | Value |
|------|-------|
| `AWS_ACCESS_KEY_ID` | Tu AWS Access Key |
| `AWS_SECRET_ACCESS_KEY` | Tu AWS Secret Key |

### Paso 3: Configurar Environment "production"

1. Ve a **Settings** → **Environments**
2. Click **New environment**
3. Nombre: `production`
4. Habilita **Required reviewers** y agrega tu usuario
5. **Save protection rules**

### Paso 4: Hacer push y activar workflow

```powershell
# Hacer un cambio para activar el workflow
git add .
git commit -m "Trigger GitHub Actions"
git push
```

### Paso 5: Monitorear workflow

1. Ve a la pestaña **Actions** en GitHub
2. Verás el workflow corriendo
3. El job `apply` esperará tu aprobación manual
4. Click en **Review deployments** → **Approve and deploy**

---

## 📸 Evidencias

### Evidencia 1: Terraform Local
```powershell
# Captura de terminal con estos comandos:
terraform init
terraform validate
terraform plan
terraform apply
terraform output
```

### Evidencia 2: AWS Console
1. **EC2 Dashboard**: Mostrar instancia creada
   - Ve a: https://console.aws.amazon.com/ec2/
   - Captura con tag `web-datasource`

2. **VPC Dashboard**: Mostrar VPC y subnet usadas
   - Ve a: https://console.aws.amazon.com/vpc/

3. **AMIs**: Mostrar AMI seleccionado
   - EC2 → AMIs → Buscar el ID del AMI usado

### Evidencia 3: Servidor Web
```powershell
# Captura del navegador visitando:
# http://TU_IP_PUBLICA
```

### Evidencia 4: GitHub Actions
1. Captura del workflow en ejecución
2. Captura del plan de Terraform en logs
3. Captura de la aprobación manual
4. Captura del apply exitoso

### Evidencia 5: Data Sources
```powershell
# Captura de terraform show mostrando los data sources:
terraform show | Select-String "data."
```

---

## 🔧 Troubleshooting

### Error: VPC not found
```terraform
# En main.tf, cambiar a VPC por defecto:
data "aws_vpc" "selected" {
  default = true
}
```

### Error: No subnets found
```powershell
# Verificar subnets disponibles
aws ec2 describe-subnets --filters "Name=vpc-id,Values=VPC_ID"
```

### Error: GitHub Actions falla
- Verifica que los secrets `AWS_ACCESS_KEY_ID` y `AWS_SECRET_ACCESS_KEY` estén configurados
- Verifica que el environment `production` exista

### Error: No se puede conectar a EC2
- Espera 2-3 minutos después del apply
- Verifica que tenga Security Group que permita tráfico HTTP (puerto 80)
- Agrega Security Group si es necesario:

```terraform
# Agregar a main.tf
resource "aws_security_group" "web" {
  name        = "web-sg"
  description = "Allow HTTP traffic"
  vpc_id      = data.aws_vpc.selected.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Agregar a la instancia EC2:
resource "aws_instance" "web" {
  # ... otras configuraciones ...
  vpc_security_group_ids = [aws_security_group.web.id]
}
```

---

## 📚 Recursos Adicionales

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Data Sources](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/vpc)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)

---

## ✅ Checklist Final

- [ ] Terraform instalado y verificado
- [ ] AWS CLI configurado con credenciales
- [ ] VPC existente identificada
- [ ] `terraform init` ejecutado
- [ ] `terraform plan` muestra 1 recurso a crear
- [ ] `terraform apply` completado exitosamente
- [ ] EC2 visible en AWS Console
- [ ] Servidor web respondiendo
- [ ] Repositorio GitHub creado
- [ ] Secrets configurados en GitHub
- [ ] Environment "production" configurado
- [ ] GitHub Actions ejecutado y aprobado
- [ ] `terraform destroy` ejecutado (para limpiar)

---

## 🎯 Objetivo Completado

Has logrado:
✅ Usar **data sources** para obtener recursos existentes
✅ Crear EC2 con AMI dinámico (sin hardcodear IDs)
✅ Automatizar con **GitHub Actions**
✅ Implementar **manual approval** en pipeline

**¡Felicitaciones! 🎉**
