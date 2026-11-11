# Codebase Concerns

## Core Sections (Required)

### 1) Top Risks (Prioritized)

| Severity | Concern | Evidence | Impact | Suggested action |
|----------|---------|----------|--------|------------------|
| **High** | **File upload protocol mismatch (Multipart vs TUS.io):** `reemplazarPropuesta` (RVIE) and `reemplazarPropuestaCompras` (RCE) send `multipart/form-data` to `/reemplazapropuesta`, whereas SUNAT SIRE API requires the **TUS.io (`1.0.0`)** resumable upload protocol at `/libros/rvierce/receptorpropuesta/web/propuesta/upload` with Base64 `Upload-Metadata` | `lib/src/comunicacion/sire_cliente_http.dart`, `lib/src/rvie/sire_rvie_servicio.dart`, `lib/src/rce/sire_rce_servicio.dart` | Proposal replacement and bulk imports fail with HTTP 404/405 against live SUNAT servers | Implement a TUS 1.0.0 upload client method in `SireClienteHttp` targeting `rvierce/receptorpropuesta/web/propuesta/upload` |
| **High** | **35-char filename bug (RS 112-2021 requires 33 chars):** `SireNomenclaturaArchivo.generarNombreArchivo` hardcodes an extra `'00'` before `codigoOperacion` (`'00$codigoOperacion...12'`), producing 35 characters (`LE206000000012026090014040000021112`) instead of 33 (`LE2060000000120260900140400021112`) | `lib/src/generador/sire_nomenclatura_archivo.dart` (L43-46), `test/sunat_sire_dart_test.dart` (L111) | SUNAT parametric validator immediately rejects every uploaded ZIP/TXT due to invalid filename length and shifted opportunity code | Remove extra `'00'`, expose `oportunidad` (`01`/`02`/`03`), `indicadorOperacion` (`0`/`1`/`2`), and `correlativo` (`NN` for subsequent adjustments) |
| **High** | **Ticket query & download endpoints/states do not match SUNAT API:** `SireTicketServicioImpl` calls `/gestionprocesos/web/consulta/ticket/{id}` and `/descarga/ticket/...`, whereas SUNAT exposes `/libros/rvierce/gestionprocesosmasivos/web/masivo/consultaestadotickets` and `/archivoreporte` with query params; `SireEstadoTicket` also lacks codes `00`, `05`, `06` | `lib/src/tickets/sire_ticket_servicio.dart`, `lib/src/modelos/sire_ticket.dart` | Ticket polling (`esperarTicket`) and report downloads fail against real SUNAT API; status `'06'` (Terminado) falls back to `enProceso` causing infinite polling until timeout | Update routes, add `perIni`/`perFin`/`page`/`perPage`/`codTipoArchivoReporte` parameters, and align `SireEstadoTicket` with SUNAT's `00..06` state table |
| **High** | **Incomplete flat-file structures & hardcoded fields in RVIE/RCE:** `SireComprobante` lacks ~20 fields required for real accounting (export value, discounts, IVAP, ICBPER plastic bag tax, RCE mixed/non-credit tax bases, detractions, retentions, modified document references for credit/debit notes `07`/`08`, CAR auto-builder, date format `DD/MM/YYYY`), hardcoding `'0.00'` or `''` in `aTramaRvie()` and `generarTramaRce()`, and duplicating `nomRazonSocial` as both issuer and customer name | `lib/src/modelos/sire_comprobante.dart` (L174-213), `lib/src/generador/sire_generador_trama.dart` (L25-82) | Credit/debit notes, exports, detractions, ICBPER, and RCE mixed-credit purchases fail SUNAT validation or corrupt accounting data; issuer name is overwritten with client name | Split or enrich models for RVIE (Anexo 3, 40+ cols), RCE National (Anexo 11, 42+ cols), and RCE Non-Domiciled (Anexo 9, 36 cols), formatting dates strictly as `DD/MM/YYYY` |
| **High** | **Divergent RCE export, summary, pagination, and `codOrigenEnvio` contracts:** RCE export uses `/exportapropuesta` instead of `/exportacioncomprobantepropuesta`; `codTipoArchivo` is omitted; `SirePaginacion` sends `numPagina`/`numRegPorPagina` instead of `page`/`perPage`; `aceptarPropuesta` sends `codOrigenEnvio: '1'` (SOL web) instead of `'2'` (API) | `lib/src/rce/sire_rce_servicio.dart`, `lib/src/rvie/sire_rvie_servicio.dart`, `lib/src/modelos/sire_paginacion.dart` | RCE proposal export 404s; pagination parameters are ignored or rejected; summary endpoints diverge from `rvierce/resumen` | Align URI paths, query parameter keys (`page`, `perPage`, `codTipoArchivo`), and `codOrigenEnvio: '2'` |
| **Medium** | **Certificate parameter validated locally but unused on wire:** `SireCertificadoDigital` is required in Production for `aceptarPropuesta`, `reemplazarPropuesta`, and `registrarPreliminar`, yet SUNAT SIRE REST API authenticates solely via OAuth 2.0 Bearer tokens (unlike SOAP CPE which uses XMLDSig), and `SireClienteHttp` never attaches the certificate to TLS or payloads | `lib/src/seguridad/sire_certificado_digital.dart`, `lib/src/comunicacion/sire_cliente_http.dart` | Forces callers in Production to load a X.509 certificate that performs no cryptographic or network function in SIRE | Clarify with user (`[ASK USER]`) whether to keep as a policy guard, bind to `IOClient` `SecurityContext`, or make optional |
| **Medium** | **Unverified Beta host (`api-sire-beta.sunat.gob.pe`) & shared `urlSeguridad`:** SUNAT historically has not maintained a public SIRE Beta sandbox matching CPE's `e-beta` | `lib/src/config/sire_entorno.dart` | Calls in `SireEntorno.pruebas` against real network fail with DNS/connection errors unless mocked | Document sandbox limitation or allow custom base URL override in `SireConfiguracion` |

