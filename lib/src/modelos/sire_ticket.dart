// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:convert';

/// Estado de procesamiento del ticket asíncrono en SUNAT.
enum SireEstadoTicket {
  enProceso(codigo: '01', descripcion: 'En Proceso / Pendiente'),
  terminado(codigo: '02', descripcion: 'Terminado Satisfactoriamente'),
  terminadoConErrores(codigo: '03', descripcion: 'Terminado con Observaciones / Errores'),
  fallido(codigo: '04', descripcion: 'Error de Procesamiento');

  final String codigo;
  final String descripcion;

  const SireEstadoTicket({
    required this.codigo,
    required this.descripcion,
  });

  static SireEstadoTicket porCodigo(String? codigo) {
    if (codigo == null) return SireEstadoTicket.enProceso;
    final normalizado = codigo.trim().padLeft(2, '0');
    for (final estado in SireEstadoTicket.values) {
      if (estado.codigo == normalizado) return estado;
    }
    return SireEstadoTicket.enProceso;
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

  /// Código de estado devuelto por el API (ej. '01', '02', '03').
  final String codEstado;

  /// Descripción legible devuelta por SUNAT para el estado actual.
  final String? desEstado;

  /// Nombre del archivo de reporte generado por SUNAT (ej. `LE20600000001...zip`).
  final String? nomArchivoReporte;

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
    this.arcReporte,
    this.archivosReporte = const [],
  });

  /// Deserializa la respuesta JSON de consulta de ticket devuelta por SUNAT.
  factory SireTicket.desdeJson(Map<String, dynamic> json) {
    final ticketNum = (json['numTicket'] ?? json['ticket'] ?? '').toString();
    final codEst = (json['codEstado'] ?? json['codEstadoProceso'] ?? '01').toString();

    List<String> archivos = [];
    if (json['archivos'] is List) {
      archivos = (json['archivos'] as List)
          .map((e) => (e is Map ? e['nomArchivo'] ?? '' : e.toString()).toString())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return SireTicket(
      numTicket: ticketNum,
      codEstado: codEst,
      fecInicio: json['fecInicio']?.toString(),
      fecFin: json['fecFin']?.toString(),
      desEstado: json['desEstado']?.toString(),
      nomArchivoReporte: json['nomArchivoReporte']?.toString(),
      arcReporte: json['arcReporte']?.toString(),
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
      if (arcReporte != null) 'arcReporte': arcReporte,
      if (archivosReporte.isNotEmpty) 'archivos': archivosReporte,
    };
  }

  /// Estado tipado del ticket.
  SireEstadoTicket get estado => SireEstadoTicket.porCodigo(codEstado);

  /// Indica si el procesamiento en SUNAT ha culminado (con o sin observaciones).
  bool get estaTerminado =>
      estado == SireEstadoTicket.terminado ||
      estado == SireEstadoTicket.terminadoConErrores ||
      estado == SireEstadoTicket.fallido;

  /// Indica si el procesamiento concluyó de manera 100% exitosa.
  bool get esExitoso => estado == SireEstadoTicket.terminado;

  /// Indica si el proceso presentó errores u observaciones que requieren atención.
  bool get tieneErrores =>
      estado == SireEstadoTicket.terminadoConErrores ||
      estado == SireEstadoTicket.fallido;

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
