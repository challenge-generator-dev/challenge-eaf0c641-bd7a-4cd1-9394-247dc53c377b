# Aprovisionamiento de Infraestructura con Terraform para el Servicio de Ordenes

El servicio de ordenes requiere una infraestructura robusta y versionada para operar eficientemente. Utilizando Terraform, aprovisionarás la infraestructura AWS necesaria para el servicio, asegurando que todos los componentes estén correctamente configurados y versionados.

## Informacion General

| Campo | Valor |
|-------|-------|
| **Tema** | Infraestructura como codigo para el servicio de ordenes |
| **Nivel** | senior-l2 |
| **Tipo** | practical |
| **Tiempo estimado** | 8 horas |

## Fases del Reto

### Fase 0: Configuración del Proyecto

**Objetivo:** Tener el proyecto base del reto funcionando en tu máquina: clonar el repositorio, instalar las herramientas y verificar que compila y arranca antes de empezar a practicar.

**Tiempo estimado:** 15-30 minutos

**Instrucciones:**

- Instala las herramientas para ejecutar el proyecto: JDK 17+ y Maven 3.9+ · Terraform 1.5+.
- Clona el repositorio del reto (el enlace viene en la entrega del reto y en la sección "Repositorio del Proyecto" del PDF) y ábrelo en tu IDE.
- Instala las dependencias y compila ejecutando `(cd infra && terraform init -backend=false && terraform -chdir=modules/network init -backend=false && terraform -chdir=modules/orders init -backend=false && terraform -chdir=modules/state init -backend=false && terraform validate && terraform -chdir=modules/network validate && terraform -chdir=modules/orders validate && terraform -chdir=modules/state validate) && (cd api && mvn -q -B -DskipTests -Dspring-boot.repackage.skip=true package)` en la raíz del repositorio.
- Confirma que el comando termina sin errores: el proyecto arranca y sus pruebas corren.
- Ubica los archivos de práctica: son los que contienen `TODO(reto)` (búscalos en el repositorio). Lee el README.md y el AGENTS.md antes de empezar.

**Entregable:** El proyecto compila/arranca sin errores con `(cd infra && terraform init -backend=false && terraform -chdir=modules/network init -backend=false && terraform -chdir=modules/orders init -backend=false && terraform -chdir=modules/state init -backend=false && terraform validate && terraform -chdir=modules/network validate && terraform -chdir=modules/orders validate && terraform -chdir=modules/state validate) && (cd api && mvn -q -B -DskipTests -Dspring-boot.repackage.skip=true package)`.

<details>
<summary>Pistas de conocimiento</summary>

- Los archivos con `TODO(reto)` son el ejercicio: el resto del repositorio ya está resuelto y no hace falta tocarlo.
- Si el comando de verificación falla, revisa la versión de las herramientas instaladas antes de modificar código.
- AGENTS.md describe el reto, el comando de verificación y las reglas del repositorio.

</details>

### Fase 1: Configuración Inicial

**Objetivo:** Configurar el entorno de Terraform para el aprovisionamiento de la infraestructura AWS.

**Tiempo estimado:** 2 horas

**Instrucciones:**

- Declara en el componente infra la versión de Terraform, el proveedor AWS y las variables de región y capacidad mínima, sin credenciales embebidas.
- Implementa el descubrimiento de zonas disponibles como pieza de código y utiliza su poscondición para detener la ejecución cuando no exista capacidad Multi-AZ suficiente.
- La evidencia es la configuración versionada y sus pruebas de plan con proveedor simulado; no se aceptan capturas de consola ni configuración manual del entorno.

**Entregable:** Módulo Terraform de contexto AWS con versión de proveedor, variables y descubrimiento de zonas verificable mediante plan.

<details>
<summary>Pistas de conocimiento</summary>

- Uso de Terraform para la gestión de infraestructura como código.
- Configuración de proveedores en Terraform.

</details>

### Fase 2: Aprovisionamiento de Recursos

**Objetivo:** Aprovisionar los recursos AWS necesarios utilizando Terraform.

