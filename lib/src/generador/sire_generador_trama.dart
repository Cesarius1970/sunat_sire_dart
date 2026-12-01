// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import '../modelos/sire_comprobante.dart';
import '../modelos/sire_comprobante_no_domiciliado.dart';
import '../modelos/sire_comprobante_rce.dart';

/// Generador de contenido en texto plano estructurado con delimitador pleca (`|`)
/// conforme a los Anexos 3 (RVIE), 11 (RCE Nacional) y 9 (RCE No Domiciliados) de SUNAT.
class SireGeneradorTrama {
  /// Genera la trama de texto para el archivo de reemplazo, complemento o ajuste de Ventas (RVIE Anexo 3).
  static String generarTramaRvie(List<SireComprobante> comprobantes) {
    if (comprobantes.isEmpty) {
      return '';
    }
    final buffer = StringBuffer();
    for (int i = 0; i < comprobantes.length; i++) {
      buffer.write(comprobantes[i].aTramaRvie());
      if (i < comprobantes.length - 1) {
        buffer.write('\r\n');
      }
    }
    return buffer.toString();
  }

  /// Genera la trama de texto para compras nacionales (RCE Anexo 11 - 41 columnas).
  static String generarTramaRce(List<SireComprobante> comprobantes) {
    if (comprobantes.isEmpty) {
      return '';
    }
    final buffer = StringBuffer();
    for (int i = 0; i < comprobantes.length; i++) {
      final c = comprobantes[i];
      if (c is SireComprobanteRce) {
        buffer.write(c.aTramaRce());
      } else {
        final linea = [
          c.numRuc,
          c.nomRazonSocialEmisor ?? '',
          SireComprobante.codPeriodoTributario(c.fecEmision),
          c.numCar ?? '',
          SireComprobante.formatearFechaSunat(c.fecEmision),
          c.fecVcto != null
              ? SireComprobante.formatearFechaSunat(c.fecVcto!)
              : '',
          c.codTipoCpe,
          c.numSerie,
          '', // Año DUA/DAM
          c.numCpe,
          '', // Número final si es rango
          c.codDocIdentidad ?? '',
          c.numDocIdentidad ?? '',
          c.nomRazonSocial ?? '',
          c.mtoBiGravada.toStringAsFixed(2),
          c.mtoIgv.toStringAsFixed(2),
          '0.00', // Base imponible gravada no destinada a crédito
          '0.00', // IGV no destinado a crédito
          '0.00', // Base imponible compras sin crédito
          '0.00', // IGV compras sin crédito
          c.mtoBiExonerada.toStringAsFixed(2),
          c.mtoBiInafecta.toStringAsFixed(2),
          c.mtoIsc.toStringAsFixed(2),
          '0.00', // Impuesto consumo bolsas plásticas
          c.mtoOtrosTributos.toStringAsFixed(2),
          c.mtoTotal.toStringAsFixed(2),
          c.codMoneda,
          c.tipoCambio != null ? c.tipoCambio!.toStringAsFixed(3) : '',
          '', // Fecha emisión doc modificado
          '', // Tipo doc modificado
          '', // Serie doc modificado
          '', // Código aduana doc modificado
          '', // Número correlativo doc modificado
          '', // Fecha emisión constancia detracción
          '', // Número constancia detracción
          '', // Marca retención
          '', // Clasificación bienes y servicios
          '', // Identificación del contrato
          '', // Error de tipo de cambio
          '', // Indicador comprobante cancelado con medio de pago
          c.codEstado,
        ].join('|');
        buffer.write(linea);
      }

      if (i < comprobantes.length - 1) {
        buffer.write('\r\n');
      }
    }
    return buffer.toString();
  }

  /// Genera la trama de texto para compras a sujetos no domiciliados (RCE Anexo 9 - 36 columnas).
  static String generarTramaRceNoDomiciliados(
    List<SireComprobanteNoDomiciliado> comprobantes,
  ) {
    if (comprobantes.isEmpty) {
      return '';
    }
    final buffer = StringBuffer();
    for (int i = 0; i < comprobantes.length; i++) {
      buffer.write(comprobantes[i].aTramaNoDomiciliado());
      if (i < comprobantes.length - 1) {
        buffer.write('\r\n');
      }
    }
    return buffer.toString();
  }
}
