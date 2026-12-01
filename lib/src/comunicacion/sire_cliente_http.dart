// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:async';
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
/// Gestiona la inyección automática de tokens OAuth2, reintento único ante HTTP 401,
/// carga resumible bajo protocolo TUS 1.0.0, validación de certificados digitales
/// opcionales y timeouts configurados.
class SireClienteHttp {
  final SireConfiguracion configuracion;
  final SireServicioAutenticacion servicioAutenticacion;
  final http.Client _clienteInterno;

  SireClienteHttp({
    required this.configuracion,
    required this.servicioAutenticacion,
    http.Client? clienteHttp,
  }) : _clienteInterno = clienteHttp ?? http.Client();

  /// Valida que [periodoTributario] cumpla estrictamente con el formato `AAAAMM` (6 dígitos).
  static void validarPeriodoTributario(String periodoTributario) {
    if (!RegExp(r'^\d{6}$').hasMatch(periodoTributario)) {
      throw ArgumentError.value(
        periodoTributario,
        'periodoTributario',
        'El periodo tributario debe tener exactamente 6 dígitos en formato AAAAMM.',
      );
    }
  }

  /// Decodifica una cadena JSON de forma segura retornando `null` si el cuerpo no es JSON válido.
  static dynamic decodificarJsonSeguro(String cuerpo) {
    if (cuerpo.trim().isEmpty) return null;
    try {
      return jsonDecode(cuerpo);
    } on FormatException {
      return null;
    }
  }

  /// Redacta tokens/secretos y trunca cuerpos de respuesta para evitar fugas en excepciones o logs.
  static String sanitizarMensajeRespuesta(
    String cuerpo, {
    int maxLongitud = 256,
  }) {
    final redacted = cuerpo.replaceAll(
      RegExp(
        r'(Bearer\s+\S+|"(?:access_token|client_secret|password)"\s*:\s*"[^"]*")',
        caseSensitive: false,
      ),
      '[REDACTED]',
    );
    if (redacted.length <= maxLongitud) return redacted;
    return '${redacted.substring(0, maxLongitud)}...';
  }

  /// Valida el certificado digital si fue proporcionado explícitamente.
  ///
  /// En la API REST del SIRE, la autenticación se realiza vía OAuth 2.0 Bearer Token,
  /// por lo que el certificado digital es opcional (`null` permitido en ambos entornos).
  /// Si se pasa explícitamente un certificado Mock en **Producción**, lanza [SireExcepcionCertificado].
  SireCertificadoDigital? resolverCertificado(
    SireCertificadoDigital? certificadoEntrante,
  ) {
    if (certificadoEntrante == null) {
      return null;
    }
    certificadoEntrante.validarParaEntorno(configuracion.entorno);
    return certificadoEntrante;
  }

  Uri _construirUri(String ruta, [Map<String, String>? parametrosConsulta]) {
    var uri = Uri.parse('${configuracion.urlSire}$ruta');
    if (parametrosConsulta != null && parametrosConsulta.isNotEmpty) {
      uri = uri.replace(queryParameters: {
        ...uri.queryParameters,
        ...parametrosConsulta,
      });
    }
    return uri;
  }

  Future<http.Response> _ejecutarConReintento401(
    Future<http.Response> Function(String encabezadoAutorizacion) llamada,
  ) async {
    try {
      final token = await servicioAutenticacion.obtenerToken();
      final respuesta = await llamada(token.encabezadoAutorizacion);
      if (respuesta.statusCode == 401) {
        final tokenRenovado =
            await servicioAutenticacion.obtenerToken(forzarRenovacion: true);
        return await llamada(tokenRenovado.encabezadoAutorizacion);
      }
      return respuesta;
    } on TimeoutException catch (e) {
      throw SireExcepcionHttp(
        'Tiempo de espera agotado en comunicación con SUNAT: ${sanitizarMensajeRespuesta(e.toString())}',
      );
    } on http.ClientException catch (e) {
      throw SireExcepcionHttp(
        'Error de red al comunicar con SUNAT: ${sanitizarMensajeRespuesta(e.message)}',
      );
    }
  }

  /// Ejecuta una petición GET contra un endpoint del SIRE.
  Future<http.Response> get(
    String ruta, {
    Map<String, String>? parametrosConsulta,
    SireCertificadoDigital? certificado,
  }) async {
    resolverCertificado(certificado);
    final uri = _construirUri(ruta, parametrosConsulta);

    return _ejecutarConReintento401(
      (autorizacion) => _clienteInterno
          .get(
            uri,
            headers: {
              ...configuracion.encabezadosPersonalizados,
              'Authorization': autorizacion,
              'Accept': 'application/json',
            },
          )
          .timeout(configuracion.tiempoEspera),
    );
  }

