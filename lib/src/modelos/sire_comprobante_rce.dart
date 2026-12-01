// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'sire_comprobante.dart';

/// Comprobante especializado para el Registro de Compras Electrónico Nacional (RCE - Anexo 11).
class SireComprobanteRce extends SireComprobante {
  /// Año de emisión de la DUA o DSI (para importaciones).
  final String? anioEmisionDua;

  /// Número final del rango.
  final String? numFinalRango;

  /// Base imponible de adquisiciones gravadas destinadas a operaciones gravadas y no gravadas (DGNG).
  final double mtoBiGravadaDgng;

  /// IGV de adquisiciones gravadas destinadas a operaciones gravadas y no gravadas (DGNG).
  final double mtoIgvDgng;

  /// Base imponible de adquisiciones gravadas destinadas a operaciones no gravadas (DNG).
  final double mtoBiGravadaDng;

  /// IGV de adquisiciones gravadas destinadas a operaciones no gravadas (DNG).
  final double mtoIgvDng;

  /// Impuesto al consumo de bolsas de plástico (ICBPER).
  final double mtoIcbper;

  /// Fecha de emisión del comprobante que se modifica.
  final String? fecEmisionMod;

  /// Tipo de comprobante que se modifica.
  final String? codTipoCpeMod;

  /// Serie del comprobante que se modifica.
  final String? numSerieMod;

  /// Código de aduana del documento modificado (Catálogo Aduanas).
  final String? codAduanaMod;

  /// Número correlativo del comprobante que se modifica.
  final String? numCpeMod;

  /// Fecha de emisión de constancia de depósito de detracción.
  final String? fecDetraccion;

  /// Número de constancia de depósito de detracción.
  final String? numDetraccion;

  /// Marca de comprobante sujeto a retención (`1` si aplica).
  final String? indRetencion;

  /// Clasificación de bienes y servicios adquiridos (Tabla 30 SUNAT).
  final String? clasificacionBienesServicios;

  /// Identificación del contrato o proyecto.
  final String? idContrato;

  /// Indicador de error de tipo de cambio (`1` si aplica).
  final String? indErrorTipoCambio;

  /// Indicador de comprobante cancelado con medio de pago (`1` si aplica).
  final String? indMedioPago;

  const SireComprobanteRce({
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
    this.anioEmisionDua,
    this.numFinalRango,
    this.mtoBiGravadaDgng = 0.0,
    this.mtoIgvDgng = 0.0,
    this.mtoBiGravadaDng = 0.0,
    this.mtoIgvDng = 0.0,
    this.mtoIcbper = 0.0,
    this.fecEmisionMod,
    this.codTipoCpeMod,
    this.numSerieMod,
    this.codAduanaMod,
    this.numCpeMod,
    this.fecDetraccion,
    this.numDetraccion,
    this.indRetencion,
    this.clasificacionBienesServicios,
    this.idContrato,
    this.indErrorTipoCambio,
    this.indMedioPago,
  });

  /// Deserializa desde JSON de SUNAT incluyendo campos extendidos de RCE.
  factory SireComprobanteRce.desdeJson(Map<String, dynamic> json) {
    final base = SireComprobante.desdeJson(json);
    return SireComprobanteRce(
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
      anioEmisionDua: json['anioEmisionDua']?.toString(),
      numFinalRango: json['numFinalRango']?.toString(),
      mtoBiGravadaDgng: SireComprobante.parseMonto(json['mtoBiGravadaDgng']),
      mtoIgvDgng: SireComprobante.parseMonto(json['mtoIgvDgng']),
      mtoBiGravadaDng: SireComprobante.parseMonto(json['mtoBiGravadaDng']),
      mtoIgvDng: SireComprobante.parseMonto(json['mtoIgvDng']),
      mtoIcbper: SireComprobante.parseMonto(json['mtoIcbper']),
      fecEmisionMod: json['fecEmisionMod']?.toString(),
      codTipoCpeMod: json['codTipoCpeMod']?.toString(),
      numSerieMod: json['numSerieMod']?.toString(),
      codAduanaMod: json['codAduanaMod']?.toString(),
      numCpeMod: json['numCpeMod']?.toString(),
      fecDetraccion: json['fecDetraccion']?.toString(),
      numDetraccion: json['numDetraccion']?.toString(),
      indRetencion: json['indRetencion']?.toString(),
      clasificacionBienesServicios:
          json['clasificacionBienesServicios']?.toString(),
      idContrato: json['idContrato']?.toString(),
      indErrorTipoCambio: json['indErrorTipoCambio']?.toString(),
      indMedioPago: json['indMedioPago']?.toString(),
    );
  }

