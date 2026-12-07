# IOT_EX2_2026_1 — Examen Final 1TEL05 (Microservicios HR)

Solución completa del Examen Final del curso **Servicios y Aplicaciones para IoT (`1TEL05`) — PUCP (2026-1)** basada en una arquitectura de microservicios con **Spring Boot 4.1.0**, **Spring Cloud 2025.1.2**, **Eureka Discovery**, **OpenFeign**, **Spring Cloud Gateway** y **MySQL 8**.

---

## 1. Arquitectura general

```text
Cliente (Postman / curl / App)
        │
        ▼
API Gateway (8080) ──────────────► Discovery / Eureka Server (8761)
   │   api-gateway                       ▲               ▲
   │                                     │               │
   ├──► Service Listar (8074) ───────────┘               │
   │      service-employee-hr ──► MySQL (BD: hr)         │
   │                                                     │
   └──► Service Buscar (8044) ───────────────────────────┘
          service-buscar-hr ──► OpenFeign ──► service-employee-hr (8074)
```

| Proyecto | Nombre en Eureka (`spring.application.name`) | Puerto | Rol |
|---|---|---|---|
| `EF_2026_1_Discovery` | `eureka-server` | `8761` | Directorio de servicios (registro y descubrimiento). |
| `EF_2026_1_Service_Listar` | `service-employee-hr` | `8074` | Acceso a MySQL (`hr`): listar, ordenar, consultar por ID y registrar empleados. |
| `EF_2026_1_Service_Buscar` | `service-buscar-hr` | `8044` | Consume a `service-employee-hr` vía OpenFeign y filtra por letra inicial con Gson. |
| `EF_2026_1_APIGateway` | `api-gateway` | `8080` | Punto de entrada único; reescribe rutas `/api/...` hacia `/rh/...` usando `lb://`. |

---

## 2. Qué se hizo, cómo y para qué (detalle por proyecto)

### A. `EF_2026_1_Discovery` (Eureka Server — creado desde cero)
El ZIP base del examen no incluía el servidor Discovery, pero el resto de microservicios dependen de él para registrarse y localizarse por nombre sin hardcodear IPs ni puertos.

- **`pom.xml`**: configurado con `spring-boot-starter-parent:4.1.0`, `spring-cloud-dependencies:2025.1.2`, Java `17` y `spring-cloud-starter-netflix-eureka-server`.
- **`EfDiscoveryApplication.java`**: anotado con `@EnableEurekaServer` para habilitar el servidor y el panel web en `http://localhost:8761`.
- **`application.yml`**: configurado en el puerto `8761` con `eureka.client.register-with-eureka: false` y `eureka.client.fetch-registry: false` para que actúe exclusivamente como servidor y no intente registrarse consigo mismo.

---

### B. `EF_2026_1_Service_Listar` (`service-employee-hr`, puerto `8074`)
Microservicio conectado a MySQL (`hr`) mediante Spring Data JPA. En el proyecto base había marcadores `xxxx` que se completaron así:

- **`EmployeeController.java`**:
  - Se agregó `@RestController` y `@RequestMapping("/rh/empleado")` para exponer respuestas JSON bajo la ruta base del enunciado.
  - `GET /rh/empleado/` → devuelve `employeeRepository.findAll()`.
  - `GET /rh/empleado/ordenarpor/{ordercolum}` → recibe `@PathVariable("ordercolum") String ordercolum`, traduce `firstname` / `lastname` / `jobtitle` a los atributos JPA (`firstName`, `lastName`, `jobID.jobTitle`) y devuelve `employeeRepository.findAll(Sort.by(Sort.Direction.ASC, ordercolum))`.
  - `GET /rh/empleado/{id}` → recibe `@PathVariable("id") Integer id` y devuelve `employeeRepository.findById(id).get()`.
  - `POST /rh/empleado` → guarda un nuevo empleado en MySQL y devuelve `{ "id": <id> }`.
- **`application.yml`**:
  - Se configuró `server.port: 8074`.
  - Se configuró la conexión a `jdbc:mysql://localhost:3306/hr` usando `${DB_USERNAME:root}` y `${DB_PASSWORD:root}` para poder inyectar credenciales por variables de entorno o editarlas directamente.
  - Se agregó `eureka.client.service-url.defaultZone: http://localhost:8761/eureka`.
- **`EFListar20252Application.java`**: se añadió `@EnableDiscoveryClient`.

---

### C. `EF_2026_1_Service_Buscar` (`service-buscar-hr`, puerto `8044`)
Microservicio sin conexión directa a base de datos: usa **OpenFeign** para consultar a `service-employee-hr` y **Gson** para filtrar el JSON.

- **`ServiceBuscarClient.java`**:
  - Se corrigió la declaración agregando `interface` y `@FeignClient(name = "service-employee-hr")`.
  - Se mapeó el endpoint remoto:
    ```java
    @GetMapping("/rh/empleado/ordenarpor/{ordercolum}")
    String listar(@PathVariable("ordercolum") String ordercolum);
    ```
- **`BuscarController.java`** (`GET /rh/filtrarempleado/{word}/{order}`):
  - Llama a `serviceBuscarClient.listar(item_b)` para obtener la lista ordenada en JSON desde `service-employee-hr`.
  - Deserializa el JSON a `ArrayList<Employee>` con `Gson` y `TypeToken`.
  - Filtra los empleados cuyo campo (`firstName`, `lastName` o `jobID.jobTitle`) empieza por `item_a` **sin distinguir mayúsculas ni minúsculas** (`.toLowerCase().startsWith(prefijo)`) y validando `null` para evitar `NullPointerException`.
  - Serializa la lista filtrada de vuelta a JSON con `gson.toJson(buscarempleado)`.
