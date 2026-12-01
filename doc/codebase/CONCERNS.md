# Codebase Concerns

## Core Sections (Required)

### 1) Top Risks (All Resolved in v0.2.0)

| Severity | Concern | Evidence | Status in v0.2.0 | Resolution / Remaining note |
|----------|---------|----------|------------------|-----------------------------|
| **High** | **File upload protocol mismatch (Multipart vs TUS.io)** | `lib/src/comunicacion/sire_cliente_http.dart`, `lib/src/rvie/sire_rvie_servicio.dart`, `lib/src/rce/sire_rce_servicio.dart` | **Resolved** | Implemented `subirArchivoTus` (TUS 1.0.0 `POST` + chunked `PATCH` + Base64 `Upload-Metadata`) targeting `/libros/rvierce/receptorpropuesta/web/propuesta/upload`. |
| **High** | **35-char filename bug (RS 112-2021 requires 33 chars)** | `lib/src/generador/sire_nomenclatura_archivo.dart`, `test/sunat_sire_dart_test.dart` | **Resolved** | Removed extra `'00'`; generates exact 33-char base (`LE...2`) plus optional 2-digit `correlativoAjuste` when `CC=03`. |
| **High** | **Ticket query & download endpoints/states mismatch** | `lib/src/tickets/sire_ticket_servicio.dart`, `lib/src/modelos/sire_ticket.dart` | **Resolved** | Updated to `consultaestadotickets` & `archivoreporte` with query params, mapped states `00`..`06` + `desconocido`, added exponential backoff in `esperarTicket`. |
| **High** | **Incomplete flat-file structures & hardcoded fields** | `lib/src/modelos/sire_comprobante*.dart`, `lib/src/generador/sire_generador_trama.dart` | **Resolved** | Added specialized `SireComprobanteRvie` (Anexo 3), `SireComprobanteRce` (Anexo 11), `SireComprobanteNoDomiciliado` (Anexo 9), `nomRazonSocialEmisor`, `DD/MM/YYYY` formatting, and `generarCar()`. |
| **High** | **Divergent RCE export, summary, pagination, and `codOrigenEnvio` contracts** | `lib/src/rce/sire_rce_servicio.dart`, `lib/src/rvie/sire_rvie_servicio.dart`, `lib/src/modelos/sire_paginacion.dart` | **Resolved** | Aligned `exportacioncomprobantepropuesta`, `page`/`perPage`, centralized `rvierce/resumen/web/resumencomprobantes`, and `codOrigenEnvio: '2'`. |
| **Medium** | **Certificate parameter validated locally but unused on wire** | `lib/src/seguridad/sire_certificado_digital.dart`, `lib/src/comunicacion/sire_cliente_http.dart` | **Resolved** | Made `SireCertificadoDigital` optional (`null` allowed in Production & Pruebas); explicit `mockPruebas()` in Production still throws `SireExcepcionCertificado`; removed unnecessary `sunat_cpe_dart` dependency. |
| **Medium** | **Unverified Beta host (`api-sire-beta.sunat.gob.pe`)** | `lib/src/config/sire_entorno.dart`, `lib/src/config/sire_configuracion.dart` | **Resolved** | Documented absence of public SUNAT Beta server and added `urlBaseSirePersonalizada` / `urlSeguridadPersonalizada` overrides in `SireConfiguracion` and `SireCliente`. |

### 2) Technical Debt

| Debt item | Status | Where | Notes |
|-----------|--------|-------|-------|
| Missing core SIRE API modules (Periods, Complement, Non-Domiciled upload, Inconsistencies, Adjustments, Constancias, Inclusion/Exclusion, Preliminar delete) | **Resolved** | `lib/src/padron/`, `lib/src/rvie/`, `lib/src/rce/` | Added `SirePadronServicio` and all missing RVIE/RCE operations. |
| Unclosed `http.Client` in `SireServicioAutenticacionImpl` | **Resolved** | `lib/src/sire_cliente.dart` | `SireCliente` now instantiates a single shared `http.Client` closed by `cerrar()`. |
| Unused `SireBase` & `SireExcepcionHttp`, stale `README.md` / `CHANGELOG.md` | **Resolved** | `lib/src/sunat_sire_dart_base.dart`, `lib/src/comunicacion/sire_cliente_http.dart`, `README.md`, `CHANGELOG.md` | `README.md` and `CHANGELOG.md` synced to `0.2.0`; `SireBase` marked `@Deprecated`; `SireExcepcionHttp` wired to network/timeout errors in `SireClienteHttp`. |
| Unguarded `jsonDecode` on HTTP 200 responses | **Resolved** | `lib/src/comunicacion/sire_cliente_http.dart`, services | Added `SireClienteHttp.decodificarJsonSeguro` returning `SireRespuestaApi.fallida` on non-JSON 200 bodies. |

