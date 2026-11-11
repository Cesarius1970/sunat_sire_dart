# Coding Conventions

## Core Sections (Required)

### 1) Naming Rules

| Item | Rule | Example | Evidence |
|------|------|---------|----------|
| Files | Spanish `snake_case` with `sire_` prefix for domain modules | `sire_cliente_http.dart`, `sire_rce_servicio.dart` | `lib/src/comunicacion/sire_cliente_http.dart`, `AGENTS.md` |
| Functions/methods | Spanish `lowerCamelCase`; JSON keys preserve exact SUNAT API names | `consultarPropuesta`, `esperarTicket`, `desdeJson`, `aJson` | `lib/src/rvie/sire_rvie_servicio.dart`, `lib/src/modelos/sire_ticket.dart` |
| Types/interfaces | Spanish `UpperCamelCase` prefixed with `Sire` (enums, classes, exceptions) | `SireCliente`, `SireComprobante`, `SireExcepcionHttp` | `lib/src/sire_cliente.dart`, `AGENTS.md` |
| Private members | Leading underscore `_` per Dart privacy semantics | `_clienteInterno`, `_tokenCache`, `_configuracion` | `lib/src/autenticacion/sire_servicio_autenticacion.dart` |
| Constants/JSON fields | LowerCamelCase enum values in Spanish; exact SUNAT contract keys on DTOs | `numTicket`, `fecInicio`, `mtoBiGravada`, `perTributario` | `lib/src/modelos/sire_comprobante.dart`, `AGENTS.md` |

### 2) Formatting and Linting

- Formatter: Standard `dart format` (no custom `page_width` override).
- Linter: Dart analyzer configured via `analysis_options.yaml` including `package:lints/recommended.yaml` (`lints: ^6.0.0`).
- Most relevant enforced rules: Recommended Dart lints (type safety, `const` constructors where applicable, `@override` annotations, library directives with triple-slash DartDoc `///`).
- Run commands: `dart analyze` and `dart format --output=none --set-exit-if-changed .`

### 3) Import and Module Conventions

- Import grouping/order: `dart:` SDK imports first (`dart:async`, `dart:convert`), followed by `package:` imports (`package:http/http.dart`), then relative internal imports (`../modelos/sire_ticket.dart`).
- Alias vs relative import policy: Relative imports inside `lib/src/`; `package:sunat_sire_dart/sunat_sire_dart.dart` in `test/` and `example/`; `http` and `cpe` namespace aliases for external HTTP and CPE packages.
- Public exports/barrel policy: Single top-level public barrel `lib/sunat_sire_dart.dart` re-exporting domain sub-barrels (`sire_catalogos.dart`, `sire_modelos.dart`, `sire_generador.dart`) and service files. Every source file starts with a 2-line copyright header for César A Vergara Buenaventura (except `lib/src/sunat_sire_dart_base.dart`).

### 4) Error and Logging Conventions

- Error strategy by layer:
  - **Auth & Security & Transport setup:** Throw typed custom exceptions implementing `Exception`: `SireExcepcionAutenticacion`, `SireExcepcionCertificado`, `SireExcepcionHttp` (defined, though `SireClienteHttp` currently returns raw `http.Response` and lets timeouts/network errors bubble).
  - **Domain Services (`rvie`, `rce`, `tickets`):** Catch HTTP non-200 status codes and return structured `SireRespuestaApi.fallida(...)` with `esExitosa: false`, `codigoEstadoHttp`, and `cuerpoOriginal` instead of throwing. Uncaught `jsonDecode` or socket exceptions propagate to caller.
- Logging style and required context fields: Zero logging statements in `lib/` (no `print` or `package:logging`); `print` is used only in `example/sunat_sire_dart_example.dart`.
- Sensitive-data redaction rules: None implemented; `SireCredenciales` has no custom `toString()`, and raw HTTP error bodies are embedded directly in exception/failure strings (`[TODO]` if structured logging is added).

### 5) Testing Conventions

- Test file naming/location rule: Located in `test/` with `_test.dart` suffix (`test/sunat_sire_dart_test.dart`), organized by Spanish `group(...)` and `test(...)` blocks.
- Mocking strategy norm: In-memory HTTP mocking via `MockClient` from `package:http/testing.dart` injected into `SireServicioAutenticacionImpl` or `SireCliente.pruebas` / `SireCliente.produccion`.
- Coverage expectation: No automated threshold configured (`[TODO]`); project rules (`AGENTS.md`) require passing `dart analyze` and `dart test` before committing.

### 6) Evidence

- `AGENTS.md`
- `GEMINI.md`
- `analysis_options.yaml`
- `lib/sunat_sire_dart.dart`
- `lib/src/autenticacion/sire_servicio_autenticacion.dart`
- `lib/src/rvie/sire_rvie_servicio.dart`
- `test/sunat_sire_dart_test.dart`
