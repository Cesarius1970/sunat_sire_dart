// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:convert';

/// Estado de procesamiento del ticket asíncrono en SUNAT (`00`..`06`).
enum SireEstadoTicket {
  noIniciado(codigo: '00', descripcion: 'No iniciado'),
  cargado(codigo: '01', descripcion: 'Cargado / En cola'),
  enValidacion(codigo: '02', descripcion: 'En validación'),
  enProceso(codigo: '03', descripcion: 'En proceso'),
  rechazado(codigo: '04', descripcion: 'Rechazado / Fallido'),
  procesadoConErrores(codigo: '05', descripcion: 'Procesado con errores'),
  terminado(codigo: '06', descripcion: 'Terminado'),
  desconocido(codigo: '99', descripcion: 'Desconocido');

  final String codigo;
  final String descripcion;

  const SireEstadoTicket({
    required this.codigo,
    required this.descripcion,
  });

  /// Convierte el código de estado devuelto por SUNAT al valor de [SireEstadoTicket].
  static SireEstadoTicket porCodigo(String? codigo) {
    if (codigo == null || codigo.trim().isEmpty) {
      return SireEstadoTicket.desconocido;
    }
    final normalizado = codigo.trim().padLeft(2, '0');
    for (final estado in SireEstadoTicket.values) {
      if (estado.codigo == normalizado) return estado;
    }
    return SireEstadoTicket.desconocido;
  }
}

/// Modelo representativo del ticket devuelto por SUNAT para operaciones asíncronas.
///
/// **Nota de compatibilidad:** Los nombres de atributos preservan los nombres exactos
/// del contrato JSON de SUNAT (`numTicket`, `fecInicio`, `codEstado`, `nomArchivoReporte`).
class SireTicket {
  /// Número de ticket asignado por SUNAT (ej. `2026010000000123`).
  final String numTicket;

  /// Fecha y hora de recepción y registro del ticket en formato SUNAT.
  final String? fecInicio;

  /// Fecha y hora de finalización del procesamiento.
  final String? fecFin;

  /// Código de estado devuelto por el API (`00`..`06`).
  final String codEstado;

  /// Descripción legible devuelta por SUNAT para el estado actual.
  final String? desEstado;

  /// Nombre del archivo de reporte generado por SUNAT (ej. `LE20600000001...zip`).
  final String? nomArchivoReporte;

  /// Código del tipo de archivo de reporte retornado por SUNAT (ej. `01`).
  final String? codTipoArchivoReporte;

  /// Contenido en Base64 del reporte (si fue devuelto en línea por el API).
  final String? arcReporte;

  /// Lista de archivos o reportes descargables asociados al ticket.
  final List<String> archivosReporte;

  const SireTicket({
    required this.numTicket,
    required this.codEstado,
    this.fecInicio,
    this.fecFin,
    this.desEstado,
    this.nomArchivoReporte,
    this.codTipoArchivoReporte,
    this.arcReporte,
    this.archivosReporte = const [],
  });

  /// Deserializa la respuesta JSON de creación o consulta de ticket devuelta por SUNAT.
  ///
  /// Soporta formato plano y estructuras anidadas (`registros[0]`, `detalleTicket`, `archivoReporte`).
  factory SireTicket.desdeJson(Map<String, dynamic> json) {
    Map<String, dynamic> fuente = json;
    if (json['registros'] is List && (json['registros'] as List).isNotEmpty) {
      final primero = (json['registros'] as List).first;
      if (primero is Map<String, dynamic>) {
        fuente = primero;
      }
    }

    final detalle = fuente['detalleTicket'] is Map<String, dynamic>
        ? fuente['detalleTicket'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final ticketNum = (fuente['numTicket'] ??
            fuente['ticket'] ??
            json['numTicket'] ??
            json['ticket'] ??
            '')
        .toString();
    final codEst = (fuente['codEstadoProceso'] ??
            fuente['codEstado'] ??
            detalle['codEstadoProceso'] ??
            detalle['codEstado'] ??
            '00')
        .toString();

    final List<String> archivos = [];
    String? nomArchivoPrincipal = fuente['nomArchivoReporte']?.toString();
    String? codTipoArchivo = fuente['codTipoArchivoReporte']?.toString();

    final rawArchivos =
        fuente['archivoReporte'] ?? fuente['archivos'] ?? detalle['archivoReporte'];
    if (rawArchivos is List) {
      for (final item in rawArchivos) {
        if (item is Map) {
          final nombre = (item['nomArchivoReporte'] ?? item['nomArchivo'] ?? '').toString();
          if (nombre.isNotEmpty) {
            archivos.add(nombre);
            nomArchivoPrincipal ??= nombre;
          }
          codTipoArchivo ??= item['codTipoArchivoReporte']?.toString();
        } else {
          final nombre = item.toString();
          if (nombre.isNotEmpty) {
            archivos.add(nombre);
            nomArchivoPrincipal ??= nombre;
          }
        }
      }
    }

    return SireTicket(
      numTicket: ticketNum,
      codEstado: codEst,
      fecInicio: (fuente['fecInicio'] ?? detalle['fecInicio'])?.toString(),
      fecFin: (fuente['fecFin'] ?? detalle['fecFin'])?.toString(),
      desEstado:
          (fuente['desEstadoProceso'] ?? fuente['desEstado'] ?? detalle['desEstadoProceso'])
              ?.toString(),
      nomArchivoReporte: nomArchivoPrincipal,
      codTipoArchivoReporte: codTipoArchivo,
      arcReporte: fuente['arcReporte']?.toString(),
      archivosReporte: archivos,
    );
  }

  /// Serializa a formato JSON compatible con SUNAT.
  Map<String, dynamic> aJson() {
    return {
      'numTicket': numTicket,
      'codEstado': codEstado,
      if (fecInicio != null) 'fecInicio': fecInicio,
      if (fecFin != null) 'fecFin': fecFin,
      if (desEstado != null) 'desEstado': desEstado,
      if (nomArchivoReporte != null) 'nomArchivoReporte': nomArchivoReporte,
      if (codTipoArchivoReporte != null)
        'codTipoArchivoReporte': codTipoArchivoReporte,
      if (arcReporte != null) 'arcReporte': arcReporte,
      if (archivosReporte.isNotEmpty) 'archivos': archivosReporte,
    };
  }

  /// Estado tipado del ticket.
  SireEstadoTicket get estado => SireEstadoTicket.porCodigo(codEstado);

  /// Indica si el procesamiento en SUNAT ha culminado (`04`, `05` o `06`).
  bool get estaTerminado =>
      estado == SireEstadoTicket.terminado ||
      estado == SireEstadoTicket.procesadoConErrores ||
      estado == SireEstadoTicket.rechazado;

  /// Indica si el procesamiento concluyó de manera 100% exitosa (`06`).
  bool get esExitoso => estado == SireEstadoTicket.terminado;

  /// Indica si el proceso presentó errores u observaciones que requieren atención (`04` o `05`).
  bool get tieneErrores =>
      estado == SireEstadoTicket.procesadoConErrores ||
      estado == SireEstadoTicket.rechazado;

  /// Bytes decodificados del archivo de reporte si viene embebido en Base64.
  List<int>? get bytesReporteEmbebido {
    if (arcReporte == null || arcReporte!.trim().isEmpty) return null;
    try {
      return base64Decode(arcReporte!.trim());
    } catch (_) {
      return null;
    }
  }
}
