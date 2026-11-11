# Manual Técnico: sunat_sire_dart

## 1. Visión General
`sunat_sire_dart` es una biblioteca integral en lenguaje Dart desarrollada para conectarse e interactuar con los servicios web API del **Sistema Integrado de Registros Electrónicos (SIRE)** de la SUNAT (Perú), cubriendo los dos libros tributarios electrónicos:
- **RVIE**: Registro de Ventas e Ingresos Electrónico (código de libro `140400`).
- **RCE**: Registro de Compras Electrónico nacional (`080400`) y compras de no domiciliados (`080500`).

La biblioteca implementa autenticación OAuth 2.0 con credenciales SOL, consulta de propuestas, descarga masiva, aceptación, reemplazo mediante tramas delimitadas por plecas (`|`) empaquetadas en ZIP según la Resolución de Superintendencia N° 112-2021/SUNAT, seguimiento de tickets asíncronos y gestión rigurosa de certificados digitales por entorno.

---

## 2. Estructura de Directorios del Proyecto

```
sunat_sire_dart/
├── doc/
│   ├── HISTORICO_PROMPTS.md          # Registro secuencial y numerado de interacciones
│   └── MANUAL_TECNICO.md             # Este manual técnico de arquitectura y especificación
├── lib/
│   ├── sunat_sire_dart.dart          # Punto de entrada y exportaciones públicas unificadas
│   └── src/
│       ├── sunat_sire_dart_base.dart # Clases base del paquete
│       ├── sire_cliente.dart         # Fachada principal de acceso a todos los servicios
│       ├── config/
│       │   ├── sire_entorno.dart     # Entornos Producción vs Pruebas (Beta)
│       │   ├── sire_credenciales.dart# Credenciales RUC, SOL, Client ID y Client Secret
│       │   └── sire_configuracion.dart# Configuración global y tiempos de espera
│       ├── seguridad/
│       │   └── sire_certificado_digital.dart # Certificado X.509/PKCS#12 y regla de entorno
│       ├── autenticacion/
│       │   ├── sire_token.dart       # Modelo de Token Bearer OAuth 2.0 y expiración
│       │   └── sire_servicio_autenticacion.dart # Flujo OAuth 2.0 y renovación automática
│       ├── catalogos/
│       │   ├── sire_catalogos.dart   # Exportador central de catálogos
│       │   ├── sire_catalogo_01_tipo_documento.dart # Catálogo 01 (DNI, RUC, Pasaporte, etc.)
│       │   ├── sire_catalogo_02_tipo_comprobante.dart # Catálogo 02 (Factura, Boleta, NC, ND, etc.)
│       │   ├── sire_catalogo_03_tipo_moneda.dart # Catálogo 03 ISO 4217 (PEN, USD, EUR, etc.)
│       │   ├── sire_catalogo_07_tipo_afectacion_igv.dart # Catálogo 07 (Gravado, Exonerado, Inafecto)
│       │   ├── sire_catalogo_aduana.dart # Dependencias aduaneras para DAM/DUA
│       │   ├── sire_catalogo_estado_comprobante.dart # Estado en propuesta (Activo, Anulado, etc.)
│       │   └── sire_catalogo_tipo_ajuste.dart # Tipos de ajuste (Inclusión, Exclusión, Sustitución)
│       ├── modelos/
│       │   ├── sire_modelos.dart     # Exportador central de modelos
│       │   ├── sire_ticket.dart      # Ticket asíncrono SUNAT (numTicket, codEstado, reporte)
│       │   ├── sire_comprobante.dart # Comprobante de pago para propuestas y tramas
│       │   ├── sire_propuesta_resumen.dart # Resumen de totales de ventas/compras
│       │   ├── sire_paginacion.dart  # Paginación para consultas masivas
│       │   └── sire_respuesta_api.dart # Envoltorio de respuestas API
│       ├── generador/
│       │   ├── sire_generador.dart   # Exportador de generación de archivos
│       │   ├── sire_nomenclatura_archivo.dart # Nomenclatura oficial RS 112-2021 (33 caracteres)
│       │   ├── sire_generador_trama.dart # Generador de tramas delimitadas con plecas (`|`)
│       │   └── sire_empaquetador_zip.dart # Compresión y descompresión ZIP en memoria
│       ├── comunicacion/
│       │   └── sire_cliente_http.dart # Cliente HTTP con inyección OAuth2 y mTLS/certificados
│       ├── rvie/
│       │   └── sire_rvie_servicio.dart # Servicio de Registro de Ventas e Ingresos Electrónico
│       ├── rce/
│       │   └── sire_rce_servicio.dart  # Servicio de Registro de Compras Electrónico y No Domiciliados
│       └── tickets/
│           └── sire_ticket_servicio.dart # Sondeo (polling) y descarga de reportes de tickets
├── test/
│   └── sunat_sire_dart_test.dart     # Suite completa de pruebas unitarias
├── example/
│   └── sunat_sire_dart_example.dart  # Ejemplo ejecutable completo de uso
├── AUTHORS                           # Autoría oficial del proyecto
├── LICENSE                           # Licencia MIT a nombre de César A Vergara Buenaventura
├── CHANGELOG.md                      # Registro de versiones de la biblioteca
├── README.md                         # Documentación para pub.dev
├── analysis_options.yaml             # Reglas del linter Dart
└── pubspec.yaml                      # Definición del paquete y dependencias
```

