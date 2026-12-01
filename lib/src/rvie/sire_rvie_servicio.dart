// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'package:http/http.dart' as http;
import '../comunicacion/sire_cliente_http.dart';
import '../generador/sire_empaquetador_zip.dart';
import '../generador/sire_generador_trama.dart';
import '../generador/sire_nomenclatura_archivo.dart';
import '../modelos/sire_comprobante.dart';
import '../modelos/sire_constancia.dart';
import '../modelos/sire_inconsistencia.dart';
import '../modelos/sire_paginacion.dart';
import '../modelos/sire_propuesta_resumen.dart';
import '../modelos/sire_respuesta_api.dart';
import '../modelos/sire_ticket.dart';
import '../seguridad/sire_certificado_digital.dart';

/// Contrato para el servicio del Registro de Ventas e Ingresos Electrónico (RVIE) de SUNAT.
abstract class SireRvieServicio {
  /// Consulta los comprobantes incluidos en la propuesta de ventas para el [periodoTributario] (`AAAAMM`).
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuesta({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  });

  /// Solicita de forma asíncrona la exportación masiva de la propuesta RVIE (`0` TXT, `1` CSV).
  Future<SireRespuestaApi<SireTicket>> descargarPropuesta({
    required String periodoTributario,
    String codTipoArchivo = '0',
    Map<String, String>? filtros,
  });

  /// Acepta formalmente la propuesta de ventas emitida por SUNAT (`codOrigenEnvio: '2'` para API).
  Future<SireRespuestaApi<SireTicket>> aceptarPropuesta({
    required String periodoTributario,
    String codOrigenEnvio = '2',
    SireCertificadoDigital? certificado,
  });

  /// Reemplaza la propuesta RVIE enviando un archivo ZIP vía protocolo TUS 1.0.0.
  Future<SireRespuestaApi<SireTicket>> reemplazarPropuesta({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  });

  /// Complementa la propuesta RVIE con comprobantes adicionales vía TUS 1.0.0.
  Future<SireRespuestaApi<SireTicket>> complementarPropuesta({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  });

  /// Incluye o excluye comprobantes específicos de la propuesta RVIE por número de CAR.
  Future<SireRespuestaApi<SireTicket>> incluirExcluirComprobantes({
    required String periodoTributario,
    required List<String> numCars,
    required bool incluir,
    SireCertificadoDigital? certificado,
  });

  /// Registra el preliminar del RVIE para generación de libros y anotación de registro.
  Future<SireRespuestaApi<SireTicket>> registrarPreliminar({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  });

  /// Elimina el registro preliminar del RVIE para el [periodoTributario].
  Future<SireRespuestaApi<SireTicket>> eliminarPreliminar({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  });

  /// Registra ajustes posteriores del RVIE (`CC=03`) con [correlativoAjuste] vía TUS 1.0.0.
  Future<SireRespuestaApi<SireTicket>> registrarAjustesPosteriores({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    required String correlativoAjuste,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  });

  /// Consulta el resumen de totales de la propuesta de ventas para el [periodoTributario].
  Future<SireRespuestaApi<SirePropuestaResumen>> consultarResumenPropuesta({
    required String periodoTributario,
    String codTipoResumen = '1',
    String codTipoArchivo = '0',
  });

  /// Consulta las inconsistencias o alertas del RVIE para el [periodoTributario].
  Future<SireRespuestaApi<List<SireInconsistencia>>> consultarInconsistencias({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  });

  /// Descarga la Constancia de Recepción (CDR) del RVIE para el [periodoTributario].
  Future<SireRespuestaApi<SireConstancia>> descargarConstancia({
    required String periodoTributario,
  });
}

/// Implementación concreta del servicio RVIE consumiendo los servicios web API de SUNAT.
class SireRvieServicioImpl implements SireRvieServicio {
  static const String _codLibroRvie = '140000';
  static const String _rutaTusUpload =
      '/libros/rvierce/receptorpropuesta/web/propuesta/upload';

  final SireClienteHttp _clienteHttp;

  SireRvieServicioImpl(this._clienteHttp);

