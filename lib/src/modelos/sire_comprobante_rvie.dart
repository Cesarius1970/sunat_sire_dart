// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'sire_comprobante.dart';

/// Comprobante especializado para el Registro de Ventas e Ingresos Electrónico (RVIE - Anexo 3).
class SireComprobanteRvie extends SireComprobante {
  /// Número final del rango (para tickets/resúmenes consolidados).
  final String? numFinalRango;

  /// Valor facturado de exportación.
  final double mtoValFactExpo;

  /// Descuento de la base imponible.
  final double mtoDsctoBi;

  /// Descuento del IGV.
  final double mtoDsctoIgv;

  /// Base imponible de ventas del arroz pilado (IVAP).
  final double mtoBiIvap;

  /// Impuesto a las ventas del arroz pilado (IVAP).
  final double mtoIvap;

  /// Impuesto al consumo de bolsas de plástico (ICBPER).
  final double mtoIcbper;

  /// Fecha de emisión del comprobante modificado (notas de crédito/débito).
  final String? fecEmisionMod;

  /// Tipo de comprobante modificado (Catálogo 02).
  final String? codTipoCpeMod;

  /// Serie del comprobante modificado.
  final String? numSerieMod;

  /// Número correlativo del comprobante modificado.
  final String? numCpeMod;

  /// Identificación del contrato o proyecto de operadores de sociedades irregulares.
  final String? idContrato;

  /// Indicador de error de tipo de cambio (`1` si aplica).
  final String? indErrorTipoCambio;

  /// Indicador de comprobante cancelado con medio de pago (`1` si aplica).
  final String? indMedioPago;

  const SireComprobanteRvie({
    super.numCar,
    required super.numRuc,
    super.nomRazonSocialEmisor,
    required super.codTipoCpe,
    required super.numSerie,
    required super.numCpe,
    required super.fecEmision,
    super.fecVcto,
    super.codDocIdentidad,
    super.numDocIdentidad,
    super.nomRazonSocial,
    super.codMoneda = 'PEN',
    super.tipoCambio,
    super.mtoBiGravada = 0.0,
    super.mtoIgv = 0.0,
    super.mtoBiExonerada = 0.0,
    super.mtoBiInafecta = 0.0,
    super.mtoIsc = 0.0,
    super.mtoOtrosTributos = 0.0,
    required super.mtoTotal,
    super.codEstado = '1',
    this.numFinalRango,
    this.mtoValFactExpo = 0.0,
    this.mtoDsctoBi = 0.0,
    this.mtoDsctoIgv = 0.0,
    this.mtoBiIvap = 0.0,
    this.mtoIvap = 0.0,
    this.mtoIcbper = 0.0,
    this.fecEmisionMod,
    this.codTipoCpeMod,
    this.numSerieMod,
    this.numCpeMod,
    this.idContrato,
    this.indErrorTipoCambio,
    this.indMedioPago,
  });

