# Starter Karate DSL

Proyecto de **Charly Automatiza**, creado originalmente en [Twitch](https://www.twitch.tv/charlyautomatiza), para aprender automatización de APIs REST y GraphQL con Karate.

**Karate 2.1.5** · **Java 21+** · **JUnit 6** · Maven Wrapper.

El camino por defecto es reproducible: un mock local de Karate inicia en un puerto libre, ejecuta las pruebas por HTTP y se detiene. No necesitás Docker, tokens, servicios en Internet ni datos reales para ejecutar los escenarios. La primera descarga de Maven y dependencias sí requiere conectividad.

## 1. Empezar

Instalá un **JDK 21 o superior** (no solo un JRE): [Eclipse Temurin](https://adoptium.net/temurin/releases/). Comprobá `java -version` y `javac -version`, y configurá `JAVA_HOME` si corresponde.

```bash
git clone https://github.com/charlyautomatiza/starter-karate-dsl.git
cd starter-karate-dsl
./mvnw -B -ntp clean verify
```

En Windows con PowerShell, reemplazá `./mvnw` por `./mvnw.cmd`. El wrapper fija Maven 3.10.3 y verifica el SHA-256 de la distribución; no es necesario instalar Maven por separado. Ambos scripts incluyen un ajuste de seguridad sobre el wrapper 3.4.0: las credenciales quedan limitadas al origen inicial (esquema, host y puerto) y se rechazan las redirecciones de HTTPS a HTTP. Si se regenera el wrapper, conservar el ajuste o verificar que la versión nueva lo incorpora; ejecutar `bash scripts/test-wrapper-auth.sh` para comprobarlo.

## 2. Aprender a partir de los ejemplos

| Ejemplo | Qué demuestra | Archivo |
|---|---|---|
| Listar y consultar usuarios | Contrato JSON, `match each`, seleccionar por ID sin depender del orden | [users.feature](src/test/java/examples/users/users.feature) |
| Crear, consultar y eliminar | Reuso de setup con `call read`, capturar ID y `Location`, escenario autónomo | [users.feature](src/test/java/examples/users/users.feature), [create-user.feature](src/test/java/helpers/create-user.feature) |
| Datos inválidos y recursos ausentes | Particiones válidas/inválidas, `Scenario Outline`, 400/404 y contrato de error | [users.feature](src/test/java/examples/users/users.feature) |
| Acceso protegido | Header Bearer sintético, 401 y validación de respuesta autorizada | [users.feature](src/test/java/examples/users/users.feature) |
| Consultas GraphQL | Query inline y desde archivo, operación nombrada, variables, aserciones anidadas | [users-gql.feature](src/test/java/examples/usersgql/users-gql.feature) |
| Errores GraphQL | HTTP 200 **no** equivale a operación exitosa: comprobar `errors` y `data` | [users-gql.feature](src/test/java/examples/usersgql/users-gql.feature) |
| Consistencia eventual | `202 Accepted`, identificador de trabajo y polling con `retry until` y límite | [jobs.feature](src/test/java/examples/jobs/jobs.feature) |

El [mock](src/test/java/mocks/user-api.feature) es un doble de prueba con fixtures sintéticos; simula un subconjunto de contratos GraphQL, **no** implementa un motor ni un esquema GraphQL real. Los resultados prueban la lógica de los ejemplos contra el doble; no son una certificación de APIs externas.

## 3. Ejecutar lo que necesitás

```bash
# Suite completa
./mvnw -B -ntp clean test

# Smoke, escenarios negativos, REST o GraphQL
./mvnw test "-Dkarate.options=--tags @smoke"
./mvnw test "-Dkarate.options=--tags @negative"
./mvnw test "-Dkarate.options=--tags @rest"
./mvnw test "-Dkarate.options=--tags @graphql_examples"

# Comandos históricos conservados
./mvnw test "-Dkarate.options=--tags @create_user"
./mvnw test "-Dkarate.options=--tags @get_users"
./mvnw test "-Dkarate.options=--tags @run"

# Runners específicos, también utilizables desde el IDE
./mvnw test -Dtest=UsersRunner
./mvnw test -Dtest=UsersGqlRunner
```

`ExamplesTest` ejecuta en paralelo con cinco threads; un filtro que no selecciona escenarios falla explícitamente. Los runners específicos arrancan su propio mock y exponen nodos dinámicos en JUnit. El entorno local es el predeterminado: no se usa una API pública como fallback.

## 4. Reportes y debugging

- Reporte HTML de Karate: `target/karate-reports/karate-summary.html`.
- Reportes JUnit XML: `target/karate-reports/junit-xml/`; Cucumber JSON: `target/karate-reports/cucumber-json/`. Maven también genera los reportes de Surefire en `target/surefire-reports/`.
- En IntelliJ, importá el proyecto Maven, elegí JDK 21+ y ejecutá `ExamplesTest` o los runners por feature desde JUnit. El debugger de Java es útil para el runner o el mock.
- En VS Code, consultá la [guía oficial de Karate](https://docs.karatelabs.io/ide-support/vs-code/) y ejecutá el runner Maven para que exista la URL local antes de arrancar el feature. No asumas que ejecutar un feature suelto desde el editor arranca el mock.

Para aprender a leer un reporte rojo, existe un escenario deliberadamente fallido fuera de la suite principal. **Este comando debe fallar** y generar reportes separados; no usarlo como gate de CI:

```bash
./mvnw test -Dtest=FailureDemoRunner
```

Abrí `target/failure-demo-reports/karate-summary.html` para inspeccionar valores reales y esperados. Volvé a ejecutar la suite normal para trabajar con el gate verde.

## 5. CI y mantenimiento

[GitHub Actions](.github/workflows/karate-test-runner.yml) ejecuta `clean verify` en Linux y Windows (runner Windows Server 2025), con JDK 21 y 25, para cada push/PR y bajo demanda. Windows usa `mvnw.cmd` desde PowerShell y un directorio de distribución Maven nuevo; Linux usa `mvnw` y ejecuta la regresión de seguridad del instalador Java compartido. Conserva reportes como artefactos incluso si falla el test. No necesita endpoints públicos. [Dependabot](.github/dependabot.yml) propone actualizaciones semanales de Maven y Actions tras integrar esta configuración; no aprueba ni fusiona PRs.

Al cambiar Karate u otra dependencia:
1. Revisar [releases oficiales](https://github.com/karatelabs/karate/releases) y la [guía de migración v1 → v2](https://docs.karatelabs.io/getting-started/migration-from-v1/).
2. Verificar compatibilidad de Java, JUnit, plugins y acciones; no usar versiones dinámicas ni prereleases por defecto.
3. Ejecutar `./mvnw clean verify`, runners o tags afectados y `./mvnw dependency:tree`.
4. Revisar evidencia real, no publicar reportes con secretos ni reemplazar aserciones por esperas fijas.

### Qué cambió de Karate 1.5.0 a 2.1.5

- JDK 21+ y artefacto `karate-junit6`, con JUnit explícito alineado al POM de Karate.
- Runner nativo `io.karatelabs.core.Runner` y `SuiteResult`; `io.karatelabs.junit6.Karate` para runners dinámicos.
- Configuración de logging v2 y proveedor SLF4J Logback explícito alineado a Karate; no depende de GraalVM o de los imports `com.intuit.karate`.
- `@parallel=false` se reemplaza por `@lock` para recursos realmente compartidos (no se necesita en esta suite); cuerpos HTTP con Content-Type explícito; credenciales ficticias y sin desactivar el enmascarado.
- El ejemplo incorrecto de GraphQL ya no rompe el gate: sus tres filas son válidas, y la demostración fallida está aislada.

Las reglas para cualquier coding agent están en [AGENTS.md](AGENTS.md). Ver [Karate documentation](https://docs.karatelabs.io/) para profundizar.
