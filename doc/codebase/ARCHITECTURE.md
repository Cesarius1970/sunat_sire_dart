# Architecture

## Core Sections (Required)

### 1) Architectural Style

- Primary style: Facade + Service-Layer REST Client with Domain Generator Utilities.
- Why this classification: `SireCliente` acts as a unified facade (`lib/src/sire_cliente.dart`) instantiating and exposing decoupled abstract service contracts (`SireServicioAutenticacion`, `SireRvieServicio`, `SireRceServicio`, `SireTicketServicio`) backed by a shared HTTP transport (`SireClienteHttp`) and stateless flat-file/ZIP builders (`lib/src/generador/`).
- Primary constraints:
  1. Pure Dart cross-platform compatibility (`package:http` + `package:archive`, no `dart:io` socket bindings).
  2. Strict environment-based certificate policy (`SireCertificadoDigital` rejects mock certificates in Production).
  3. Spanish domain nomenclature with `Sire` prefix while preserving exact SUNAT JSON keys (`numTicket`, `mtoBiGravada`, `perTributario`).

### 2) System Flow

```text
[SireCliente] -> [SireRvieServicio / SireRceServicio] -> [SireGeneradorTrama + SireEmpaquetadorZip] -> [SireClienteHttp] -> [SireServicioAutenticacion] -> [SUNAT API -> SireRespuestaApi<T>]
```

1. **Initialization:** Caller constructs `SireCliente.produccion(...)` or `SireCliente.pruebas(...)` with `SireCredenciales`, wiring `SireConfiguracion`, `SireServicioAutenticacionImpl`, `SireClienteHttp`, and book services (`lib/src/sire_cliente.dart`).
2. **Domain Invocation & Payload Prep:** Caller invokes a domain operation such as `cliente.rvie.reemplazarPropuesta(...)`. For file operations, the service builds the filename (`SireNomenclaturaArchivo`), pipe-delimited text (`SireGeneradorTrama`), and in-memory ZIP (`SireEmpaquetadorZip`) (`lib/src/rvie/sire_rvie_servicio.dart`).
3. **Certificate Guard:** `SireClienteHttp.resolverCertificado(...)` enforces non-null, non-mock `SireCertificadoDigital` in `SireEntorno.produccion` or injects `SireCertificadoDigital.mockPruebas()` in `SireEntorno.pruebas` (`lib/src/comunicacion/sire_cliente_http.dart`).
4. **OAuth2 Token Resolution:** `SireClienteHttp` calls `servicioAutenticacion.obtenerToken()`, returning the cached `SireToken` if valid (>60s remaining) or posting `grant_type=password` to `urlSeguridad/{clientId}/oauth2/token/` (`lib/src/autenticacion/sire_servicio_autenticacion.dart`).
5. **Transport & Wrapping:** `SireClienteHttp` sends the HTTP request with `Authorization` header and timeout; the service parses the HTTP 200 payload into typed models (`SireTicket`, `SireComprobante`, `SirePropuestaResumen`) wrapped in `SireRespuestaApi<T>`.
6. **Async Ticket Polling:** For ticketed operations, caller invokes `cliente.tickets.esperarTicket(...)` which polls `consultarEstadoTicket` every 3s (default) until `estaTerminado` or timeout (`lib/src/tickets/sire_ticket_servicio.dart`).

### 3) Layer/Module Responsibilities