  /// Deserializa desde JSON de SUNAT incluyendo campos extendidos de RVIE.
  factory SireComprobanteRvie.desdeJson(Map<String, dynamic> json) {
    final base = SireComprobante.desdeJson(json);
    return SireComprobanteRvie(
      numCar: base.numCar,
      numRuc: base.numRuc,
      nomRazonSocialEmisor: base.nomRazonSocialEmisor,
      codTipoCpe: base.codTipoCpe,
      numSerie: base.numSerie,
      numCpe: base.numCpe,
      fecEmision: base.fecEmision,
      fecVcto: base.fecVcto,
      codDocIdentidad: base.codDocIdentidad,
      numDocIdentidad: base.numDocIdentidad,
      nomRazonSocial: base.nomRazonSocial,
      codMoneda: base.codMoneda,
      tipoCambio: base.tipoCambio,
      mtoBiGravada: base.mtoBiGravada,
      mtoIgv: base.mtoIgv,
      mtoBiExonerada: base.mtoBiExonerada,
      mtoBiInafecta: base.mtoBiInafecta,
      mtoIsc: base.mtoIsc,
      mtoOtrosTributos: base.mtoOtrosTributos,
      mtoTotal: base.mtoTotal,
      codEstado: base.codEstado,
      numFinalRango: json['numFinalRango']?.toString(),
      mtoValFactExpo: SireComprobante.parseMonto(json['mtoValFactExpo']),
      mtoDsctoBi: SireComprobante.parseMonto(json['mtoDsctoBi']),
      mtoDsctoIgv: SireComprobante.parseMonto(json['mtoDsctoIgv']),
      mtoBiIvap: SireComprobante.parseMonto(json['mtoBiIvap']),
      mtoIvap: SireComprobante.parseMonto(json['mtoIvap']),
      mtoIcbper: SireComprobante.parseMonto(json['mtoIcbper']),
      fecEmisionMod: json['fecEmisionMod']?.toString(),
      codTipoCpeMod: json['codTipoCpeMod']?.toString(),
      numSerieMod: json['numSerieMod']?.toString(),
      numCpeMod: json['numCpeMod']?.toString(),
      idContrato: json['idContrato']?.toString(),
      indErrorTipoCambio: json['indErrorTipoCambio']?.toString(),
      indMedioPago: json['indMedioPago']?.toString(),
    );
  }

  @override
  Map<String, dynamic> aJson() {
    return {
      ...super.aJson(),
      if (numFinalRango != null) 'numFinalRango': numFinalRango,
      'mtoValFactExpo': mtoValFactExpo,
      'mtoDsctoBi': mtoDsctoBi,
      'mtoDsctoIgv': mtoDsctoIgv,
      'mtoBiIvap': mtoBiIvap,
      'mtoIvap': mtoIvap,
      'mtoIcbper': mtoIcbper,
      if (fecEmisionMod != null) 'fecEmisionMod': fecEmisionMod,
      if (codTipoCpeMod != null) 'codTipoCpeMod': codTipoCpeMod,
      if (numSerieMod != null) 'numSerieMod': numSerieMod,
      if (numCpeMod != null) 'numCpeMod': numCpeMod,
      if (idContrato != null) 'idContrato': idContrato,
      if (indErrorTipoCambio != null) 'indErrorTipoCambio': indErrorTipoCambio,
      if (indMedioPago != null) 'indMedioPago': indMedioPago,
    };
  }

  @override
  String aTramaRvie() {
    return [
      numRuc,
      nomRazonSocialEmisor ?? '',
      SireComprobante.codPeriodoTributario(fecEmision),
      numCar ?? '',
      SireComprobante.formatearFechaSunat(fecEmision),
      fecVcto != null ? SireComprobante.formatearFechaSunat(fecVcto!) : '',
      codTipoCpe,
      numSerie,
      numCpe,
      numFinalRango ?? '',
      codDocIdentidad ?? '',
      numDocIdentidad ?? '',
      nomRazonSocial ?? '',
      mtoValFactExpo.toStringAsFixed(2),
      mtoBiGravada.toStringAsFixed(2),
      mtoDsctoBi.toStringAsFixed(2),
      mtoIgv.toStringAsFixed(2),
      mtoDsctoIgv.toStringAsFixed(2),
      mtoBiExonerada.toStringAsFixed(2),
      mtoBiInafecta.toStringAsFixed(2),
      mtoIsc.toStringAsFixed(2),
      mtoBiIvap.toStringAsFixed(2),
      mtoIvap.toStringAsFixed(2),
      mtoIcbper.toStringAsFixed(2),
      mtoOtrosTributos.toStringAsFixed(2),
      mtoTotal.toStringAsFixed(2),
      codMoneda,
      tipoCambio != null ? tipoCambio!.toStringAsFixed(3) : '',
      fecEmisionMod != null
          ? SireComprobante.formatearFechaSunat(fecEmisionMod!)
          : '',
      codTipoCpeMod ?? '',
      numSerieMod ?? '',
      numCpeMod ?? '',
      idContrato ?? '',
      indErrorTipoCambio ?? '',
      indMedioPago ?? '',
      codEstado,
    ].join('|');
  }
}
