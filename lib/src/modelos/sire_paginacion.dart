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

  factory SirePaginacion.desdeJson(Map<String, dynamic> json) {
    return SirePaginacion(
      numPagina: (json['numPagina'] ?? json['page'] ?? 1) as int,
      numRegPorPagina: (json['numRegPorPagina'] ?? json['perPage'] ?? 100) as int,
      totalRegistros: (json['totalRegistros'] ?? json['total'] ?? 0) as int,
    );
  }

  Map<String, String> aParametrosConsulta() {
    return {
      'numPagina': numPagina.toString(),
      'numRegPorPagina': numRegPorPagina.toString(),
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
