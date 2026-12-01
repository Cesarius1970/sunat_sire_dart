# Manual Técnico: sunat_sire_dart (v0.2.0)

## 1. Visión General
`sunat_sire_dart` es una biblioteca en lenguaje Dart puro desarrollada para interactuar con la API REST del **Sistema Integrado de Registros Electrónicos (SIRE)** de la SUNAT (Perú), cubriendo:
- **Padrón**: Consulta de ejercicios y periodos tributarios habilitados (`SirePadronServicio`).
- **RVIE**: Registro de Ventas e Ingresos Electrónico (libro `140000` / archivo `140400`).
- **RCE**: Registro de Compras Electrónico nacional (`080000` / archivo `080400`) y sujetos no domiciliados (`080500`).

La biblioteca implementa autenticación OAuth 2.0 (`Bearer`) con reintento único ante HTTP `401`, carga resumible **TUS 1.0.0** (`POST` + `PATCH` por bloques), nomenclatura reglamentaria de 33 caracteres según R.S. N° 112-2021/SUNAT, tramas especializadas (Anexos 3, 9 y 11) empaquetadas en ZIP, seguimiento de tickets (`00..06`) con backoff exponencial y adaptador opcional para `sunat_cpe_dart`.

---

## 2. Estructura de Directorios del Proyecto

```
sunat_sire_dart/
├── doc/
│   ├── HISTORICO_PROMPTS.md          # Registro secuencial y numerado de interacciones
│   └── MANUAL_TECNICO.md             # Manual técnico de arquitectura y especificación
├── docs/codebase/                    # Auditoría arquitectónica y comparativa SUNAT SIRE
├── lib/
│   ├── sunat_sire_dart.dart          # Barrel público unificado
│   └── src/
│       ├── sire_cliente.dart         # Fachada principal (padron, rvie, rce, tickets)
│       ├── config/                   # Entornos, credenciales y URLs personalizables
│       ├── seguridad/                # Certificado digital opcional y adaptador sunat_cpe_dart
│       ├── autenticacion/            # Token Bearer OAuth 2.0 y caché en memoria
│       ├── catalogos/                # Catálogos oficiales SUNAT (01, 02, 03, 07, Aduana, Estado, Ajuste)
│       ├── modelos/                  # Modelos base y especializados (RVIE, RCE, No Domiciliado, Periodo, Inconsistencia, Constancia, Ticket)
│       ├── generador/                # Nomenclatura 33 chars, tramas RVIE/RCE/NoDom y ZIP
│       ├── comunicacion/             # SireClienteHttp (TUS 1.0.0, retry 401, decodificación segura)
│       ├── padron/                   # Consulta de periodos del padrón SIRE
│       ├── rvie/                     # Servicio RVIE completo
│       ├── rce/                      # Servicio RCE y No Domiciliados completo
│       └── tickets/                  # Sondeo (consultaestadotickets) y descarga (archivoreporte)
├── test/
│   └── sunat_sire_dart_test.dart     # Suite de pruebas unitarias con MockClient
└── example/
    └── sunat_sire_dart_example.dart  # Ejemplo ejecutable offline
```

---

## 3. Módulos y Componentes Clave (v0.2.0)

### 3.1 Configuración (`lib/src/config/`)
- **`SireEntorno`**: `produccion` (`api-sire.sunat.gob.pe`) y `pruebas`. SUNAT no mantiene un servidor Beta público equivalente a `e-beta` para SIRE; usar `urlBaseSirePersonalizada` / `urlSeguridadPersonalizada` en `SireConfiguracion` o `MockClient`.
- **`SireCredenciales`**: RUC, usuario SOL, clave SOL, Client ID y Client Secret.

### 3.2 Seguridad (`lib/src/seguridad/`)
- **`SireCertificadoDigital`**: Opcional (`null` permitido en Producción y Pruebas, ya que la API REST del SIRE autentica con OAuth 2.0 Bearer). Si se pasa `mockPruebas()` explícitamente en Producción, `validarParaEntorno` lanza `SireExcepcionCertificado`. Mantiene interoperabilidad bidireccional con `sunat_cpe_dart`.

### 3.3 Transporte HTTP (`lib/src/comunicacion/sire_cliente_http.dart`)
- Inyecta `Authorization: Bearer ...` con prioridad sobre `encabezadosPersonalizados`.
- Reintenta automáticamente una vez ante HTTP `401` forzando renovación de token.
- Implementa **`subirArchivoTus`** (protocolo TUS 1.0.0: `POST` de creación con `Tus-Resumable: 1.0.0`, `Upload-Length`, `Upload-Metadata` Base64 y `PATCH` por bloques configurables de 5 MB por defecto).
- Provee `validarPeriodoTributario` (`^\d{6}$`) y `decodificarJsonSeguro`.

### 3.4 Nomenclatura, Modelos Especializados y Tramas (`lib/src/modelos/`, `lib/src/generador/`)
- **`SireNomenclaturaArchivo`**: `LE` + `RUC[11]` + `AAAAMM[6]` + `00` + `COD_LIBRO[6]` + `CC[2]` + `O[1]` + `I[1]` + `M[1]` + `2` (+ `NN[2]` si `CC=03`). Longitud base exacta: **33 caracteres**.
- **Modelos especializados**: `SireComprobanteRvie` (Anexo 3), `SireComprobanteRce` (Anexo 11) y `SireComprobanteNoDomiciliado` (Anexo 9) extienden `SireComprobante`, con formato de fecha `DD/MM/YYYY` (`formatearFechaSunat`) y cálculo de CAR (`generarCar`).
- **Catálogos**: `SireCatalogo01TipoDocumento`, `SireCatalogo02TipoComprobante`, `SireCatalogo03TipoMoneda`, `SireCatalogo07TipoAfectacionIgv`, `SireCatalogoAduana`, `SireCatalogoEstadoComprobante`, `SireCatalogoTipoAjuste`.

### 3.5 Servicios de Negocio (`padron`, `rvie`, `rce`, `tickets`)
- **`SirePadronServicio`**: `consultarPeriodos` (`/libros/rvierce/padron/web/omisos/{codLibro}/periodos`).
- **`SireRvieServicio` y `SireRceServicio`**: Consulta, exportación (`exportapropuesta` / `exportacioncomprobantepropuesta`), aceptación (`codOrigenEnvio: '2'`), reemplazo/complemento/ajustes vía TUS 1.0.0, inclusión/exclusión por CAR, preliminar (`POST` y `DELETE`), resumen centralizado (`rvierce/resumen/web/resumencomprobantes`), inconsistencias, constancias y carga de No Domiciliados (`080500`).
- **`SireTicketServicio`**: `consultaestadotickets`, `archivoreporte`, estados `00..06` y polling con backoff exponencial en `esperarTicket`.

---

## 4. Convenciones y Validación
- Idioma español y prefijo `Sire` / `SIRE`, preservando nombres exactos de campos JSON y parámetros HTTP de SUNAT.
- Validación mediante `dart analyze`, `dart test` y `dart pub publish --dry-run`.
