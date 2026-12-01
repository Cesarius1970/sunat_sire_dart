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

  /// RUC del contribuyente / emisor.
  final String numRuc;

  /// Razón social del contribuyente declarante (columna 2 de las tramas RVIE/RCE).
  final String? nomRazonSocialEmisor;

  /// Código de tipo de documento del comprobante (Catálogo 02 SUNAT, ej. '01', '03', '07').
  final String codTipoCpe;

  /// Serie del comprobante (ej. 'F001', 'B001', 'E001').
  final String numSerie;

  /// Número correlativo del comprobante (hasta 10 dígitos en CAR).
  final String numCpe;

  /// Fecha de emisión en formato YYYY-MM-DD o DD/MM/YYYY.
  final String fecEmision;

  /// Fecha de vencimiento o de pago.
  final String? fecVcto;

  /// Tipo de documento de identidad del cliente o proveedor (Catálogo 01).
  final String? codDocIdentidad;

  /// Número de documento de identidad del cliente o proveedor.
  final String? numDocIdentidad;

  /// Apellidos y nombres o razón social del cliente o proveedor.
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
    this.nomRazonSocialEmisor,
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

  /// Convierte cualquier valor numérico o texto en `double`.
  static double parseMonto(dynamic valor) {
    if (valor == null) return 0.0;
    if (valor is num) return valor.toDouble();
    return double.tryParse(valor.toString()) ?? 0.0;
  }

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
    return SireComprobante(
      numCar: json['numCar']?.toString(),
      numRuc: (json['numRuc'] ?? json['rucEmisor'] ?? '').toString(),
      nomRazonSocialEmisor:
          (json['nomRazonSocialEmisor'] ?? json['nomRazonSocialContribuyente'])
              ?.toString(),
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
      if (nomRazonSocialEmisor != null)
        'nomRazonSocialEmisor': nomRazonSocialEmisor,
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

  /// Construye el Código de Anotación de Registro (CAR) de 27 caracteres según formato SUNAT.
  String generarCar() {
    final ruc = numRuc.trim().padLeft(11, '0');
    final tipo = codTipoCpe.trim().padLeft(2, '0');
    final serie = numSerie.trim().padLeft(4, '0');
    final numero = numCpe.trim().padLeft(10, '0');
    return '$ruc$tipo$serie$numero';
  }

  /// Genera la línea de trama estructurada delimitada por plecas (`|`) para reemplazo en RVIE (Anexo 3).
  String aTramaRvie() {
    return [
      numRuc,
      nomRazonSocialEmisor ?? '',
      codPeriodoTributario(fecEmision),
      numCar ?? '',
      formatearFechaSunat(fecEmision),
      fecVcto != null ? formatearFechaSunat(fecVcto!) : '',
      codTipoCpe,
      numSerie,
      numCpe,
      '', // Número final si es rango
      codDocIdentidad ?? '',
      numDocIdentidad ?? '',
      nomRazonSocial ?? '',
      '0.00', // Valor facturado exportación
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

  /// Formatea una fecha (`YYYY-MM-DD` o `DD/MM/YYYY`) al estándar `DD/MM/YYYY` requerido por los anexos SIRE.
  static String formatearFechaSunat(String fecha) {
    final valor = fecha.trim();
    if (valor.isEmpty) return '';
    final matchIso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(valor);
    if (matchIso != null) {
      return '${matchIso.group(3)}/${matchIso.group(2)}/${matchIso.group(1)}';
    }
    return valor;
  }

  /// Extrae el periodo tributario en formato `YYYYMM` desde `YYYY-MM-DD` o `DD/MM/YYYY`.
  static String codPeriodoTributario(String fecha) {
    final valor = fecha.trim();
    final matchIso = RegExp(r'^(\d{4})-(\d{2})-\d{2}').firstMatch(valor);
    if (matchIso != null) {
      return '${matchIso.group(1)}${matchIso.group(2)}';
    }
    final matchLatam = RegExp(r'^\d{2}/(\d{2})/(\d{4})').firstMatch(valor);
    if (matchLatam != null) {
      return '${matchLatam.group(2)}${matchLatam.group(1)}';
    }
    final limpia = valor.replaceAll('-', '').replaceAll('/', '');
    if (limpia.length == 6 && limpia.startsWith('20')) {
      return limpia;
    }
    return '';
  }
}
