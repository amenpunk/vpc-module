# Módulo Terraform — AWS VPC Multi-AZ

Módulo reutilizable de Terraform para aprovisionar una red **AWS VPC** distribuida en 2 Zonas de Disponibilidad (2 subredes públicas y 2 privadas), con Internet Gateway, tablas de enrutamiento separadas, Security Groups encadenados por capa (público/privado) y **NAT Gateway opcional** para control de costos en entornos de laboratorio o desarrollo.

---

## Arquitectura

```text
                                   ( INTERNET )
                                        │
                      [ TCP 22, 80, 443 desde var.admin_cidr ]
                                        │
                                        ▼
                            ┌───────────────────────┐
                            │   Internet Gateway    │
                            │    (<vpc_name>-igw)   │
                            └───────────┬───────────┘
  ┌─────────────────────────────────────┼─────────────────────────────────────┐
  │ VPC: var.vpc_name (10.0.0.0/21)     │                                     │
  │ DNS Support & Hostnames: true       │  Multi-AZ: data.aws_availability    │
  │ enable_nat_gateway: false (default) │  Costo base (sin NAT): $0.00 / hora │
  │                                     ▼                                     │
  │                    ┌─────────────────────────────────┐                    │
  │                    │       public_route_table        │                    │
  │                    │   10.0.0.0/21 ──► local         │                    │
  │                    │   0.0.0.0/0   ──► lab_igw       │                    │
  │                    └────────┬───────────────┬────────┘                    │
  │                             │               │                             │
  │       ┌─────────────────────▼────┐     ┌────▼─────────────────────┐       │
  │       │   AZ 1 (names[0])        │     │   AZ 2 (names[1])        │       │
  │       │ ┌──────────────────────┐ │     │ ┌──────────────────────┐ │       │
  │       │ │      public_a        │ │     │ │      public_b        │ │       │
  │       │ │    10.0.1.0/27       │ │     │ │    10.0.2.0/27       │ │       │
  │       │ │  IP Publica: SI      │ │     │ │  IP Publica: SI      │ │       │
  │       │ │  NACL: lab_acls      │ │     │ │  NACL: lab_acls      │ │       │
  │       │ │  SG: public_lab_sg   │ │     │ │  SG: public_lab_sg   │ │       │
  │       │ └──────────┬───────────┘ │     │ └──────────┬───────────┘ │       │
  │       │            │ TCP 22,3306 │     │            │ TCP 22,3306 │       │
  │       │            ▼             │     │            ▼             │       │
  │       │ ┌──────────────────────┐ │     │ ┌──────────────────────┐ │       │
  │       │ │      private_a       │ │     │ │      private_b       │ │       │
  │       │ │    10.0.3.0/27       │ │     │ │    10.0.4.0/27       │ │       │
  │       │ │  IP Publica: NO      │ │     │ │  IP Publica: NO      │ │       │
  │       │ │  NACL: default VPC   │ │     │ │  NACL: default VPC   │ │       │
  │       │ │  SG: private_lab_sg  │ │     │ │  SG: private_lab_sg  │ │       │
  │       │ └──────────▲───────────┘ │     │ └──────────▲───────────┘ │       │
  │       └────────────┼─────────────┘     └────────────┼─────────────┘       │
  │                    └────────┬───────────────┬───────┘                     │
  │                             │               │                             │
  │                    ┌────────┴───────────────┴────────┐                    │
  │                    │      private_route_table        │                    │
  │                    │   10.0.0.0/21 ──► local         │                    │
  │                    │   0.0.0.0/0   ──► NAT (opcional)│                    │
  │                    └─────────────────────────────────┘                    │
  └───────────────────────────────────────────────────────────────────────────┘
```

> **Modo con NAT Gateway (`enable_nat_gateway = true`):** Se aprovisionan automáticamente una Elastic IP (`aws_eip`), un NAT Gateway (`aws_nat_gateway`) en `public_a` y la ruta `0.0.0.0/0` en `private_route_table` para dar salida a internet a las subredes privadas.

---

## Requisitos

