// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Representa la Constancia de Recepción (CDR / Constancia de Presentación) del SIRE.
class SireConstancia {
  /// Número de constancia de recepción asignado por SUNAT.
  final String? numConstancia;

  /// Periodo tributario al que corresponde la constancia (`AAAAMM`).
  final String perTributario;

  /// Código del libro electrónico (`140000` RVIE o `080000` RCE).
  final String codLibro;

  /// Fecha de generación de la constancia.
  final String? fecGeneracion;

  /// Nombre sugerido del archivo de constancia.
  final String nomArchivo;

  /// Contenido binario del documento PDF o archivo descargado.
  final List<int> bytesPdf;

  const SireConstancia({
    this.numConstancia,
    required this.perTributario,
    required this.codLibro,
    this.fecGeneracion,
    required this.nomArchivo,
    required this.bytesPdf,
  });
}