  SireRespuestaApi<SireTicket> _procesarRespuestaTicket(
    http.Response respuesta,
    String contextoError,
  ) {
    if (respuesta.statusCode == 200 || respuesta.statusCode == 201) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json is! Map<String, dynamic>) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) en $contextoError.',
          codigoEstadoHttp: respuesta.statusCode,
          cuerpoOriginal: respuesta.body,
        );
      }
      return SireRespuestaApi.exitosa(
        SireTicket.desdeJson(json),
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: json,
      );
    }
    return SireRespuestaApi.fallida(
      'Error en $contextoError: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }

  Future<SireRespuestaApi<SireTicket>> _subirTramaRvieTus({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    required String codigoOperacion,
    required String codProceso,
    required String codigoMoneda,
    required String contextoError,
    String? correlativoAjuste,
    SireCertificadoDigital? certificado,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruc = _clienteHttp.configuracion.credenciales.ruc;
    final nombreBase = SireNomenclaturaArchivo.generarNombreArchivo(
      ruc: ruc,
      periodoTributario: periodoTributario,
      tipoLibro: SireTipoLibro.rvie,
      codigoOperacion: codigoOperacion,
      conContenido: comprobantes.isNotEmpty,
      codigoMoneda: codigoMoneda,
      correlativoAjuste: correlativoAjuste,
      extension: '',
    );

    final nombreTxt = '$nombreBase.txt';
    final nombreZip = '$nombreBase.zip';
    final tramaTxt = SireGeneradorTrama.generarTramaRvie(comprobantes);
    final bytesZip = SireEmpaquetadorZip.comprimirTexto(
      contenidoTexto: tramaTxt,
      nombreArchivoTxt: nombreTxt,
    );

    final respuesta = await _clienteHttp.subirArchivoTus(
      ruta: _rutaTusUpload,
      bytesArchivo: bytesZip,
      metadatos: {
        'filename': nombreZip,
        'filetype': 'application/zip',
        'numRuc': ruc,
        'perTributario': periodoTributario,
        'codOrigenEnvio': '2',
        'codProceso': codProceso,
        'nomArchivoImportacion': nombreZip,
        'codLibro': _codLibroRvie,
      },
      certificado: certificado,
    );

    return _procesarRespuestaTicket(respuesta, contextoError);
  }

  @override
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuesta({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvie/propuesta/web/propuesta/$periodoTributario/comprobantes';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: paginacion.aParametrosConsulta(),
    );

    if (respuesta.statusCode == 200) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json == null) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) al consultar propuesta RVIE.',
          codigoEstadoHttp: respuesta.statusCode,
          cuerpoOriginal: respuesta.body,
        );
      }

      final lista = <SireComprobante>[];
      final registros = json is Map
          ? (json['registros'] ?? json['comprobantes'] ?? json['items'] ?? [])
          : (json is List ? json : []);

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
    }

    return SireRespuestaApi.fallida(
      'Error al consultar propuesta RVIE: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> descargarPropuesta({
    required String periodoTributario,
    String codTipoArchivo = '0',
    Map<String, String>? filtros,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvie/propuesta/web/propuesta/$periodoTributario/exportapropuesta';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: {
        'codTipoArchivo': codTipoArchivo,
        ...?filtros,
      },
    );
    return _procesarRespuestaTicket(respuesta, 'exportación de propuesta RVIE');
  }

  @override
  Future<SireRespuestaApi<SireTicket>> aceptarPropuesta({
    required String periodoTributario,
    String codOrigenEnvio = '2',
    SireCertificadoDigital? certificado,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvie/propuesta/web/propuesta/$periodoTributario/aceptapropuesta';

    final respuesta = await _clienteHttp.postJson(
      ruta,
      cuerpo: {
        'perTributario': periodoTributario,
        'codOrigenEnvio': codOrigenEnvio,
      },
      certificado: certificado,
    );
    return _procesarRespuestaTicket(respuesta, 'aceptación de propuesta RVIE');
  }

  @override
  Future<SireRespuestaApi<SireTicket>> reemplazarPropuesta({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  }) {
    return _subirTramaRvieTus(
      periodoTributario: periodoTributario,
      comprobantes: comprobantes,
      codigoOperacion: '02',
      codProceso: '3',
      codigoMoneda: codigoMoneda,
      contextoError: 'reemplazo de propuesta RVIE',
      certificado: certificado,
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> complementarPropuesta({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  }) {
    return _subirTramaRvieTus(
      periodoTributario: periodoTributario,
      comprobantes: comprobantes,
      codigoOperacion: '02',
      codProceso: '4',
      codigoMoneda: codigoMoneda,
      contextoError: 'complemento de propuesta RVIE',
      certificado: certificado,
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> incluirExcluirComprobantes({
    required String periodoTributario,
    required List<String> numCars,
    required bool incluir,
    SireCertificadoDigital? certificado,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvie/propuesta/web/propuesta/$periodoTributario/comprobantes/incluirexcluir';

    final respuesta = await _clienteHttp.postJson(
      ruta,
      cuerpo: {
        'perTributario': periodoTributario,
        'codAccion': incluir ? '1' : '0',
        'lisNumCar': numCars,
      },
      certificado: certificado,
    );
    return _procesarRespuestaTicket(
      respuesta,
      'inclusión/exclusión de comprobantes RVIE',
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> registrarPreliminar({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvie/preliminar/web/registros/$periodoTributario/preliminar';

    final respuesta = await _clienteHttp.postJson(
      ruta,
      cuerpo: {'perTributario': periodoTributario},
      certificado: certificado,
    );
    return _procesarRespuestaTicket(respuesta, 'registro de preliminar RVIE');
  }

  @override
  Future<SireRespuestaApi<SireTicket>> eliminarPreliminar({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvie/preliminar/web/registros/$periodoTributario/preliminar';

    final respuesta = await _clienteHttp.delete(
      ruta,
      parametrosConsulta: {'perTributario': periodoTributario},
      certificado: certificado,
    );
    return _procesarRespuestaTicket(respuesta, 'eliminación de preliminar RVIE');
  }

  @override
  Future<SireRespuestaApi<SireTicket>> registrarAjustesPosteriores({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    required String correlativoAjuste,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  }) {
    return _subirTramaRvieTus(
      periodoTributario: periodoTributario,
      comprobantes: comprobantes,
      codigoOperacion: '03',
      codProceso: '13',
      codigoMoneda: codigoMoneda,
      correlativoAjuste: correlativoAjuste,
      contextoError: 'ajustes posteriores RVIE',
      certificado: certificado,
    );
  }

  @override
  Future<SireRespuestaApi<SirePropuestaResumen>> consultarResumenPropuesta({
    required String periodoTributario,
    String codTipoResumen = '1',
    String codTipoArchivo = '0',
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvierce/resumen/web/resumencomprobantes/$periodoTributario/$codTipoResumen/$codTipoArchivo/exporta';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: {'codLibro': _codLibroRvie},
    );
    if (respuesta.statusCode == 200) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json is! Map<String, dynamic>) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) al consultar resumen de propuesta RVIE.',
          codigoEstadoHttp: respuesta.statusCode,
          cuerpoOriginal: respuesta.body,
        );
      }
      return SireRespuestaApi.exitosa(
        SirePropuestaResumen.desdeJson(json),
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: json,
      );
    }

    return SireRespuestaApi.fallida(
      'Error al consultar resumen de propuesta RVIE: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }

  @override
  Future<SireRespuestaApi<List<SireInconsistencia>>> consultarInconsistencias({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvie/inconsistencias/web/inconsistencias/$periodoTributario/consulta';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: paginacion.aParametrosConsulta(),
    );

    if (respuesta.statusCode == 200) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json == null) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) al consultar inconsistencias RVIE.',
          codigoEstadoHttp: respuesta.statusCode,
          cuerpoOriginal: respuesta.body,
        );
      }

      final lista = <SireInconsistencia>[];
      final registros = json is Map
          ? (json['registros'] ?? json['inconsistencias'] ?? json['items'] ?? [])
          : (json is List ? json : []);

      if (registros is List) {
        for (final item in registros) {
          if (item is Map<String, dynamic>) {
            lista.add(SireInconsistencia.desdeJson(item));
          }
        }
      }

      return SireRespuestaApi.exitosa(
        lista,
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: json,
      );
    }

    return SireRespuestaApi.fallida(
      'Error al consultar inconsistencias RVIE: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }

  @override
  Future<SireRespuestaApi<SireConstancia>> descargarConstancia({
    required String periodoTributario,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvierce/constancia/web/constancias/$periodoTributario/descarga';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: {'codLibro': _codLibroRvie},
    );

    if (respuesta.statusCode == 200) {
      return SireRespuestaApi.exitosa(
        SireConstancia(
          perTributario: periodoTributario,
          codLibro: _codLibroRvie,
          nomArchivo: 'constancia_rvie_$periodoTributario.pdf',
          bytesPdf: respuesta.bodyBytes,
        ),
        codigoEstadoHttp: respuesta.statusCode,
      );
    }

    return SireRespuestaApi.fallida(
      'Error al descargar constancia RVIE: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }
}
