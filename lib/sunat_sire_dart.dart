// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Biblioteca oficial en Dart para interactuar con la API del Sistema Integrado
/// de Registros Electrónicos (SIRE) de la SUNAT (RVIE y RCE).
///
/// Ofrece soporte completo para:
/// - Autenticación OAuth 2.0 y gestión de tokens SOL.
/// - Registro de Ventas e Ingresos Electrónico (RVIE).
/// - Registro de Compras Electrónico (RCE) y no domiciliados.
/// - Manejo asíncrono y sondeo de tickets de SUNAT.
/// - Generación y empaquetado de tramas estructuradas en texto y archivos ZIP (RS 112-2021).
/// - Catálogos oficiales completos (tipos de comprobante, documentos, monedas, afectaciones IGV, aduanas).
/// - Control estricto de certificados digitales por entorno (Producción vs Pruebas).
library;

// Clases base
export 'src/sunat_sire_dart_base.dart';

// Configuración y credenciales
export 'src/config/sire_configuracion.dart';
export 'src/config/sire_credenciales.dart';
export 'src/config/sire_entorno.dart';

// Seguridad y certificados digitales
export 'src/seguridad/sire_certificado_digital.dart';

// Autenticación OAuth 2.0
export 'src/autenticacion/sire_servicio_autenticacion.dart';
export 'src/autenticacion/sire_token.dart';

// Catálogos oficiales SUNAT
export 'src/catalogos/sire_catalogos.dart';

// Modelos de datos y entidades
export 'src/modelos/sire_modelos.dart';

// Generación de archivos y tramas
export 'src/generador/sire_generador.dart';

// Servicios de comunicación
export 'src/comunicacion/sire_cliente_http.dart';

// Módulos especializados
export 'src/padron/sire_padron_servicio.dart';
export 'src/rce/sire_rce_servicio.dart';
export 'src/rvie/sire_rvie_servicio.dart';
export 'src/tickets/sire_ticket_servicio.dart';

// Fachada principal del cliente
export 'src/sire_cliente.dart';
