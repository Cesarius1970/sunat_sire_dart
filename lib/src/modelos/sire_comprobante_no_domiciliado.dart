// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'sire_comprobante.dart';

/// Comprobante especializado para el Registro de Compras de Sujetos No Domiciliados (`080500` - Anexo 9).
class SireComprobanteNoDomiciliado extends SireComprobante {
  /// Valor de las adquisiciones no gravadas en el exterior.
  final double mtoAdqNoGravadas;

  /// Valor de otros conceptos adicionales.
  final double mtoOtrosConceptos;

  /// País de residencia del sujeto no domiciliado (Tabla 35 SUNAT).
  final String paisResidencia;

  /// Domicilio en el extranjero del sujeto no domiciliado.
  final String? domicilioExtranjero;

  /// Número de identificación tributaria del sujeto no domiciliado (NIF / Tax ID).
  final String nifNoDomiciliado;

  /// Apellidos y nombres o razón social del beneficiario efectivo de los pagos.
  final String? nomBeneficiario;

  /// País de residencia del beneficiario efectivo (Tabla 35 SUNAT).
  final String? paisBeneficiario;

  /// Vínculo entre el contribuyente y el residente en el extranjero (Tabla 27 SUNAT).
  final String? vinculoContribuyente;

  /// Monto de la renta bruta.
  final double mtoRentaBruta;

  /// Deducción / costo de enajenación de bienes de capital.
  final double mtoDeduccionCosto;

  /// Monto de la renta neta.
  final double mtoRentaNeta;

  /// Tasa de retención aplicada (%).
  final double tasaRetencion;

  /// Impuesto retenido.
  final double mtoImpuestoRetenido;

  /// Código del convenio para evitar la doble imposición (Tabla 25 SUNAT).
  final String? codConvenioDobleImposicion;

  /// Código de exoneración aplicada (Tabla 33 SUNAT).
  final String? codExoneracionAplicada;

  /// Código de tipo de renta (Tabla 31 SUNAT).
  final String? codTipoRenta;

  /// Código de modalidad del servicio prestado por el no domiciliado (Tabla 32 SUNAT).
  final String? codModalidadServicio;

  /// Indicador de aplicación del artículo 76 de la Ley del Impuesto a la Renta (`1` si aplica).
  final String? indArt76;

  /// Código de aduana de la DUA/DSI que sustenta el crédito fiscal.
  final String? codAduanaDua;

  /// Año de emisión de la DUA/DSI.
  final String? anioEmisionDua;

  /// Número de la DUA/DSI o comprobante que sustenta el crédito fiscal.
  final String? numComprobanteDua;

  /// Monto del IGV por utilización de servicios / DUA.
  final double mtoIgvDua;

  const SireComprobanteNoDomiciliado({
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
    super.codMoneda = 'USD',
    super.tipoCambio,
    super.mtoBiGravada = 0.0,
    super.mtoIgv = 0.0,
    super.mtoBiExonerada = 0.0,
    super.mtoBiInafecta = 0.0,
    super.mtoIsc = 0.0,
    super.mtoOtrosTributos = 0.0,
    required super.mtoTotal,
    super.codEstado = '0',
    this.mtoAdqNoGravadas = 0.0,
    this.mtoOtrosConceptos = 0.0,
    required this.paisResidencia,
    this.domicilioExtranjero,
    required this.nifNoDomiciliado,
    this.nomBeneficiario,
    this.paisBeneficiario,
    this.vinculoContribuyente,
    this.mtoRentaBruta = 0.0,
    this.mtoDeduccionCosto = 0.0,
    this.mtoRentaNeta = 0.0,
    this.tasaRetencion = 0.0,
    this.mtoImpuestoRetenido = 0.0,
    this.codConvenioDobleImposicion = '00',
    this.codExoneracionAplicada,
    this.codTipoRenta,
    this.codModalidadServicio,
    this.indArt76,
    this.codAduanaDua,
    this.anioEmisionDua,
    this.numComprobanteDua,
    this.mtoIgvDua = 0.0,
  });

