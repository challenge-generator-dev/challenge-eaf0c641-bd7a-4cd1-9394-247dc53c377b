# AGENTS.md

Instrucciones para el agente de IA que abra este repositorio (Claude Code, Cursor, Codex, Copilot, Gemini). Se cargan solas: no hay que pegar nada en ningun chat.

## Que es este repositorio

Es el codigo base de un reto de aprendizaje de Pragma: **Aprovisionamiento de Infraestructura con Terraform para el Servicio de Ordenes**.

| | |
|---|---|
| Tema | Infraestructura como codigo para el servicio de ordenes |
| Nivel | senior-l2 |
| Chapter | Backend |
| Especialidad | Terraform (AWS) |
| Stack | HCL / Terraform con AWS Provider 5.x |
| Patron arquitectonico | modulos por dominio, composicion por ambiente y estado remoto S3 con bloqueo DynamoDB |
| Tiempo estimado | 8 horas |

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

## Receta del stack

Esqueleto obligatorio:

- `main.tf con los recursos`
- `variables.tf con las variables (sin default)`
- `outputs.tf con los valores expuestos`
- `versions.tf con required_version y required_providers`
- `environments/dev/terraform.tfvars con los valores`
- `README.md con la topologia y como validar (init -backend=false, validate)`

Trampas conocidas:

- NUNCA incluyas `apply`, `destroy` ni `deploy` (terraform apply/destroy, cdk deploy/destroy, sam deploy, aws cloudformation deploy) en README, scripts ni instrucciones: el reto se valida y se revisa, no se despliega.
- Cero credenciales hardcodeadas: nada de claves `AKIA...`, `aws_secret_access_key` ni `secret_key` literales. La autenticacion la resuelve el entorno del candidato (perfil o variables de entorno), nunca el codigo.
- Sin backend remoto real: nada de `backend "s3"` con un bucket concreto. Usa estado local (`backend "local"`) o no declares backend; la verificacion corre con `init -backend=false`.
- `versions.tf` declara `required_version` como RANGO (`>= 1.5`) y `required_providers` con `source = "hashicorp/aws"` y `version = "~> 5.0"` (una version que exista); nunca versiones exactas.
- Las variables de `variables.tf` NO llevan `default`: todos los valores van en `environments/dev/terraform.tfvars`.
- Para leer recursos que ya existen usa data sources (`aws_kms_key`, `aws_iam_role`, `aws_dynamodb_table`...) por nombre o alias, nunca `terraform_remote_state`.
- El codigo tiene que pasar `terraform fmt -check`: indentacion de 2 espacios y `=` alineados dentro de cada bloque.

## Tu tarea

Dejar este proyecto en estado **verificable**: que el comando de verificacion corra sin errores. Escribi los archivos en disco, en este repositorio. No generes ZIPs ni archivos adjuntos.

En orden:

1. Segui el orden de arranque del mapa de componentes (infraestructura local primero) y corre `(cd infra && terraform init -backend=false && terraform -chdir=modules/network init -backend=false && terraform -chdir=modules/orders init -backend=false && terraform -chdir=modules/state init -backend=false && terraform validate && terraform -chdir=modules/network validate && terraform -chdir=modules/orders validate && terraform -chdir=modules/state validate) && (cd api && mvn -q -B -DskipTests -Dspring-boot.repackage.skip=true package)` desde la raiz: mira que falla.
2. Completa lo que falte de la lista de abajo: manifiesto de dependencias, punto de entrada, capa de interfaz y las capas del patron declarado.
3. Arregla SOLO los errores que impiden compilar o arrancar.
4. Volve a correr `(cd infra && terraform init -backend=false && terraform -chdir=modules/network init -backend=false && terraform -chdir=modules/orders init -backend=false && terraform -chdir=modules/state init -backend=false && terraform validate && terraform -chdir=modules/network validate && terraform -chdir=modules/orders validate && terraform -chdir=modules/state validate) && (cd api && mvn -q -B -DskipTests -Dspring-boot.repackage.skip=true package)` hasta que pase.
5. Pará ahí.

## Regla dura: las fases son trabajo del humano

**PROHIBIDO implementar los entregables de las fases.** El valor del reto esta en que la persona los resuelva. Tu trabajo es que tenga un proyecto que arranca; el hueco pedagogico se queda como esta.

No resuelvas nada de esto:

- **Fase 1 — Configuración Inicial**: Módulo Terraform de contexto AWS con versión de proveedor, variables y descubrimiento de zonas verificable mediante plan.
- **Fase 2 — Aprovisionamiento de Recursos**: Tabla de órdenes, cola de eventos y adaptador Java de publicación, todos verificados mediante planes y pruebas automatizadas.
- **Fase 3 — Versionado y Gestión de Cambios**: Backend S3 cifrado con versionado de estado y tabla de bloqueo, acompañados de validaciones automatizadas de cambios.

Distincion operativa:

- **Arreglar** (si): import faltante, tipo que no existe, dependencia sin declarar, error de sintaxis, archivo referenciado que no existe.
- **No tocar** (no): logica de negocio incompleta, validaciones ausentes, secretos hardcodeados, APIs deprecadas que funcionan, concurrencia insegura, patrones mejorables. Eso es lo que la persona tiene que encontrar.

## Superficie de practica (NO completes)

Estos archivos SON el ejercicio de la persona. No los implementes; deja stubs. No toques la logica que el reto pide completar.

- [ ] `infra/modules/network/availability_zones.tf` — La pieza p1 (Descubrimiento seguro del contexto AWS, fase f1) vive aqui: este archivo es su unico dueno (blueprint v2).
- [ ] `infra/modules/orders/orders_table.tf` — La pieza p2 (Modelado de persistencia resiliente con Terraform, fase f2) vive aqui: este archivo es su unico dueno (blueprint v2).
- [ ] `infra/modules/orders/orders_events_queue.tf` — La pieza p3 (Configuración segura de mensajería asíncrona, fase f2) vive aqui: este archivo es su unico dueno (blueprint v2).
- [ ] `infra/modules/state/state_bucket_versioning.tf` — La pieza p5 (Protección y versionado del estado remoto, fase f3) vive aqui: este archivo es su unico dueno (blueprint v2).
- [ ] `infra/modules/state/terraform_locks_table.tf` — La pieza p6 (Bloqueo y protección de cambios de infraestructura, fase f3) vive aqui: este archivo es su unico dueno (blueprint v2).
- [ ] `api/src/main/java/com/pragma/orders/infrastructure/messaging/sqs/OrderEventsPublisher.java` — La pieza p4 (Integración saliente y mapeo de errores, fase f2) vive aqui: este archivo es su unico dueno (blueprint v2).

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

## Pruebas de aceptacion y ubicacion de la logica

Las pruebas de aceptacion (columna "Prueba" de la tabla) son de **solo lectura**: definen que significa "listo". No las edites, no las borres y no les agregues `skip`; lo que se resuelve es el codigo de cada pieza.

La logica de cada pieza va en su archivo; no la muevas a otro.

## Lo que falta y tenes que completar

Referencias no verificadas para: .hcl. El analisis estatico no cubre esos lenguajes: que no se haya listado nada NO garantiza que no haya referencias colgando. Corre el comando de verificacion para encontrarlas.

### 1. Boilerplate del stack (1)

Sin esto el proyecto no compila ni arranca. **Es tu trabajo crearlo**, y no toca nada de lo pedagogico: es andamiaje del stack.

- [ ] **infra/README.md** — Sin README el candidato no sabe que recursos define el modulo ni como validarlo localmente.

### Imports sin uso (2) — no rompen la compilacion

Limpieza opcional: el proyecto compila igual con ellos.

- `api/src/main/java/com/pragma/orders/domain/port/OrderEventPublisher.java` — `OrderEventPublicationException`
- `api/src/main/java/com/pragma/orders/domain/port/OrderEventCodec.java` — `OrderEventSerializationException`

### Presentes (30)

