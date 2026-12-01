// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'package:http/http.dart' as http;
import '../comunicacion/sire_cliente_http.dart';
import '../generador/sire_empaquetador_zip.dart';
import '../generador/sire_generador_trama.dart';
import '../generador/sire_nomenclatura_archivo.dart';
import '../modelos/sire_comprobante.dart';
import '../modelos/sire_comprobante_no_domiciliado.dart';
import '../modelos/sire_constancia.dart';
import '../modelos/sire_inconsistencia.dart';
import '../modelos/sire_paginacion.dart';
import '../modelos/sire_propuesta_resumen.dart';
import '../modelos/sire_respuesta_api.dart';
import '../modelos/sire_ticket.dart';
import '../seguridad/sire_certificado_digital.dart';

/// Contrato para el servicio del Registro de Compras Electrónico (RCE) de SUNAT.
abstract class SireRceServicio {
  /// Consulta los comprobantes incluidos en la propuesta de compras para el [periodoTributario] (`AAAAMM`).
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuestaCompras({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  });

  /// Consulta comprobantes de compras emitidos por sujetos no domiciliados en el [periodoTributario].
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuestaNoDomiciliados({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  });

  /// Solicita de forma asíncrona la exportación de la propuesta de compras nacional (`exportacioncomprobantepropuesta`).
  Future<SireRespuestaApi<SireTicket>> descargarPropuestaCompras({
    required String periodoTributario,
    String codTipoArchivo = '0',
    String codOrigenEnvio = '2',
    Map<String, String>? filtros,
  });

  /// Acepta formalmente la propuesta de compras nacional emitida por SUNAT (`codOrigenEnvio: '2'`).
  Future<SireRespuestaApi<SireTicket>> aceptarPropuestaCompras({
    required String periodoTributario,
    String codOrigenEnvio = '2',
    SireCertificadoDigital? certificado,
  });

  /// Reemplaza la propuesta RCE nacional (Anexo 11) enviando un ZIP vía protocolo TUS 1.0.0.
  Future<SireRespuestaApi<SireTicket>> reemplazarPropuestaCompras({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  });

  /// Carga comprobantes de compras a sujetos no domiciliados (`080500` - Anexo 9) vía TUS 1.0.0.
  Future<SireRespuestaApi<SireTicket>> cargarNoDomiciliados({
    required String periodoTributario,
    required List<SireComprobanteNoDomiciliado> comprobantes,
    String codigoMoneda = '2',
    SireCertificadoDigital? certificado,
  });

  /// Complementa la propuesta de compras RCE vía protocolo TUS 1.0.0.
  Future<SireRespuestaApi<SireTicket>> complementarPropuestaCompras({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  });

  /// Incluye o excluye comprobantes específicos de la propuesta RCE por número de CAR.
  Future<SireRespuestaApi<SireTicket>> incluirExcluirComprobantesCompras({
    required String periodoTributario,
    required List<String> numCars,
    required bool incluir,
    SireCertificadoDigital? certificado,
  });

  /// Registra el preliminar del RCE para generación de libros y anotación de compras.
  Future<SireRespuestaApi<SireTicket>> registrarPreliminarCompras({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  });

  /// Elimina el registro preliminar del RCE para el [periodoTributario].
  Future<SireRespuestaApi<SireTicket>> eliminarPreliminarCompras({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  });

  /// Registra ajustes posteriores del RCE (`CC=03`) con [correlativoAjuste] vía TUS 1.0.0.
  Future<SireRespuestaApi<SireTicket>> registrarAjustesPosterioresCompras({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    required String correlativoAjuste,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  });

  /// Consulta el resumen de totales de la propuesta de compras para el [periodoTributario].
  Future<SireRespuestaApi<SirePropuestaResumen>> consultarResumenPropuesta({
    required String periodoTributario,
    String codTipoResumen = '1',
    String codTipoArchivo = '0',
  });

  /// Consulta las inconsistencias o alertas del RCE para el [periodoTributario].
  Future<SireRespuestaApi<List<SireInconsistencia>>> consultarInconsistenciasCompras({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  });

  /// Descarga la Constancia de Recepción (CDR) del RCE para el [periodoTributario].
  Future<SireRespuestaApi<SireConstancia>> descargarConstanciaCompras({
    required String periodoTributario,
  });
}

