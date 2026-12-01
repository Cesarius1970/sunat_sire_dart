# External Integrations

## Core Sections (Required)

### 1) Integration Inventory

| System | Type (API/DB/Queue/etc) | Purpose | Auth model | Criticality | Evidence |
|--------|---------------------------|---------|------------|-------------|----------|
| SUNAT API Seguridad (`api-seguridad.sunat.gob.pe`) | External REST API | Issue OAuth 2.0 Bearer access tokens (`grant_type=password`) using SOL credentials + `client_id` / `client_secret` | OAuth 2.0 Password Grant (`application/x-www-form-urlencoded`) | High | `lib/src/config/sire_entorno.dart`, `lib/src/autenticacion/sire_servicio_autenticacion.dart` |
| SUNAT API SIRE Producción (`api-sire.sunat.gob.pe/v1/contribuyente/migeigv`) | External REST API | Production RVIE (`140400`) and RCE (`080400` / `080500`) proposals, replacements, preliminaries, and tickets | OAuth 2.0 `Bearer` token (+ local `SireCertificadoDigital` guard) | High | `lib/src/config/sire_entorno.dart`, `lib/src/comunicacion/sire_cliente_http.dart` |
| SUNAT API SIRE Pruebas (`api-sire-beta.sunat.gob.pe/v1/contribuyente/migeigv`) | External REST API | Beta/homologation target configured for `SireEntorno.pruebas` (note: public availability on SUNAT infrastructure is unverified/unreliable; see Extended Section) | OAuth 2.0 `Bearer` token | Medium | `lib/src/config/sire_entorno.dart` |
| `sunat_cpe_dart` (`^0.1.0`) | Dart Package Integration | Bidirectional conversion between `SireCertificadoDigital` and `CPE_CertificadoDigital` | In-memory object adapter | Low | `pubspec.yaml`, `lib/src/seguridad/sire_certificado_digital.dart` |

### 2) Data Stores

| Store | Role | Access layer | Key risk | Evidence |
|-------|------|--------------|----------|----------|
| In-memory `_tokenCache` (`SireToken?`) | Caches active OAuth 2.0 Bearer token until `expiresIn - 60s` | `SireServicioAutenticacionImpl` | Lost on process restart; not shared across isolates/instances; stale if revoked server-side before TTL | `lib/src/autenticacion/sire_servicio_autenticacion.dart`, `lib/src/autenticacion/sire_token.dart` |

*(No SQL/NoSQL databases, disk caches, or message queues are used.)*

### 3) Secrets and Credentials Handling

- Credential sources: Passed in-memory by consumer via `SireCredenciales` (`ruc`, `usuarioSol`, `claveSol`, `clientId`, `clientSecret`) and `SireCertificadoDigital` (`certificadoBase64`, `clavePrivadaPem`, `clave`, `bytesCertificado`).
- Hardcoding checks: No real credentials hardcoded in `lib/`; `test/` and `example/` use synthetic test values (`20600000001`, `MODDATOS`, `SireCertificadoDigital.mockPruebas()`).
- Rotation or lifecycle notes: `SireToken` auto-renews 60 seconds prior to `expiresIn`; `limpiarSesion()` clears `_tokenCache` manually. Client secret / SOL rotation requires instantiating a new `SireCliente` with updated `SireConfiguracion`.

### 4) Reliability and Failure Behavior

- Retry/backoff behavior: **None** on HTTP transport or 401/429/5xx responses. Fixed-interval polling (`intervalo = 3s`, `timeout = 2m`) exists only in `SireTicketServicioImpl.esperarTicket(...)`.
- Timeout policy: Configured globally on `SireConfiguracion.tiempoEspera` (default `60s`), applied via `.timeout(...)` on `obtenerToken`, `get`, `postJson`, and `postArchivo`.
- Circuit-breaker or fallback behavior: None.

### 5) Observability for Integrations

- Logging around external calls: **No** (`SireClienteHttp` and services do not log requests, status codes, or latencies).
- Metrics/tracing coverage: **No** OpenTelemetry, metrics, or request-ID propagation.
- Missing visibility gaps: No request/response interceptor hooks, no correlation of SUNAT `errors` array (`cod` / `msg` in HTTP 422 responses), and no polling attempt telemetry in `esperarTicket`.

### 6) Evidence