### 2) Technical Debt

| Debt item | Why it exists | Where | Risk if ignored | Suggested fix |
|-----------|---------------|-------|-----------------|---------------|
| Missing core SIRE API modules (Periods, Complement, Non-Domiciled upload, Inconsistencies, Adjustments, Constancias) | Initial v0.1.0 covered only happy-path Proposal/Replace/Preliminary skeletons | `lib/src/rvie/`, `lib/src/rce/` | Cannot complete end-to-end monthly tax closing when inconsistencies, non-domiciled invoices (`080500`), or prior-period adjustments exist | Add `SirePadronServicio` and expand `SireRvieServicio` / `SireRceServicio` per SUNAT manuals |
| Unclosed `http.Client` in `SireServicioAutenticacionImpl` | When `clienteHttp == null`, both `SireServicioAutenticacionImpl` and `SireClienteHttp` instantiate separate `http.Client()` instances, and `cerrar()` only closes one | `lib/src/sire_cliente.dart` (L49-56, L101) | Socket/connection leak in long-running server processes | Instantiate a single shared `http.Client` in `SireCliente` factory and pass it to both classes |
| Unused `SireBase` & `SireExcepcionHttp` classes, stale `README.md` / `CHANGELOG.md` | Leftover scaffolding from initial package template and SDK downgrade (`0.1.1` missing in `CHANGELOG.md`, `README.md` badge says Dart `3.13+` vs `^3.11.1`) | `lib/src/sunat_sire_dart_base.dart`, `lib/src/comunicacion/sire_cliente_http.dart`, `README.md`, `CHANGELOG.md` | Confuses consumers and lowers pub.dev documentation accuracy | Sync `CHANGELOG.md` (`0.1.1`) and `README.md`, wire `SireExcepcionHttp` on network failures |
| Unguarded `jsonDecode` on HTTP 200 responses | Services assume every HTTP 200 body is a JSON `Map<String, dynamic>` | `lib/src/rvie/sire_rvie_servicio.dart`, `lib/src/rce/sire_rce_servicio.dart`, `lib/src/tickets/sire_ticket_servicio.dart` | Throws unhandled `FormatException` / `TypeError` if SUNAT gateway returns HTML maintenance page or plain text | Wrap `jsonDecode` in `try/catch` and return `SireRespuestaApi.fallida` |

### 3) Security Concerns

| Risk | OWASP category (if applicable) | Evidence | Current mitigation | Gap |
|------|--------------------------------|----------|--------------------|-----|
| Plaintext credentials & raw server responses in memory/exceptions | A02:2021 Cryptographic Failures / A09 Security Logging | `lib/src/config/sire_credenciales.dart`, `lib/src/autenticacion/sire_servicio_autenticacion.dart` | No `toString()` override exposing fields on `SireCredenciales` | Error strings embed raw `respuesta.body` verbatim; no redaction helper if exceptions are logged upstream |
| Path/parameter injection on unencoded URL segments | A03:2021 Injection | `lib/src/rvie/sire_rvie_servicio.dart` (`$periodoTributario`), `lib/src/tickets/sire_ticket_servicio.dart` (`$numTicket`, `$nomArchivoReporte`) | None (`periodoTributario` and `numTicket` interpolated directly into URI path) | Validate `periodoTributario` against `^\d{6}$` and pass filenames/tickets via encoded query parameters (`Uri.replace(queryParameters: ...)`) |

### 4) Performance and Scaling Concerns

