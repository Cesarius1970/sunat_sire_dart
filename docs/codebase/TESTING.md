# Testing Patterns

## Core Sections (Required)

### 1) Test Stack and Commands

- Primary test framework: `package:test` (`^1.25.6`)
- Assertion/mocking tools: Built-in `package:test` matchers (`expect`, `equals`, `isTrue`, `throwsA`) + `MockClient` from `package:http/testing.dart`
- Commands:

```bash
dart test
dart test test/sunat_sire_dart_test.dart
dart test --coverage=coverage
```

*(Note: No separate integration/e2e test suite or `package:coverage` dev dependency is currently configured in `pubspec.yaml`.)*

### 2) Test Layout

- Test file placement pattern: Dedicated top-level `test/` directory (`test/sunat_sire_dart_test.dart`).
- Naming convention: `<feature_or_package>_test.dart` (currently a single monolithic file with 5 `group(...)` blocks and 13 `test(...)` cases).
- Setup files and where they run: No global `dart_test.yaml` or `setUp`/`tearDown` hooks; test fixtures (`SireCredenciales`, `MockClient`) are instantiated inline per `group` or `test`.

### 3) Test Scope Matrix

| Scope | Covered? | Typical target | Notes |
|-------|----------|----------------|-------|
| Unit | Yes | `SireCredenciales`, `SireEntorno`, `SireCertificadoDigital`, `SireCatalogo01..07`, `SireNomenclaturaArchivo`, `SireGeneradorTrama`, `SireEmpaquetadorZip`, `SireServicioAutenticacionImpl`, `SireRvieServicioImpl` | 13 tests passing (`dart test`) |
| Integration | No | Live SUNAT `api-seguridad` / `api-sire` or `api-sire-beta` | All HTTP calls are intercepted by in-memory `MockClient` |
| E2E | No | Full OAuth2 -> Export -> TUS Upload -> Ticket Poll -> Download against SUNAT | Not present (`[TODO]`) |

### 4) Mocking and Isolation Strategy

- Main mocking approach: Constructor injection of `http.Client` (`MockClient((request) async => ...)`) into `SireServicioAutenticacionImpl`, `SireCliente.pruebas`, and `SireCliente.produccion`.
- Isolation guarantees: Each `test(...)` creates its own `MockClient` and `SireCliente` instance, avoiding shared `_tokenCache` state across tests.
- Common failure mode in tests: Mock URL matchers use loose substring checks (e.g., `request.url.path.contains('/aceptapropuesta')`), which pass against self-defined routes without validating exact official SUNAT SIRE URI schemas, TUS headers, or 33-character filename lengths (test asserts 35-char `'LE206000000012026090014040000021112.zip'`).

### 5) Coverage and Quality Signals

- Coverage tool + threshold: `[TODO]` — No coverage package or minimum threshold is enforced; no CI workflow (`.github/workflows/`) exists.
- Current reported coverage: `[TODO]` (not measured in repo; 13/13 unit tests pass).
- Known gaps/flaky areas:
  - Zero tests for `SireRceServicioImpl` (purchases, non-domiciled, RCE flat-file `generarTramaRce`).
  - Zero tests for `SireTicketServicioImpl` (`consultarEstadoTicket`, `esperarTicket` polling/timeout, `descargarArchivoReporte`).
  - Zero tests for `SirePropuestaResumen`, `SirePaginacion`, `SireCatalogoAduana`, `SireCatalogoEstadoComprobante`, `SireCatalogoTipoAjuste`.
  - Zero negative HTTP tests (401 expired token, 422 SUNAT validation error, 500 server error, malformed JSON, timeout).

### 6) Evidence

- `pubspec.yaml`
- `test/sunat_sire_dart_test.dart`
- `docs/codebase/.codebase-scan.txt`