  @override
  Map<String, dynamic> aJson() {
    return {
      ...super.aJson(),
      if (anioEmisionDua != null) 'anioEmisionDua': anioEmisionDua,
      if (numFinalRango != null) 'numFinalRango': numFinalRango,
      'mtoBiGravadaDgng': mtoBiGravadaDgng,
      'mtoIgvDgng': mtoIgvDgng,
      'mtoBiGravadaDng': mtoBiGravadaDng,
      'mtoIgvDng': mtoIgvDng,
      'mtoIcbper': mtoIcbper,
      if (fecEmisionMod != null) 'fecEmisionMod': fecEmisionMod,
      if (codTipoCpeMod != null) 'codTipoCpeMod': codTipoCpeMod,
      if (numSerieMod != null) 'numSerieMod': numSerieMod,
      if (codAduanaMod != null) 'codAduanaMod': codAduanaMod,
      if (numCpeMod != null) 'numCpeMod': numCpeMod,
      if (fecDetraccion != null) 'fecDetraccion': fecDetraccion,
      if (numDetraccion != null) 'numDetraccion': numDetraccion,
      if (indRetencion != null) 'indRetencion': indRetencion,
      if (clasificacionBienesServicios != null)
        'clasificacionBienesServicios': clasificacionBienesServicios,
      if (idContrato != null) 'idContrato': idContrato,
      if (indErrorTipoCambio != null) 'indErrorTipoCambio': indErrorTipoCambio,
      if (indMedioPago != null) 'indMedioPago': indMedioPago,
    };
  }

  /// Genera la línea de trama estructurada delimitada por plecas (`|`) para RCE (Anexo 11 - 41 columnas).
  String aTramaRce() {
    return [
      numRuc,
      nomRazonSocialEmisor ?? '',
      SireComprobante.codPeriodoTributario(fecEmision),
      numCar ?? '',
      SireComprobante.formatearFechaSunat(fecEmision),
      fecVcto != null ? SireComprobante.formatearFechaSunat(fecVcto!) : '',
      codTipoCpe,
      numSerie,
      anioEmisionDua ?? '',
      numCpe,
      numFinalRango ?? '',
      codDocIdentidad ?? '',
      numDocIdentidad ?? '',
      nomRazonSocial ?? '',
      mtoBiGravada.toStringAsFixed(2),
      mtoIgv.toStringAsFixed(2),
      mtoBiGravadaDgng.toStringAsFixed(2),
      mtoIgvDgng.toStringAsFixed(2),
      mtoBiGravadaDng.toStringAsFixed(2),
      mtoIgvDng.toStringAsFixed(2),
      mtoBiExonerada.toStringAsFixed(2),
      mtoBiInafecta.toStringAsFixed(2),
      mtoIsc.toStringAsFixed(2),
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
      codAduanaMod ?? '',
      numCpeMod ?? '',
      fecDetraccion != null
          ? SireComprobante.formatearFechaSunat(fecDetraccion!)
          : '',
      numDetraccion ?? '',
      indRetencion ?? '',
      clasificacionBienesServicios ?? '',
      idContrato ?? '',
      indErrorTipoCambio ?? '',
      indMedioPago ?? '',
      codEstado,
    ].join('|');
  }
}
