// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import '../catalogos/sire_catalogo_01_tipo_documento.dart';
import '../catalogos/sire_catalogo_02_tipo_comprobante.dart';
import '../catalogos/sire_catalogo_03_tipo_moneda.dart';
import '../catalogos/sire_catalogo_estado_comprobante.dart';

/// Representa un comprobante de pago electrónico en las propuestas y libros del SIRE (RVIE y RCE).
///
/// Los nombres de propiedades siguen los estándares de nomenclatura de la API de SUNAT
/// para facilitar la serialización y evitar incompatibilidades de contrato.
class SireComprobante {
  /// Código de Anotación de Registro (CAR) asignado por SUNAT (27 caracteres).
  final String? numCar;

  /// RUC del emisor o contribuyente.
  final String numRuc;

  /// Código de tipo de documento del comprobante (Catálogo 02 SUNAT, ej. '01', '03', '07').
  final String codTipoCpe;

  /// Serie del comprobante (ej. 'F001', 'B001', 'E001').
  final String numSerie;

  /// Número correlativo del comprobante (hasta 8 dígitos numéricos).
  final String numCpe;

  /// Fecha de emisión en formato YYYY-MM-DD o DD/MM/YYYY.
  final String fecEmision;

  /// Fecha de vencimiento o de pago.
  final String? fecVcto;

  /// Tipo de documento de identidad del cliente o proveedor (Catálogo 01).
  final String? codDocIdentidad;

  /// Número de documento de identidad del cliente o proveedor.
  final String? numDocIdentidad;

  /// Apellidos y nombres o razón social.
  final String? nomRazonSocial;

  /// Código de moneda (Catálogo 03 SUNAT, ej. 'PEN', 'USD').
  final String codMoneda;

  /// Tipo de cambio utilizado en la operación.
  final double? tipoCambio;

  /// Monto de la base imponible de operaciones gravadas con IGV.
  final double mtoBiGravada;

  /// Monto del Impuesto General a las Ventas (IGV) e Impuesto de Promoción Municipal (IPM).
  final double mtoIgv;

  /// Monto total de operaciones exoneradas.
  final double mtoBiExonerada;

  /// Monto total de operaciones inafectas.
  final double mtoBiInafecta;

  /// Monto del Impuesto Selectivo al Consumo (ISC).
  final double mtoIsc;

  /// Monto de otros tributos y cargos no incluidos en la base imponible.
  final double mtoOtrosTributos;

  /// Importe total del comprobante de pago.
  final double mtoTotal;

  /// Estado del comprobante en la propuesta (1 = Activo, 0 = Anulado, 2 = Rechazado).
  final String codEstado;

  const SireComprobante({
    this.numCar,
    required this.numRuc,
    required this.codTipoCpe,
    required this.numSerie,
    required this.numCpe,
    required this.fecEmision,
    this.fecVcto,
    this.codDocIdentidad,
    this.numDocIdentidad,
    this.nomRazonSocial,
    this.codMoneda = 'PEN',
    this.tipoCambio,
    this.mtoBiGravada = 0.0,
    this.mtoIgv = 0.0,
    this.mtoBiExonerada = 0.0,
    this.mtoBiInafecta = 0.0,
    this.mtoIsc = 0.0,
    this.mtoOtrosTributos = 0.0,
    required this.mtoTotal,
    this.codEstado = '1',
  });

  /// Tipo de comprobante tipado.
  SireCatalogo02TipoComprobante? get tipoComprobante =>
      SireCatalogo02TipoComprobante.porCodigo(codTipoCpe);

  /// Tipo de documento de identidad tipado.
  SireCatalogo01TipoDocumento? get tipoDocumentoIdentidad =>
      SireCatalogo01TipoDocumento.porCodigo(codDocIdentidad);

  /// Moneda tipada.
  SireCatalogo03TipoMoneda? get moneda =>
      SireCatalogo03TipoMoneda.porCodigo(codMoneda);

  /// Estado de comprobante tipado.
  SireCatalogoEstadoComprobante? get estadoComprobante =>
      SireCatalogoEstadoComprobante.porCodigo(codEstado);

