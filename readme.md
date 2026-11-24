# Objetivos:

- Crear una vpc 
- dos publicas y dos privadas

## Requisitos:

- CIDR : [10.0.1.0/27,10.0.2.0/27,10.0.3.0/27,10.0.4.0/27] 
- security group puerto 80 abierto para todas
- la red 3 y la red 4 son las privadas
- la red 0 y 1 son publicas
- nacl default para todas las redes y allow todo
- tabla de rutas -> individual para cada una

** limitaciones
- no usar ia.
- fmt y validate
- un plan y apply sin varios intentos
- sintaxis de memoria y recursos se buscan desde la doc oficial
- no crear vpc gateway ni internet gateway

---

# Siguientes Pasos (Ruta Terraform Associate)

> Mismas reglas: **sin IA**, usando únicamente la documentación oficial de Terraform/AWS Provider, validando con `terraform fmt` y `terraform validate`.

## Lab 2: Completar Red, Expresiones y `for_each` Avanzado (~1 hora)
- [ ] **Públicas vs Privadas**: Hacer que `aws_subnet.lab_subnets` active `map_public_ip_on_launch = true` **únicamente** en las subredes públicas usando una función nativa de Terraform (ej. `startswith`) evaluando `each.key`.
- [ ] **Tablas de rutas individuales**: Crear 4 Route Tables (una por cada subred) usando `for_each` y asociar cada una a su subred correspondiente mediante `aws_route_table_association`.
- [ ] **Asociar la NACL**: Hacer que `aws_network_acl.lab_acls` se asocie a las 4 subredes creadas usando una expresión `for` o `values(...)[*].id` en el argumento `subnet_ids`.
- [ ] **Reglas dinámicas en Security Group**: Usar la variable `allowed_ports` (`[22, 80, 443]`) que ya tienes en `variables.tf` para crear las 3 reglas de entrada sin repetir bloques de código (usando `for_each` con `toset()` en `aws_vpc_security_group_ingress_rule` o un bloque `dynamic`).
- [ ] **Outputs con expresiones**: Agregar en `outputs.tf` un output `subnet_ids` que devuelva un mapa `{ "nombre_subred" = "subnet-id" }` usando una expresión `for`.

## Lab 3: Data Sources y Locals (~1 hora)
- [ ] **Data Source de AZs**: Consultar las zonas de disponibilidad activas en la región actual usando `data "aws_availability_zones"`.
- [ ] **Distribución Multi-AZ**: Asignar dinámicamente una `availability_zone` a cada subred del `for_each`.
- [ ] **Bloque `locals`**: Crear un bloque `locals` con etiquetas comunes (`Environment = "lab"`, `ManagedBy = "terraform"`, `Project = var.vpc_name`) y combinarlas en todos los recursos con la función `merge()`.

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