---

## 3. Módulos y Componentes Detallados

### 3.1 Módulo de Configuración (`lib/src/config/`)
- **`SireEntorno`**:
  - `produccion`: Apunta a `https://api-seguridad.sunat.gob.pe` y `https://api-sire.sunat.gob.pe/v1/contribuyente/migeigv`.
  - `pruebas`: Apunta al entorno Beta de homologación de SUNAT `https://api-sire-beta.sunat.gob.pe/v1/contribuyente/migeigv`.
- **`SireCredenciales`**:
  - Encapsula RUC (11 dígitos), usuario SOL, clave SOL, Client ID y Client Secret.
  - Genera automáticamente el usuario compuesto `{RUC}{usuarioSol}` requerido por el endpoint OAuth.
- **`SireConfiguracion`**:
  - Parámetros de timeout (por defecto 60 segundos), encabezados HTTP adicionales y acceso centralizado a URLs del entorno.

### 3.2 Módulo de Seguridad y Certificados (`lib/src/seguridad/`)
- **`SireCertificadoDigital`**:
  - Permite cargar certificados X.509 / PKCS#12 desde bytes o Base64 con contraseña.
  - Provee `SireCertificadoDigital.mockPruebas()` con bandera `esMock: true`.
  - **Regla Estricta de Entorno:**
    - Si el entorno es **Producción**, el método `validarParaEntorno` arroja `SireExcepcionCertificado` si se intenta usar un certificado Mock o si falta el certificado requerido.
    - Si el entorno es **Pruebas (Beta)**, si el llamador no provee un certificado, el cliente inyecta automáticamente el certificado Mock.
  - **Interoperabilidad con `sunat_cpe_dart`:**
    - Métodos bidireccionales `desdeCpeCertificado()` y `aCpeCertificado()` para compartir certificados entre facturación electrónica (CPE) y registros (SIRE).

### 3.3 Módulo de Autenticación (`lib/src/autenticacion/`)
- **`SireToken`**:
  - Representa el token Bearer devuelto por SUNAT, con tiempo de expiración y comprobación automática de vigencia con margen de anticipación de 60 segundos.
- **`SireServicioAutenticacion` / `SireServicioAutenticacionImpl`**:
  - Ejecuta la petición POST `application/x-www-form-urlencoded` con `grant_type: password` y `scope: https://api-sire.sunat.gob.pe`.
  - Implementa caché local en memoria para no solicitar tokens innecesariamente en cada llamada.

### 3.4 Módulo de Catálogos SUNAT (`lib/src/catalogos/`)
- **`SireCatalogo01TipoDocumento`**: DNI (1), Carné de Extranjería (4), RUC (6), Pasaporte (7), TIN (C), IN (D), PTP (F), etc.
- **`SireCatalogo02TipoComprobante`**: Factura (01), Recibo por Honorarios (02), Boleta (03), Liquidación de Compra (04), Nota de Crédito (07), Nota de Débito (08), Recibo de Servicios Públicos (14), DUA/DAM (50), etc.
- **`SireCatalogo03TipoMoneda`**: Códigos ISO 4217 (PEN, USD, EUR, GBP, JPY, etc.).
- **`SireCatalogo07TipoAfectacionIgv`**: Operaciones gravadas (10..17), exoneradas (20..21), inafectas (30..37) y exportación (40).
- **`SireCatalogoAduana`**: Códigos de intendencias aduaneras SUNAT (Callao, Paita, Ilo, Matarani, etc.).
- **`SireCatalogoEstadoComprobante`**: Anulado (0), Activo (1), Rechazado (2).

### 3.5 Módulo Generador y de Tramas (`lib/src/generador/`)
- **`SireNomenclaturaArchivo`**:
  - Genera el nombre estandarizado de 33 caracteres según la RS N° 112-2021:
    `LE` + `RUC[11]` + `YYYYMM[6]` + `00` + `COD_LIBRO[6]` + `00` + `COD_OPERA[2]` + `IND_CONTENIDO[1]` + `IND_MONEDA[1]` + `1` + `2` + `.zip`