| Concern | Evidence | Current symptom | Scaling risk | Suggested improvement |
|---------|----------|-----------------|--------------|-----------------------|
| Full in-memory string & ZIP buffering for bulk books | `lib/src/generador/sire_generador_trama.dart`, `lib/src/generador/sire_empaquetador_zip.dart`, `lib/src/tickets/sire_ticket_servicio.dart` | Builds entire `.txt` `StringBuffer`, UTF-8 byte list, and `Archive` in RAM | High GC pressure or OOM for large taxpayers (*PRICOS*) with >100,000 monthly vouchers | Support chunked/streamed file generation and TUS chunked `PATCH` uploads for large datasets |
| Fixed linear polling without jitter/backoff | `lib/src/tickets/sire_ticket_servicio.dart` (L67-99) | Polls every 3s unconditionally up to 2 minutes | Rate-limiting (HTTP 429) when monitoring multiple concurrent tickets | Add configurable exponential backoff with jitter |

### 5) Fragile/High-Churn Areas

| Area | Why fragile | Churn signal | Safe change strategy |
|------|-------------|--------------|----------------------|
| `doc/HISTORICO_PROMPTS.md` & `doc/MANUAL_TECNICO.md` | Must be updated on every single agent interaction per `AGENTS.md` | Top churn in scan (`7` and `4` commits respectively) | Append sequentially to `HISTORICO_PROMPTS.md` and keep `MANUAL_TECNICO.md` synchronized whenever public classes or endpoints change |
| `pubspec.yaml` | SDK constraint adjusted post-publish (`^3.13.4` -> `^3.11.1`, version `0.1.1`) | `4` commits in scan | Verify `dart analyze`, `dart test`, and `dart pub publish --dry-run` after any manifest edit |
| `lib/src/rce/sire_rce_servicio.dart` & `lib/src/rvie/sire_rvie_servicio.dart` | Largest code files (10.5KB and 9.1KB) with duplicated JSON list parsing and zero RCE HTTP test coverage | Top source files by size in scan | Extract shared response/list parser into `SireClienteHttp` and add `MockClient` contract tests per endpoint before refactoring |

### 6) `[ASK USER]` Questions

1. `[ASK USER]` **Certificado digital en SIRE REST API:** La API REST oficial del SIRE de SUNAT autentica exclusivamente con OAuth 2.0 (`Bearer` token + Clave SOL) y no emplea firma XMLDSig ni mTLS con certificado X.509 (a diferencia de CPE). Actualmente `SireCertificadoDigital` se exige por parámetro en Producción pero no se envía ni firma nada en la red. ¿Deseas mantener esta exigencia como candado de política interna del llamador, vincularlo a mTLS (`SecurityContext`), o hacerlo opcional en SIRE?
2. `[ASK USER]` **Entorno de Pruebas (`api-sire-beta.sunat.gob.pe`):** SUNAT no mantiene un servidor Beta público estable para SIRE equivalente al de CPE (`e-beta`), por lo que los integradores suelen probar lectura en Producción o contra un servidor Mock local. ¿Deseas permitir configurar una `urlBasePersonalizada` en `SireConfiguracion` para apuntar a un simulador/mock propio en entorno de Pruebas?
3. `[ASK USER]` **Alcance de refactorización de endpoints y tramas oficiales:** Se detectaron diferencias críticas frente a los manuales oficiales de SUNAT (subida de ZIP mediante protocolo **TUS.io** en `rvierce/receptorpropuesta`, longitud de nombre de archivo de **35 vs 33 caracteres**, rutas de tickets `consultaestadotickets`/`archivoreporte`, códigos de estado `00..06`, y columnas completas de los Anexos 3, 8, 9, 11 y 12). ¿Priorizamos corregir primero los endpoints/contratos existentes (v0.2.0 breaking fix) o implementar también todos los módulos faltantes (Padrón de periodos, Complemento, No Domiciliados carga, Ajustes Posteriores, Inconsistencias y Constancias)?
4. `[ASK USER]` **Separación de modelos de comprobante (RVIE vs RCE vs No Domiciliados):** Actualmente `SireComprobante` es un único modelo simplificado para Ventas y Compras, pero SUNAT exige estructuras muy distintas (ej. RCE tiene 3 tipos de base imponible según destino de crédito fiscal, DUA/DAM, detracciones; No Domiciliados tiene convenios de doble imposición y renta). ¿Prefieres submodelos especializados (`SireComprobanteRvie`, `SireComprobanteRce`, `SireComprobanteNoDomiciliado`) o mantener una clase unificada con campos opcionales?

### 7) Evidence

- `docs/codebase/.codebase-scan.txt`
- `lib/src/generador/sire_nomenclatura_archivo.dart`
- `lib/src/generador/sire_generador_trama.dart`
- `lib/src/modelos/sire_comprobante.dart`
- `lib/src/modelos/sire_ticket.dart`
- `lib/src/modelos/sire_paginacion.dart`
- `lib/src/comunicacion/sire_cliente_http.dart`
- `lib/src/rvie/sire_rvie_servicio.dart`
- `lib/src/rce/sire_rce_servicio.dart`
- `lib/src/tickets/sire_ticket_servicio.dart`
- `test/sunat_sire_dart_test.dart`
