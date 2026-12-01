// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Credenciales de autenticación para los servicios web API SIRE de SUNAT.
///
/// SUNAT exige 5 parámetros para generar el token OAuth 2.0:
/// - [ruc]: RUC del contribuyente emisor (11 dígitos).
/// - [usuarioSol]: Usuario SOL con permisos sobre SIRE.
/// - [claveSol]: Clave SOL correspondiente al usuario.
/// - [clientId]: ID de cliente asignado en el módulo API SUNAT.
/// - [clientSecret]: Secreto de cliente correspondiente al [clientId].
class SireCredenciales {
  /// RUC de la empresa o contribuyente (11 dígitos).
  final String ruc;

  /// Usuario SOL del contribuyente.
  final String usuarioSol;

  /// Contraseña o Clave SOL.
  final String claveSol;

  /// Client ID emitido por SUNAT en el registro de la aplicación.
  final String clientId;

  /// Client Secret emitido por SUNAT en el registro de la aplicación.
  final String clientSecret;

  const SireCredenciales({
    required this.ruc,
    required this.usuarioSol,
    required this.claveSol,
    required this.clientId,
    required this.clientSecret,
  });

  /// Nombre de usuario compuesto requerido por el flujo OAuth2 de SUNAT: `{RUC}{usuarioSol}`.
  String get usuarioCompuesto => '${ruc.trim()}${usuarioSol.trim()}';

  /// Valida que los campos no estén vacíos y que el RUC contenga exactamente 11 dígitos numéricos.
  bool get sonValidas {
    return RegExp(r'^\d{11}$').hasMatch(ruc.trim()) &&
        usuarioSol.trim().isNotEmpty &&
        claveSol.trim().isNotEmpty &&
        clientId.trim().isNotEmpty &&
        clientSecret.trim().isNotEmpty;
  }

  @override
  String toString() =>
      'SireCredenciales(ruc: $ruc, usuarioSol: $usuarioSol, clientId: $clientId, claveSol: ***, clientSecret: ***)';
}
