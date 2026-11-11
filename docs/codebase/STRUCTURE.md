# Codebase Structure

## Core Sections (Required)

### 1) Top-Level Map

| Path | Purpose | Evidence |
|------|---------|----------|
| `lib/` | Public package barrel (`sunat_sire_dart.dart`) and internal implementation modules (`lib/src/`) | `lib/sunat_sire_dart.dart` |
| `test/` | Unit test suite covering configuration, certificates, catalogs, flat-file/ZIP generation, and mocked HTTP flows | `test/sunat_sire_dart_test.dart` |
| `example/` | Runnable usage demonstration initializing `SireCliente.pruebas` and generating RVIE flat-file payloads | `example/sunat_sire_dart_example.dart` |
| `doc/` | Project governance documentation: prompt interaction log (`HISTORICO_PROMPTS.md`) and technical manual (`MANUAL_TECNICO.md`) | `doc/HISTORICO_PROMPTS.md`, `doc/MANUAL_TECNICO.md` |
| `docs/codebase/` | Automated codebase knowledge and architecture analysis artifacts | `docs/codebase/.codebase-scan.txt` |
| `AGENTS.md` / `GEMINI.md` | Mandatory project rules (Spanish naming, `Sire` prefix, Conventional Commits, mandatory commit per turn) | `AGENTS.md`, `GEMINI.md` |
| `pubspec.yaml` | Dart package manifest, SDK constraint, dependencies, and pub.dev metadata | `pubspec.yaml` |

### 2) Entry Points

- Main runtime entry: `lib/sunat_sire_dart.dart` (library barrel exporting `SireCliente` and all public types).
- Secondary entry points (worker/cli/jobs): `example/sunat_sire_dart_example.dart` (demo CLI script) and `test/sunat_sire_dart_test.dart` (test suite).
- How entry is selected (script/config): Consumers import `package:sunat_sire_dart/sunat_sire_dart.dart` as standard Dart library convention resolved via `pubspec.yaml`.

### 3) Module Boundaries

| Boundary | What belongs here | What must not be here |
|----------|-------------------|------------------------|
| `lib/src/config/` | Environment URLs (`SireEntorno`), SOL/OAuth credentials (`SireCredenciales`), timeout/header config (`SireConfiguracion`) | HTTP calls, business logic, or flat-file formatting |
| `lib/src/seguridad/` | Certificate container (`SireCertificadoDigital`), environment mock guard, `sunat_cpe_dart` adapter | Direct network transport or OAuth token exchange |
| `lib/src/autenticacion/` | OAuth 2.0 token model (`SireToken`), token request/caching (`SireServicioAutenticacionImpl`) | Book-specific (RVIE/RCE) endpoint paths or payload parsing |
| `lib/src/comunicacion/` | Authenticated HTTP wrapper (`SireClienteHttp`) handling `Bearer` headers, JSON POST, and multipart uploads | Domain model serialization or flat-file pipe generation |
| `lib/src/catalogos/` | SUNAT parametric enums (`SireCatalogo01..07`, customs, statuses, adjustment types) | Mutable state, I/O, or HTTP logic |
| `lib/src/modelos/` | DTOs for tickets, vouchers (`SireComprobante`), summaries, pagination, and `SireRespuestaApi<T>` | Network calls or certificate validation |
| `lib/src/generador/` | File naming (`SireNomenclaturaArchivo`), pipe-delimited builders (`SireGeneradorTrama`), ZIP utility (`SireEmpaquetadorZip`) | HTTP requests or OAuth state |
| `lib/src/rvie/`, `lib/src/rce/`, `lib/src/tickets/` | Domain service contracts and concrete REST implementations for sales, purchases, and async ticket polling | Direct OAuth token management (delegated to `SireClienteHttp`) |
| `lib/src/sire_cliente.dart` | Unified facade (`SireCliente`) wiring auth, HTTP helper, RVIE, RCE, and ticket services | Endpoint-specific URL strings or raw JSON parsing |

### 4) Naming and Organization Rules

- File naming pattern: `snake_case` in Spanish prefixed with `sire_` inside `lib/src/` (e.g., `sire_cliente_http.dart`, `sire_rce_servicio.dart`, `sire_catalogo_01_tipo_documento.dart`).
- Directory organization pattern: Feature and domain-layer hybrid under `lib/src/` (`config`, `seguridad`, `autenticacion`, `comunicacion`, `catalogos`, `modelos`, `generador`, `rvie`, `rce`, `tickets`).
- Import aliasing or path conventions: Internal files in `lib/src/` use relative imports (`../modelos/sire_ticket.dart`); external package `sunat_cpe_dart` is aliased as `cpe` and `package:http/http.dart` as `http`; sub-barrels (`sire_catalogos.dart`, `sire_modelos.dart`, `sire_generador.dart`) aggregate exports for `lib/sunat_sire_dart.dart`.

### 5) Evidence

- `docs/codebase/.codebase-scan.txt`
- `lib/sunat_sire_dart.dart`
- `lib/src/sire_cliente.dart`
- `lib/src/catalogos/sire_catalogos.dart`
- `lib/src/modelos/sire_modelos.dart`
- `lib/src/generador/sire_generador.dart`
