// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Resumen de totales y métricas de una propuesta SIRE (RVIE o RCE).
class SirePropuestaResumen {
  /// Cantidad total de comprobantes incluidos en la propuesta.
  final int totalComprobantes;

  /// Sumatoria de bases imponibles gravadas.
  final double totalBiGravada;

  /// Sumatoria total de IGV/IPM.
  final double totalIgv;

  /// Sumatoria total de montos exonerados.
  final double totalExonerado;

  /// Sumatoria total de montos inafectos.
  final double totalInafecto;

  /// Sumatoria total de ISC.
  final double totalIsc;

  /// Sumatoria total de otros tributos.
  final double totalOtrosTributos;

  /// Importe total acumulado.
  final double totalImporte;

  const SirePropuestaResumen({
    this.totalComprobantes = 0,
    this.totalBiGravada = 0.0,
    this.totalIgv = 0.0,
    this.totalExonerado = 0.0,
    this.totalInafecto = 0.0,
    this.totalIsc = 0.0,
    this.totalOtrosTributos = 0.0,
    this.totalImporte = 0.0,
  });

  factory SirePropuestaResumen.desdeJson(Map<String, dynamic> json) {
    double parseMonto(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return SirePropuestaResumen(
      totalComprobantes: (json['totalComprobantes'] ?? json['numReg'] ?? 0) as int,
      totalBiGravada: parseMonto(json['totalBiGravada'] ?? json['mtoTotalBiGravada']),
      totalIgv: parseMonto(json['totalIgv'] ?? json['mtoTotalIgv']),
      totalExonerado: parseMonto(json['totalExonerado'] ?? json['mtoTotalExonerado']),
      totalInafecto: parseMonto(json['totalInafecto'] ?? json['mtoTotalInafecto']),
      totalIsc: parseMonto(json['totalIsc'] ?? json['mtoTotalIsc']),
      totalOtrosTributos: parseMonto(json['totalOtrosTributos']),
      totalImporte: parseMonto(json['totalImporte'] ?? json['mtoTotalImporte']),
    );
  }

  Map<String, dynamic> aJson() {
    return {
      'totalComprobantes': totalComprobantes,
      'totalBiGravada': totalBiGravada,
      'totalIgv': totalIgv,
      'totalExonerado': totalExonerado,
      'totalInafecto': totalInafecto,
      'totalIsc': totalIsc,
      'totalOtrosTributos': totalOtrosTributos,
      'totalImporte': totalImporte,
    };
  }
}
