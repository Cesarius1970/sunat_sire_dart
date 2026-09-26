// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:async';
import 'dart:convert';
import '../comunicacion/sire_cliente_http.dart';
import '../modelos/sire_respuesta_api.dart';
import '../modelos/sire_ticket.dart';
import '../seguridad/sire_certificado_digital.dart';

/// Contrato para el monitoreo y descarga de archivos asociados a tickets asíncronos en SIRE SUNAT.
abstract class SireTicketServicio {
  /// Consulta el estado actual del ticket con número [numTicket].
  Future<SireRespuestaApi<SireTicket>> consultarEstadoTicket({
    required String numTicket,
    SireCertificadoDigital? certificado,
  });

  /// Realiza sondeo periódico (polling) hasta que el ticket alcance un estado terminal o transcurra [timeout].
  Future<SireRespuestaApi<SireTicket>> esperarTicket({
    required String numTicket,
    Duration intervalo = const Duration(seconds: 3),
    Duration timeout = const Duration(minutes: 2),
    SireCertificadoDigital? certificado,
  });

  /// Descarga el archivo de reporte generado por SUNAT correspondiente al [numTicket].
  Future<SireRespuestaApi<List<int>>> descargarArchivoReporte({
    required String numTicket,
    required String nomArchivoReporte,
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
    SireCertificadoDigital? certificado,
  }) async {
    final ruta = '/gestionprocesos/web/consulta/ticket/$numTicket';

    final respuesta = await _clienteHttp.get(
      ruta,
      certificado: certificado,
    );

    if (respuesta.statusCode == 200) {
      final json = jsonDecode(respuesta.body) as Map<String, dynamic>;
      final ticket = SireTicket.desdeJson(json);
      return SireRespuestaApi.exitosa(ticket, codigoEstadoHttp: respuesta.statusCode);
    } else {
      return SireRespuestaApi.fallida(
        'Error al consultar estado del ticket $numTicket: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }

  @override
  Future<SireRespuestaApi<SireTicket>> esperarTicket({
    required String numTicket,
    Duration intervalo = const Duration(seconds: 3),
    Duration timeout = const Duration(minutes: 2),
    SireCertificadoDigital? certificado,
  }) async {
    final inicio = DateTime.now();

    while (true) {
      final resultado = await consultarEstadoTicket(
        numTicket: numTicket,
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

      await Future.delayed(intervalo);
    }
  }

  @override
  Future<SireRespuestaApi<List<int>>> descargarArchivoReporte({
    required String numTicket,
    required String nomArchivoReporte,
    SireCertificadoDigital? certificado,
  }) async {
    final ruta =
        '/gestionprocesos/web/descarga/ticket/$numTicket/archivo/$nomArchivoReporte';

    final respuesta = await _clienteHttp.get(
      ruta,
      certificado: certificado,
    );

    if (respuesta.statusCode == 200) {
      return SireRespuestaApi.exitosa(
        respuesta.bodyBytes,
        codigoEstadoHttp: respuesta.statusCode,
      );
    } else {
      return SireRespuestaApi.fallida(
        'Error al descargar archivo $nomArchivoReporte del ticket $numTicket: ${respuesta.body}',
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: respuesta.body,
      );
    }
  }
}