  /// Deserializa desde JSON de SUNAT incluyendo atributos de No Domiciliados.
  factory SireComprobanteNoDomiciliado.desdeJson(Map<String, dynamic> json) {
    final base = SireComprobante.desdeJson(json);
    return SireComprobanteNoDomiciliado(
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
      mtoAdqNoGravadas: SireComprobante.parseMonto(json['mtoAdqNoGravadas']),
      mtoOtrosConceptos: SireComprobante.parseMonto(json['mtoOtrosConceptos']),
      paisResidencia: (json['paisResidencia'] ?? '').toString(),
      domicilioExtranjero: json['domicilioExtranjero']?.toString(),
      nifNoDomiciliado: (json['nifNoDomiciliado'] ?? '').toString(),
      nomBeneficiario: json['nomBeneficiario']?.toString(),
      paisBeneficiario: json['paisBeneficiario']?.toString(),
      vinculoContribuyente: json['vinculoContribuyente']?.toString(),
      mtoRentaBruta: SireComprobante.parseMonto(json['mtoRentaBruta']),
      mtoDeduccionCosto: SireComprobante.parseMonto(json['mtoDeduccionCosto']),
      mtoRentaNeta: SireComprobante.parseMonto(json['mtoRentaNeta']),
      tasaRetencion: SireComprobante.parseMonto(json['tasaRetencion']),
      mtoImpuestoRetenido:
          SireComprobante.parseMonto(json['mtoImpuestoRetenido']),
      codConvenioDobleImposicion:
          json['codConvenioDobleImposicion']?.toString() ?? '00',
      codExoneracionAplicada: json['codExoneracionAplicada']?.toString(),
      codTipoRenta: json['codTipoRenta']?.toString(),
      codModalidadServicio: json['codModalidadServicio']?.toString(),
      indArt76: json['indArt76']?.toString(),
      codAduanaDua: json['codAduanaDua']?.toString(),
      anioEmisionDua: json['anioEmisionDua']?.toString(),
      numComprobanteDua: json['numComprobanteDua']?.toString(),
      mtoIgvDua: SireComprobante.parseMonto(json['mtoIgvDua']),
    );
  }

  @override
  Map<String, dynamic> aJson() {
    return {
      ...super.aJson(),
      'mtoAdqNoGravadas': mtoAdqNoGravadas,
      'mtoOtrosConceptos': mtoOtrosConceptos,
      'paisResidencia': paisResidencia,
      if (domicilioExtranjero != null)
        'domicilioExtranjero': domicilioExtranjero,
      'nifNoDomiciliado': nifNoDomiciliado,
      if (nomBeneficiario != null) 'nomBeneficiario': nomBeneficiario,
      if (paisBeneficiario != null) 'paisBeneficiario': paisBeneficiario,
      if (vinculoContribuyente != null)
        'vinculoContribuyente': vinculoContribuyente,
      'mtoRentaBruta': mtoRentaBruta,
      'mtoDeduccionCosto': mtoDeduccionCosto,
      'mtoRentaNeta': mtoRentaNeta,
      'tasaRetencion': tasaRetencion,
      'mtoImpuestoRetenido': mtoImpuestoRetenido,
      if (codConvenioDobleImposicion != null)
        'codConvenioDobleImposicion': codConvenioDobleImposicion,
      if (codExoneracionAplicada != null)
        'codExoneracionAplicada': codExoneracionAplicada,
      if (codTipoRenta != null) 'codTipoRenta': codTipoRenta,
      if (codModalidadServicio != null)
        'codModalidadServicio': codModalidadServicio,
      if (indArt76 != null) 'indArt76': indArt76,
      if (codAduanaDua != null) 'codAduanaDua': codAduanaDua,
      if (anioEmisionDua != null) 'anioEmisionDua': anioEmisionDua,
      if (numComprobanteDua != null) 'numComprobanteDua': numComprobanteDua,
      'mtoIgvDua': mtoIgvDua,
    };
  }

  /// Genera la línea de trama estructurada delimitada por plecas (`|`) para RCE No Domiciliados (Anexo 9 - 36 columnas).
  String aTramaNoDomiciliado() {
    return [
      SireComprobante.codPeriodoTributario(fecEmision),
      numCar ?? '',
      SireComprobante.formatearFechaSunat(fecEmision),
      codTipoCpe,
      numSerie,
      numCpe,
      mtoAdqNoGravadas.toStringAsFixed(2),
      mtoOtrosConceptos.toStringAsFixed(2),
      mtoTotal.toStringAsFixed(2),
      codTipoCpe == '91' ? codTipoCpe : '',
      numSerie,
      anioEmisionDua ?? '',
      numComprobanteDua ?? '',
      mtoIgvDua.toStringAsFixed(2),
      codMoneda,
      tipoCambio != null ? tipoCambio!.toStringAsFixed(3) : '',
      paisResidencia,
      nomRazonSocial ?? '',
      domicilioExtranjero ?? '',
      nifNoDomiciliado,
      numDocIdentidad ?? '',
      nomBeneficiario ?? '',
      paisBeneficiario ?? '',
      vinculoContribuyente ?? '',
      mtoRentaBruta.toStringAsFixed(2),
      mtoDeduccionCosto.toStringAsFixed(2),
      mtoRentaNeta.toStringAsFixed(2),
      tasaRetencion.toStringAsFixed(2),
      mtoImpuestoRetenido.toStringAsFixed(2),
      codConvenioDobleImposicion ?? '00',
      codExoneracionAplicada ?? '',
      codTipoRenta ?? '',
      codModalidadServicio ?? '',
      indArt76 ?? '',
      '', // Estado / anotación complementaria
      codEstado,
    ].join('|');
  }
}
