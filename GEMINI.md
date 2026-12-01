# sunat_sire_dart

Cliente Dart puro para la API del Sistema Integrado de Registros Electrónicos (SIRE) de SUNAT Perú (RVIE y RCE), compatible con Dart SDK `^3.11.1`.

## WHERE TO LOOK

- Para mapa de módulos, capas y dependencias internas, ver `doc/codebase/STRUCTURE.md` y `doc/codebase/ARCHITECTURE.md`.
- Para formato Dart, orden de imports, cabecera de copyright y manejo de errores por capa, ver `doc/codebase/CONVENTIONS.md`.
- Antes de modificar endpoints SUNAT, tickets, paginación, tramas/ZIP o política de certificados, ver `doc/codebase/INTEGRATIONS.md` y `doc/codebase/CONCERNS.md`.
- Para estrategia de pruebas con `MockClient` y brechas de cobertura, ver `doc/codebase/TESTING.md`.
- Para trazabilidad obligatoria y documentación viva del proyecto, actualizar `doc/HISTORICO_PROMPTS.md` y `doc/MANUAL_TECNICO.md`.

## ARCHITECTURE

- `lib/sunat_sire_dart.dart` es el único barrel público; exportar ahí todo símbolo público nuevo y usar imports relativos dentro de `lib/src/`.
- `SireCliente` (`lib/src/sire_cliente.dart`) es la fachada principal (`padron`, `rvie`, `rce`, `tickets`) y comparte un único `http.Client` entre `SireServicioAutenticacionImpl` y `SireClienteHttp`, cerrado mediante `cerrar()`.
- `sunat_cpe_dart` solo actúa como adaptador DTO bidireccional en `lib/src/seguridad/sire_certificado_digital.dart`.
- `SireClienteHttp` (`lib/src/comunicacion/sire_cliente_http.dart`) gestiona TUS 1.0.0 (`subirArchivoTus`), reintento único HTTP `401`, validación `periodoTributario` (`^\d{6}$`) y `decodificarJsonSeguro`; los servicios envuelven fallos en `SireRespuestaApi.fallida`, mientras autenticación y certificados lanzan excepciones.

## INVARIANTS

- Preservar exactamente los nombres de campos JSON y parámetros HTTP del contrato SUNAT (ej. `numTicket`, `fecInicio`, `codEstado`, `nomArchivoReporte`, `perTributario`, `page`, `perPage`) sin renombrarlos al español.
- El certificado digital es opcional (`SireCertificadoDigital?` por defecto `null`) en Producción y Pruebas; si se pasa `SireCertificadoDigital.mockPruebas()` explícitamente en `SireEntorno.produccion`, lanzar `SireExcepcionCertificado`.
- La nomenclatura R.S. N° 112-2021/SUNAT en `SireNomenclaturaArchivo` genera 33 caracteres base (+2 de correlativo cuando `CC=03`); las tramas RVIE (`SireComprobanteRvie`, 36 cols), RCE (`SireComprobanteRce`, 41 cols) y No Domiciliados (`SireComprobanteNoDomiciliado`, 36 cols) usan delimitador `|`, fechas `DD/MM/YYYY`, saltos `\r\n` sin salto final y montos con 2 decimales.

## CONVENTIONS

- Escribir identificadores, comentarios, documentación (`///`) y commits en español, salvo palabras reservadas de Dart, identificadores exigidos por librerías externas o contratos exactos de la API SUNAT.
- Usar prefijo `Sire` en clases, tipos y enums (`UpperCamelCase`), `SIRE` en constantes/acrónimos según estilo Dart y `sire` en variables/métodos (`lowerCamelCase`) según fluidez.
- Seguir los 4 principios de Karpathy: pensar antes de programar (declarar suposiciones y aclarar dudas), simplicidad primero, cambios quirúrgicos y ejecución guiada por metas verificables.
- Registrar secuencialmente cada interacción en `doc/HISTORICO_PROMPTS.md` y mantener actualizado `doc/MANUAL_TECNICO.md` junto con comentarios `///`.
- Generar un commit Git al finalizar cada fase o interacción sin dejar trabajo pendiente; usar Conventional Commits (`<tipo>(<alcance opcional>): <descripción concisa>` con tipos `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`).
- Nombrar ramas como `feature/<nombre>`, `bugfix/<nombre>`, `hotfix/<nombre>`, `release/<versión>` o `chore/<nombre>`; remoto oficial: `https://github.com/Cesarius1970/sunat_sire_dart.git`.

## ANTI-PATTERNS

- No crear ni duplicar carpetas de documentación en `docs/` (plural): toda documentación del paquete vive únicamente bajo `doc/` (convención oficial de Pub layout), incluyendo `doc/codebase/`.
- No asumir que `SireCertificadoDigital` configura mTLS o firma criptográfica en `SireClienteHttp`: SIRE REST autentica vía OAuth 2.0 Bearer y `mockPruebas()` contiene Base64 sintético no decodificable.
- No asumir que `api-sire-beta.sunat.gob.pe` está disponible públicamente en SUNAT; usar `urlBaseSirePersonalizada` en `SireConfiguracion` o `MockClient` para pruebas.
- No usar `multipart/form-data` ni nombres de 35 caracteres base para cargas de propuesta en SIRE; usar `subirArchivoTus` (TUS 1.0.0) y 33 caracteres base.
- No ejecutar `git add .` ni `git add -A` sin inspeccionar cambios de fin de línea (CRLF/LF) en el árbol de trabajo.

## VALIDATION

- Ejecutar `dart analyze` (0 issues bajo `package:lints/recommended.yaml`), `dart test` y `dart pub publish --dry-run` antes de cerrar cambios de release.

## NOTES

- `lib/src/sunat_sire_dart_base.dart` (`SireBase`) y `SireExcepcionHttp` son símbolos legados retenidos por compatibilidad; no agregar lógica nueva en `SireBase`.
- `GEMINI.md` se mantiene sincronizado con este archivo.