**Tiempo estimado:** 3 horas

**Instrucciones:**

- Declara la tabla y la cola como recursos Terraform independientes, cada uno en su propio archivo de módulo, con sus reglas de protección y validación.
- Implementa en el componente api el adaptador que publica eventos de órdenes mediante el puerto de salida, manteniendo los tipos de AWS fuera del dominio.
- La evidencia de aprovisionamiento es un plan válido y las pruebas de los recursos y del adaptador, incluidos errores de configuración y fallos de KMS y SQS.

**Entregable:** Tabla de órdenes, cola de eventos y adaptador Java de publicación, todos verificados mediante planes y pruebas automatizadas.

<details>
<summary>Pistas de conocimiento</summary>

- Creación y configuración de recursos en Terraform.
- Aplicación de planes de Terraform.

</details>

### Fase 3: Versionado y Gestión de Cambios

**Objetivo:** Versionar la infraestructura y gestionar cambios utilizando Terraform.

**Tiempo estimado:** 3 horas

**Instrucciones:**

- Codifica el versionado del bucket de estado y la tabla de bloqueo como piezas Terraform independientes dentro del módulo de estado.
- Declara el backend S3 con cifrado y bloqueo, y ejecuta fmt, validate y plan como controles del proceso de cambio.
- Verifica con proveedor simulado la idempotencia, el rechazo de versionado suspendido y la protección de la tabla de bloqueo; el entregable no es un procedimiento manual.

**Entregable:** Backend S3 cifrado con versionado de estado y tabla de bloqueo, acompañados de validaciones automatizadas de cambios.

<details>
<summary>Pistas de conocimiento</summary>

- Prácticas de versionado y gestión de cambios en infraestructura como código.
- Integración continua en proyectos de Terraform.

</details>

## Dimensiones Evaluadas

- **queEs**: ¿Qué es Terraform y cómo se utiliza para aprovisionar infraestructura?
- **paraQueSirve**: ¿Para qué sirve versionar la infraestructura utilizando Terraform?
- **comoSeUsa**: ¿Cómo se configuran y aprovisionan recursos en AWS utilizando Terraform?

## Criterios de Evaluacion

- Configuración inicial de Terraform realizada correctamente.
- Aprovisionamiento de recursos AWS utilizando Terraform.
- Versionado de la infraestructura en un repositorio de control de versiones.
- Implementación de un proceso para gestionar cambios en la infraestructura.

## Mapa de fases

La **Fase 0** es clonar el repositorio, instalar dependencias y correr las pruebas de aceptacion: todas fallan porque la logica de cada pieza esta pendiente.

