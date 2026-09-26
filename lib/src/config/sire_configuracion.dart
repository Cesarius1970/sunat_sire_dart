// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'sire_credenciales.dart';
import 'sire_entorno.dart';

/// Configuración global para el cliente del SIRE de SUNAT.
class SireConfiguracion {
  /// Entorno de destino (Producción o Pruebas/Beta).
  final SireEntorno entorno;

  /// Credenciales SOL y claves OAuth 2.0 del contribuyente.
  final SireCredenciales credenciales;

  /// Tiempo máximo de espera para peticiones HTTP (por defecto 60 segundos).
  final Duration tiempoEspera;

  /// Encabezados HTTP adicionales a incluir en las solicitudes.
  final Map<String, String> encabezadosPersonalizados;

  const SireConfiguracion({
    required this.credenciales,
    this.entorno = SireEntorno.pruebas,
    this.tiempoEspera = const Duration(seconds: 60),
    this.encabezadosPersonalizados = const {},
  });

  /// URL base configurada para operaciones SIRE según el entorno actual.
  String get urlSire => entorno.urlSire;

  /// URL base configurada para seguridad y autenticación según el entorno actual.
  String get urlSeguridad => entorno.urlSeguridad;

  /// Crea una copia de la configuración modificando solo los parámetros especificados.
  SireConfiguracion copyWith({
    SireEntorno? entorno,
    SireCredenciales? credenciales,
    Duration? tiempoEspera,
    Map<String, String>? encabezadosPersonalizados,
  }) {
    return SireConfiguracion(
      entorno: entorno ?? this.entorno,
      credenciales: credenciales ?? this.credenciales,
      tiempoEspera: tiempoEspera ?? this.tiempoEspera,
      encabezadosPersonalizados:
          encabezadosPersonalizados ?? this.encabezadosPersonalizados,
    );
  }
}
