# sunat_sire_dart

Cliente Dart puro para la API del Sistema Integrado de Registros Electrónicos (SIRE) de SUNAT Perú (RVIE y RCE), compatible con Dart SDK `^3.11.1`.

## WHERE TO LOOK

- Para mapa de módulos, capas y dependencias internas, ver `docs/codebase/STRUCTURE.md` y `docs/codebase/ARCHITECTURE.md`.
- Para formato Dart, orden de imports, cabecera de copyright y manejo de errores por capa, ver `docs/codebase/CONVENTIONS.md`.
- Antes de modificar endpoints SUNAT, tickets, paginación, tramas/ZIP o política de certificados, ver `docs/codebase/INTEGRATIONS.md` y `docs/codebase/CONCERNS.md`.
- Para estrategia de pruebas con `MockClient` y brechas de cobertura, ver `docs/codebase/TESTING.md`.
- Para trazabilidad obligatoria y documentación viva del proyecto, actualizar `doc/HISTORICO_PROMPTS.md` y `doc/MANUAL_TECNICO.md`.

## ARCHITECTURE

- `lib/sunat_sire_dart.dart` es el único barrel público; exportar ahí todo símbolo público nuevo y usar imports relativos dentro de `lib/src/`.
- `SireCliente` (`lib/src/sire_cliente.dart`) es la fachada principal con inyección de `http.Client` por constructor; `sunat_cpe_dart` solo actúa como adaptador DTO bidireccional en `lib/src/seguridad/sire_certificado_digital.dart`.
- `SireClienteHttp` (`lib/src/comunicacion/sire_cliente_http.dart`) retorna `http.Response` crudo sin lanzar `SireExcepcionHttp` ni reintentar HTTP 401; los servicios (`rvie`, `rce`, `tickets`) envuelven fallos en `SireRespuestaApi.fallida`, mientras autenticación y certificados lanzan excepciones.

## INVARIANTS

- Preservar exactamente los nombres de campos JSON y parámetros HTTP del contrato SUNAT (ej. `numTicket`, `fecInicio`, `codEstado`, `nomArchivoReporte`, `perTributario`) sin renombrarlos al español.
- En `SireEntorno.produccion`, toda operación mutante (`aceptar*`, `reemplazar*`, `registrarPreliminar*`) debe rechazar certificados `null` o `esMock == true` con `SireExcepcionCertificado`; en `SireEntorno.pruebas`, `null` resuelve a `SireCertificadoDigital.mockPruebas()`.
- Las tramas planas RVIE (36 columnas en `SireComprobante.aTramaRvie`) y RCE (41 columnas en `SireGeneradorTrama.generarTramaRce`) usan delimitador `|`, saltos `\r\n` sin salto final, montos con 2 decimales y el `.txt` dentro del `.zip` con el mismo nombre base del paquete.

## CONVENTIONS

- Escribir identificadores, comentarios, documentación (`///`) y commits en español, salvo palabras reservadas de Dart, identificadores exigidos por librerías externas o contratos exactos de la API SUNAT.
- Usar prefijo `Sire` en clases, tipos y enums (`UpperCamelCase`), `SIRE` en constantes/acrónimos según estilo Dart y `sire` en variables/métodos (`lowerCamelCase`) según fluidez.
- Seguir los 4 principios de Karpathy: pensar antes de programar (declarar suposiciones y aclarar dudas), simplicidad primero, cambios quirúrgicos y ejecución guiada por metas verificables.
- Registrar secuencialmente cada interacción en `doc/HISTORICO_PROMPTS.md` y mantener actualizado `doc/MANUAL_TECNICO.md` junto con comentarios `///`.
- Generar un commit Git al finalizar cada fase o interacción sin dejar trabajo pendiente; usar Conventional Commits (`<tipo>(<alcance opcional>): <descripción concisa>` con tipos `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`).
- Nombrar ramas como `feature/<nombre>`, `bugfix/<nombre>`, `hotfix/<nombre>`, `release/<versión>` o `chore/<nombre>`; remoto oficial: `https://github.com/Cesarius1970/sunat_sire_dart.git`.

## ANTI-PATTERNS

- No asumir que `SireCertificadoDigital` configura mTLS o firma criptográfica en `SireClienteHttp`: solo valida la política por entorno y `mockPruebas()` contiene Base64 sintético no decodificable.
- No asumir que `SireCliente.cerrar()` cierra el `http.Client` interno de `SireServicioAutenticacionImpl` cuando no se inyecta `clienteHttp`; inyectar un `http.Client` compartido si se requiere cierre determinístico.
- No asumir que los endpoints actuales de tickets, reemplazo (`multipart` vs TUS.io), paginación, `jsonDecode` sobre HTTP 200 o la nomenclatura de 35 caracteres coinciden con producción SUNAT sin revisar `docs/codebase/CONCERNS.md` e `INTEGRATIONS.md`.
- No resolver silenciosamente las decisiones marcadas `[ASK USER]` en `docs/codebase/CONCERNS.md`; consultar al usuario antes de implementarlas.
- No ejecutar `git add .` ni `git add -A` sin inspeccionar cambios de fin de línea (CRLF/LF) en el árbol de trabajo.

## VALIDATION

- Ejecutar `dart analyze` (0 issues bajo `package:lints/recommended.yaml`) y `dart test` antes de cerrar cualquier cambio de código.
- Los tests HTTP actuales en `test/sunat_sire_dart_test.dart` usan `MockClient` con coincidencia laxa de subcadenas en URL y fijan la nomenclatura actual de 35 caracteres; agregar pruebas específicas al corregir rutas, errores HTTP o flujos de RCE y tickets.

## NOTES

- `lib/src/sunat_sire_dart_base.dart` (`SireBase`) es un stub residual exportado sin uso; no agregar lógica nueva en ese archivo.
- `GEMINI.md` duplica las reglas base del proyecto; mantenerlo alineado cuando el usuario solicite sincronizar ambos archivos.