- `lib/src/config/sire_entorno.dart`
- `lib/src/autenticacion/sire_servicio_autenticacion.dart`
- `lib/src/comunicacion/sire_cliente_http.dart`
- `lib/src/rvie/sire_rvie_servicio.dart`
- `lib/src/rce/sire_rce_servicio.dart`
- `lib/src/tickets/sire_ticket_servicio.dart`

---

## Extended Sections: Endpoint-by-Endpoint Audit vs Official SUNAT SIRE API (Actualizado v0.2.0)

Comparison of `sunat_sire_dart` v0.2.0 routes/contracts against SUNAT's official *Manual de Servicios Web API - SIRE (RVIE & RCE)* and *RS N° 112-2021/SUNAT / RS N° 040-2022/SUNAT*:

| Operation | Implemented in `sunat_sire_dart` (v0.2.0) | Official SUNAT SIRE API Specification | Status |
|-----------|-------------------------------------------|---------------------------------------|--------|
| **OAuth 2.0 Token** | `POST .../v1/clientessol/{clientId}/oauth2/token/` (`grant_type=password`, `Bearer` default, single HTTP 401 retry) | Same endpoint and form-urlencoded parameters; returns `access_token` | **Aligned** |
| **Query Periods (Padrón)** | `GET /libros/rvierce/padron/web/omisos/{codLibro}/periodos` (`SirePadronServicio`) | Same (`140000` RVIE, `080000` RCE) | **Aligned** |
| **RVIE Export Proposal** | `GET /libros/rvie/propuesta/web/propuesta/{per}/exportapropuesta?codTipoArchivo=0&...` | Same (`codTipoArchivo`: `0`=TXT, `1`=CSV + filtros) | **Aligned** |
| **RCE Export Proposal** | `GET /libros/rce/propuesta/web/propuesta/{per}/exportacioncomprobantepropuesta?codTipoArchivo=0&codOrigenEnvio=2&...` | Same | **Aligned** |
| **RVIE Accept Proposal** | `POST /libros/rvie/propuesta/web/propuesta/{per}/aceptapropuesta` (`codOrigenEnvio: '2'`) | Same | **Aligned** |
| **RCE Accept Proposal** | `POST /libros/rce/propuesta/web/registroslibros/{per}/aceptarpropuesta` (`codOrigenEnvio: '2'`) | Same | **Aligned** |
| **Replace / Complement / Adjustments / Non-Domiciled (TUS 1.0.0)** | `POST` + chunked `PATCH` (`Tus-Resumable: 1.0.0`, `Upload-Length`, Base64 `Upload-Metadata`) at `/libros/rvierce/receptorpropuesta/web/propuesta/upload` | Same TUS 1.0.0 endpoint & metadata | **Aligned** |
| **Ticket Status Query** | `GET /libros/rvierce/gestionprocesosmasivos/web/masivo/consultaestadotickets?numTicket=...&page=1&perPage=20` (`00..06`) | Same endpoint, query params, and state codes `00..06` | **Aligned** |
| **Ticket File Download** | `GET /libros/rvierce/gestionprocesosmasivos/web/masivo/archivoreporte?nomArchivoReporte=...&codTipoArchivoReporte=01&numTicket=...` | Same query-parameter endpoint | **Aligned** |
| **Proposal Summary** | `GET /libros/rvierce/resumen/web/resumencomprobantes/{per}/{codTipoResumen}/{codTipoArchivo}/exporta?codLibro=...` | Same centralized `rvierce/resumen` endpoint | **Aligned** |
| **Pagination Params** | Sends `?page=1&perPage=100` (`SirePaginacion`) | Same | **Aligned** |
| **Flat-File Naming (RS 112-2021)** | Exact **33-char** base (`LE`+`RUC(11)`+`YYYYMM(6)`+`00`+`LIBRO(6)`+`CC(2)`+`O(1)`+`I(1)`+`M(1)`+`2`) + optional `NN` for `CC=03` | Exact **33-char** base (+ `NN` when `CC=03`) | **Aligned** |
| **Extended SIRE Workflows** | `incluirExcluirComprobantes*`, `eliminarPreliminar*`, `consultarInconsistencias*`, `descargarConstancia*`, `cargarNoDomiciliados` (`080500` Anexo 9), `registrarAjustesPosteriores*` | Corresponding SIRE RVIE/RCE operations | **Aligned** |
