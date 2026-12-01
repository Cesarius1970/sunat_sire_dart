// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../comunicacion/sire_cliente_http.dart';
import '../config/sire_configuracion.dart';
import 'sire_token.dart';

/// Excepción ocurrida durante el proceso de autenticación con SUNAT.
class SireExcepcionAutenticacion implements Exception {
  /// Mensaje del error devuelto o detectado.
  final String mensaje;

  /// Código de estado HTTP retornado por SUNAT (si aplica).
  final int? codigoEstado;

  const SireExcepcionAutenticacion(this.mensaje, {this.codigoEstado});

  @override
  String toString() =>
      'SireExcepcionAutenticacion: $mensaje${codigoEstado != null ? ' (HTTP $codigoEstado)' : ''}';
}

/// Contrato para el servicio de autenticación OAuth 2.0 del SIRE.
abstract class SireServicioAutenticacion {
  /// Obtiene un token válido. Si el token actual sigue vigente, lo reutiliza; de lo contrario solicita uno nuevo.
  Future<SireToken> obtenerToken({bool forzarRenovacion = false});

  /// Invalida el token en memoria para forzar una nueva petición al servidor.
  void limpiarSesion();
}

/// Implementación del servicio OAuth 2.0 contra los servidores de seguridad de SUNAT.
class SireServicioAutenticacionImpl implements SireServicioAutenticacion {
  final SireConfiguracion _configuracion;
  final http.Client _clienteHttp;

  SireToken? _tokenCache;

  SireServicioAutenticacionImpl(
    this._configuracion, {
    http.Client? clienteHttp,
  }) : _clienteHttp = clienteHttp ?? http.Client();

  @override
  void limpiarSesion() {
    _tokenCache = null;
  }

  @override
  Future<SireToken> obtenerToken({bool forzarRenovacion = false}) async {
    if (!forzarRenovacion && _tokenCache != null && !_tokenCache!.estaExpirado) {
      return _tokenCache!;
    }

    final credenciales = _configuracion.credenciales;
    if (!credenciales.sonValidas) {
      throw const SireExcepcionAutenticacion(
        'Las credenciales configuradas son inválidas o están incompletas. '
        'Verifique RUC, Usuario SOL, Clave SOL, Client ID y Client Secret.',
      );
    }

    final urlToken = Uri.parse(
        '${_configuracion.urlSeguridad}/${credenciales.clientId}/oauth2/token/');

    final cuerpo = {
      'grant_type': 'password',
      'scope': 'https://api-sire.sunat.gob.pe',
      'client_id': credenciales.clientId,
      'client_secret': credenciales.clientSecret,
      'username': credenciales.usuarioCompuesto,
      'password': credenciales.claveSol,
    };

    try {
      final respuesta = await _clienteHttp
          .post(
            urlToken,
            headers: {
              ..._configuracion.encabezadosPersonalizados,
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: cuerpo,
          )
          .timeout(_configuracion.tiempoEspera);

      if (respuesta.statusCode == 200) {
        final mapa = jsonDecode(respuesta.body) as Map<String, dynamic>;
        _tokenCache = SireToken.desdeJson(mapa);
        return _tokenCache!;
      } else {
        String mensajeError;
        try {
          final errorJson = jsonDecode(respuesta.body) as Map<String, dynamic>;
          mensajeError = (errorJson['error_description'] ??
                  errorJson['message'] ??
                  errorJson['error'] ??
                  respuesta.body)
              .toString();
        } catch (_) {
          mensajeError = respuesta.body;
        }

        throw SireExcepcionAutenticacion(
          'Error al autenticar contra SUNAT: ${SireClienteHttp.sanitizarMensajeRespuesta(mensajeError)}',
          codigoEstado: respuesta.statusCode,
        );
      }
    } catch (e) {
      if (e is SireExcepcionAutenticacion) rethrow;
      throw SireExcepcionAutenticacion(
          'Fallo de comunicación en autenticación: ${SireClienteHttp.sanitizarMensajeRespuesta(e.toString())}');
    }
  }
}
