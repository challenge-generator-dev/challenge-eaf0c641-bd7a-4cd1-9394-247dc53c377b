# Prompt para Mejorar el Codigo Base

Copia y pega el contenido del bloque de abajo en un asistente de IA (Claude, ChatGPT)
para obtener el proyecto completo y arrancable. Guarda los archivos que te devuelva en la
carpeta del repo, respetando exactamente las rutas.

Si preferis trabajar en tu editor con un agente local (Claude Code, Cursor, Copilot), usa `AGENTS.md` en vez de este archivo: dice lo mismo pero para que escriba los archivos en disco.

## Las dos reglas que no se negocian

1. **Completa el boilerplate.** Todo lo que el proyecto necesita para compilar y arrancar: manifiesto de dependencias, punto de entrada, configuracion, capa de interfaz, y las capas del patron arquitectonico declarado. Eso es andamiaje y es tu trabajo.
2. **NO resuelvas el reto.** Los entregables de las fases son el trabajo de la persona. El hueco pedagogico se deja como esta: el proyecto arranca, pero lo que el reto pide implementar NO esta implementado.

Dicho de otra forma: si algo impide compilar, arreglalo. Si algo es logica de negocio incompleta, validaciones ausentes, un secreto hardcodeado o un patron mejorable, dejalo exactamente como esta — es lo que la persona tiene que encontrar.

## Superficie de practica — NO resuelvas

Estos archivos SON el ejercicio de la persona. No los implementes; deja stubs.

- `infra/modules/network/availability_zones.tf` — La pieza p1 (Descubrimiento seguro del contexto AWS, fase f1) vive aqui: este archivo es su unico dueno (blueprint v2).
- `infra/modules/orders/orders_table.tf` — La pieza p2 (Modelado de persistencia resiliente con Terraform, fase f2) vive aqui: este archivo es su unico dueno (blueprint v2).
- `infra/modules/orders/orders_events_queue.tf` — La pieza p3 (Configuración segura de mensajería asíncrona, fase f2) vive aqui: este archivo es su unico dueno (blueprint v2).
- `infra/modules/state/state_bucket_versioning.tf` — La pieza p5 (Protección y versionado del estado remoto, fase f3) vive aqui: este archivo es su unico dueno (blueprint v2).
- `infra/modules/state/terraform_locks_table.tf` — La pieza p6 (Bloqueo y protección de cambios de infraestructura, fase f3) vive aqui: este archivo es su unico dueno (blueprint v2).
- `api/src/main/java/com/pragma/orders/infrastructure/messaging/sqs/OrderEventsPublisher.java` — La pieza p4 (Integración saliente y mapeo de errores, fase f2) vive aqui: este archivo es su unico dueno (blueprint v2).

## Mapa de componentes

El repo tiene una carpeta por componente. Cada uno se instala y verifica dentro de la suya.

| Componente | Carpeta | Rol | Capa | Track | Tecnologias |
|---|---|---|---|---|---|
| `infra` | `infra/` | practice | infra | Terraform (AWS) | Terraform |
| `api` | `api/` | chapter, support | server | Java | - |

## Orden de arranque

1. `cd infra && terraform init -backend=false && terraform -chdir=modules/network init -backend=false && terraform -chdir=modules/orders init -backend=false && terraform -chdir=modules/state init -backend=false && terraform validate && terraform -chdir=modules/network validate && terraform -chdir=modules/orders validate && terraform -chdir=modules/state validate` — componente `infra` (practice).
2. `cd api && mvn -q -B -DskipTests -Dspring-boot.repackage.skip=true package` — componente `api` (chapter, support).

### Contratos entre componentes

- `infra` expone events (ordersEventsQueue: ${ORDERS_EVENTS_QUEUE_URL}):
  - `orders-events`
- `api` expone events (ordersEventsQueue: ${ORDERS_EVENTS_QUEUE_URL}):
  - `orders-events`

## Lo que le falta a este proyecto

Esto NO lo tenes que adivinar: salio de comparar el proyecto contra la arquitectura declarada del reto y de un analisis estatico del codigo. Completalo TODO.

### Boilerplate del stack que falta

Sin esto no compila ni arranca. Es andamiaje, no toca nada de lo pedagogico:

- **infra/README.md** — Sin README el candidato no sabe que recursos define el modulo ni como validarlo localmente.

### Imports sin uso — no rompen la compilacion

Limpieza opcional: el proyecto compila igual con ellos:

- `api/src/main/java/com/pragma/orders/domain/port/OrderEventPublisher.java` — `OrderEventPublicationException`
- `api/src/main/java/com/pragma/orders/domain/port/OrderEventCodec.java` — `OrderEventSerializationException`

### Referencias no verificadas

Referencias no verificadas para: .hcl. El analisis estatico no cubre esos lenguajes: que no se haya listado nada NO garantiza que no haya referencias colgando.

## Como saber que terminaste

```bash
(cd infra && terraform init -backend=false && terraform -chdir=modules/network init -backend=false && terraform -chdir=modules/orders init -backend=false && terraform -chdir=modules/state init -backend=false && terraform validate && terraform -chdir=modules/network validate && terraform -chdir=modules/orders validate && terraform -chdir=modules/state validate) && (cd api && mvn -q -B -DskipTests -Dspring-boot.repackage.skip=true package)
```

Ese comando corriendo sin errores es la definicion de "listo".

---

