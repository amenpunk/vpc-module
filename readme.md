
# Siguientes Pasos (Ruta Terraform Associate)

> Mismas reglas: **sin IA**, usando únicamente la documentación oficial de Terraform/AWS Provider, validando con `terraform fmt` y `terraform validate`.

## Lab 2: Completar Red, Expresiones y `for_each` Avanzado (~1 hora)
- [x] **Públicas vs Privadas**: Hacer que `aws_subnet.lab_subnets` active `map_public_ip_on_launch = true` **únicamente** en las subredes públicas usando una función nativa de Terraform (ej. `startswith`) evaluando `each.key`.
- [x] **Tablas de rutas individuales**: Crear 4 Route Tables (una por cada subred) usando `for_each` y asociar cada una a su subred correspondiente mediante `aws_route_table_association`.
- [x] **Asociar la NACL**: Hacer que `aws_network_acl.lab_acls` se asocie a las 4 subredes creadas usando una expresión `for` o `values(...)[*].id` en el argumento `subnet_ids`.
- [x] **Reglas dinámicas en Security Group**: Usar la variable `allowed_ports` (`[22, 80, 443]`) que ya tienes en `variables.tf` para crear las 3 reglas de entrada sin repetir bloques de código (usando `for_each` con `toset()` en `aws_vpc_security_group_ingress_rule` o un bloque `dynamic`).
- [x] **Outputs con expresiones**: Agregar en `outputs.tf` un output `subnet_ids` que devuelva un mapa `{ "nombre_subred" = "subnet-id" }` usando una expresión `for`.

## Lab 3: Data Sources, Locals y Preparación para EC2 (~1.5 horas)
- [x] **Data Source de AZs**: Consultar las zonas de disponibilidad activas en la región actual usando `data "aws_availability_zones"`.
- [x] **Distribución Multi-AZ**: Asignar dinámicamente una `availability_zone` a cada subred del `for_each`.
- [x] **Bloque `locals`**: Crear un bloque `locals` con etiquetas comunes (`Environment = "lab"`, `ManagedBy = "terraform"`, `Project = var.vpc_name`) y combinarlas en todos los recursos con la función `merge()`.
- [x] **DNS en la VPC**: Habilitar `enable_dns_support = true` y `enable_dns_hostnames = true` en `aws_vpc.lab_vpc` para que las instancias EC2 públicas reciban nombre DNS y funcionen servicios internos de AWS.
- [x] **Conectividad para subredes privadas**: Definir la estrategia de salida para `private_route_table` (ej. un VPC Gateway Endpoint gratuito para S3 con `aws_vpc_endpoint`, o un `aws_eip` + `aws_nat_gateway` en `public_a` recordando destruir al finalizar por costo).
- [x] **Output `vpc_id`**: Agregar en `outputs.tf` el output `vpc_id` (`aws_vpc.lab_vpc.id`) para poder reutilizar la VPC al lanzar recursos externos.
- [x] **Seguridad por capas (SG privado y SSH)**: Restringir el puerto `22` en el SG público (ej. variable `admin_cidr` con tu IP `/32`) y crear un `aws_security_group` para subredes privadas que acepte tráfico únicamente desde `referenced_security_group_id = aws_security_group.lab_sg.id`.

## Lab 4: Remote State y Manipulación de Estado (~1 hora)
- [ ] **Backend S3**: Ejecutar `bucket.sh` (si no existe el bucket) y configurar el bloque `backend "s3"` dentro de `terraform {}` en `provider.tf`.
- [ ] **Migración de estado**: Migrar tu `terraform.tfstate` local hacia S3 usando el comando correspondiente de `terraform init` y verificar que el estado local quede vacío.
- [ ] **Práctica de CLI State**:
  - Listar todos los recursos del estado con `terraform state list`.
  - Mostrar los atributos de una subred específica con `terraform state show`.
  - Renombrar `aws_vpc.lab_vpc` a `aws_vpc.main` en el código y usar `terraform state mv` (o un bloque `moved {}`) para que `terraform plan` muestre **0 cambios** (sin destruir ni recrear la VPC).

## Lab 5: Modularización (~1 hora)
- [ ] **Crear módulo local**: Mover la lógica de la VPC a `./modules/vpc/` (`main.tf`, `variables.tf`, `outputs.tf`).
- [ ] **Consumir el módulo**: Desde el `main.tf` raíz, invocar `module "vpc_dev"` pasando las variables necesarias y exponer los outputs del módulo hijo en el `outputs.tf` raíz.