  /// Deserializa desde JSON retornado por los servicios web de SUNAT.
  factory SireComprobante.desdeJson(Map<String, dynamic> json) {
    double parseMonto(dynamic valor) {
      if (valor == null) return 0.0;
      if (valor is num) return valor.toDouble();
      return double.tryParse(valor.toString()) ?? 0.0;
    }

    return SireComprobante(
      numCar: json['numCar']?.toString(),
      numRuc: (json['numRuc'] ?? json['rucEmisor'] ?? '').toString(),
      codTipoCpe: (json['codTipoCpe'] ?? json['codTipoDoc'] ?? '01').toString(),
      numSerie: (json['numSerie'] ?? json['numSerieCpe'] ?? '').toString(),
      numCpe: (json['numCpe'] ?? json['numDoc'] ?? '').toString(),
      fecEmision: (json['fecEmision'] ?? json['fechaEmision'] ?? '').toString(),
      fecVcto: json['fecVcto']?.toString(),
      codDocIdentidad: json['codDocIdentidad']?.toString(),
      numDocIdentidad: json['numDocIdentidad']?.toString(),
      nomRazonSocial: json['nomRazonSocial']?.toString(),
      codMoneda: (json['codMoneda'] ?? 'PEN').toString(),
      tipoCambio: json['tipoCambio'] != null
          ? double.tryParse(json['tipoCambio'].toString())
          : null,
      mtoBiGravada: parseMonto(json['mtoBiGravada'] ?? json['mtoBi']),
      mtoIgv: parseMonto(json['mtoIgv']),
      mtoBiExonerada: parseMonto(json['mtoBiExonerada'] ?? json['mtoExonerado']),
      mtoBiInafecta: parseMonto(json['mtoBiInafecta'] ?? json['mtoInafecto']),
      mtoIsc: parseMonto(json['mtoIsc']),
      mtoOtrosTributos: parseMonto(json['mtoOtrosTributos']),
      mtoTotal: parseMonto(json['mtoTotal'] ?? json['mtoImporteTotal']),
      codEstado: (json['codEstado'] ?? '1').toString(),
    );
  }

  /// Serializa a JSON compatible con el esquema de SUNAT.
  Map<String, dynamic> aJson() {
    return {
      if (numCar != null) 'numCar': numCar,
      'numRuc': numRuc,
      'codTipoCpe': codTipoCpe,
      'numSerie': numSerie,
      'numCpe': numCpe,
      'fecEmision': fecEmision,
      if (fecVcto != null) 'fecVcto': fecVcto,
      if (codDocIdentidad != null) 'codDocIdentidad': codDocIdentidad,
      if (numDocIdentidad != null) 'numDocIdentidad': numDocIdentidad,
      if (nomRazonSocial != null) 'nomRazonSocial': nomRazonSocial,
      'codMoneda': codMoneda,
      if (tipoCambio != null) 'tipoCambio': tipoCambio,
      'mtoBiGravada': mtoBiGravada,
      'mtoIgv': mtoIgv,
      'mtoBiExonerada': mtoBiExonerada,
      'mtoBiInafecta': mtoBiInafecta,
      'mtoIsc': mtoIsc,
      'mtoOtrosTributos': mtoOtrosTributos,
      'mtoTotal': mtoTotal,
      'codEstado': codEstado,
    };
  }

  /// Genera la línea de trama estructurada delimitada por plecas (`|`) para reemplazo en RVIE (Anexo 2).
  String aTramaRvie() {
    return [
      numRuc,
      nomRazonSocial ?? '',
      codPeriodoTributario(fecEmision),
      numCar ?? '',
      fecEmision,
      fecVcto ?? '',
      codTipoCpe,
      numSerie,
      numCpe,
      '', // Número final si es rango
      codDocIdentidad ?? '',
      numDocIdentidad ?? '',
      nomRazonSocial ?? '',
      '', // Valor facturado exportación
      mtoBiGravada.toStringAsFixed(2),
      '0.00', // Descuento base imponible
      mtoIgv.toStringAsFixed(2),
      '0.00', // Descuento IGV
      mtoBiExonerada.toStringAsFixed(2),
      mtoBiInafecta.toStringAsFixed(2),
      mtoIsc.toStringAsFixed(2),
      '0.00', // Base imponible arroz pilado
      '0.00', // Impuesto arroz pilado
      '0.00', // Impuesto consumo bolsas plásticas
      mtoOtrosTributos.toStringAsFixed(2),
      mtoTotal.toStringAsFixed(2),
      codMoneda,
      tipoCambio != null ? tipoCambio!.toStringAsFixed(3) : '',
      '', // Fecha emisión doc modificado
      '', // Tipo doc modificado
      '', // Serie doc modificado
      '', // Correlativo doc modificado
      '', // Identificación del contrato
      '', // Error de tipo de cambio
      '', // Indicador comprobante cancelado con medio de pago
      codEstado,
    ].join('|');
  }

  /// Extrae el periodo tributario en formato YYYYMM de una fecha.
  static String codPeriodoTributario(String fecha) {
    final limpia = fecha.replaceAll('-', '').replaceAll('/', '');
    if (limpia.length >= 6) {
      if (limpia.startsWith('20')) {
        return limpia.substring(0, 6);
      }
    }
    return '';
  }
}
