// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Representa una inconsistencia o alerta detectada por SUNAT sobre un comprobante en SIRE.
class SireInconsistencia {
  /// Código de Anotación de Registro (CAR) del comprobante observado.
  final String? numCar;

  /// Código de inconsistencia asignado por SUNAT.
  final String codInconsistencia;

  /// Descripción detallada de la inconsistencia detectada.
  final String desInconsistencia;

  /// RUC del emisor/contribuyente involucrado.
  final String? numRuc;

  /// Tipo de comprobante observado (Catálogo 02).
  final String? codTipoCpe;

  /// Serie del comprobante observado.
  final String? numSerie;

  /// Número correlativo del comprobante observado.
  final String? numCpe;

  const SireInconsistencia({
    this.numCar,
    required this.codInconsistencia,
    required this.desInconsistencia,
    this.numRuc,
    this.codTipoCpe,
    this.numSerie,
    this.numCpe,
  });

  /// Deserializa desde JSON de SUNAT.
  factory SireInconsistencia.desdeJson(Map<String, dynamic> json) {
    return SireInconsistencia(
      numCar: json['numCar']?.toString(),
      codInconsistencia:
          (json['codInconsistencia'] ?? json['codError'] ?? '').toString(),
      desInconsistencia: (json['desInconsistencia'] ??
              json['desError'] ??
              json['mensaje'] ??
              '')
          .toString(),
      numRuc: (json['numRuc'] ?? json['numDocIdentidad'])?.toString(),
      codTipoCpe: (json['codTipoCpe'] ?? json['codTipoCDP'])?.toString(),
      numSerie: (json['numSerie'] ?? json['numSerieCDP'])?.toString(),
      numCpe: (json['numCpe'] ?? json['numCDP'])?.toString(),
    );
  }

  /// Serializa a formato JSON compatible con SUNAT.
  Map<String, dynamic> aJson() {
    return {
      if (numCar != null) 'numCar': numCar,
      'codInconsistencia': codInconsistencia,
      'desInconsistencia': desInconsistencia,
      if (numRuc != null) 'numRuc': numRuc,
      if (codTipoCpe != null) 'codTipoCpe': codTipoCpe,
      if (numSerie != null) 'numSerie': numSerie,
      if (numCpe != null) 'numCpe': numCpe,
    };
  }
}
