// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:async';
import '../comunicacion/sire_cliente_http.dart';
import '../modelos/sire_respuesta_api.dart';
import '../modelos/sire_ticket.dart';
import '../seguridad/sire_certificado_digital.dart';

/// Contrato para el monitoreo y descarga de archivos asociados a tickets asíncronos en SIRE SUNAT.
abstract class SireTicketServicio {
  /// Consulta el estado actual del ticket con número [numTicket] vía `consultaestadotickets`.
  Future<SireRespuestaApi<SireTicket>> consultarEstadoTicket({
    required String numTicket,
    String? perIni,
    String? perFin,
    int page = 1,
    int perPage = 20,
    SireCertificadoDigital? certificado,
  });

  /// Realiza sondeo periódico con backoff exponencial hasta alcanzar un estado terminal o agotar [timeout].
  Future<SireRespuestaApi<SireTicket>> esperarTicket({
    required String numTicket,
    String? perIni,
    String? perFin,
    Duration intervalo = const Duration(seconds: 3),
    double factorBackoff = 1.5,
    Duration intervaloMaximo = const Duration(seconds: 30),
    Duration timeout = const Duration(minutes: 2),
    SireCertificadoDigital? certificado,
  });

  /// Descarga el archivo de reporte generado por SUNAT mediante `archivoreporte`.
  Future<SireRespuestaApi<List<int>>> descargarArchivoReporte({
    required String numTicket,
    required String nomArchivoReporte,
    String codTipoArchivoReporte = '01',
    String? codLibro,
    String? perTributario,
    String? codProceso,
    SireCertificadoDigital? certificado,
  });
}

/// Implementación concreta del servicio de tickets asíncronos de SIRE.
class SireTicketServicioImpl implements SireTicketServicio {
  final SireClienteHttp _clienteHttp;

  SireTicketServicioImpl(this._clienteHttp);

  @override
  Future<SireRespuestaApi<SireTicket>> consultarEstadoTicket({
    required String numTicket,
    String? perIni,
    String? perFin,
    int page = 1,
    int perPage = 20,
    SireCertificadoDigital? certificado,
  }) async {
    const ruta =
        '/libros/rvierce/gestionprocesosmasivos/web/masivo/consultaestadotickets';
    final parametros = <String, String>{
      'numTicket': numTicket,
      'page': page.toString(),
      'perPage': perPage.toString(),
      'perIni': ?perIni,
      'perFin': ?perFin,
    };

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: parametros,
      certificado: certificado,
    );

    if (respuesta.statusCode == 200) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json is! Map<String, dynamic>) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) al consultar estado del ticket $numTicket.',
          codigoEstadoHttp: respuesta.statusCode,
          cuerpoOriginal: respuesta.body,
        );
      }
      final ticket = SireTicket.desdeJson(json);
      return SireRespuestaApi.exitosa(
        ticket,
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: json,
      );
    }

    return SireRespuestaApi.fallida(
      'Error al consultar estado del ticket $numTicket: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }

  @override
  Future<SireRespuestaApi<SireTicket>> esperarTicket({
    required String numTicket,
    String? perIni,
    String? perFin,
    Duration intervalo = const Duration(seconds: 3),
    double factorBackoff = 1.5,
    Duration intervaloMaximo = const Duration(seconds: 30),
    Duration timeout = const Duration(minutes: 2),
    SireCertificadoDigital? certificado,
  }) async {
    final inicio = DateTime.now();
    var esperaActual = intervalo;

    while (true) {
      final resultado = await consultarEstadoTicket(
        numTicket: numTicket,
        perIni: perIni,
        perFin: perFin,
        certificado: certificado,
      );

      if (!resultado.esExitosa || resultado.datos == null) {
        return resultado;
      }

      final ticket = resultado.datos!;
      if (ticket.estaTerminado) {
        return resultado;
      }

      if (DateTime.now().difference(inicio) >= timeout) {
        return SireRespuestaApi.fallida(
          'Tiempo de espera agotado ($timeout) aguardando la finalización del ticket $numTicket',
          codigoEstadoHttp: 408,
        );
      }

      await Future.delayed(esperaActual);
      final siguienteMs = (esperaActual.inMilliseconds * factorBackoff).round();
      final maxMs = intervaloMaximo.inMilliseconds;
      esperaActual = Duration(milliseconds: siguienteMs > maxMs ? maxMs : siguienteMs);
    }
  }

  @override
  Future<SireRespuestaApi<List<int>>> descargarArchivoReporte({
    required String numTicket,
    required String nomArchivoReporte,
    String codTipoArchivoReporte = '01',
    String? codLibro,
    String? perTributario,
    String? codProceso,
    SireCertificadoDigital? certificado,
  }) async {
    const ruta =
        '/libros/rvierce/gestionprocesosmasivos/web/masivo/archivoreporte';
    final parametros = <String, String>{
      'nomArchivoReporte': nomArchivoReporte,
      'codTipoArchivoReporte': codTipoArchivoReporte,
      'numTicket': numTicket,
      'codLibro': ?codLibro,
      'perTributario': ?perTributario,
      'codProceso': ?codProceso,
    };

    final respuesta = await _clienteHttp.get(
      ruta,
      parametrosConsulta: parametros,
      certificado: certificado,
    );

    if (respuesta.statusCode == 200) {
      return SireRespuestaApi.exitosa(
        respuesta.bodyBytes,
        codigoEstadoHttp: respuesta.statusCode,
      );
    }

    return SireRespuestaApi.fallida(
      'Error al descargar archivo $nomArchivoReporte del ticket $numTicket: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }
}