| Nombre | Versión |
| :--- | :--- |
| Terraform | `>= 1.5.0` |
| Provider `hashicorp/aws` | `~> 5.0` |

---

## Ejemplo de uso

```hcl
provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "git::https://github.com/<usuario>/<repo-vpc>.git?ref=v1.0.0"

  vpc_name           = "app-lab-vpc"
  admin_cidr         = "203.0.113.10/32"
  enable_nat_gateway = false
}

resource "aws_instance" "public_ec2" {
  ami                    = "ami-0c02fb55956c7d316"
  instance_type          = "t3.micro"
  subnet_id              = module.vpc.public_subnet[0]
  vpc_security_group_ids = [module.vpc.public_sg]
}

resource "aws_instance" "private_ec2" {
  ami                    = "ami-0c02fb55956c7d316"
  instance_type          = "t3.micro"
  subnet_id              = module.vpc.private_subnet[0]
  vpc_security_group_ids = [module.vpc.private_sg]
}
```

---

## Inputs (Variables)

| Variable | Tipo | Default | Descripción |
| :--- | :--- | :--- | :--- |
| `vpc_name` | `string` | `"lab-terra-vpc"` | Nombre base para la VPC y prefijo de recursos asociados. |
| `vpc_cidr` | `string` | `"10.0.0.0/21"` | Bloque CIDR principal de la VPC. |
| `vpc_cidr_blocks` | `map(string)` | `public_a/b`, `private_a/b` (`/27`) | Mapa de subredes (`public_*` activa IP pública automática; `*_a` y `*_b` distribuyen en 2 AZs). |
| `allowed_ports` | `list(string)` | `["22", "80", "443"]` | Puertos TCP permitidos de entrada en `public_lab_sg` desde `admin_cidr`. |
| `allowed_ports_private` | `list(string)` | `["22", "3306"]` | Puertos TCP permitidos en `private_lab_sg` provenientes únicamente de `public_lab_sg`. |
| `admin_cidr` | `string` | `"192.168.1.10/32"` | CIDR IPv4 autorizado para acceder al Security Group público (recomendado pasar tu IP `/32`). |
| `enable_nat_gateway` | `bool` | `false` | Si es `true`, crea EIP + NAT Gateway en `public_a` y ruta `0.0.0.0/0` en la tabla privada. |

---

## Outputs

| Output | Tipo | Descripción |
| :--- | :--- | :--- |
| `vpc_id` | `string` | ID de la VPC creada. |
| `vpc_arn` | `string` | ARN de la VPC creada. |
| `public_sg` | `string` | ID del Security Group para recursos en subredes públicas. |
| `private_sg` | `string` | ID del Security Group para recursos en subredes privadas. |
| `public_subnet` | `list(string)` | Lista de IDs de las subredes públicas. |
| `private_subnet` | `list(string)` | Lista de IDs de las subredes privadas. |

---

## Consideraciones importantes

* **Costos en AWS:** Con `enable_nat_gateway = false`, todos los recursos de red del módulo tienen costo **$0.00 USD/hora** (recuerda que lanzar instancias EC2 en subredes públicas asignará una IPv4 pública con cargo de ~$0.005/h mientras la instancia exista). Activar `enable_nat_gateway = true` genera un costo aproximado de **~$0.05 USD/hora** (NAT Gateway + Elastic IP).
* **Seguridad por defecto:**
  * `public_lab_sg` restringe todos los puertos de `allowed_ports` exclusivamente al bloque `admin_cidr`.
  * `private_lab_sg` no acepta tráfico directo desde internet; únicamente permite conexiones originadas desde recursos que tengan asignado `public_lab_sg` (ej. acceso SSH por *bastion host* o conexión a base de datos).
* **Convención de nombres en `vpc_cidr_blocks`:** El módulo usa los prefijos `"public"` / `"private"` y los sufijos `"_a"` / `"_b"` en las llaves del mapa para asignar automáticamente IPs públicas, tablas de rutas y Zonas de Disponibilidad. Si personalizas `vpc_cidr_blocks` con `enable_nat_gateway = true`, conserva la llave `"public_a"`.