- **`SireGeneradorTrama`**:
  - Genera las líneas de texto plano con delimitador pleca (`|`) para RVIE (Anexo 2) y RCE (Anexo 3), formateando bases imponibles, IGV, exoneraciones y tipo de cambio a 2 y 3 decimales.
- **`SireEmpaquetadorZip`**:
  - Comprime el archivo de texto estructurado en memoria dentro de un archivo ZIP con el nombre reglamentario para su transmisión a SUNAT.

### 3.6 Módulo de Servicios de Negocio (`lib/src/rvie/`, `lib/src/rce/`, `lib/src/tickets/`)
- **`SireRvieServicio`**:
  - `consultarPropuesta(...)`: Lista los comprobantes de la propuesta de ventas.
  - `descargarPropuesta(...)`: Solicita ticket asíncrono para descarga masiva de ventas.
  - `aceptarPropuesta(...)`: Acepta la propuesta emitida por SUNAT.
  - `reemplazarPropuesta(...)`: Genera la trama, empaqueta el ZIP y lo envía vía multipart POST.
  - `registrarPreliminar(...)`: Confirma el preliminar para generación de libro.
- **`SireRceServicio`**:
  - Consultas de propuestas nacionales y de no domiciliados, aceptación, reemplazo y registro de preliminar de compras.
- **`SireTicketServicio`**:
  - `consultarEstadoTicket(...)`: Consulta el estado de procesamiento del ticket.
  - `esperarTicket(...)`: Realiza polling con intervalo y timeout configurables hasta alcanzar estado terminal.
  - `descargarArchivoReporte(...)`: Descarga los bytes del reporte generado por SUNAT.

### 3.7 Fachada Unificada (`SireCliente`)
- Provee un único punto de acceso fluido:
  ```dart
  final cliente = SireCliente.pruebas(credenciales: misCredenciales);
  final propuesta = await cliente.rvie.consultarPropuesta(periodoTributario: '202609');
  final ticket = await cliente.rvie.aceptarPropuesta(periodoTributario: '202609');
  final ticketFinal = await cliente.tickets.esperarTicket(numTicket: ticket.datos!.numTicket);
  ```

---

## 4. Convenciones de Idioma y Nomenclatura

- **Idioma:** Español en nombres de clases, métodos, variables, comentarios y documentación técnica.
- **Prefijo Sire / SIRE:**
  - Clases y enums: Prefijo `Sire` en UpperCamelCase (ej. `SireCliente`, `SireTicket`, `SireComprobante`).
  - Constantes: `SIRE` donde corresponda.
  - Variables y métodos: Inclusión de `sire` en lowerCamelCase (ej. `sireCliente`).
  - **Excepción del API:** Se respetan los identificadores exactos del contrato JSON de SUNAT (`numTicket`, `fecInicio`, `codEstado`, `nomArchivoReporte`, `mtoBiGravada`, etc.) para asegurar total compatibilidad en la serialización.

---

## 5. Pruebas y Validación

El paquete cuenta con un conjunto integral de pruebas unitarias en `test/sunat_sire_dart_test.dart` ejecutables mediante:
```bash
dart test
```
Las pruebas cubren:
- Validación de credenciales y entornos.
- Control estricto de certificados digitales Mock en Producción vs Pruebas.
- Interoperabilidad con `package:sunat_cpe_dart`.
- Códigos de catálogos oficiales SUNAT.
- Nomenclatura y tramas de archivos según RS 112-2021.
- Ciclo de compresión y descompresión ZIP.
- Mocks HTTP para flujo de token OAuth2, consultas RVIE y manejo de tickets.

---

## 6. Documentación de Conocimiento de Código y Brechas API (`docs/codebase/`)

El directorio `docs/codebase/` aloja la auditoría arquitectónica y comparativa frente a la especificación oficial de los Servicios Web API del SIRE de SUNAT:
- `STACK.md`: Entorno Dart (`^3.11.1`), dependencias de producción (`http`, `archive`, `sunat_cpe_dart`) y herramientas de desarrollo.
- `STRUCTURE.md`: Mapa de directorios, puntos de entrada y límites modulares.
- `ARCHITECTURE.md`: Flujo de sistema, responsabilidades por capa y riesgos arquitectónicos.
- `CONVENTIONS.md`: Reglas de idioma español, prefijo `Sire`, manejo de errores y pruebas.
- `INTEGRATIONS.md`: Inventario de integraciones y matriz detallada endpoint por endpoint frente a SUNAT (protocolo TUS.io, rutas `rvierce`, paginación, nomenclatura RS 112-2021).
- `TESTING.md`: Estrategia de aislamiento con `MockClient` y brechas de cobertura actuales.
- `CONCERNS.md`: Riesgos priorizados, deuda técnica, seguridad, escalabilidad y decisiones abiertas (`[ASK USER]`).