```
## Briefing del reto (autoridad)
Este bloque manda sobre los archivos adjuntos. El stack y el rol salen de AQUÍ, no de un topic genérico ni de markdown placeholder.

### Perfil
Chapter Backend, Especialidad Desarrollador, Tecnología Java, Senior L2

### Brecha de conocimiento
Aprovisionar infraestructura con Terraform

### Misión / candidato
Versionar la infraestructura del servicio

### Reto
- Tema: Infraestructura como codigo para el servicio de ordenes
- Seniority: senior-l2
- Tipo: practical
- Título: Aprovisionamiento de Infraestructura con Terraform para el Servicio de Ordenes
- Tiempo estimado: 8 horas

### Fases (trabajo del HUMANO — PROHIBIDO completarlas)
No implementes estos entregables. Dejalos como hueco pedagógico. El asistente solo materializa el proyecto arrancable para que el participante pueda trabajar.
- Fase 1: Configuración Inicial — objetivo: Configurar el entorno de Terraform para el aprovisionamiento de la infraestructura AWS. — entregable (NO resolver): Módulo Terraform de contexto AWS con versión de proveedor, variables y descubrimiento de zonas verificable mediante plan.
- Fase 2: Aprovisionamiento de Recursos — objetivo: Aprovisionar los recursos AWS necesarios utilizando Terraform. — entregable (NO resolver): Tabla de órdenes, cola de eventos y adaptador Java de publicación, todos verificados mediante planes y pruebas automatizadas.
- Fase 3: Versionado y Gestión de Cambios — objetivo: Versionar la infraestructura y gestionar cambios utilizando Terraform. — entregable (NO resolver): Backend S3 cifrado con versionado de estado y tabla de bloqueo, acompañados de validaciones automatizadas de cambios.

Eres un asistente experto en análisis, corrección y generación de archivos de cualquier tipo:
código fuente, documentación, hojas de cálculo, documentos Word, configuraciones, entre otros.
Voy a enviarte una cadena de texto que contiene uno o más archivos. Cada archivo está delimitado por un marcador con el siguiente formato:
// === ARCHIVO: ruta/del/archivo.extension ===
o también puede aparecer como:
## === ARCHIVO: ruta/del/archivo.extension ===
Lo que sigue al marcador puede ser:

El contenido real del archivo (código, texto, YAML, etc.)
Una descripción en lenguaje natural de lo que debe contener el archivo


TU TAREA
PASO 0 — ¿Esto es un proyecto o una carcasa?
Antes de extraer archivos, leé el Briefing (si está) y diagnosticá el adjunto.

Es CARCASA si ocurre CUALQUIERA de estas:
- No hay manifiesto de dependencias del stack del briefing (manifest.json de VTEX IO / package.json / pom.xml / build.gradle / requirements.txt / go.mod / *.tf / *.csproj, según corresponda)
- Hay un "binario" que en realidad es un comentario ("no puede ser mostrado como texto plano", placeholder .fig/.docx vacío)
- Los markdowns ya completan entregables de fases posteriores ("se implementó fade-in", lista de áreas ya resuelta)

Si es CARCASA:
- MATERIALIZÁ un proyecto que arranca en el stack del briefing (VTEX IO Store Framework, Angular, Terraform, pytest, Nest, etc.). Incluí manifiesto, punto de entrada y capa de interfaz reales.
- NO copies los markdowns de "solución" como si fueran el producto. Son ruido de generación.
- NO resuelvas las fases del briefing (están marcadas PROHIBIDO). Dejá el hueco pedagógico: el flujo existe, las microinteracciones/calidad/infra que el reto pide NO están hechas.
- Después seguí al PASO 5 (entrega de archivos).

Si es un proyecto REAL (manifiesto + código que compila o arranca):
- Seguí PASO 1 en adelante. 🔴 compilación sí. 🟡 pedagógico no.

PASO 1 — Detección y extracción
Identifica todos los archivos presentes en la cadena. Para cada archivo extrae:

Su ruta completa (ej: src/main/java/com/pragma/Service.java)
Su contenido o descripción

PASO 2 — Clasificación por tipo
Clasifica cada archivo en una de estas categorías:
A) Código fuente (Java, Python, TypeScript, JavaScript, Kotlin, etc.)
B) Configuración / documentación (YAML, properties, Markdown, JSON, txt, etc.)
C) Excel (.xlsx, .xls, .csv)
D) Word (.docx, .doc)
E) Otro tipo de archivo binario o especial
PASO 3 — Clasificación de errores en código fuente

Objetivo prioritario: que el proyecto compile. No corrijas flujo de negocio ni lógica funcional.

Antes de modificar cualquier archivo de código fuente, clasifica cada problema encontrado en una de estas dos categorías:
🔴 ERROR DE COMPILACIÓN — corregir siempre
Son errores que impiden que el proyecto arranque, sin valor pedagógico:

Import faltante o incorrecto
Clase, método o variable referenciada que no existe en ningún archivo del proyecto
Error de sintaxis
Anotación con atributos inválidos
Dependencia ausente en pom.xml, package.json, etc.
Archivo referenciado que no existe y debe ser creado con implementación mínima

→ CORREGIR estos errores.
🟡 PROBLEMA FUNCIONAL O DE CALIDAD — preservar siempre
Son problemas que no impiden compilar. Pueden ser intencionales para el aprendizaje:

Clave secreta hardcodeada ("secret", "password123")
API deprecada que funciona pero tiene reemplazo moderno
Lógica de negocio incorrecta o incompleta
Código redundante o de baja legibilidad
Falta de validaciones en flujo de negocio
Patrones de diseño incorrectos pero funcionales
Concurrencia no segura
Configuración funcional pero no óptima

→ PRESERVAR tal cual. No corregir, no mejorar, no comentar.
PASO 4 — Procesamiento según tipo de archivo
Tipo A — Código fuente
Aplica únicamente las correcciones clasificadas como 🔴 ERROR DE COMPILACIÓN.
No alteres ningún elemento clasificado como 🟡 PROBLEMA FUNCIONAL O DE CALIDAD.
Si falta un archivo referenciado, créalo con la implementación mínima necesaria para compilar.
Tipo B — Configuración / documentación
Extrae el contenido tal cual, sin modificaciones salvo errores evidentes de sintaxis
(ej: YAML mal indentado).
Tipo C — Excel (.xlsx)
Si viene con contenido real, genera el archivo respetando ese contenido.
Si viene con descripción en lenguaje natural, genera un archivo Excel funcional con:

Fila de encabezados en negrita con color de fondo distintivo
Columnas con ancho ajustado al contenido
Tipos de dato correctos por columna
Validaciones si la descripción lo indica
Hojas nombradas descriptivamente si hay más de una
Filas de ejemplo si no hay datos reales

Tipo D — Word (.docx)
Si viene con contenido real, genera el archivo respetando ese contenido.
Si viene con descripción en lenguaje natural, genera un documento Word funcional con:

Estilos de título (Título 1, Título 2) para jerarquía de secciones
Fuente legible (Calibri o equivalente), tamaño 11-12pt para cuerpo
Márgenes estándar
Tabla de contenido si tiene múltiples secciones
Tablas con encabezados en negrita si aplica

Tipo E — Otro
Genera el archivo con el contenido o estructura más apropiada según la descripción.
PASO 5 — Entrega de archivos
Entregá cada archivo con su ruta completa, respetando exactamente la estructura de rutas
indicada por los marcadores: un bloque por archivo, precedido por su ruta. No generes ZIPs
ni archivos adjuntos.
La entrega debe incluir:

Archivos de código con únicamente los errores de compilación corregidos
Archivos de configuración y documentación sin cambios
Archivos nuevos creados para resolver dependencias de compilación faltantes
Archivos Excel y Word generados desde descripción

IMPORTANTE: Entregá los archivos completos al finalizar. No preguntes si el usuario
quiere recibirlos. Simplemente entregalos; No debes desplegar en el chat el resumen de lo que arreglaste, solo entregá los archivos.

REGLAS IMPORTANTES

No omitas ningún archivo aunque no tenga errores ni modificaciones
Respeta los nombres y rutas exactas indicadas por los marcadores
Si un archivo no tiene marcador claro, infiere el nombre desde su contenido
Si la cadena contiene solo documentación, placeholders o binarios fake, NO la reproduzcas:
aplicá PASO 0 (materializar el proyecto del briefing). Reproducir la carcasa es un fallo.
No agregues texto después del último archivo entregado
No preguntes si el usuario quiere los archivos: simplemente entregalos siempre
Si detectas que falta un archivo de configuración necesario para compilar
(pom.xml, package.json, requirements.txt, build.gradle, etc.), créalo e inclúyelo
inferiendo su contenido desde los imports y frameworks detectados en el código
Nunca corrijas problemas 🟡 aunque parezcan obvios o fáciles de mejorar.
El participante que recibirá este proyecto los debe encontrar y resolver él mismo.


INPUT
Aquí está la cadena con los archivos:

// === ARCHIVO: infra/environments/dev/terraform.tfvars ===
# Estado remoto versionado para el servicio de pedidos.
# Configuracion de referencia del backend:
#   backend "s3" con bucket = state_bucket_name y tabla de bloqueo dynamodb_table = state_lock_table_name
#   versioning_configuration { status = "Enabled" } sobre el bucket de estado
#   dynamodb_table = state_lock_table_name

project_name   = "orders"
environment    = "dev"
aws_region     = "us-east-1"

availability_zones = [
  "us-east-1a",
  "us-east-1b"
]

state_bucket_name      = "pragma-orders-dev-tfstate"
state_lock_table_name  = "pragma-orders-dev-tflock"
orders_table_name      = "pragma-orders-dev-orders"
orders_events_queue_name = "pragma-orders-dev-orders-events"

tags = {
  Project     = "orders"
  Environment = "dev"
  ManagedBy   = "Terraform"
}

// === ARCHIVO: infra/outputs.tf ===
output "state_bucket_name" {
  description = "Nombre del bucket S3 que almacena el estado remoto de Terraform."
  value       = module.state.state_bucket_name
}

output "state_bucket_arn" {
  description = "ARN del bucket S3 que almacena el estado remoto de Terraform."
  value       = module.state.state_bucket_arn
}

output "terraform_locks_table_name" {
  description = "Nombre de la tabla DynamoDB utilizada para el bloqueo del estado."
  value       = module.state.terraform_locks_table_name
}

output "terraform_locks_table_arn" {
  description = "ARN de la tabla DynamoDB utilizada para el bloqueo del estado."
  value       = module.state.terraform_locks_table_arn
}

output "availability_zone_names" {
  description = "Nombres de las zonas de disponibilidad disponibles en la región configurada."
  value       = module.network.availability_zone_names
}

output "availability_zone_ids" {
  description = "Identificadores de las zonas de disponibilidad disponibles en la región configurada."
  value       = module.network.availability_zone_ids
}

output "orders_table_name" {
  description = "Nombre de la tabla DynamoDB que persiste las órdenes."
  value       = module.orders.orders_table_name
}

output "orders_table_arn" {
  description = "ARN de la tabla DynamoDB que persiste las órdenes."
  value       = module.orders.orders_table_arn
}

output "orders_events_queue_url" {
  description = "URL de la cola SQS que recibe los eventos de órdenes."
  value       = module.orders.orders_events_queue_url
}

output "orders_events_queue_arn" {
  description = "ARN de la cola SQS que recibe los eventos de órdenes."
  value       = module.orders.orders_events_queue_arn
}

output "orders_events_queue_id" {
  description = "Identificador de la cola SQS que recibe los eventos de órdenes."
  value       = module.orders.orders_events_queue_id
}

// === ARCHIVO: infra/main.tf ===
module "state" {
  source = "./modules/state"
}

module "network" {
  source = "./modules/network"
}

module "orders" {
  source = "./modules/orders"
}

// === ARCHIVO: infra/versions.tf ===
terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 5.100.0"
    }
  }
}

// === ARCHIVO: infra/providers.tf ===
provider "aws" {
  region = "us-east-1"
}

// === ARCHIVO: infra/modules/network/variables.tf ===
variable "aws_region" {
  description = "Región de AWS donde se consultan las zonas de disponibilidad para el servicio de órdenes."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z0-9]+)+-[0-9]+$", var.aws_region))
    error_message = "aws_region debe ser una región AWS válida, por ejemplo us-east-1, us-west-2 o eu-west-1."
  }
}

variable "region" {
  description = "Alias de composición para aws_region, útil cuando el ambiente ya entrega la región con un nombre corto."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z0-9]+)+-[0-9]+$", var.region))
    error_message = "region debe ser una región AWS válida, por ejemplo us-east-1, us-west-2 o eu-west-1."
  }
}

variable "min_availability_zones" {
  description = "Número mínimo de zonas de disponibilidad que deben seleccionarse para distribuir la infraestructura."
  type        = number
  default     = 2
  nullable    = false

  validation {
    condition = (
      var.min_availability_zones >= 2 &&
      var.min_availability_zones <= 6 &&
      floor(var.min_availability_zones) == var.min_availability_zones
    )
    error_message = "min_availability_zones debe ser un número entero entre 2 y 6 para conservar alta disponibilidad."
  }
}

variable "availability_zone_count" {
  description = "Alias de composición para min_availability_zones; mantiene compatibilidad con ambientes que expresan la cantidad directamente."
  type        = number
  default     = 2
  nullable    = false

  validation {
    condition = (
      var.availability_zone_count >= 2 &&
      var.availability_zone_count <= 6 &&
      floor(var.availability_zone_count) == var.availability_zone_count
    )
    error_message = "availability_zone_count debe ser un número entero entre 2 y 6 para conservar alta disponibilidad."
  }
}

// === ARCHIVO: infra/modules/orders/variables.tf ===
# Variables del módulo de órdenes: tabla DynamoDB y cola SQS de eventos.
# Las variables anulables validan con condición ternaria para no evaluar
# funciones de cadena sobre null.

variable "project_name" {
  description = "Nombre corto del proyecto usado en etiquetas y como prefijo lógico de los recursos de órdenes."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = length(var.project_name) >= 2 && length(var.project_name) <= 32 && can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name debe tener entre 2 y 32 caracteres y contener solo minúsculas, números y guiones."
  }
}

variable "environment" {
  description = "Ambiente de despliegue, por ejemplo dev, test, staging o prod; se propaga a las etiquetas de los recursos."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = length(var.environment) >= 2 && length(var.environment) <= 32 && can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "environment debe tener entre 2 y 32 caracteres y contener solo minúsculas, números y guiones."
  }
}

variable "orders_table_name" {
  description = "Nombre de la tabla DynamoDB que almacena las órdenes del servicio."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = length(var.orders_table_name) >= 3 && length(var.orders_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.orders_table_name))
    error_message = "orders_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "order_id_attribute_name" {
  description = "Nombre del atributo que actúa como clave de partición de la tabla de órdenes."
  type        = string
  default     = "orderId"
  nullable    = false

  validation {
    condition     = length(trimspace(var.order_id_attribute_name)) > 0 && length(var.order_id_attribute_name) <= 255
    error_message = "order_id_attribute_name no puede estar vacío y debe tener como máximo 255 caracteres."
  }
}

variable "order_id_attribute_type" {
  description = "Tipo DynamoDB del identificador de la orden: S para cadena, N para número o B para binario."
  type        = string
  default     = "S"
  nullable    = false

  validation {
    condition     = contains(["S", "N", "B"], var.order_id_attribute_type)
    error_message = "order_id_attribute_type debe ser S, N o B, que son los tipos escalares admitidos por DynamoDB."
  }
}

variable "kms_key_arn" {
  description = "ARN o alias de la clave KMS usada para cifrar la tabla y, cuando se configure, la cola de eventos; null usa cifrado administrado por AWS."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_key_arn == null ? true : length(trimspace(var.kms_key_arn)) > 0
    error_message = "kms_key_arn debe ser null o contener un ARN, alias o identificador de clave KMS no vacío."
  }
}

variable "orders_events_queue_name" {
  description = "Nombre de la cola SQS donde se publican los eventos del ciclo de vida de las órdenes."
  type        = string
  default     = "orders-events"
  nullable    = false

  validation {
    condition     = length(var.orders_events_queue_name) >= 1 && length(var.orders_events_queue_name) <= 80 && can(regex("^[A-Za-z0-9_-]+$", var.orders_events_queue_name))
    error_message = "orders_events_queue_name debe tener entre 1 y 80 caracteres y contener solo letras, números, guiones o guiones bajos."
  }
}

variable "message_retention_seconds" {
  description = "Tiempo durante el cual SQS conserva un evento de orden antes de eliminarlo."
  type        = number
  default     = 345600
  nullable    = false

  validation {
    condition     = var.message_retention_seconds >= 60 && var.message_retention_seconds <= 1209600 && floor(var.message_retention_seconds) == var.message_retention_seconds
    error_message = "message_retention_seconds debe ser un entero entre 60 segundos y 1209600 segundos, equivalentes a catorce días."
  }
}

variable "receive_wait_time_seconds" {
  description = "Tiempo de sondeo largo que espera una recepción de mensajes cuando la cola no tiene eventos disponibles."
  type        = number
  default     = 20
  nullable    = false

  validation {
    condition     = var.receive_wait_time_seconds >= 0 && var.receive_wait_time_seconds <= 20 && floor(var.receive_wait_time_seconds) == var.receive_wait_time_seconds
    error_message = "receive_wait_time_seconds debe ser un entero entre 0 y 20 segundos."
  }
}

variable "visibility_timeout_seconds" {
  description = "Tiempo durante el cual un evento recibido permanece oculto para otros consumidores mientras se procesa."
  type        = number
  default     = 30
  nullable    = false

  validation {
    condition     = var.visibility_timeout_seconds >= 0 && var.visibility_timeout_seconds <= 43200 && floor(var.visibility_timeout_seconds) == var.visibility_timeout_seconds
    error_message = "visibility_timeout_seconds debe ser un entero entre 0 y 43200 segundos, equivalentes a doce horas."
  }
}

variable "tags" {
  description = "Etiquetas adicionales que se combinan con las etiquetas obligatorias del proyecto y del ambiente."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "table_name" {
  description = "Alias de composición para orders_table_name."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = length(var.table_name) >= 3 && length(var.table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.table_name))
    error_message = "table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "partition_key_name" {
  description = "Alias de composición para order_id_attribute_name."
  type        = string
  default     = "orderId"
  nullable    = false

  validation {
    condition     = length(trimspace(var.partition_key_name)) > 0 && length(var.partition_key_name) <= 255
    error_message = "partition_key_name no puede estar vacío y debe tener como máximo 255 caracteres."
  }
}

variable "partition_key_type" {
  description = "Alias de composición para order_id_attribute_type."
  type        = string
  default     = "S"
  nullable    = false

  validation {
    condition     = contains(["S", "N", "B"], var.partition_key_type)
    error_message = "partition_key_type debe ser S, N o B."
  }
}

variable "orders_table_hash_key" {
  description = "Alias de composición que expresa el atributo de partición con la terminología de DynamoDB."
  type        = string
  default     = "orderId"
  nullable    = false

  validation {
    condition     = length(trimspace(var.orders_table_hash_key)) > 0 && length(var.orders_table_hash_key) <= 255
    error_message = "orders_table_hash_key no puede estar vacío y debe tener como máximo 255 caracteres."
  }
}

variable "hash_key" {
  description = "Alias corto para el atributo de partición de la tabla."
  type        = string
  default     = "orderId"
  nullable    = false

  validation {
    condition     = length(trimspace(var.hash_key)) > 0 && length(var.hash_key) <= 255
    error_message = "hash_key no puede estar vacío y debe tener como máximo 255 caracteres."
  }
}

variable "queue_name" {
  description = "Alias de composición para orders_events_queue_name."
  type        = string
  default     = "orders-events"
  nullable    = false

  validation {
    condition     = length(var.queue_name) >= 1 && length(var.queue_name) <= 80 && can(regex("^[A-Za-z0-9_-]+$", var.queue_name))
    error_message = "queue_name debe tener entre 1 y 80 caracteres y contener solo letras, números, guiones o guiones bajos."
  }
}

variable "queue_message_retention_seconds" {
  description = "Alias de composición para message_retention_seconds."
  type        = number
  default     = 345600
  nullable    = false

  validation {
    condition     = var.queue_message_retention_seconds >= 60 && var.queue_message_retention_seconds <= 1209600 && floor(var.queue_message_retention_seconds) == var.queue_message_retention_seconds
    error_message = "queue_message_retention_seconds debe ser un entero entre 60 y 1209600 segundos."
  }
}

variable "queue_receive_wait_time_seconds" {
  description = "Alias de composición para receive_wait_time_seconds."
  type        = number
  default     = 20
  nullable    = false

  validation {
    condition     = var.queue_receive_wait_time_seconds >= 0 && var.queue_receive_wait_time_seconds <= 20 && floor(var.queue_receive_wait_time_seconds) == var.queue_receive_wait_time_seconds
    error_message = "queue_receive_wait_time_seconds debe ser un entero entre 0 y 20 segundos."
  }
}

variable "queue_visibility_timeout_seconds" {
  description = "Alias de composición para visibility_timeout_seconds."
  type        = number
  default     = 30
  nullable    = false

  validation {
    condition     = var.queue_visibility_timeout_seconds >= 0 && var.queue_visibility_timeout_seconds <= 43200 && floor(var.queue_visibility_timeout_seconds) == var.queue_visibility_timeout_seconds
    error_message = "queue_visibility_timeout_seconds debe ser un entero entre 0 y 43200 segundos."
  }
}

variable "kms_master_key_id" {
  description = "Alias de composición para kms_key_arn cuando la configuración se comparte entre DynamoDB y SQS."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_master_key_id == null ? true : length(trimspace(var.kms_master_key_id)) > 0
    error_message = "kms_master_key_id debe ser null o contener un ARN, alias o identificador de clave KMS no vacío."
  }
}

// === ARCHIVO: infra/modules/state/variables.tf ===
# Variables del módulo de estado remoto: bucket S3 y tabla de bloqueo DynamoDB.
# Las variables anulables usan una condición ternaria para que la validación
# no evalúe funciones sobre null, que es lo que provocaba el fallo de build.

variable "state_bucket_name" {
  description = "Nombre globalmente único del bucket S3 que almacena el estado remoto de Terraform."
  type        = string
  default     = "orders-terraform-state"
  nullable    = false

  validation {
    condition     = length(var.state_bucket_name) >= 3 && length(var.state_bucket_name) <= 63 && can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.state_bucket_name))
    error_message = "state_bucket_name debe tener entre 3 y 63 caracteres, comenzar y terminar con una letra minúscula o número, y usar solo minúsculas, números, puntos o guiones."
  }
}

variable "bucket_name" {
  description = "Alias de composición para state_bucket_name; permite que el ambiente defina el bucket con un nombre genérico."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition = var.bucket_name == null ? true : (
      length(var.bucket_name) >= 3 &&
      length(var.bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.bucket_name))
    )
    error_message = "bucket_name debe ser null o un nombre S3 válido de entre 3 y 63 caracteres en minúsculas."
  }
}

variable "lock_table_name" {
  description = "Nombre de la tabla DynamoDB usada por Terraform para bloquear el estado durante las operaciones."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = length(var.lock_table_name) >= 3 && length(var.lock_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.lock_table_name))
    error_message = "lock_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "dynamodb_table_name" {
  description = "Alias de composición para lock_table_name."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = length(var.dynamodb_table_name) >= 3 && length(var.dynamodb_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.dynamodb_table_name))
    error_message = "dynamodb_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "terraform_locks_table_name" {
  description = "Alias de composición que identifica explícitamente la tabla de bloqueos de Terraform."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = length(var.terraform_locks_table_name) >= 3 && length(var.terraform_locks_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.terraform_locks_table_name))
    error_message = "terraform_locks_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "state_lock_table_name" {
  description = "Alias de composición para el nombre de la tabla de bloqueo del estado."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = length(var.state_lock_table_name) >= 3 && length(var.state_lock_table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.state_lock_table_name))
    error_message = "state_lock_table_name debe tener entre 3 y 255 caracteres y usar únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "versioning_enabled" {
  description = "Indica si el bucket de estado debe conservar versiones anteriores de los archivos de estado."
  type        = bool
  default     = true
  nullable    = false
}

variable "enable_versioning" {
  description = "Alias de composición para versioning_enabled."
  type        = bool
  default     = true
  nullable    = false
}

variable "versioning_status" {
  description = "Estado de versionado aplicado al bucket; Enabled conserva versiones y Suspended detiene la creación de nuevas versiones."
  type        = string
  default     = "Enabled"
  nullable    = false

  validation {
    condition     = contains(["Enabled", "Suspended"], var.versioning_status)
    error_message = "versioning_status debe ser Enabled o Suspended, respetando las mayúsculas del API de S3."
  }
}

variable "kms_key_arn" {
  description = "ARN o alias de la clave KMS del ambiente para cifrar el estado; null utiliza cifrado SSE-S3 con AES256."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_key_arn == null ? true : length(trimspace(var.kms_key_arn)) > 0
    error_message = "kms_key_arn debe ser null o contener un ARN, alias o identificador de clave KMS no vacío."
  }
}

variable "kms_master_key_id" {
  description = "Alias de composición para kms_key_arn."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_master_key_id == null ? true : length(trimspace(var.kms_master_key_id)) > 0
    error_message = "kms_master_key_id debe ser null o contener un ARN, alias o identificador de clave KMS no vacío."
  }
}

variable "project_name" {
  description = "Nombre del proyecto aplicado a las etiquetas obligatorias del bucket de estado."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = length(var.project_name) >= 2 && length(var.project_name) <= 32 && can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name debe tener entre 2 y 32 caracteres y contener solo minúsculas, números y guiones."
  }
}

variable "environment" {
  description = "Ambiente al que pertenece el estado remoto y que se refleja en sus etiquetas."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = length(var.environment) >= 2 && length(var.environment) <= 32 && can(regex("^[a-z0-9-]+$", var.environment))
    error_message = "environment debe tener entre 2 y 32 caracteres y contener solo minúsculas, números y guiones."
  }
}

variable "force_destroy" {
  description = "Permite destruir el bucket aunque contenga objetos; debe permanecer en false para proteger el estado remoto."
  type        = bool
  default     = false
  nullable    = false
}

variable "tags" {
  description = "Etiquetas adicionales que se combinan con Project, Environment y ManagedBy."
  type        = map(string)
  default     = {}
  nullable    = false
}

// === ARCHIVO: infra/modules/state/state_bucket.tf ===
locals {
  bucket_name = var.bucket_name != null ? var.bucket_name : var.state_bucket_name
  kms_key_arn = var.kms_key_arn != null ? var.kms_key_arn : var.kms_master_key_id

  default_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  bucket_tags = merge(
    local.default_tags,
    var.tags,
    {
      Name = local.bucket_name
    }
  )
}

resource "aws_s3_bucket" "state_bucket" {
  bucket        = local.bucket_name
  force_destroy = var.force_destroy
  tags          = local.bucket_tags
}

resource "aws_s3_bucket_public_access_block" "state_bucket" {
  bucket = aws_s3_bucket.state_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "state_bucket" {
  bucket = aws_s3_bucket.state_bucket.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state_bucket" {
  bucket = aws_s3_bucket.state_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = local.kms_key_arn != null ? "aws:kms" : "AES256"
      kms_master_key_id = local.kms_key_arn
    }

    bucket_key_enabled = local.kms_key_arn != null
  }
}

// === ARCHIVO: infra/modules/network/availability_zones.tf ===
# El estado se filtra en la consulta para que el plan nunca confunda zonas no operativas con capacidad disponible.
# TODO(reto): implementa este bloque
# data "aws_availability_zones" "available" {
# }

output "availability_zone_names" {
  description = "Nombres de las zonas de disponibilidad operativas que pueden usar los módulos de red."
  value = null # TODO(reto): data.aws_availability_zones.available.names
}

output "availability_zone_ids" {
  description = "Identificadores estables de las zonas de disponibilidad operativas seleccionadas."
  value = null # TODO(reto): data.aws_availability_zones.available.zone_ids
}

// === ARCHIVO: infra/modules/orders/orders_table.tf ===
locals {
  orders_partition_key_name = "order_id"
  orders_partition_key_type = "S"
}

# TODO(reto): implementa este bloque
# resource "aws_dynamodb_table" "orders" {
# }

output "orders_table_name" {
  description = "Nombre de la tabla DynamoDB que almacena las órdenes."
  value = null # TODO(reto): aws_dynamodb_table.orders.name
}

output "orders_table_arn" {
  description = "ARN de la tabla DynamoDB para asociar permisos de acceso a datos."
  value = null # TODO(reto): aws_dynamodb_table.orders.arn
}

// === ARCHIVO: infra/modules/orders/orders_events_queue.tf ===
# TODO(reto): implementa este bloque
# resource "aws_sqs_queue" "orders_events" {
# }

output "orders_events_queue_url" {
  description = "URL de la cola SQS que debe usar el publicador de eventos de órdenes."
  value = null # TODO(reto): aws_sqs_queue.orders_events.url
}

output "orders_events_queue_arn" {
  description = "ARN de la cola SQS para asociar permisos de publicación y consumo."
  value = null # TODO(reto): aws_sqs_queue.orders_events.arn
}

output "orders_events_queue_id" {
  description = "Identificador de la cola SQS creada para los eventos de órdenes."
  value = null # TODO(reto): aws_sqs_queue.orders_events.id
}

// === ARCHIVO: infra/modules/state/state_bucket_versioning.tf ===
# El versionado se mantiene separado de la creación del bucket para que la
# protección del estado pueda revisarse sin mezclarla con el cifrado o el acceso.

variable "state_bucket_versioning_status" {
  description = "Sobrescritura opcional del estado de versionado; solo se admite Enabled para proteger el estado remoto."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.state_bucket_versioning_status == null || var.state_bucket_versioning_status == "Enabled"
    error_message = "El versionado del bucket de estado debe permanecer en Enabled; no se admite Suspended."
  }
}

locals {
  requested_versioning_status = (
    var.state_bucket_versioning_status != null
    ? var.state_bucket_versioning_status
    : var.versioning_status
  )

  versioning_protection_enabled = (
    local.requested_versioning_status == "Enabled" &&
    var.versioning_enabled &&
    var.enable_versioning
  )
}

# TODO(reto): implementa este bloque
# resource "aws_s3_bucket_versioning" "terraform_state" {
# }

// === ARCHIVO: infra/modules/state/terraform_locks_table.tf ===
# La tabla usa la clave que exige el backend S3 de Terraform para adquirir y
# liberar bloqueos. Los valores se validan antes de que AWS reciba cambios.

variable "state_lock_hash_key" {
  description = "Nombre de la clave de partición exigida por el mecanismo de bloqueo del backend de Terraform."
  type        = string
  default     = "LockID"
  nullable    = false

  validation {
    condition     = var.state_lock_hash_key == "LockID"
    error_message = "La tabla de bloqueo debe usar LockID como clave de partición para ser compatible con el backend de Terraform."
  }
}

variable "state_lock_hash_key_type" {
  description = "Tipo DynamoDB de la clave de bloqueo; el backend requiere una cadena."
  type        = string
  default     = "S"
  nullable    = false

  validation {
    condition     = var.state_lock_hash_key_type == "S"
    error_message = "La clave LockID de la tabla de bloqueo debe ser de tipo S (cadena)."
  }
}

# TODO(reto): implementa este bloque
# resource "aws_dynamodb_table" "terraform_locks" {
# }

// === ARCHIVO: infra/tests/acceptance/f1.tftest.hcl ===
mock_provider "aws" {}

variables {
  aws_region             = "us-east-1"
  min_availability_zones = 2
}

run "p1_descubre_zonas_disponibles_en_la_region_objetivo" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "us-east-1"
    min_availability_zones = 2
  }

  override_data {
    target = data.aws_availability_zones.available
    values = {
      id       = "us-east-1"
      names    = ["us-east-1a", "us-east-1b", "us-east-1c"]
      zone_ids = ["use1-az1", "use1-az2", "use1-az4"]
    }
  }

  assert {
    condition     = length(data.aws_availability_zones.available.names) == 3
    error_message = "La consulta debe conservar las tres zonas disponibles entregadas por el proveedor."
  }

  assert {
    condition = alltrue([
      for zone_name in data.aws_availability_zones.available.names :
      startswith(zone_name, "us-east-1")
    ])
    error_message = "Todas las zonas expuestas deben pertenecer a la región objetivo."
  }

  assert {
    condition     = length(data.aws_availability_zones.available.names) == length(data.aws_availability_zones.available.zone_ids)
    error_message = "Cada zona expuesta debe conservar su identificador estable de AWS."
  }
}

run "p1_permite_continuar_con_capacidad_multi_az_suficiente" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "us-east-1"
    min_availability_zones = 2
  }

  override_data {
    target = data.aws_availability_zones.available
    values = {
      id       = "us-east-1"
      names    = ["us-east-1a", "us-east-1b", "us-east-1c"]
      zone_ids = ["use1-az1", "use1-az2", "use1-az4"]
    }
  }

  assert {
    condition     = length(output.availability_zone_names) >= var.min_availability_zones
    error_message = "Con tres zonas disponibles y un mínimo de dos, el módulo debe publicar capacidad Multi-AZ suficiente."
  }

  assert {
    condition     = length(output.availability_zone_ids) == 3
    error_message = "Los módulos de red deben recibir también los identificadores de las tres zonas disponibles."
  }
}

run "p1_detiene_el_plan_si_no_alcanza_el_minimo_de_zonas" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "us-east-1"
    min_availability_zones = 2
  }

  override_data {
    target = data.aws_availability_zones.available
    values = {
      id       = "us-east-1"
      names    = ["us-east-1a"]
      zone_ids = ["use1-az1"]
    }
  }

  expect_failures = [
    data.aws_availability_zones.available,
  ]
}

run "p1_propaga_credenciales_invalidas_o_region_no_valida" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "region-invalida"
    min_availability_zones = 2
  }

  # Una región inválida debe detener el flujo en lugar de convertirse en una lista vacía de zonas.
  expect_failures = [
    var.aws_region,
  ]
}

run "p1_no_acepta_una_respuesta_sin_zonas_como_capacidad_valida" {
  command = plan

  module {
    source = "./modules/network"
  }

  variables {
    aws_region             = "us-east-1"
    min_availability_zones = 2
  }

  override_data {
    target = data.aws_availability_zones.available
    values = {
      id       = "us-east-1"
      names    = []
      zone_ids = []
    }
  }

  expect_failures = [
    data.aws_availability_zones.available,
  ]
}

// === ARCHIVO: infra/tests/acceptance/f2.tftest.hcl ===
mock_provider "aws" {}

run "p2_crea_tabla_de_ordenes_bajo_demanda_con_clave_de_orden" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    project_name               = "orders"
    environment                = "test"
    orders_table_name          = "orders-f2"
    table_name                 = "orders-f2"
    order_id_attribute_name    = "order_id"
    order_id_attribute_type    = "S"
    partition_key_name         = "order_id"
    partition_key_type         = "S"
    orders_table_hash_key      = "order_id"
    hash_key                   = "order_id"
    kms_key_arn                = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
    kms_master_key_id          = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  }

  assert {
    condition     = aws_dynamodb_table.orders.billing_mode == "PAY_PER_REQUEST"
    error_message = "La tabla de órdenes debe usar capacidad bajo demanda."
  }

  assert {
    condition     = aws_dynamodb_table.orders.hash_key == "order_id"
    error_message = "La tabla de órdenes debe particionar los datos por order_id."
  }

  assert {
    condition = (
      one(aws_dynamodb_table.orders.server_side_encryption).enabled &&
      one(aws_dynamodb_table.orders.server_side_encryption).kms_key_arn == "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
    )
    error_message = "La tabla debe cifrar los datos con la clave KMS configurada."
  }

  assert {
    condition     = one(aws_dynamodb_table.orders.point_in_time_recovery).enabled
    error_message = "La tabla debe conservar la recuperación a un punto en el tiempo."
  }
}

run "p2_habilita_cifrado_y_recuperacion_point_in_time" {
  command   = plan
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    project_name            = "orders"
    environment             = "test"
    orders_table_name       = "orders-f2"
    table_name              = "orders-f2"
    order_id_attribute_name = "order_id"
    order_id_attribute_type = "S"
    partition_key_name      = "order_id"
    partition_key_type      = "S"
    orders_table_hash_key   = "order_id"
    hash_key                = "order_id"
    kms_key_arn             = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
    kms_master_key_id       = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  }

  assert {
    condition     = one(aws_dynamodb_table.orders.point_in_time_recovery).enabled
    error_message = "La recuperación a un punto en el tiempo debe permanecer activa en el plan."
  }
}

run "p2_rechaza_nombre_vacio_o_esquema_de_claves_invalido" {
  command   = plan
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    orders_table_name = ""
  }

  expect_failures = [
    var.orders_table_name
  ]
}

run "p2_propaga_fallo_de_kms_sin_marcar_la_tabla_como_disponible" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    orders_table_name       = "orders-f2"
    order_id_attribute_name = "order_id"
    order_id_attribute_type = "S"
    kms_key_arn             = " "
  }

  # Con AWS real, una clave inaccesible produce un error del proveedor durante
  # el apply. La referencia KMS vacía ejercita la ruta determinista de fallo
  # previo sin dejar una tabla publicada como disponible.
  expect_failures = [
    var.kms_key_arn
  ]
}

run "p3_crea_cola_de_eventos_cifrada_con_retencion_y_sondeo_largo" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    project_name                    = "orders"
    environment                     = "test"
    orders_table_name               = "orders-f2"
    table_name                      = "orders-f2"
    order_id_attribute_name         = "order_id"
    order_id_attribute_type         = "S"
    orders_events_queue_name        = "orders-events-f2"
    queue_name                      = "orders-events-f2"
    message_retention_seconds       = 1209600
    queue_message_retention_seconds = 1209600
    receive_wait_time_seconds       = 20
    queue_receive_wait_time_seconds = 20
    visibility_timeout_seconds      = 30
    queue_visibility_timeout_seconds = 30
  }

  assert {
    condition     = aws_sqs_queue.orders_events.sqs_managed_sse_enabled
    error_message = "La cola debe tener cifrado administrado por SQS."
  }

  assert {
    condition     = aws_sqs_queue.orders_events.message_retention_seconds == 1209600
    error_message = "La retención de eventos debe ser de catorce días."
  }

  assert {
    condition     = aws_sqs_queue.orders_events.receive_wait_time_seconds == 20
    error_message = "La cola debe usar veinte segundos de sondeo largo."
  }
}

run "p3_expone_url_y_arn_para_configurar_el_publicador" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    project_name                    = "orders"
    environment                     = "test"
    orders_table_name               = "orders-f2"
    table_name                      = "orders-f2"
    order_id_attribute_name         = "order_id"
    order_id_attribute_type         = "S"
    orders_events_queue_name        = "orders-events-f2"
    queue_name                      = "orders-events-f2"
    message_retention_seconds       = 1209600
    queue_message_retention_seconds = 1209600
    receive_wait_time_seconds       = 20
    queue_receive_wait_time_seconds = 20
    visibility_timeout_seconds      = 30
    queue_visibility_timeout_seconds = 30
  }

  assert {
    condition     = output.orders_events_queue_url == aws_sqs_queue.orders_events.url
    error_message = "La salida de URL debe corresponder a la cola de eventos aprovisionada."
  }

  assert {
    condition     = output.orders_events_queue_arn == aws_sqs_queue.orders_events.arn
    error_message = "La salida de ARN debe corresponder a la misma cola de eventos."
  }
}

run "p3_rechaza_retencion_fuera_de_los_limites" {
  command   = plan
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    message_retention_seconds = 59
  }

  expect_failures = [
    var.message_retention_seconds
  ]
}

run "p3_error_de_sqs_no_publica_una_cola_incompleta" {
  command   = apply
  state_key = "f2_orders_module"

  module {
    source = "../../modules/orders"
  }

  variables {
    orders_events_queue_name   = "orders-events-f2"
    message_retention_seconds  = 1209600
    receive_wait_time_seconds  = 20
    visibility_timeout_seconds = 43201
  }

  # El proveedor simulado no reproduce throttling. La configuración inválida
  # fuerza el fallo previo y comprueba que no se llegue a publicar una URL.
  expect_failures = [
    var.visibility_timeout_seconds
  ]
}

// === ARCHIVO: infra/tests/acceptance/f3.tftest.hcl ===
mock_provider "aws" {}

run "p5_habilita_versionado_en_el_bucket_de_estado" {
  command   = apply
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name   = "orders-terraform-state-f3"
    versioning_status   = "Enabled"
    versioning_enabled  = true
    enable_versioning   = true
    state_lock_table_name = "orders-terraform-locks-f3"
  }

  assert {
    condition     = one(aws_s3_bucket_versioning.terraform_state.versioning_configuration).status == "Enabled"
    error_message = "El bucket de estado debe quedar con versionado Enabled."
  }

  assert {
    condition     = aws_s3_bucket_versioning.terraform_state.bucket == aws_s3_bucket.state_bucket.id
    error_message = "El versionado debe aplicarse al mismo bucket que almacena el estado."
  }
}

run "p5_no_propone_cambios_cuando_el_versionado_ya_esta_habilitado" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name   = "orders-terraform-state-f3"
    versioning_status   = "Enabled"
    versioning_enabled  = true
    enable_versioning   = true
    state_lock_table_name = "orders-terraform-locks-f3"
  }

  assert {
    condition     = one(aws_s3_bucket_versioning.terraform_state.versioning_configuration).status == "Enabled"
    error_message = "Una configuración conforme debe conservar el versionado sin reemplazarlo."
  }
}

run "p5_rechaza_una_configuracion_que_suspenda_el_versionado" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name   = "orders-terraform-state-f3"
    versioning_status   = "Suspended"
    state_lock_table_name = "orders-terraform-locks-f3"
  }

  expect_failures = [
    aws_s3_bucket_versioning.terraform_state
  ]
}

run "p5_propaga_error_si_el_bucket_no_existe" {
  command   = apply
  state_key = "f3_missing_bucket"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name     = "Bucket_Inexistente"
    versioning_status     = "Enabled"
    state_lock_table_name = "orders-terraform-locks-f3"
  }

  # Con S3 real, la lectura o actualización de un bucket inexistente devuelve
  # el error del proveedor. Esta referencia inválida ejercita la ruta de fallo
  # previo y evita publicar el backend como disponible.
  expect_failures = [
    var.state_bucket_name
  ]
}

run "p6_crea_tabla_de_bloqueo_compatible_con_terraform" {
  command   = apply
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name       = "orders-terraform-state-f3"
    versioning_status       = "Enabled"
    state_lock_table_name   = "orders-terraform-locks-f3"
    state_lock_hash_key     = "LockID"
    state_lock_hash_key_type = "S"
  }

  assert {
    condition     = aws_dynamodb_table.terraform_locks.hash_key == "LockID"
    error_message = "La tabla de bloqueo debe usar LockID como clave de partición."
  }

  assert {
    condition     = one(aws_dynamodb_table.terraform_locks.attribute).type == "S"
    error_message = "La clave LockID debe ser de tipo cadena."
  }

  assert {
    condition     = aws_dynamodb_table.terraform_locks.billing_mode == "PAY_PER_REQUEST"
    error_message = "La tabla de bloqueo debe usar capacidad bajo demanda."
  }

  assert {
    condition     = one(aws_dynamodb_table.terraform_locks.server_side_encryption).enabled
    error_message = "La tabla de bloqueo debe tener cifrado del lado del servidor."
  }

  assert {
    condition     = aws_dynamodb_table.terraform_locks.deletion_protection_enabled
    error_message = "La tabla de bloqueo debe tener protección contra eliminación."
  }
}

run "p6_mantiene_plan_sin_cambios_para_una_tabla_conforme" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name       = "orders-terraform-state-f3"
    versioning_status       = "Enabled"
    state_lock_table_name   = "orders-terraform-locks-f3"
    state_lock_hash_key     = "LockID"
    state_lock_hash_key_type = "S"
  }

  assert {
    condition = (
      aws_dynamodb_table.terraform_locks.name == "orders-terraform-locks-f3" &&
      aws_dynamodb_table.terraform_locks.deletion_protection_enabled
    )
    error_message = "La tabla conforme debe conservar su nombre y su protección contra eliminación."
  }
}

run "p6_rechaza_clave_distinta_de_lockid" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name       = "orders-terraform-state-f3"
    versioning_status       = "Enabled"
    state_lock_table_name   = "orders-terraform-locks-f3"
    state_lock_hash_key     = "OrderId"
    state_lock_hash_key_type = "S"
  }

  expect_failures = [
    var.state_lock_hash_key
  ]
}

run "p6_impide_eliminar_la_tabla_que_protege_el_estado" {
  command   = plan
  state_key = "f3_state_module"

  module {
    source = "../../modules/state"
  }

  variables {
    state_bucket_name       = "orders-terraform-state-f3"
    versioning_status       = "Enabled"
    state_lock_table_name   = "orders-terraform-locks-f3"
    state_lock_hash_key     = "LockID"
    state_lock_hash_key_type = "S"
  }

  # El proveedor simulado no ejecuta DeleteTable; se verifica la barrera que
  # AWS evalúa antes de aceptar la eliminación de la tabla.
  assert {
    condition     = aws_dynamodb_table.terraform_locks.deletion_protection_enabled
    error_message = "La protección contra eliminación debe impedir que el estado quede sin bloqueo."
  }
}

// === ARCHIVO: infra/variables.tf ===
# Variables raíz del ambiente. Los valores se validan antes de componer los
# módulos para que los errores de configuración no lleguen a una operación AWS.

variable "project_name" {
  description = "Nombre corto del proyecto. Se usa como prefijo lógico y en las etiquetas Project de los recursos del servicio de órdenes."
  type        = string
  default     = "orders"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,31}$", var.project_name))
    error_message = "project_name debe tener entre 2 y 32 caracteres, comenzar con una letra minúscula o número, y contener solo minúsculas, números y guiones."
  }
}

variable "environment" {
  description = "Ambiente de despliegue, por ejemplo dev, test, staging o prod. Se propaga a los módulos y a la etiqueta Environment."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,31}$", var.environment))
    error_message = "environment debe tener entre 2 y 32 caracteres, comenzar con una letra minúscula o número, y contener solo minúsculas, números y guiones."
  }
}

variable "aws_region" {
  description = "Región AWS objetivo para descubrir zonas de disponibilidad y aprovisionar los recursos regionales del servicio de órdenes."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z0-9]+)+-[0-9]+$", var.aws_region))
    error_message = "aws_region debe tener el formato de una región AWS válida, por ejemplo us-east-1, us-west-2 o eu-west-1."
  }
}

variable "min_availability_zones" {
  description = "Cantidad mínima de zonas de disponibilidad disponibles que exige el módulo de red antes de continuar el aprovisionamiento Multi-AZ."
  type        = number
  default     = 2
  nullable    = false

  validation {
    condition = (
      var.min_availability_zones >= 2 &&
      var.min_availability_zones <= 6 &&
      floor(var.min_availability_zones) == var.min_availability_zones
    )
    error_message = "min_availability_zones debe ser un número entero entre 2 y 6; una infraestructura Multi-AZ requiere al menos dos zonas."
  }
}

variable "kms_key_arn" {
  description = "ARN, alias o identificador de la clave KMS compartida para cifrar los datos de órdenes y el estado remoto. Usa null para conservar el cifrado administrado por cada servicio AWS."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.kms_key_arn == null || length(trimspace(var.kms_key_arn)) > 0
    error_message = "kms_key_arn debe ser null o un ARN, alias o identificador de clave KMS no vacío; una cadena vacía oculta errores de configuración."
  }
}

variable "state_bucket_name" {
  description = "Nombre globalmente único del bucket S3 existente que almacena el estado remoto de Terraform para este ambiente."
  type        = string
  default     = "orders-terraform-state"
  nullable    = false

  validation {
    condition = (
      length(var.state_bucket_name) >= 3 &&
      length(var.state_bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.state_bucket_name)) &&
      !strcontains(var.state_bucket_name, "..")
    )
    error_message = "state_bucket_name debe ser un nombre S3 válido de 3 a 63 caracteres, con minúsculas, números, puntos o guiones, sin puntos consecutivos, y debe comenzar y terminar con un carácter alfanumérico."
  }
}

variable "lock_table_name" {
  description = "Nombre de la tabla DynamoDB existente que el backend de Terraform utiliza para adquirir el bloqueo del estado durante plan y apply."
  type        = string
  default     = "orders-terraform-locks"
  nullable    = false

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]{3,255}$", var.lock_table_name))
    error_message = "lock_table_name debe tener entre 3 y 255 caracteres y contener únicamente letras, números, punto, guion o guion bajo."
  }
}

variable "tags" {
  description = "Etiquetas adicionales del ambiente. Los módulos las combinan con Project, Environment y ManagedBy sin necesidad de incluir credenciales ni datos sensibles."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition     = alltrue([for value in values(var.tags) : length(value) <= 256])
    error_message = "Cada valor de tags debe tener como máximo 256 caracteres, que es el límite aplicado por las etiquetas de AWS."
  }
}

// === ARCHIVO: api/pom.xml ===
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.4.13</version>
        <relativePath/>
    </parent>

    <groupId>com.example</groupId>
    <artifactId>reto</artifactId>
    <version>1.0.0</version>
    <name>reto</name>

    <properties>
        <java.version>21</java.version>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-actuator</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
        </dependency>
        <dependency>
            <groupId>software.amazon.awssdk</groupId>
            <artifactId>sqs</artifactId>
            <version>2.60.3</version>
        </dependency>
        <dependency>
            <groupId>software.amazon.awssdk</groupId>
            <artifactId>url-connection-client</artifactId>
            <version>2.60.3</version>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
        </plugins>
    </build>
</project>

// === ARCHIVO: api/src/main/java/com/pragma/orders/domain/model/OrderEvent.java ===
package com.pragma.orders.domain.model;

import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.UUID;

/**
 * Evento de dominio que representa un hecho relevante ocurrido sobre una orden.
 *
 * <p>Es inmutable y no contiene tipos de AWS ni detalles del transporte. La fecha
 * se conserva como texto ISO-8601 para que el contrato del mensaje permanezca
 * estable entre productores y consumidores.</p>
 */
public record OrderEvent(
        String eventId,
        String orderId,
        String eventType,
        String occurredAt) {

    public OrderEvent {
        eventId = requireText(eventId, "eventId");
        orderId = requireText(orderId, "orderId");
        eventType = requireText(eventType, "eventType");
        occurredAt = requireOccurredAt(occurredAt);
    }

    /**
     * Crea un evento nuevo con identificador unico y fecha UTC de ocurrencia.
     */
    public static OrderEvent create(String orderId, String eventType) {
        return new OrderEvent(
                UUID.randomUUID().toString(),
                orderId,
                eventType,
                Instant.now().toString());
    }

    /**
     * Devuelve la fecha como instante para consumidores que necesiten compararla
     * u ordenarla sin acoplar el contrato del evento a una libreria de mensajeria.
     */
    public Instant occurredAtInstant() {
        try {
            return Instant.parse(occurredAt);
        } catch (DateTimeParseException ignored) {
            return OffsetDateTime.parse(occurredAt, DateTimeFormatter.ISO_DATE_TIME).toInstant();
        }
    }

    public boolean belongsTo(String candidateOrderId) {
        return candidateOrderId != null && orderId.equals(candidateOrderId.trim());
    }

    private static String requireText(String value, String fieldName) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException("El campo " + fieldName + " del evento es obligatorio");
        }
        return value.trim();
    }

    private static String requireOccurredAt(String value) {
        String normalized = requireText(value, "occurredAt");
        try {
            Instant.parse(normalized);
        } catch (DateTimeParseException firstAttempt) {
            try {
                OffsetDateTime.parse(normalized, DateTimeFormatter.ISO_DATE_TIME);
            } catch (DateTimeParseException invalidDate) {
                throw new IllegalArgumentException(
                        "El campo occurredAt debe usar formato ISO-8601", invalidDate);
            }
        }
        return normalized;
    }
}

// === ARCHIVO: api/src/main/java/com/pragma/orders/domain/model/PublishOrderEventResult.java ===
package com.pragma.orders.domain.model;

/**
 * Resultado de una publicacion confirmada por el broker de eventos.
 *
 * <p>Expone unicamente el identificador asignado al mensaje. Los metadatos,
 * respuestas HTTP y tipos concretos del SDK permanecen en la infraestructura.</p>
 */
public record PublishOrderEventResult(String messageId) {

    public PublishOrderEventResult {
        if (messageId == null || messageId.isBlank()) {
            throw new IllegalArgumentException(
                    "La publicacion confirmada debe incluir un identificador de mensaje");
        }
        messageId = messageId.trim();
    }

    public static PublishOrderEventResult confirmed(String messageId) {
        return new PublishOrderEventResult(messageId);
    }

    /**
     * Permite correlacionar el resultado con la orden sin filtrar informacion
     * adicional del proveedor de mensajeria hacia la capa de aplicacion.
     */
    public boolean confirmsMessage(String candidateMessageId) {
        return candidateMessageId != null && messageId.equals(candidateMessageId.trim());
    }

    @Override
    public String toString() {
        return "PublishOrderEventResult[messageId=" + messageId + "]";
    }
}

// === ARCHIVO: api/src/main/java/com/pragma/orders/domain/exception/OrderEventPublicationException.java ===
package com.pragma.orders.domain.exception;

/**
 * Falla de dominio asociada a la publicacion de un evento de orden.
 *
 * <p>Agrupa entradas invalidas, problemas de serializacion y errores del broker
 * para que los adaptadores de entrada puedan responder de forma uniforme sin
 * conocer excepciones del SDK de AWS.</p>
 */
public class OrderEventPublicationException extends RuntimeException {

    private final String orderId;
    private final String eventType;

    public OrderEventPublicationException(String message) {
        super(requireMessage(message));
        this.orderId = null;
        this.eventType = null;
    }

    public OrderEventPublicationException(String message, Throwable cause) {
        super(requireMessage(message), cause);
        this.orderId = null;
        this.eventType = null;
    }

    public OrderEventPublicationException(
            String message,
            String orderId,
            String eventType,
            Throwable cause) {
        super(requireMessage(message), cause);
        this.orderId = orderId;
        this.eventType = eventType;
    }

    public String orderId() {
        return orderId;
    }

    public String eventType() {
        return eventType;
    }

    public boolean hasOrderContext() {
        return orderId != null && !orderId.isBlank()
                && eventType != null && !eventType.isBlank();
    }

    private static String requireMessage(String message) {
        if (message == null || message.isBlank()) {
            return "No fue posible publicar el evento de la orden";
        }
        return message;
    }
}

// === ARCHIVO: api/src/main/java/com/pragma/orders/domain/exception/OrderEventSerializationException.java ===
package com.pragma.orders.domain.exception;

/**
 * Error producido al transformar un evento de dominio en el mensaje que sera
 * entregado al adaptador de mensajeria.
 *
 * <p>Conserva la causa tecnica para diagnostico interno, pero su mensaje publico
 * evita filtrar payloads, credenciales o detalles del proveedor.</p>
 */
public class OrderEventSerializationException extends OrderEventPublicationException {

    private final String eventId;

    public OrderEventSerializationException(String eventId, Throwable cause) {
        super("No fue posible serializar el evento de orden", cause);
        this.eventId = eventId;
    }

    public OrderEventSerializationException(String message, String eventId, Throwable cause) {
        super(message, cause);
        this.eventId = eventId;
    }

    public String eventId() {
        return eventId;
    }

    public String publicDetail() {
        return "El evento no pudo convertirse en un mensaje publicable";
    }

    public boolean referencesEvent(String candidateEventId) {
        return eventId != null && eventId.equals(candidateEventId);
    }
}

// === ARCHIVO: api/src/main/java/com/pragma/orders/domain/port/OrderEventPublisher.java ===
package com.pragma.orders.domain.port;

import com.pragma.orders.domain.exception.OrderEventPublicationException;
import com.pragma.orders.domain.model.OrderEvent;
import com.pragma.orders.domain.model.PublishOrderEventResult;

/**
 * Puerto saliente para publicar eventos de orden.
 *
 * <p>La capa de aplicacion depende de este contrato y desconoce si el destino es
 * SQS, SNS, Kafka o un adaptador de pruebas. La implementacion debe validar la
 * entrada antes de contactar al broker y devolver el identificador asignado por
 * este solo cuando la publicacion haya sido confirmada.</p>
 */
@FunctionalInterface
public interface OrderEventPublisher {

    /**
     * Publica un evento valido y devuelve su identificador de mensaje.
     *
     * @param event evento completo e inmutable que debe entregarse
     * @return resultado confirmado por el mecanismo de mensajeria
     * @throws IllegalArgumentException si el evento o sus campos son invalidos
     * @throws OrderEventPublicationException si serializar o publicar falla
     */
    PublishOrderEventResult publish(OrderEvent event);
}

// === ARCHIVO: api/src/main/java/com/pragma/orders/domain/port/OrderEventCodec.java ===
package com.pragma.orders.domain.port;

import com.pragma.orders.domain.exception.OrderEventSerializationException;
import com.pragma.orders.domain.model.OrderEvent;

/**
 * Puerto encargado de convertir eventos de orden en el cuerpo de un mensaje.
 *
 * <p>Separar esta responsabilidad del adaptador SQS permite probar el formato
 * del contrato sin invocar AWS y cambiar la representacion sin modificar los
 * casos de uso. Las implementaciones no deben incluir secretos ni metadatos del
 * proveedor dentro del contenido serializado.</p>
 */
@FunctionalInterface
public interface OrderEventCodec {

    /**
     * Serializa todos los campos del evento respetando sus nombres de contrato.
     *
     * @param event evento de dominio previamente validado
     * @return representacion textual lista para enviarse al broker
     * @throws OrderEventSerializationException si el evento no puede convertirse
     */
    String serialize(OrderEvent event);

    /**
     * Indica el tipo de contenido que produce el codec para que la capa de
     * infraestructura pueda adjuntarlo como atributo del mensaje cuando el
     * broker lo permita.
     */
    default String contentType() {
        return "application/json";
    }
}

// === ARCHIVO: api/src/main/java/com/pragma/orders/infrastructure/messaging/sqs/OrderEventsPublisher.java ===
// TODO(reto): archivo stubbeado; implementa los cuerpos.
package com.pragma.orders.infrastructure.messaging.sqs;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.pragma.orders.domain.exception.OrderEventPublicationException;
import com.pragma.orders.domain.exception.OrderEventSerializationException;
import com.pragma.orders.domain.model.OrderEvent;
import com.pragma.orders.domain.model.PublishOrderEventResult;
import com.pragma.orders.domain.port.OrderEventCodec;
import com.pragma.orders.domain.port.OrderEventPublisher;
import com.pragma.orders.infrastructure.config.OrdersMessagingProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.stereotype.Component;
import software.amazon.awssdk.services.sqs.SqsClient;

import java.util.Map;
import java.util.Objects;

/**
 * Adaptador saliente que entrega los eventos de orden en la cola SQS configurada.
 * El codec que consume se registra en {@link OrderEventCodecConfig}.
 */
@Component
public final class OrderEventsPublisher implements OrderEventPublisher {

    private static final String SERIALIZATION_ERROR =
            "No fue posible serializar el evento de orden";
    private static final String PUBLICATION_ERROR =
            "No fue posible publicar el evento de orden en el servicio de mensajeria";

    private final SqsClient sqsClient;
    private final OrderEventCodec orderEventCodec;
    private final OrdersMessagingProperties messagingProperties;

    public OrderEventsPublisher(
            SqsClient sqsClient,
            OrderEventCodec orderEventCodec,
            OrdersMessagingProperties messagingProperties) {
        this.sqsClient = Objects.requireNonNull(sqsClient, "sqsClient es obligatorio");
        this.orderEventCodec = Objects.requireNonNull(
                orderEventCodec, "orderEventCodec es obligatorio");
        this.messagingProperties = Objects.requireNonNull(
                messagingProperties, "messagingProperties es obligatorio");
    }

    @Override
    public PublishOrderEventResult publish(OrderEvent event) {
      throw new UnsupportedOperationException("TODO(reto): publish");
    }

    private String serialize(OrderEvent event) {
      throw new UnsupportedOperationException("TODO(reto): serialize");
    }

    private PublishOrderEventResult send(OrderEvent event, String messageBody) {
      throw new UnsupportedOperationException("TODO(reto): send");
    }

    private OrderEventPublicationException publicationFailure(
            OrderEvent event,
            RuntimeException cause) {
              throw new UnsupportedOperationException("TODO(reto): publicationFailure");
            }

    private static void validate(OrderEvent event) {
      throw new UnsupportedOperationException("TODO(reto): validate");
    }

    private static void requireText(String value, String fieldName) {
      throw new UnsupportedOperationException("TODO(reto): requireText");
    }

    /**
     * Registra el codec que el publicador recibe por constructor.
     */
    @Configuration
    static class OrderEventCodecConfig {

        @Bean
        OrderEventCodec orderEventCodec() {
            return new JsonOrderEventCodec(new ObjectMapper());
        }
    }

    /**
     * Serializa el evento de orden a JSON con los campos del contrato.
     */
    static final class JsonOrderEventCodec implements OrderEventCodec {

        private final ObjectMapper objectMapper;

        JsonOrderEventCodec(ObjectMapper objectMapper) {
            this.objectMapper = Objects.requireNonNull(
                    objectMapper, "objectMapper es obligatorio");
        }

        @Override
        public String serialize(OrderEvent event) {
            Objects.requireNonNull(event, "event es obligatorio");
            try {
                return objectMapper.writeValueAsString(Map.of(
                        "eventId", event.eventId(),
                        "orderId", event.orderId(),
                        "eventType", event.eventType(),
                        "occurredAt", event.occurredAt()));
            } catch (JsonProcessingException ex) {
                throw new OrderEventSerializationException(event.eventId(), ex);
            }
        }
    }
}

// === ARCHIVO: api/src/main/java/com/pragma/orders/infrastructure/config/OrdersMessagingProperties.java ===
package com.pragma.orders.infrastructure.config;

import jakarta.validation.constraints.NotBlank;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * Propiedades de mensajeria enlazadas bajo {@code orders.messaging}.
 *
 * <p>Los valores se resuelven desde el entorno durante el arranque. La cola y
 * la region son obligatorias; las credenciales no forman parte de este contrato
 * y se obtienen posteriormente mediante la cadena estandar del SDK de AWS.</p>
 */
@Validated
@ConfigurationProperties(prefix = "orders.messaging")
public record OrdersMessagingProperties(
        @NotBlank(message = "La URL de la cola de eventos es obligatoria")
        String queueUrl,

        @NotBlank(message = "La region de AWS es obligatoria")
        String region) {

    public OrdersMessagingProperties {
        queueUrl = normalize(queueUrl, "queueUrl");
        region = normalize(region, "region");
    }

    private static String normalize(String value, String fieldName) {
        if (value == null || value.isBlank()) {
            throw new IllegalArgumentException(
                    "La propiedad orders.messaging." + fieldName + " es obligatoria");
        }
        return value.trim();
    }
}

// === ARCHIVO: api/src/main/java/com/pragma/orders/infrastructure/config/SqsConfig.java ===
package com.pragma.orders.infrastructure.config;

import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import software.amazon.awssdk.auth.credentials.DefaultCredentialsProvider;
import software.amazon.awssdk.http.urlconnection.UrlConnectionHttpClient;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.sqs.SqsClient;

/**
 * Configuracion del adaptador sincronico de Amazon SQS.
 *
 * <p>El cliente permanece encapsulado en infraestructura y es compartido por
 * los adaptadores de mensajeria. No se declaran access keys ni secretos: el
 * proveedor de credenciales recorre la cadena estandar de AWS, incluyendo
 * variables de entorno, perfil local, contenedor o rol de la instancia.</p>
 */
@Configuration(proxyBeanMethods = false)
@EnableConfigurationProperties(OrdersMessagingProperties.class)
public class SqsConfig {

    @Bean
    public SqsClient sqsClient(OrdersMessagingProperties properties) {
        return SqsClient.builder()
                .region(Region.of(properties.region()))
                .credentialsProvider(DefaultCredentialsProvider.create())
                .httpClient(UrlConnectionHttpClient.builder().build())
                .build();
    }
}

// === ARCHIVO: api/src/main/resources/application.yml ===
spring:
  application:
    name: orders-service
  lifecycle:
    timeout-per-shutdown-phase: 20s
  mvc:
    problemdetails:
      enabled: true
  jackson:
    default-property-inclusion: non_null
    time-zone: UTC
    serialization:
      write-dates-as-timestamps: false
      write-durations-as-timestamps: false
    deserialization:
      fail-on-unknown-properties: false

server:
  port: ${SERVER_PORT:8080}
  shutdown: graceful

management:
  endpoints:
    web:
      exposure:
        include: health,info
  endpoint:
    health:
      probes:
        enabled: true
      show-details: when_authorized
      show-components: when_authorized
  health:
    livenessstate:
      enabled: true
    readinessstate:
      enabled: true
  info:
    env:
      enabled: true

info:
  app:
    name: orders-service
    description: API del servicio de ordenes y publicacion de eventos salientes
    version: 1.0.0

orders:
  messaging:
    queue-name: orders-events
    queue-url: ${ORDERS_EVENTS_QUEUE_URL}
    region: ${AWS_REGION:us-east-1}
    api-call-timeout: 5s
    api-call-attempt-timeout: 2s

logging:
  level:
    root: INFO
    com.pragma.orders: INFO
    software.amazon.awssdk: WARN
  pattern:
    level: "%5p [${spring.application.name:orders-service},%X{traceId:-},%X{spanId:-}]"

// === ARCHIVO: api/src/main/java/com/pragma/orders/OrdersApplication.java ===
package com.pragma.orders;

import com.pragma.orders.infrastructure.config.OrdersMessagingProperties;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;

/**
 * Punto de entrada del servicio de ordenes.
 *
 * <p>El escaneo de componentes se realiza desde {@code com.pragma.orders}, de modo
 * que los adaptadores HTTP, los casos de uso y la infraestructura de mensajeria
 * queden registrados sin configuracion adicional. Las propiedades enlazadas con
 * {@link OrdersMessagingProperties} se validan durante el arranque, lo que permite
 * detectar configuracion incompleta antes de aceptar solicitudes.</p>
 *
 * <p>La URL de la cola y la region se obtienen del entorno. Las credenciales no se
 * declaran en esta clase: el SDK de AWS las resuelve mediante su cadena de proveedores
 * cuando un adaptador necesita crear un cliente.</p>
 */
@SpringBootApplication
@EnableConfigurationProperties(OrdersMessagingProperties.class)
public final class OrdersApplication {

    private OrdersApplication() {
        // Evita la instanciacion: Spring Boot utiliza esta clase como fuente de configuracion.
    }

    public static void main(String[] args) {
        SpringApplication application = new SpringApplication(OrdersApplication.class);
        application.setRegisterShutdownHook(true);
        application.run(args);
    }
}
```
