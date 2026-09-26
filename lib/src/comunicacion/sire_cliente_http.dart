// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../autenticacion/sire_servicio_autenticacion.dart';
import '../config/sire_configuracion.dart';
import '../seguridad/sire_certificado_digital.dart';

/// Excepción para fallos ocurridos en el cliente HTTP de comunicación con SUNAT.
class SireExcepcionHttp implements Exception {
  final String mensaje;
  final int? codigoEstado;
  final String? cuerpoRespuesta;

  const SireExcepcionHttp(
    this.mensaje, {
    this.codigoEstado,
    this.cuerpoRespuesta,
  });

  @override
  String toString() =>
      'SireExcepcionHttp: $mensaje${codigoEstado != null ? ' [HTTP $codigoEstado]' : ''}';
}

/// Cliente HTTP especializado para la API SIRE de SUNAT.
///
/// Gestiona la inyección automática de tokens OAuth2, validación rigurosa de certificados digitales
/// según el entorno (Producción o Pruebas) y timeouts configurados.
class SireClienteHttp {
  final SireConfiguracion configuracion;
  final SireServicioAutenticacion servicioAutenticacion;
  final http.Client _clienteInterno;

  SireClienteHttp({
    required this.configuracion,
    required this.servicioAutenticacion,
    http.Client? clienteHttp,
  }) : _clienteInterno = clienteHttp ?? http.Client();

  /// Valida y resuelve el certificado digital aplicable para la operación.
  ///
  /// En **Producción**, si se provee un certificado Mock, arroja [SireExcepcionCertificado].
  /// En **Pruebas (Beta)**, si no se provee un certificado, se suministra automáticamente uno Mock.
  SireCertificadoDigital resolverCertificado(SireCertificadoDigital? certificadoEntrante) {
    if (configuracion.entorno.esProduccion) {
      if (certificadoEntrante == null) {
        throw const SireExcepcionCertificado(
          'Se requiere un certificado digital válido emitido por una entidad certificadora para esta operación en Producción.',
        );
      }
      certificadoEntrante.validarParaEntorno(configuracion.entorno);
      return certificadoEntrante;
    } else {
      // En entorno de Pruebas: si viene certificado se valida, si no se usa el mock
      final cert = certificadoEntrante ?? SireCertificadoDigital.mockPruebas();
      cert.validarParaEntorno(configuracion.entorno);
      return cert;
    }
  }

  /// Ejecuta una petición GET contra un endpoint del SIRE.
  Future<http.Response> get(
    String ruta, {
    Map<String, String>? parametrosConsulta,
    SireCertificadoDigital? certificado,
  }) async {
    if (certificado != null) {
      certificado.validarParaEntorno(configuracion.entorno);
    }

    final token = await servicioAutenticacion.obtenerToken();
    var uri = Uri.parse('${configuracion.urlSire}$ruta');
    if (parametrosConsulta != null && parametrosConsulta.isNotEmpty) {
      uri = uri.replace(queryParameters: {
        ...uri.queryParameters,
        ...parametrosConsulta,
      });
    }

    final respuesta = await _clienteInterno
        .get(
          uri,
          headers: {
            'Authorization': token.encabezadoAutorizacion,
            'Accept': 'application/json',
            ...configuracion.encabezadosPersonalizados,
          },
        )
        .timeout(configuracion.tiempoEspera);

    return respuesta;
  }

  /// Ejecuta una petición POST con cuerpo JSON.
  Future<http.Response> postJson(
    String ruta, {
    required Map<String, dynamic> cuerpo,
    SireCertificadoDigital? certificado,
  }) async {
    if (certificado != null) {
      certificado.validarParaEntorno(configuracion.entorno);
    }

    final token = await servicioAutenticacion.obtenerToken();
    final uri = Uri.parse('${configuracion.urlSire}$ruta');

    final respuesta = await _clienteInterno
        .post(
          uri,
          headers: {
            'Authorization': token.encabezadoAutorizacion,
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            ...configuracion.encabezadosPersonalizados,
          },
          body: jsonEncode(cuerpo),
        )
        .timeout(configuracion.tiempoEspera);

    return respuesta;
  }

  /// Ejecuta una petición POST multipart para envío de archivos (ZIP de reemplazo o propuestas).
  Future<http.Response> postArchivo(
    String ruta, {
    required List<int> bytesArchivo,
    required String nombreArchivo,
    Map<String, String>? camposAdicionales,
    SireCertificadoDigital? certificado,
  }) async {
    final certResuelto = resolverCertificado(certificado);
    certResuelto.validarParaEntorno(configuracion.entorno);

    final token = await servicioAutenticacion.obtenerToken();
    final uri = Uri.parse('${configuracion.urlSire}$ruta');

    final peticionMultipart = http.MultipartRequest('POST', uri);
    peticionMultipart.headers['Authorization'] = token.encabezadoAutorizacion;
    peticionMultipart.headers.addAll(configuracion.encabezadosPersonalizados);

    if (camposAdicionales != null) {
      peticionMultipart.fields.addAll(camposAdicionales);
    }

    final archivoMultipart = http.MultipartFile.fromBytes(
      'file',
      bytesArchivo,
      filename: nombreArchivo,
    );
    peticionMultipart.files.add(archivoMultipart);

    final respuestaTransmitida = await _clienteInterno
        .send(peticionMultipart)
        .timeout(configuracion.tiempoEspera);

    return await http.Response.fromStream(respuestaTransmitida);
  }

  /// Cierra el cliente HTTP liberando recursos.
  void cerrar() {
    _clienteInterno.close();
  }
}
