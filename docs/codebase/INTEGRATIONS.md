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

## Extended Sections: Endpoint-by-Endpoint Audit vs Official SUNAT SIRE API

Comparison of current `sunat_sire_dart` routes/contracts against SUNAT's official *Manual de Servicios Web API - SIRE (RVIE & RCE)* and *RS N° 112-2021/SUNAT / RS N° 040-2022/SUNAT*:

| Operation | Implemented in `sunat_sire_dart` | Official SUNAT SIRE API Specification | Gap / Status |
|-----------|----------------------------------|---------------------------------------|--------------|
| **OAuth 2.0 Token** | `POST .../v1/clientessol/{clientId}/oauth2/token/` (`grant_type=password`, `scope=https://api-sire.sunat.gob.pe`, `username={RUC}{usuarioSol}`) | Same endpoint and form-urlencoded parameters; returns `access_token` | **Aligned** (minor: `SireToken` defaults `tokenType` to lowercase `'bearer'`; standard HTTP header uses `'Bearer'`). |
| **Query Periods (Padrón)** | *Not implemented* | `GET /libros/rvierce/padron/web/omisos/{codLibro}/periodos` (`140000` RVIE, `080000` RCE) | **Missing endpoint** (cannot list active/open `perTributario` periods). |
| **RVIE Export Proposal** | `GET /libros/rvie/propuesta/web/propuesta/{per}/exportapropuesta` (no query params) | `GET /libros/rvie/propuesta/web/propuesta/{per}/exportapropuesta?codTipoArchivo=0&...` | **Partial**: `codTipoArchivo` (`0`=TXT, `1`=CSV) is required by SUNAT, plus optional filters (`fecDocumentoDesde`, `mtoTotalDesde`, `codTipoCDP`, etc.). |
| **RCE Export Proposal** | `GET /libros/rce/propuesta/web/propuesta/{per}/exportapropuesta` | `GET /libros/rce/propuesta/web/propuesta/{per}/exportacioncomprobantepropuesta?codTipoArchivo=0&codOrigenEnvio=2...` | **Broken route & missing params**: RCE uses `exportacioncomprobantepropuesta`, not `exportapropuesta`, and requires `codTipoArchivo` & `codOrigenEnvio`. |
| **RVIE Accept Proposal** | `POST /libros/rvie/propuesta/web/propuesta/{per}/aceptapropuesta` (`codOrigenEnvio: '1'`) | `POST /libros/rvie/propuesta/web/propuesta/{per}/aceptapropuesta` | **Partial**: SUNAT API manual specifies `codOrigenEnvio='2'` for Web Service API (`'1'` = SOL Portal) and empty/query params depending on version. |
| **RCE Accept Proposal** | `POST /libros/rce/propuesta/web/registroslibros/{per}/aceptarpropuesta` | `POST /libros/rce/propuesta/web/registroslibros/{per}/aceptarpropuesta` | **Partial**: Verify `codOrigenEnvio` (`'2'` = API) and query/body contract for RCE with/without credit alerts. |
| **Replace Proposal (RVIE & RCE)** | `POST multipart/form-data` to `/libros/{rvie\|rce}/propuesta/web/propuesta/{per}/reemplazapropuesta` | **TUS.io Resumable Upload** (`POST` + `PATCH` or creation-with-upload) at `/libros/rvierce/receptorpropuesta/web/propuesta/upload` with `Tus-Resumable: 1.0.0`, `Upload-Length`, `Upload-Metadata` | **Critical divergence**: SUNAT SIRE bulk file reception uses tus.io protocol on `rvierce/receptorpropuesta`, not standard `multipart/form-data` on `reemplazapropuesta`. |
| **Ticket Status Query** | `GET /gestionprocesos/web/consulta/ticket/{numTicket}` | `GET /libros/rvierce/gestionprocesosmasivos/web/masivo/consultaestadotickets?perIni=...&perFin=...&page=1&perPage=20&numTicket=...` | **Broken route & contract**: Missing `/libros/rvierce/gestionprocesosmasivos/web/masivo/` prefix, required `perIni`/`perFin`/`page`/`perPage` params, and `SireEstadoTicket` only maps `01..04` whereas SUNAT returns `00..06` (`05`=Procesado con errores, `06`=Terminado). |
| **Ticket File Download** | `GET /gestionprocesos/web/descarga/ticket/{numTicket}/archivo/{nom}` | `GET /libros/rvierce/gestionprocesosmasivos/web/masivo/archivoreporte?nomArchivoReporte=...&codTipoArchivoReporte=...&codLibro=...` | **Broken route & query params**: Path-based URL in code does not match SUNAT's query-parameter endpoint `archivoreporte`. |
| **Proposal Summary** | `GET /libros/{rvie\|rce}/propuesta/web/propuesta/{per}/resumen` | `GET /libros/rvierce/resumen/web/resumencomprobantes/{per}/{codTipoResumen}/{codTipoArchivo}/exporta?codLibro=...` | **Divergent route**: SUNAT centralizes summaries under `/libros/rvierce/resumen/web/resumencomprobantes/...`. |
| **Pagination Params** | Sends `?numPagina=1&numRegPorPagina=100` (`SirePaginacion`) | SUNAT SIRE endpoints expect `?page=1&perPage=100` | **Mismatch**: Note `SirePaginacion.desdeJson` reads `page`/`perPage` as fallback, but `aParametrosConsulta()` emits `numPagina`/`numRegPorPagina`. |
| **Flat-File Naming (RS 112-2021)** | Generates **35-char** base: `LE` + `RUC(11)` + `YYYYMM(6)` + `00` + `LIBRO(6)` + `00` + `OPERA(2)` + `CONT(1)` + `MON(1)` + `12` | Exact **33-char** base: `LE` + `RUC(11)` + `YYYYMM(6)` + `00` + `LIBRO(6)` + `OPORTUNIDAD(2)` + `OPERACION(1)` + `CONT(1)` + `MON(1)` + `2` | **Bug**: Extra `'00'` inserted before `codigoOperacion` (pos 28-29) shifts length from 33 to 35 chars, causing immediate filename rejection by SUNAT. |
| **Missing SIRE Workflows** | Only 6 RVIE + 7 RCE basic methods | Complement proposal, Inclusion/Exclusion, Non-domiciled upload (`080500` Anexo 9), Exchange rate load, Subsequent Adjustments (*Ajustes Posteriores* PLE/SIRE), Preliminary deletion, Inconsistencies, CAR & Casillas reports, Constancia de Recepción | **Missing features** across both RVIE and RCE lifecycles. |
