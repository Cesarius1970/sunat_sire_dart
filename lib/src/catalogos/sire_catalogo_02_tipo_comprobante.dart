// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Catálogo 02 de SUNAT: Tipo de comprobante de pago o documento aplicable a SIRE (RVIE y RCE).
enum SireCatalogo02TipoComprobante {
  otros(codigo: '00', descripcion: 'Otros documentos'),
  factura(codigo: '01', descripcion: 'Factura'),
  reciboPorHonorarios(codigo: '02', descripcion: 'Recibo por Honorarios'),
  boletaDeVenta(codigo: '03', descripcion: 'Boleta de Venta'),
  liquidacionCompra(codigo: '04', descripcion: 'Liquidación de Compra'),
  boletoAereo(codigo: '05', descripcion: 'Boleto de Transporte Aéreo'),
  cartaPorteAereo(codigo: '06', descripcion: 'Carta de Porte Aéreo'),
  notaDeCredito(codigo: '07', descripcion: 'Nota de Crédito'),
  notaDeDebito(codigo: '08', descripcion: 'Nota de Débito'),
  guiaRemisionRemitente(codigo: '09', descripcion: 'Guía de Remisión - Remitente'),
  reciboServicioPublico(codigo: '14', descripcion: 'Recibo por Servicios Públicos'),
  documentoBancario(codigo: '13', descripcion: 'Documento emitido por bancos e instituciones financieras'),
  comprobanteRetencion(codigo: '20', descripcion: 'Comprobante de Retención'),
  comprobantePercepcion(codigo: '40', descripcion: 'Comprobante de Percepción'),
  duaDam(codigo: '50', descripcion: 'Declaración Única de Aduanas (DUA) / Declaración Aduanera de Mercancías (DAM)'),
  despachoSimplificado(codigo: '52', descripcion: 'Despacho Simplificado de Importación'),
  declaracionMensajeria(codigo: '53', descripcion: 'Declaración de Mensajería o Courier'),
  liquidacionCobranza(codigo: '54', descripcion: 'Liquidación de Cobranza'),
  comprobanteNoDomiciliado(codigo: '91', descripcion: 'Comprobante de No Domiciliado'),
  excesoCreditoFiscal(codigo: '97', descripcion: 'Nota de Crédito - No Domiciliado'),
  excesoDebitoFiscal(codigo: '98', descripcion: 'Nota de Débito - No Domiciliado');

  /// Código de dos dígitos oficial de SUNAT.
  final String codigo;

  /// Descripción oficial del comprobante.
  final String descripcion;

  const SireCatalogo02TipoComprobante({
    required this.codigo,
    required this.descripcion,
  });

  /// Busca por código SUNAT de comprobante.
  static SireCatalogo02TipoComprobante? porCodigo(String? codigo) {
    if (codigo == null) return null;
    final normalizado = codigo.trim().padLeft(2, '0');
    for (final tipo in SireCatalogo02TipoComprobante.values) {
      if (tipo.codigo == normalizado) return tipo;
    }
    return null;
  }
}
