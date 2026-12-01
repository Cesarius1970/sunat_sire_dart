// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Representa un periodo tributario habilitado para un ejercicio fiscal en el padrón SIRE.
class SirePeriodo {
  /// Periodo tributario en formato `AAAAMM` (ej. `202609`).
  final String perTributario;

  /// Código de estado del periodo ante SUNAT (ej. `01` Abierto, `02` Presentado).
  final String codEstado;

  /// Descripción del estado del periodo.
  final String desEstado;

  const SirePeriodo({
    required this.perTributario,
    required this.codEstado,
    required this.desEstado,
  });

  /// Deserializa desde JSON de SUNAT (`padron/web/omisos/.../periodos`).
  factory SirePeriodo.desdeJson(Map<String, dynamic> json) {
    return SirePeriodo(
      perTributario: (json['perTributario'] ?? '').toString(),
      codEstado: (json['codEstado'] ?? '').toString(),
      desEstado: (json['desEstado'] ?? '').toString(),
    );
  }

  /// Serializa a formato JSON compatible con SUNAT.
  Map<String, dynamic> aJson() {
    return {
      'perTributario': perTributario,
      'codEstado': codEstado,
      'desEstado': desEstado,
    };
  }
}

/// Representa un ejercicio fiscal (`AAAA`) devuelto por la consulta de periodos del padrón SIRE.
class SireEjercicio {
  /// Año fiscal (ej. `2026`).
  final String numEjercicio;

  /// Descripción del estado del ejercicio.
  final String desEstado;

  /// Lista de periodos tributarios asociados al ejercicio.
  final List<SirePeriodo> periodos;

  const SireEjercicio({
    required this.numEjercicio,
    required this.desEstado,
    this.periodos = const [],
  });

  /// Deserializa desde JSON de SUNAT (`padron/web/omisos/.../periodos`).
  factory SireEjercicio.desdeJson(Map<String, dynamic> json) {
    final rawPeriodos = json['lisPeriodos'] ?? json['periodos'];
    final listaPeriodos = <SirePeriodo>[];
    if (rawPeriodos is List) {
      for (final item in rawPeriodos) {
        if (item is Map<String, dynamic>) {
          listaPeriodos.add(SirePeriodo.desdeJson(item));
        }
      }
    }

    return SireEjercicio(
      numEjercicio: (json['numEjercicio'] ?? '').toString(),
      desEstado: (json['desEstado'] ?? '').toString(),
      periodos: listaPeriodos,
    );
  }

  /// Serializa a formato JSON compatible con SUNAT.
  Map<String, dynamic> aJson() {
    return {
      'numEjercicio': numEjercicio,
      'desEstado': desEstado,
      'lisPeriodos': periodos.map((p) => p.aJson()).toList(),
    };
  }
}