- **`application.yml`**: se configuró `server.port: 8044` y `defaultZone: http://localhost:8761/eureka`.
- **`pom.xml`**: se eliminó la etiqueta fija `<version>3.0.0</version>` de `spring-cloud-starter-circuitbreaker-resilience4j` (incompatible con Spring Boot 4.1.0) para que el BOM de Spring Cloud `2025.1.2` gestione automáticamente la versión `5.0.2`.

---

### D. `EF_2026_1_APIGateway` (`api-gateway`, puerto `8080`)
Puerta de entrada única que oculta los puertos internos y traduce las rutas públicas `/api/...` a `/rh/...`.

- **`pom.xml`**: se añadieron las dos dependencias que faltaban:
  - `spring-cloud-starter-gateway-server-webflux` *(nombre del starter de Spring Cloud Gateway 5.x en Spring Cloud 2025.1.2)*.
  - `spring-cloud-starter-netflix-eureka-client` *(para resolver `lb://...` vía Eureka)*.
- **`FcGatewayApplication.java`**: se agregó `@EnableDiscoveryClient`.
- **`application.yml`**: se configuraron las **5 reglas de enrutamiento** bajo `spring.cloud.gateway.server.webflux.routes` usando `predicates` (`Path` + `Method`) y el filtro `SetPath`:

| Método y Ruta Pública (Gateway `:8080`) | Servicio Destino (Eureka) | Ruta Interna Reescrita |
|---|---|---|
| `GET /api/employee/` | `lb://service-employee-hr` | `GET /rh/empleado/` |
| `POST /api/employee` | `lb://service-employee-hr` | `POST /rh/empleado` |
| `GET /api/employee/{id}` | `lb://service-employee-hr` | `GET /rh/empleado/{id}` |
| `GET /api/employee_plus/list_orderby/{column}` | `lb://service-employee-hr` | `GET /rh/empleado/ordenarpor/{column}` |
| `GET /api/employee_plus/filter_word_and_orderby/{word}/{orderby}` | `lb://service-buscar-hr` | `GET /rh/filtrarempleado/{word}/{orderby}` |

---

### E. `Base_de_datos_HR_2026_1.sql`
Script SQL adaptado para MySQL 8.0+ con el esquema `hr` (`jobs` y `employees`) mapeado 1:1 a las entidades `Job.java` y `Employee.java`.
- Incluye `DROP DATABASE IF EXISTS hr;` al inicio para evitar conflictos con tablas antiguas (`Error 3780`) si ya existía una BD `hr` previa.
- Carga todos los empleados y puestos usados en los ejemplos del enunciado (IDs `100`, `101`, `104`, `112`, `193`, `201`, `205`, etc.), dejando libre el `id = 210` para probar el `POST /api/employee`.

---

## 3. Cómo ejecutarlo paso a paso

### Requisitos
- **JDK 17** (o superior compatible).
- **MySQL 8.0+** corriendo en `localhost:3306`.

### Paso 1: Importar la base de datos
Ejecuta `Base_de_datos_HR_2026_1.sql` desde MySQL Workbench o desde consola:
```bash
mysql -u root -p < Base_de_datos_HR_2026_1.sql
```

### Paso 2: Configurar credenciales de MySQL
En `EF_2026_1_Service_Listar/src/main/resources/application.yml`, coloca tu usuario y contraseña de MySQL (o define las variables de entorno `DB_USERNAME` y `DB_PASSWORD`).

### Paso 3: Levantar los 4 microservicios en orden
Ejecuta cada proyecto (desde IntelliJ IDEA con JDK 17 o con `.\mvnw.cmd spring-boot:run`) respetando este orden:

1. **`EF_2026_1_Discovery`** → `http://localhost:8761`
2. **`EF_2026_1_Service_Listar`** → `http://localhost:8074`
3. **`EF_2026_1_Service_Buscar`** → `http://localhost:8044`
4. **`EF_2026_1_APIGateway`** → `http://localhost:8080`

Al recargar `http://localhost:8761`, deben aparecer registradas `API-GATEWAY`, `SERVICE-EMPLOYEE-HR` y `SERVICE-BUSCAR-HR`.

---

## 4. Pruebas de endpoints (vía API Gateway `:8080`)

```bash
# 1. Listar todos los empleados
curl http://localhost:8080/api/employee/

# 2. Consultar empleado por ID
curl http://localhost:8080/api/employee/201

# 3. Listar empleados ordenados (firstname | lastname | jobtitle)
curl http://localhost:8080/api/employee_plus/list_orderby/firstname

# 4. Filtrar por letra inicial (mayúscula o minúscula) y ordenar
curl http://localhost:8080/api/employee_plus/filter_word_and_orderby/b/firstname

# 5. Registrar nuevo empleado (Jean Picard, id 210)
curl -X POST http://localhost:8080/api/employee \
  -H "Content-Type: application/json" \
  -d '{"id":210,"firstName":"Jean","lastName":"Picard","jobID":{"id":"FI_ACCOUNT"},"email":"JPICARD","phoneNumber":"515.124.4567"}'
```

---

## 5. Nota sobre orden en `Service_Buscar`
En la página 5 del enunciado se menciona *"ordenados de forma descendente"*, pero el ejemplo de respuesta del mismo PDF (`Britney` antes que `Bruce`) y la estructura base de `BuscarController.java` conservan el orden **ascendente** que entrega `service-employee-hr`. Si se requiere estrictamente orden descendente, basta con añadir `Collections.reverse(buscarempleado);` antes de `return gson.toJson(buscarempleado);` en `BuscarController.java`.
