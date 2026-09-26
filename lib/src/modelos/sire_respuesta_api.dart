// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Envoltorio estándar para respuestas generadas por los servicios API SIRE de SUNAT.
class SireRespuestaApi<T> {
  /// Código de respuesta HTTP devuelto por el servidor.
  final int codigoEstadoHttp;

  /// Mensaje o descripción emitida por SUNAT.
  final String? mensaje;

  /// Datos procesados o entidad resultante.
  final T? datos;

  /// Indica si la operación fue atendida con éxito (HTTP 200..299).
  final bool esExitosa;

  /// Cuerpo original de la respuesta en formato texto o JSON para depuración.
  final dynamic cuerpoOriginal;

  const SireRespuestaApi({
    required this.codigoEstadoHttp,
    this.mensaje,
    this.datos,
    required this.esExitosa,
    this.cuerpoOriginal,
  });

  factory SireRespuestaApi.exitosa(
    T datos, {
    int codigoEstadoHttp = 200,
    String? mensaje,
    dynamic cuerpoOriginal,
  }) {
    return SireRespuestaApi(
      codigoEstadoHttp: codigoEstadoHttp,
      mensaje: mensaje,
      datos: datos,
      esExitosa: true,
      cuerpoOriginal: cuerpoOriginal,
    );
  }

  factory SireRespuestaApi.fallida(
    String mensaje, {
    int codigoEstadoHttp = 400,
    dynamic cuerpoOriginal,
  }) {
    return SireRespuestaApi(
      codigoEstadoHttp: codigoEstadoHttp,
      mensaje: mensaje,
      datos: null,
      esExitosa: false,
      cuerpoOriginal: cuerpoOriginal,
    );
  }
}