| Fase | Pieza (skill) | Archivo:simbolo | Criterios | Prueba | Comando |
|------|---------------|-----------------|-----------|--------|---------|
| f1 — Configuración Inicial | Descubrimiento seguro del contexto AWS | `infra/modules/network/availability_zones.tf:data.aws_availability_zones.available` | La inicialización y validación de Terraform terminan correctamente con la versión y el proveedor fijados.; El plan expone las zonas disponibles de la región objetivo y solo continúa cuando alcanza el mínimo requerido.; Una región sin capacidad suficiente o un fallo de autenticación detiene el plan con un error accionable. | `infra/tests/acceptance/f1.tftest.hcl` | `cd infra && terraform test -test-directory=tests/acceptance -filter=tests/acceptance/f1.tftest.hcl` |
| f2 — Aprovisionamiento de Recursos | Modelado de persistencia resiliente con Terraform | `infra/modules/orders/orders_table.tf:aws_dynamodb_table.orders` | El plan crea la tabla de órdenes con capacidad bajo demanda, cifrado y recuperación a un punto en el tiempo.; La cola de eventos queda cifrada, con retención y sondeo largo configurados y con URL y ARN disponibles para la aplicación.; El adaptador Java publica eventos válidos y devuelve únicamente el identificador de mensaje al dominio.; Las configuraciones inválidas y los fallos de KMS o SQS detienen la operación sin publicar una salida exitosa. | `infra/tests/acceptance/f2.tftest.hcl` | `cd infra && terraform test -test-directory=tests/acceptance -filter=tests/acceptance/f2.tftest.hcl` |
| f2 — Aprovisionamiento de Recursos | Configuración segura de mensajería asíncrona | `infra/modules/orders/orders_events_queue.tf:aws_sqs_queue.orders_events` | El plan crea la tabla de órdenes con capacidad bajo demanda, cifrado y recuperación a un punto en el tiempo.; La cola de eventos queda cifrada, con retención y sondeo largo configurados y con URL y ARN disponibles para la aplicación.; El adaptador Java publica eventos válidos y devuelve únicamente el identificador de mensaje al dominio.; Las configuraciones inválidas y los fallos de KMS o SQS detienen la operación sin publicar una salida exitosa. | `infra/tests/acceptance/f2.tftest.hcl` | `cd infra && terraform test -test-directory=tests/acceptance -filter=tests/acceptance/f2.tftest.hcl` |
| f2 — Aprovisionamiento de Recursos | Integración saliente y mapeo de errores | `api/src/main/java/com/pragma/orders/infrastructure/messaging/sqs/OrderEventsPublisher.java:OrderEventsPublisher` | El plan crea la tabla de órdenes con capacidad bajo demanda, cifrado y recuperación a un punto en el tiempo.; La cola de eventos queda cifrada, con retención y sondeo largo configurados y con URL y ARN disponibles para la aplicación.; El adaptador Java publica eventos válidos y devuelve únicamente el identificador de mensaje al dominio.; Las configuraciones inválidas y los fallos de KMS o SQS detienen la operación sin publicar una salida exitosa. | — | — |
| f3 — Versionado y Gestión de Cambios | Protección y versionado del estado remoto | `infra/modules/state/state_bucket_versioning.tf:aws_s3_bucket_versioning.terraform_state` | El estado remoto utiliza S3 con cifrado, versionado habilitado y bloqueo mediante la tabla de locks.; Una segunda ejecución sobre infraestructura conforme no propone cambios.; El versionado suspendido, un bucket inexistente o un esquema de bloqueo inválido detienen el flujo antes de dar por aplicado el cambio.; La tabla de bloqueo conserva protección contra eliminación y capacidad bajo demanda. | `infra/tests/acceptance/f3.tftest.hcl` | `cd infra && terraform test -test-directory=tests/acceptance -filter=tests/acceptance/f3.tftest.hcl` |
| f3 — Versionado y Gestión de Cambios | Bloqueo y protección de cambios de infraestructura | `infra/modules/state/terraform_locks_table.tf:aws_dynamodb_table.terraform_locks` | El estado remoto utiliza S3 con cifrado, versionado habilitado y bloqueo mediante la tabla de locks.; Una segunda ejecución sobre infraestructura conforme no propone cambios.; El versionado suspendido, un bucket inexistente o un esquema de bloqueo inválido detienen el flujo antes de dar por aplicado el cambio.; La tabla de bloqueo conserva protección contra eliminación y capacidad bajo demanda. | `infra/tests/acceptance/f3.tftest.hcl` | `cd infra && terraform test -test-directory=tests/acceptance -filter=tests/acceptance/f3.tftest.hcl` |

## Pruebas de aceptacion

Las pruebas de aceptacion (columna "Prueba" de la tabla) son de **solo lectura**: definen que significa "listo". No las edites, no las borres y no les agregues `skip`; lo que se resuelve es el codigo de cada pieza.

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

## Verificacion

El proyecto esta listo para trabajar cuando este comando corre sin errores:

```bash
(cd infra && terraform init -backend=false && terraform -chdir=modules/network init -backend=false && terraform -chdir=modules/orders init -backend=false && terraform -chdir=modules/state init -backend=false && terraform validate && terraform -chdir=modules/network validate && terraform -chdir=modules/orders validate && terraform -chdir=modules/state validate) && (cd api && mvn -q -B -DskipTests -Dspring-boot.repackage.skip=true package)
```

---

*Reto generado automaticamente por Challenge Generator - Pragma*
