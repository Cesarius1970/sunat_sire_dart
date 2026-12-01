## 0.2.0

- **Protocolo TUS 1.0.0 y transporte HTTP robusto:**
  - Implementación de carga resumible `subirArchivoTus` (`POST` creación + `PATCH` por bloques configurables de 5 MB y `Upload-Metadata` en Base64) en `SireClienteHttp`.
  - Reintento único automático ante HTTP `401` renovando el token OAuth 2.0.
  - Cierre unificado del `http.Client` compartido entre autenticación y cliente HTTP en `SireCliente.cerrar()`.
  - Validación estricta de `periodoTributario` (`^\d{6}$`), decodificación JSON segura (`decodificarJsonSeguro`), precedencia de encabezados y métodos `putJson` / `delete`.
- **Alineamiento con contratos oficiales SUNAT SIRE:**
  - Corrección de nomenclatura R.S. N° 112-2021/SUNAT a exactamente **33 caracteres** base (y 35 con correlativo `NN` cuando `CC=03`).
  - Actualización de tickets a `consultaestadotickets` y `archivoreporte` con códigos de estado `00`..`06` y backoff exponencial en `esperarTicket`.
  - Corrección de paginación (`page` / `perPage`), exportación RCE (`exportacioncomprobantepropuesta`), resúmenes centralizados (`rvierce/resumen/web/resumencomprobantes`) y `codOrigenEnvio: '2'`.
- **Nuevos módulos y modelos especializados:**
  - Nuevo servicio `SirePadronServicio` (`consultarPeriodos`) integrado en `SireCliente.padron`.
  - Nuevas operaciones en RVIE y RCE: `complementarPropuesta*`, `incluirExcluirComprobantes*`, `eliminarPreliminar*`, `registrarAjustesPosteriores*`, `consultarInconsistencias*`, `descargarConstancia*` y `cargarNoDomiciliados` (`080500` - Anexo 9).
  - Nuevos modelos: `SireComprobanteRvie`, `SireComprobanteRce`, `SireComprobanteNoDomiciliado`, `SireEjercicio`, `SirePeriodo`, `SireInconsistencia` y `SireConstancia`.
- **Configuración y certificado digital:**
  - Soporte de `urlBaseSirePersonalizada` y `urlSeguridadPersonalizada` en `SireConfiguracion` y constructores de `SireCliente`.
  - Certificado digital opcional (`null` permitido en Producción y Pruebas; rechazo explícito si se pasa `SireCertificadoDigital.mockPruebas()` en Producción).
  - **Eliminación de `sunat_cpe_dart`** (cambio incompatible: se remueven `SireCertificadoDigital.desdeCpeCertificado` y `aCpeCertificado` al no requerirse firma CPE en la API REST del SIRE).

## 0.1.1

- Ajuste de restricción del SDK Dart a `^3.11.1`.

## 0.1.0

- Versión inicial del paquete `sunat_sire_dart`.
- Configuración de estructura de directorios, metadata del paquete y documentación técnica.
- Preparación para integración con el Sistema Integrado de Registros Electrónicos (SIRE) de SUNAT (RVIE y RCE).
