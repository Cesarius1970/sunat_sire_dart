// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Parámetros y metadatos de paginación para consultas en la API SIRE.
class SirePaginacion {
  /// Número de página solicitada (inicia en 1).
  final int numPagina;

  /// Cantidad máxima de registros por página (comúnmente 100 o 500).
  final int numRegPorPagina;

  /// Total general de registros disponibles en el servidor.
  final int totalRegistros;

  const SirePaginacion({
    this.numPagina = 1,
    this.numRegPorPagina = 100,
    this.totalRegistros = 0,
  });

  static int _parseEntero(dynamic valor, int defecto) {
    if (valor == null) return defecto;
    if (valor is int) return valor;
    if (valor is num) return valor.toInt();
    return int.tryParse(valor.toString()) ?? defecto;
  }

  /// Deserializa metadatos de paginación desde JSON de SUNAT.
  factory SirePaginacion.desdeJson(Map<String, dynamic> json) {
    return SirePaginacion(
      numPagina: _parseEntero(json['page'] ?? json['numPagina'], 1),
      numRegPorPagina:
          _parseEntero(json['perPage'] ?? json['numRegPorPagina'], 100),
      totalRegistros:
          _parseEntero(json['totalRegistros'] ?? json['total'], 0),
    );
  }

  /// Convierte a parámetros query (`page`, `perPage`) requeridos por SUNAT SIRE.
  Map<String, String> aParametrosConsulta() {
    return {
      'page': numPagina.toString(),
      'perPage': numRegPorPagina.toString(),
    };
  }

  /// Calcula la cantidad total de páginas requeridas para recorrer todos los registros.
  int get totalPaginas {
    if (numRegPorPagina <= 0 || totalRegistros <= 0) return 1;
    return (totalRegistros / numRegPorPagina).ceil();
  }

  /// Indica si existe una página posterior disponible.
  bool get tienePaginaSiguiente => numPagina < totalPaginas;
}
