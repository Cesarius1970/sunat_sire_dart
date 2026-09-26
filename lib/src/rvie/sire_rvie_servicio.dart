// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:convert';
import '../comunicacion/sire_cliente_http.dart';
import '../generador/sire_empaquetador_zip.dart';
import '../generador/sire_generador_trama.dart';
import '../generador/sire_nomenclatura_archivo.dart';
import '../modelos/sire_comprobante.dart';
import '../modelos/sire_paginacion.dart';
import '../modelos/sire_propuesta_resumen.dart';
import '../modelos/sire_respuesta_api.dart';
import '../modelos/sire_ticket.dart';
import '../seguridad/sire_certificado_digital.dart';

/// Contrato para el servicio del Registro de Ventas e Ingresos Electrónico (RVIE) de SUNAT.
abstract class SireRvieServicio {
  /// Consulta los comprobantes incluidos en la propuesta de ventas para el [periodoTributario] (YYYYMM).
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuesta({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  });

  /// Solicita de forma asíncrona la descarga masiva de la propuesta de ventas (RVIE). Devuelve un [SireTicket].
  Future<SireRespuestaApi<SireTicket>> descargarPropuesta({
    required String periodoTributario,
  });

  /// Acepta formalmente la propuesta de ventas emitida por SUNAT.
  ///
  /// Requiere [certificado] digital válido en entorno de Producción.
  Future<SireRespuestaApi<SireTicket>> aceptarPropuesta({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  });

  /// Reemplaza la propuesta de ventas de SUNAT con la lista de comprobantes provista por el contribuyente.
  ///
  /// Genera automáticamente la trama en texto plano (Anexo 2) y el archivo ZIP normalizado.
  /// En Producción, el llamador debe proveer obligatoriamente su [certificado] digital.
  Future<SireRespuestaApi<SireTicket>> reemplazarPropuesta({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    SireCertificadoDigital? certificado,
  });

  /// Registra el preliminar del RVIE para generación de libros y anotación de registro.
  Future<SireRespuestaApi<SireTicket>> registrarPreliminar({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  });

  /// Consulta el resumen de totales de la propuesta de ventas para el [periodoTributario].
  Future<SireRespuestaApi<SirePropuestaResumen>> consultarResumenPropuesta({
    required String periodoTributario,
  });
}

/// Implementación concreta del servicio RVIE consumiendo los servicios web API de SUNAT.
class SireRvieServicioImpl implements SireRvieServicio {
  final SireClienteHttp _clienteHttp;

  SireRvieServicioImpl(this._clienteHttp);

  @override
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuesta({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  }) async {
    final ruta =
        '/libros/rvie/propuesta/web/propuesta/$periodoTributario/comprobantes';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: paginacion.aParametrosConsulta(),
    );

    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body);
      final List<SireComprobante> lista = [];

      dynamic registros;
      if (json is Map) {
        registros = json['registros'] ?? json['comprobantes'] ?? json['items'] ?? [];
      } else if (json is List) {
        registros = json;
      }

      if (registros is List) {
        for (final item in registros) {
          if (item is Map<String, dynamic>) {
            lista.add(SireComprobante.desdeJson(item));
          }
        }
      }

      return SireRespuestaApi.exitosa(
        lista,
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: json,
      );
    } else {
      return SireRespuestaApi.fallida(
        'Error al consultar propuesta RVIE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SireTicket>> descargarPropuesta({
    required String periodoTributario,
  }) async {
    final ruta =
        '/libros/rvie/propuesta/web/propuesta/$periodoTributario/exportapropuesta';

    final respuesta = await _clienteHttp.get(ruta);
    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      final ticket = SireTicket.desdeJson(json);
      return SireRespuestaApi.exitosa(ticket, codigoEstadoHttp: respuesta.statusCode);
    } else {
      return SireRespuestaApi.fallida(
        'Error al solicitar exportación de propuesta RVIE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SireTicket>> aceptarPropuesta({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  }) async {
    final cert = _clienteHttp.resolverCertificado(certificado);
    final ruta =
        '/libros/rvie/propuesta/web/propuesta/$periodoTributario/aceptapropuesta';

    final cuerpo = {
      'perTributario': periodoTributario,
      'codOrigenEnvio': '1', // 1 = Sistema del Contribuyente (API)
    };

    final respuesta = await _clienteHttp.postJson(
      ruta,
      cuerpo: cuerpo,
      certificado: cert,
    );

    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      return SireRespuestaApi.exitosa(
        SireTicket.desdeJson(json),
        codigoEstadoHttp: respuesta.statusCode,
      );
    } else {
      return SireRespuestaApi.fallida(
        'Error al aceptar propuesta RVIE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SireTicket>> reemplazarPropuesta({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    SireCertificadoDigital? certificado,
  }) async {
    final cert = _clienteHttp.resolverCertificado(certificado);

    final ruc = _clienteHttp.configuracion.credenciales.ruc;
    final nombreBase = SireNomenclaturaArchivo.generarNombreArchivo(
      ruc: ruc,
      periodoTributario: periodoTributario,
      tipoLibro: SireTipoLibro.rvie,
      codigoOperacion: '02', // Reemplazo
      extension: '',
    );

    final nombreTxt = '$nombreBase.txt';
    final nombreZip = '$nombreBase.zip';

    final tramaTxt = SireGeneradorTrama.generarTramaRvie(comprobantes);
    final bytesZip = SireEmpaquetadorZip.comprimirTexto(
      contenidoTexto: tramaTxt,
      nombreArchivoTxt: nombreTxt,
    );

    final ruta =
        '/libros/rvie/propuesta/web/propuesta/$periodoTributario/reemplazapropuesta';

    final respuesta = await _clienteHttp.postArchivo(
      ruta,
      bytesArchivo: bytesZip,
      nombreArchivo: nombreZip,
      camposAdicionales: {
        'perTributario': periodoTributario,
        'nomArchivoImportacion': nombreZip,
      },
      certificado: cert,
    );

    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      return SireRespuestaApi.exitosa(
        SireTicket.desdeJson(json),
        codigoEstadoHttp: respuesta.statusCode,
      );
    } else {
      return SireRespuestaApi.fallida(
        'Error al reemplazar propuesta RVIE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SireTicket>> registrarPreliminar({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  }) async {
    final cert = _clienteHttp.resolverCertificado(certificado);
    final ruta =
        '/libros/rvie/preliminar/web/registros/$periodoTributario/preliminar';

    final respuesta = await _clienteHttp.postJson(
      ruta,
      cuerpo: {'perTributario': periodoTributario},
      certificado: cert,
    );

    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      return SireRespuestaApi.exitosa(
        SireTicket.desdeJson(json),
        codigoEstadoHttp: respuesta.statusCode,
      );
    } else {
      return SireRespuestaApi.fallida(
        'Error al registrar preliminar RVIE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SirePropuestaResumen>> consultarResumenPropuesta({
    required String periodoTributario,
  }) async {
    final ruta =
        '/libros/rvie/propuesta/web/propuesta/$periodoTributario/resumen';

    final respuesta = await _clienteHttp.get(ruta);
    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      return SireRespuestaApi.exitosa(
        SirePropuestaResumen.desdeJson(json),
        codigoEstadoHttp: respuesta.statusCode,
      );
    } else {
      return SireRespuestaApi.fallida(
        'Error al consultar resumen de propuesta RVIE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }
}
