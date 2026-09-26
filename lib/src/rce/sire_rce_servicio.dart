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

/// Contrato para el servicio del Registro de Compras Electrónico (RCE) de SUNAT.
abstract class SireRceServicio {
  /// Consulta los comprobantes incluidos en la propuesta de compras para el [periodoTributario] (YYYYMM).
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuestaCompras({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  });

  /// Consulta comprobantes de compras emitidos por sujetos no domiciliados en el [periodoTributario].
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuestaNoDomiciliados({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  });

  /// Solicita de forma asíncrona la descarga de la propuesta de compras nacional (RCE).
  Future<SireRespuestaApi<SireTicket>> descargarPropuestaCompras({
    required String periodoTributario,
  });

  /// Acepta formalmente la propuesta de compras nacional emitida por SUNAT.
  ///
  /// Requiere [certificado] digital válido en entorno de Producción.
  Future<SireRespuestaApi<SireTicket>> aceptarPropuestaCompras({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  });

  /// Reemplaza la propuesta de compras de SUNAT con la lista de comprobantes nacional (Anexo 3).
  Future<SireRespuestaApi<SireTicket>> reemplazarPropuestaCompras({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    SireCertificadoDigital? certificado,
  });

  /// Registra el preliminar del RCE para generación de libros y anotación de compras.
  Future<SireRespuestaApi<SireTicket>> registrarPreliminarCompras({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  });

  /// Consulta el resumen de totales de la propuesta de compras para el [periodoTributario].
  Future<SireRespuestaApi<SirePropuestaResumen>> consultarResumenPropuesta({
    required String periodoTributario,
  });
}

/// Implementación concreta del servicio RCE consumiendo los servicios web API de SUNAT.
class SireRceServicioImpl implements SireRceServicio {
  final SireClienteHttp _clienteHttp;

  SireRceServicioImpl(this._clienteHttp);

  @override
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuestaCompras({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  }) async {
    final ruta =
        '/libros/rce/propuesta/web/propuesta/$periodoTributario/comprobantes';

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
        'Error al consultar propuesta RCE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuestaNoDomiciliados({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  }) async {
    final ruta =
        '/libros/rce/propuesta/web/propuesta/$periodoTributario/nodomiciliados/comprobantes';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: paginacion.aParametrosConsulta(),
    );

    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body);
      final List<SireComprobante> lista = [];

      dynamic registros;
      if (json is Map) {
        registros = json['registros'] ?? json['comprobantes'] ?? [];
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
        'Error al consultar propuesta RCE no domiciliados: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SireTicket>> descargarPropuestaCompras({
    required String periodoTributario,
  }) async {
    final ruta =
        '/libros/rce/propuesta/web/propuesta/$periodoTributario/exportapropuesta';

    final respuesta = await _clienteHttp.get(ruta);
    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      final ticket = SireTicket.desdeJson(json);
      return SireRespuestaApi.exitosa(ticket, codigoEstadoHttp: respuesta.statusCode);
    } else {
      return SireRespuestaApi.fallida(
        'Error al solicitar exportación de propuesta RCE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SireTicket>> aceptarPropuestaCompras({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  }) async {
    final cert = _clienteHttp.resolverCertificado(certificado);
    final ruta =
        '/libros/rce/propuesta/web/registroslibros/$periodoTributario/aceptarpropuesta';

    final cuerpo = {
      'perTributario': periodoTributario,
      'codOrigenEnvio': '1',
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
        'Error al aceptar propuesta RCE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SireTicket>> reemplazarPropuestaCompras({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    SireCertificadoDigital? certificado,
  }) async {
    final cert = _clienteHttp.resolverCertificado(certificado);

    final ruc = _clienteHttp.configuracion.credenciales.ruc;
    final nombreBase = SireNomenclaturaArchivo.generarNombreArchivo(
      ruc: ruc,
      periodoTributario: periodoTributario,
      tipoLibro: SireTipoLibro.rce,
      codigoOperacion: '02',
      extension: '',
    );

    final nombreTxt = '$nombreBase.txt';
    final nombreZip = '$nombreBase.zip';

    final tramaTxt = SireGeneradorTrama.generarTramaRce(comprobantes);
    final bytesZip = SireEmpaquetadorZip.comprimirTexto(
      contenidoTexto: tramaTxt,
      nombreArchivoTxt: nombreTxt,
    );

    final ruta =
        '/libros/rce/propuesta/web/propuesta/$periodoTributario/reemplazapropuesta';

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
        'Error al reemplazar propuesta RCE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SireTicket>> registrarPreliminarCompras({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  }) async {
    final cert = _clienteHttp.resolverCertificado(certificado);
    final ruta =
        '/libros/rce/preliminar/web/registros/$periodoTributario/preliminar';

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
        'Error al registrar preliminar RCE: ${respuesta.body}',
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
        '/libros/rce/propuesta/web/propuesta/$periodoTributario/resumen';

    final respuesta = await _clienteHttp.get(ruta);
    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      return SireRespuestaApi.exitosa(
        SirePropuestaResumen.desdeJson(json),
        codigoEstadoHttp: respuesta.statusCode,
      );
    } else {
      return SireRespuestaApi.fallida(
        'Error al consultar resumen de propuesta RCE: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }
}