### 3) Security Concerns

| Risk | OWASP category | Current status | Mitigation |
|------|----------------|----------------|------------|
| Path/parameter injection on unencoded URL segments | A03:2021 Injection | **Resolved** | `SireClienteHttp.validarPeriodoTributario` enforces `^\d{6}$`; tickets and report filenames are sent as encoded query parameters. |
| Plaintext credentials & raw server responses in exceptions | A02:2021 / A09 | **Resolved** | `SireCredenciales.toString()` redacts `claveSol`/`clientSecret` and `sonValidas` enforces `^\d{11}$`; `SireClienteHttp.sanitizarMensajeRespuesta` redacts tokens/secrets and truncates bodies in auth/HTTP exceptions. |

### 4) Performance and Scaling Concerns

| Concern | Evidence | Current status | Notes |
|---------|----------|----------------|-------|
| Full in-memory ZIP buffering before TUS upload | `lib/src/generador/sire_empaquetador_zip.dart`, `lib/src/comunicacion/sire_cliente_http.dart` | **Resolved** | TUS 1.0.0 uploads stream in configurable chunks (default 5 MB `PATCH`); in-memory ZIP compression retained intentionally for pure-Dart Web/VM portability. |
| Fixed linear polling without backoff | `lib/src/tickets/sire_ticket_servicio.dart` | **Resolved** | `esperarTicket` uses configurable exponential backoff (`factorBackoff: 1.5`, `intervaloMaximo: 30s`). |

### 5) Resolved `[ASK USER]` Decisions (Closed 2026-12-01 via `/grill-me`)

1. **Certificado digital en SIRE REST API:** Opcional (`SireCertificadoDigital?`, por defecto `null` en Producción y Pruebas), rechazando únicamente `mockPruebas()` explícito en Producción y eliminando la dependencia innecesaria `sunat_cpe_dart`.
2. **Entorno de Pruebas:** Documentado en `SireEntorno.pruebas` que SUNAT no expone Beta público estable y agregadas `urlBaseSirePersonalizada` / `urlSeguridadPersonalizada` en `SireConfiguracion`.
3. **Alcance v0.2.0:** Entrega completa en rama `feature/sire-v0.2.0` corrigiendo contratos existentes (TUS 1.0.0, 33 chars, tickets `00..06`, paginación, `codOrigenEnvio='2'`) e implementando todos los módulos faltantes (Padrón, Complemento, No Domiciliados, Ajustes, Inconsistencias, Constancias, Inclusión/Exclusión y eliminación de preliminar).
4. **Modelos de comprobante:** Subclases especializadas (`SireComprobanteRvie`, `SireComprobanteRce`, `SireComprobanteNoDomiciliado`) extendiendo `SireComprobante` para mantener compatibilidad hacia atrás.
5. **Robustez HTTP:** TUS 1.0.0 por bloques (5 MB por defecto), reintento único HTTP `401`, backoff exponencial en tickets, cierre unificado de `http.Client`, validación `^\d{6}$` y `decodificarJsonSeguro`.

### 6) Evidence

- `lib/src/comunicacion/sire_cliente_http.dart`
- `lib/src/config/sire_configuracion.dart`
- `lib/src/generador/sire_nomenclatura_archivo.dart`
- `lib/src/generador/sire_generador_trama.dart`
- `lib/src/modelos/sire_comprobante*.dart`
- `lib/src/modelos/sire_ticket.dart`
- `lib/src/padron/sire_padron_servicio.dart`
- `lib/src/rvie/sire_rvie_servicio.dart`
- `lib/src/rce/sire_rce_servicio.dart`
- `lib/src/tickets/sire_ticket_servicio.dart`
- `test/sunat_sire_dart_test.dart`