/// Implementación concreta del servicio RCE consumiendo los servicios web API de SUNAT.
class SireRceServicioImpl implements SireRceServicio {
  static const String _codLibroRce = '080000';
  static const String _codLibroNoDomiciliados = '080500';
  static const String _rutaTusUpload =
      '/libros/rvierce/receptorpropuesta/web/propuesta/upload';

  final SireClienteHttp _clienteHttp;

  SireRceServicioImpl(this._clienteHttp);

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

  Future<SireRespuestaApi<SireTicket>> _subirTramaRceTus({
    required String periodoTributario,
    required SireTipoLibro tipoLibro,
    required String codLibroMetadata,
    required String tramaTxt,
    required bool conContenido,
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
      tipoLibro: tipoLibro,
      codigoOperacion: codigoOperacion,
      conContenido: conContenido,
      codigoMoneda: codigoMoneda,
      correlativoAjuste: correlativoAjuste,
      extension: '',
    );

    final nombreTxt = '$nombreBase.txt';
    final nombreZip = '$nombreBase.zip';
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
        'codLibro': codLibroMetadata,
      },
      certificado: certificado,
    );

    return _procesarRespuestaTicket(respuesta, contextoError);
  }

  @override
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuestaCompras({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rce/propuesta/web/propuesta/$periodoTributario/comprobantes';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: paginacion.aParametrosConsulta(),
    );

    if (respuesta.statusCode == 200) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json == null) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) al consultar propuesta RCE.',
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
      'Error al consultar propuesta RCE: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }

  @override
  Future<SireRespuestaApi<List<SireComprobante>>> consultarPropuestaNoDomiciliados({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rce/propuesta/web/propuesta/$periodoTributario/nodomiciliados/comprobantes';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: paginacion.aParametrosConsulta(),
    );

    if (respuesta.statusCode == 200) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json == null) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) al consultar propuesta RCE no domiciliados.',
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
      'Error al consultar propuesta RCE no domiciliados: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> descargarPropuestaCompras({
    required String periodoTributario,
    String codTipoArchivo = '0',
    String codOrigenEnvio = '2',
    Map<String, String>? filtros,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rce/propuesta/web/propuesta/$periodoTributario/exportacioncomprobantepropuesta';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: {
        'codTipoArchivo': codTipoArchivo,
        'codOrigenEnvio': codOrigenEnvio,
        ...?filtros,
      },
    );
    return _procesarRespuestaTicket(respuesta, 'exportación de propuesta RCE');
  }

  @override
  Future<SireRespuestaApi<SireTicket>> aceptarPropuestaCompras({
    required String periodoTributario,
    String codOrigenEnvio = '2',
    SireCertificadoDigital? certificado,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rce/propuesta/web/registroslibros/$periodoTributario/aceptarpropuesta';

    final respuesta = await _clienteHttp.postJson(
      ruta,
      cuerpo: {
        'perTributario': periodoTributario,
        'codOrigenEnvio': codOrigenEnvio,
      },
      certificado: certificado,
    );
    return _procesarRespuestaTicket(respuesta, 'aceptación de propuesta RCE');
  }

  @override
  Future<SireRespuestaApi<SireTicket>> reemplazarPropuestaCompras({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  }) {
    return _subirTramaRceTus(
      periodoTributario: periodoTributario,
      tipoLibro: SireTipoLibro.rce,
      codLibroMetadata: _codLibroRce,
      tramaTxt: SireGeneradorTrama.generarTramaRce(comprobantes),
      conContenido: comprobantes.isNotEmpty,
      codigoOperacion: '02',
      codProceso: '10',
      codigoMoneda: codigoMoneda,
      contextoError: 'reemplazo de propuesta RCE',
      certificado: certificado,
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> cargarNoDomiciliados({
    required String periodoTributario,
    required List<SireComprobanteNoDomiciliado> comprobantes,
    String codigoMoneda = '2',
    SireCertificadoDigital? certificado,
  }) {
    return _subirTramaRceTus(
      periodoTributario: periodoTributario,
      tipoLibro: SireTipoLibro.rceNoDomiciliados,
      codLibroMetadata: _codLibroNoDomiciliados,
      tramaTxt: SireGeneradorTrama.generarTramaRceNoDomiciliados(comprobantes),
      conContenido: comprobantes.isNotEmpty,
      codigoOperacion: '02',
      codProceso: '11',
      codigoMoneda: codigoMoneda,
      contextoError: 'carga RCE no domiciliados',
      certificado: certificado,
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> complementarPropuestaCompras({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  }) {
    return _subirTramaRceTus(
      periodoTributario: periodoTributario,
      tipoLibro: SireTipoLibro.rce,
      codLibroMetadata: _codLibroRce,
      tramaTxt: SireGeneradorTrama.generarTramaRce(comprobantes),
      conContenido: comprobantes.isNotEmpty,
      codigoOperacion: '02',
      codProceso: '12',
      codigoMoneda: codigoMoneda,
      contextoError: 'complemento de propuesta RCE',
      certificado: certificado,
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> incluirExcluirComprobantesCompras({
    required String periodoTributario,
    required List<String> numCars,
    required bool incluir,
    SireCertificadoDigital? certificado,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rce/propuesta/web/propuesta/$periodoTributario/comprobantes/incluirexcluir';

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
      'inclusión/exclusión de comprobantes RCE',
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> registrarPreliminarCompras({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rce/preliminar/web/registros/$periodoTributario/preliminar';

    final respuesta = await _clienteHttp.postJson(
      ruta,
      cuerpo: {'perTributario': periodoTributario},
      certificado: certificado,
    );
    return _procesarRespuestaTicket(respuesta, 'registro de preliminar RCE');
  }

  @override
  Future<SireRespuestaApi<SireTicket>> eliminarPreliminarCompras({
    required String periodoTributario,
    SireCertificadoDigital? certificado,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rce/preliminar/web/registros/$periodoTributario/preliminar';

    final respuesta = await _clienteHttp.delete(
      ruta,
      parametrosConsulta: {'perTributario': periodoTributario},
      certificado: certificado,
    );
    return _procesarRespuestaTicket(respuesta, 'eliminación de preliminar RCE');
  }

  @override
  Future<SireRespuestaApi<SireTicket>> registrarAjustesPosterioresCompras({
    required String periodoTributario,
    required List<SireComprobante> comprobantes,
    required String correlativoAjuste,
    String codigoMoneda = '1',
    SireCertificadoDigital? certificado,
  }) {
    return _subirTramaRceTus(
      periodoTributario: periodoTributario,
      tipoLibro: SireTipoLibro.rce,
      codLibroMetadata: _codLibroRce,
      tramaTxt: SireGeneradorTrama.generarTramaRce(comprobantes),
      conContenido: comprobantes.isNotEmpty,
      codigoOperacion: '03',
      codProceso: '14',
      codigoMoneda: codigoMoneda,
      correlativoAjuste: correlativoAjuste,
      contextoError: 'ajustes posteriores RCE',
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
      parametrosConsulta: {'codLibro': _codLibroRce},
    );
    if (respuesta.statusCode == 200) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json is! Map<String, dynamic>) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) al consultar resumen de propuesta RCE.',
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
      'Error al consultar resumen de propuesta RCE: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }

  @override
  Future<SireRespuestaApi<List<SireInconsistencia>>> consultarInconsistenciasCompras({
    required String periodoTributario,
    SirePaginacion paginacion = const SirePaginacion(),
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rce/inconsistencias/web/inconsistencias/$periodoTributario/consulta';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: paginacion.aParametrosConsulta(),
    );

    if (respuesta.statusCode == 200) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json == null) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) al consultar inconsistencias RCE.',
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
      'Error al consultar inconsistencias RCE: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }

  @override
  Future<SireRespuestaApi<SireConstancia>> descargarConstanciaCompras({
    required String periodoTributario,
  }) async {
    SireClienteHttp.validarPeriodoTributario(periodoTributario);
    final ruta =
        '/libros/rvierce/constancia/web/constancias/$periodoTributario/descarga';

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: {'codLibro': _codLibroRce},
    );

    if (respuesta.statusCode == 200) {
      return SireRespuestaApi.exitosa(
        SireConstancia(
          perTributario: periodoTributario,
          codLibro: _codLibroRce,
          nomArchivo: 'constancia_rce_$periodoTributario.pdf',
          bytesPdf: respuesta.bodyBytes,
        ),
        codigoEstadoHttp: respuesta.statusCode,
      );
    }

    return SireRespuestaApi.fallida(
      'Error al descargar constancia RCE: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }
}