  /// Ejecuta una petición POST con cuerpo JSON.
  Future<http.Response> postJson(
    String ruta, {
    required Map<String, dynamic> cuerpo,
    Map<String, String>? parametrosConsulta,
    SireCertificadoDigital? certificado,
  }) async {
    resolverCertificado(certificado);
    final uri = _construirUri(ruta, parametrosConsulta);
    final cuerpoCodificado = jsonEncode(cuerpo);

    return _ejecutarConReintento401(
      (autorizacion) => _clienteInterno
          .post(
            uri,
            headers: {
              ...configuracion.encabezadosPersonalizados,
              'Authorization': autorizacion,
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: cuerpoCodificado,
          )
          .timeout(configuracion.tiempoEspera),
    );
  }

  /// Ejecuta una petición PUT con cuerpo JSON.
  Future<http.Response> putJson(
    String ruta, {
    required Map<String, dynamic> cuerpo,
    Map<String, String>? parametrosConsulta,
    SireCertificadoDigital? certificado,
  }) async {
    resolverCertificado(certificado);
    final uri = _construirUri(ruta, parametrosConsulta);
    final cuerpoCodificado = jsonEncode(cuerpo);

    return _ejecutarConReintento401(
      (autorizacion) => _clienteInterno
          .put(
            uri,
            headers: {
              ...configuracion.encabezadosPersonalizados,
              'Authorization': autorizacion,
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: cuerpoCodificado,
          )
          .timeout(configuracion.tiempoEspera),
    );
  }

  /// Ejecuta una petición DELETE contra un endpoint del SIRE.
  Future<http.Response> delete(
    String ruta, {
    Map<String, String>? parametrosConsulta,
    Map<String, dynamic>? cuerpo,
    SireCertificadoDigital? certificado,
  }) async {
    resolverCertificado(certificado);
    final uri = _construirUri(ruta, parametrosConsulta);
    final cuerpoCodificado = cuerpo != null ? jsonEncode(cuerpo) : null;

    return _ejecutarConReintento401(
      (autorizacion) => _clienteInterno
          .delete(
            uri,
            headers: {
              ...configuracion.encabezadosPersonalizados,
              'Authorization': autorizacion,
              if (cuerpoCodificado != null) 'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: cuerpoCodificado,
          )
          .timeout(configuracion.tiempoEspera),
    );
  }

  /// Ejecuta una petición POST multipart para envío de archivos.
  Future<http.Response> postArchivo(
    String ruta, {
    required List<int> bytesArchivo,
    required String nombreArchivo,
    Map<String, String>? camposAdicionales,
    SireCertificadoDigital? certificado,
  }) async {
    resolverCertificado(certificado);
    final uri = _construirUri(ruta);

    Future<http.Response> enviar(String autorizacion) async {
      final peticionMultipart = http.MultipartRequest('POST', uri);
      peticionMultipart.headers.addAll(configuracion.encabezadosPersonalizados);
      peticionMultipart.headers['Authorization'] = autorizacion;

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

    return _ejecutarConReintento401(enviar);
  }

  /// Ejecuta una carga resumible bajo protocolo TUS 1.0.0 (`POST` creación + `PATCH` por bloques).
  Future<http.Response> subirArchivoTus({
    required String ruta,
    required List<int> bytesArchivo,
    required Map<String, String> metadatos,
    int tamanoBloqueBytes = 5 * 1024 * 1024,
    SireCertificadoDigital? certificado,
  }) async {
    resolverCertificado(certificado);
    if (tamanoBloqueBytes <= 0) {
      throw ArgumentError.value(
        tamanoBloqueBytes,
        'tamanoBloqueBytes',
        'El tamaño de bloque TUS debe ser mayor a cero.',
      );
    }

    final uriCreacion = _construirUri(ruta);
    final uploadMetadata = metadatos.entries
        .map((e) => '${e.key} ${base64Encode(utf8.encode(e.value))}')
        .join(',');

    final respuestaCreacion = await _ejecutarConReintento401(
      (autorizacion) => _clienteInterno
          .post(
            uriCreacion,
            headers: {
              ...configuracion.encabezadosPersonalizados,
              'Authorization': autorizacion,
              'Tus-Resumable': '1.0.0',
              'Upload-Length': bytesArchivo.length.toString(),
              if (uploadMetadata.isNotEmpty) 'Upload-Metadata': uploadMetadata,
              'Accept': 'application/json',
            },
          )
          .timeout(configuracion.tiempoEspera),
    );

    if (respuestaCreacion.statusCode != 200 &&
        respuestaCreacion.statusCode != 201) {
      return respuestaCreacion;
    }

    final location = respuestaCreacion.headers['location'];
    if (location == null || location.trim().isEmpty) {
      return respuestaCreacion;
    }

    final uriCarga = uriCreacion.resolve(location.trim());

    if (bytesArchivo.isEmpty) {
      return await _ejecutarConReintento401(
        (autorizacion) => _clienteInterno
            .patch(
              uriCarga,
              headers: {
                ...configuracion.encabezadosPersonalizados,
                'Authorization': autorizacion,
                'Tus-Resumable': '1.0.0',
                'Upload-Offset': '0',
                'Content-Type': 'application/offset+octet-stream',
                'Accept': 'application/json',
              },
              body: const <int>[],
            )
            .timeout(configuracion.tiempoEspera),
      );
    }

    var offset = 0;
    late http.Response ultimaRespuesta;

    while (offset < bytesArchivo.length) {
      final fin = (offset + tamanoBloqueBytes < bytesArchivo.length)
          ? offset + tamanoBloqueBytes
          : bytesArchivo.length;
      final bloque = bytesArchivo.sublist(offset, fin);
      final offsetActual = offset;

      ultimaRespuesta = await _ejecutarConReintento401(
        (autorizacion) => _clienteInterno
            .patch(
              uriCarga,
              headers: {
                ...configuracion.encabezadosPersonalizados,
                'Authorization': autorizacion,
                'Tus-Resumable': '1.0.0',
                'Upload-Offset': offsetActual.toString(),
                'Content-Type': 'application/offset+octet-stream',
                'Accept': 'application/json',
              },
              body: bloque,
            )
            .timeout(configuracion.tiempoEspera),
      );

      if (ultimaRespuesta.statusCode != 200 &&
          ultimaRespuesta.statusCode != 204) {
        return ultimaRespuesta;
      }

      final nuevoOffset =
          int.tryParse(ultimaRespuesta.headers['upload-offset'] ?? '');
      offset = (nuevoOffset != null && nuevoOffset > offset) ? nuevoOffset : fin;
    }

    return ultimaRespuesta;
  }

  /// Cierra el cliente HTTP liberando recursos.
  void cerrar() {
    _clienteInterno.close();
  }
}
