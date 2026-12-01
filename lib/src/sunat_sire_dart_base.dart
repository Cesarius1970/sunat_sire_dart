// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Clases y tipos base para el cliente SIRE de SUNAT.
library;

/// Clase base heredada de la plantilla inicial del paquete.
@Deprecated('Usar SireCliente directamente. Será eliminado en v1.0.0.')
class SireBase {
  /// Indicador de inicialización base del componente.
  bool get estaActivo => true;
}
