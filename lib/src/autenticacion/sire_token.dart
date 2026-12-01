// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Token de acceso OAuth 2.0 devuelto por SUNAT para autorizar peticiones al SIRE.
class SireToken {
  /// Token portador (Bearer token).
  final String accessToken;

  /// Tipo de token (habitualmente 'Bearer').
  final String tokenType;

  /// Tiempo de validez del token en segundos (por defecto 3600 segundos = 1 hora).
  final int expiresIn;

  /// Momento exacto en que fue generado el token.
  final DateTime creadoEn;

  SireToken({
    required this.accessToken,
    this.tokenType = 'Bearer',
    required this.expiresIn,
    DateTime? creadoEn,
  }) : creadoEn = creadoEn ?? DateTime.now();

  /// Deserializa la respuesta JSON estándar emitida por el servidor OAuth de SUNAT.
  factory SireToken.desdeJson(Map<String, dynamic> json) {
    final rawExpires = json['expires_in'] ?? json['expiresIn'] ?? 3600;
    final expiresParsed = rawExpires is int
        ? rawExpires
        : int.tryParse(rawExpires.toString()) ?? 3600;
    return SireToken(
      accessToken: (json['access_token'] ?? json['accessToken'] ?? '').toString(),
      tokenType: (json['token_type'] ?? json['tokenType'] ?? 'Bearer').toString(),
      expiresIn: expiresParsed,
    );
  }

  /// Serializa a un mapa compatible con el contrato de SUNAT.
  Map<String, dynamic> aJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
      'expires_in': expiresIn,
    };
  }

  /// Valor para la cabecera HTTP `Authorization`.
  String get encabezadoAutorizacion => '$tokenType $accessToken';

  /// Determina si el token ha expirado o está próximo a expirar (margen de 60 segundos).
  bool get estaExpirado {
    final ahora = DateTime.now();
    final fechaExpiracion = creadoEn.add(Duration(seconds: expiresIn));
    return ahora.isAfter(fechaExpiracion.subtract(const Duration(seconds: 60)));
  }
}