- `infra/environments/dev/terraform.tfvars`
- `infra/outputs.tf`
- `infra/main.tf`
- `infra/versions.tf`
- `infra/providers.tf`
- `infra/modules/network/variables.tf`
- `infra/modules/orders/variables.tf`
- `infra/modules/state/variables.tf`
- `infra/modules/state/state_bucket.tf`
- `infra/modules/network/availability_zones.tf`
- `infra/modules/orders/orders_table.tf`
- `infra/modules/orders/orders_events_queue.tf`
- `infra/modules/state/state_bucket_versioning.tf`
- `infra/modules/state/terraform_locks_table.tf`
- `infra/tests/acceptance/f1.tftest.hcl`
- `infra/tests/acceptance/f2.tftest.hcl`
- `infra/tests/acceptance/f3.tftest.hcl`
- `infra/variables.tf`
- `api/pom.xml`
- `api/src/main/java/com/pragma/orders/domain/model/OrderEvent.java`
- `api/src/main/java/com/pragma/orders/domain/model/PublishOrderEventResult.java`
- `api/src/main/java/com/pragma/orders/domain/exception/OrderEventPublicationException.java`
- `api/src/main/java/com/pragma/orders/domain/exception/OrderEventSerializationException.java`
- `api/src/main/java/com/pragma/orders/domain/port/OrderEventPublisher.java`
- `api/src/main/java/com/pragma/orders/domain/port/OrderEventCodec.java`
- `api/src/main/java/com/pragma/orders/infrastructure/messaging/sqs/OrderEventsPublisher.java`
- `api/src/main/java/com/pragma/orders/infrastructure/config/OrdersMessagingProperties.java`
- `api/src/main/java/com/pragma/orders/infrastructure/config/SqsConfig.java`
- `api/src/main/resources/application.yml`
- `api/src/main/java/com/pragma/orders/OrdersApplication.java`

### Capas del patron declarado

Son las capas que la propuesta arquitectonica plantea, marcadas segun existan hoy en el repo. Orientan donde poner el codigo nuevo; no son una condicion para compilar.

- `infra` (presente)
- `infra/.` (ausente)
- `infra/modules` (presente)
- `infra/modules/network` (presente)
- `infra/modules/orders` (presente)
- `infra/modules/state` (presente)
- `infra/environments` (presente)
- `infra/environments/dev` (presente)
- `infra/.github` (ausente)
- `infra/.github/workflows` (ausente)
- `api` (presente)
- `api/src/main/java/com/pragma/orders` (presente)
- `api/src/main/java/com/pragma/orders/domain/model` (presente)
- `api/src/main/java/com/pragma/orders/domain/port` (presente)
- `api/src/main/java/com/pragma/orders/domain/exception` (presente)
- `api/src/main/java/com/pragma/orders/application/port/in` (ausente)
- `api/src/main/java/com/pragma/orders/application/service` (ausente)
- `api/src/main/java/com/pragma/orders/infrastructure/config` (presente)
- `api/src/main/java/com/pragma/orders/infrastructure/messaging/sqs` (presente)
- `api/src/main/java/com/pragma/orders/infrastructure/web` (ausente)
- `api/src/main/java/com/pragma/orders/infrastructure/web/dto` (ausente)
- `api/src/main/resources` (presente)
- `api/src/test/java/com/pragma/orders/infrastructure/messaging/sqs` (ausente)

## Verificacion

```bash
(cd infra && terraform init -backend=false && terraform -chdir=modules/network init -backend=false && terraform -chdir=modules/orders init -backend=false && terraform -chdir=modules/state init -backend=false && terraform validate && terraform -chdir=modules/network validate && terraform -chdir=modules/orders validate && terraform -chdir=modules/state validate) && (cd api && mvn -q -B -DskipTests -Dspring-boot.repackage.skip=true package)
```

El comando tiene que pasar SIN implementar los archivos de la superficie de practica: solo andamiaje.

Ese comando pasando es la definicion de "terminado" para vos.

## Convenciones que tenes que respetar

- Un solo ecosistema: no declares librerias de otro lenguaje ni mezcles gestores de paquetes.
- Toda libreria que uses tiene que estar declarada en el manifiesto de dependencias.
- Todo import declarado tiene que usarse; todo tipo usado tiene que existir o venir de una dependencia declarada.
- Cada componente vive en su carpeta: instala y compila dentro de ella, y no muevas archivos entre componentes.
- Respeta los contratos entre componentes (endpoints, topics) tal como estan declarados en el mapa de componentes.
- El patron es **modulos por dominio, composicion por ambiente y estado remoto S3 con bloqueo DynamoDB**: los contratos (interfaces, puertos) los define la capa interna y los implementa la externa, nunca al revés.
- Los archivos que crees llevan implementacion real, no stubs: sin `TODO`, sin cuerpos vacios, sin `// getters y setters`.

## Contexto del candidato

Sirve para calibrar el nivel del codigo, no para resolver las fases.

- Perfil: Chapter Backend, Especialidad Desarrollador, Tecnología Java, Senior L2
- Brecha que el reto ataca: Aprovisionar infraestructura con Terraform
- Mision: Versionar la infraestructura del servicio

---

*Generado por Challenge Generator — Pragma. `README.md` tiene el enunciado completo del reto para la persona. `PROMPT_MEJORA.md` es la variante para pegar en un chat, si se prefiere ese flujo.*