| Layer or module | Owns | Must not own | Evidence |
|-----------------|------|--------------|----------|
| Facade (`SireCliente`) | Dependency wiring, `.produccion()` / `.pruebas()` factories, `cerrar()` lifecycle | Endpoint paths, JSON decoding, flat-file formatting | `lib/src/sire_cliente.dart` |
| Auth (`autenticacion/`) | OAuth 2.0 password grant, in-memory `_tokenCache`, 60s expiry buffer | SIRE book endpoints, certificate validation | `lib/src/autenticacion/sire_servicio_autenticacion.dart`, `lib/src/autenticacion/sire_token.dart` |
| Transport (`comunicacion/`) | Bearer header injection, `get`/`postJson`/`postArchivo`, timeout, `resolverCertificado` | Business rules, flat-file pipe layout, JSON-to-DTO mapping | `lib/src/comunicacion/sire_cliente_http.dart` |
| Security (`seguridad/`) | X.509/PKCS#12 metadata wrapper, Production mock block, `sunat_cpe_dart` conversion | Actual TLS handshake or cryptographic XML/ZIP signing | `lib/src/seguridad/sire_certificado_digital.dart` |
| Domain Services (`rvie/`, `rce/`, `tickets/`) | Endpoint routing, orchestrating flat-file/ZIP creation, mapping HTTP responses to `SireRespuestaApi<T>` | Token caching or raw `http.Client` lifecycle | `lib/src/rvie/sire_rvie_servicio.dart`, `lib/src/rce/sire_rce_servicio.dart`, `lib/src/tickets/sire_ticket_servicio.dart` |
| Generators (`generador/`) | Filename formatting, pipe-delimited `|` serialization, UTF-8 ZIP compression/extraction | Network I/O, credentials, or environment state | `lib/src/generador/sire_nomenclatura_archivo.dart`, `lib/src/generador/sire_generador_trama.dart` |
| Models & Catalogs (`modelos/`, `catalogos/`) | Immutable DTOs, JSON serialization (`desdeJson`/`aJson`), SUNAT catalog enums | Stateful services or HTTP calls | `lib/src/modelos/sire_comprobante.dart`, `lib/src/catalogos/sire_catalogos.dart` |

### 4) Reused Patterns

| Pattern | Where found | Why it exists |
|---------|-------------|---------------|
| Facade | `lib/src/sire_cliente.dart` | Single ergonomic entry point (`cliente.rvie`, `cliente.rce`, `cliente.tickets`) |
| Abstract Interface + `Impl` | `SireServicioAutenticacion`, `SireRvieServicio`, `SireRceServicio`, `SireTicketServicio` | Decouples contracts for mocking and future SUNAT API version changes |
| Result Wrapper (`SireRespuestaApi<T>`) | `lib/src/modelos/sire_respuesta_api.dart` | Returns HTTP status, error message, and raw body without throwing on non-200 SIRE responses |
| Bidirectional Adapter | `SireCertificadoDigital.desdeCpeCertificado` / `aCpeCertificado` | Shares certificate instances seamlessly with `package:sunat_cpe_dart` |
| Constructor Dependency Injection | `SireCliente(..., clienteHttp: mockClient)` | Enables deterministic unit testing with `package:http/testing.dart` `MockClient` |

### 5) Known Architectural Risks

- **Certificate validated in-memory but never bound to TLS/signing:** `SireClienteHttp` validates `SireCertificadoDigital` via `resolverCertificado(...)`, yet `package:http` `Client` is never configured with a `SecurityContext` (mTLS) nor is any payload signed (`lib/src/comunicacion/sire_cliente_http.dart`). Note: SUNAT's REST SIRE API uses OAuth 2.0 Bearer tokens rather than mTLS/XMLDSig, creating an architectural mismatch between the certificate requirement and actual wire protocol.
- **Protocol & endpoint divergence against SUNAT SIRE v1 specification:** File uploads (`reemplazarPropuesta`) use `multipart/form-data` against `/libros/{rvie|rce}/propuesta/web/propuesta/{periodo}/reemplazapropuesta`, whereas SUNAT's SIRE API uses tus.io resumable upload headers (`Tus-Resumable: 1.0.0`, `Upload-Metadata`) on `/libros/rvierce/receptorpropuesta/web/propuesta/upload`; ticket queries and filename length (35 vs 33 chars) also diverge (detailed in `INTEGRATIONS.md` and `CONCERNS.md`).
- **Dual `http.Client` leak when default client is used:** If `clienteHttp` is `null` in `SireCliente`, `SireServicioAutenticacionImpl` and `SireClienteHttp` each instantiate a separate `http.Client()`, and `SireCliente.cerrar()` only closes `SireClienteHttp`'s client (`lib/src/sire_cliente.dart`).
- **No automatic 401 token refresh retry:** If SUNAT revokes a token before `expiresIn`, `SireClienteHttp` does not intercept HTTP 401 to call `obtenerToken(forzarRenovacion: true)`.

### 6) Evidence

- `lib/src/sire_cliente.dart`
- `lib/src/autenticacion/sire_servicio_autenticacion.dart`
- `lib/src/comunicacion/sire_cliente_http.dart`
- `lib/src/seguridad/sire_certificado_digital.dart`
- `lib/src/rvie/sire_rvie_servicio.dart`
- `lib/src/rce/sire_rce_servicio.dart`
- `lib/src/tickets/sire_ticket_servicio.dart`
