// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'package:http/http.dart' as http;
import 'autenticacion/sire_servicio_autenticacion.dart';
import 'comunicacion/sire_cliente_http.dart';
import 'config/sire_configuracion.dart';
import 'config/sire_credenciales.dart';
import 'config/sire_entorno.dart';
import 'padron/sire_padron_servicio.dart';
import 'rce/sire_rce_servicio.dart';
import 'rvie/sire_rvie_servicio.dart';
import 'tickets/sire_ticket_servicio.dart';

/// Fachada unificada y punto de entrada para interactuar con todos los servicios del SIRE de SUNAT.
class SireCliente {
  /// Configuración del cliente (entorno, credenciales, tiempos de espera).
  final SireConfiguracion configuracion;

  /// Servicio para gestión de autenticación OAuth 2.0 y tokens Bearer.
  final SireServicioAutenticacion autenticacion;

  /// Cliente HTTP interno con interceptor de token, TUS 1.0.0 y reintento 401.
  final SireClienteHttp clienteHttp;

  /// Módulo para consulta del padrón de omisos y periodos tributarios habilitados.
  final SirePadronServicio padron;

  /// Módulo especializado para el Registro de Ventas e Ingresos Electrónico (RVIE).
  final SireRvieServicio rvie;

  /// Módulo especializado para el Registro de Compras Electrónico (RCE).
  final SireRceServicio rce;

  /// Módulo para consulta, seguimiento y descarga de tickets asíncronos.
  final SireTicketServicio tickets;

  SireCliente._({
    required this.configuracion,
    required this.autenticacion,
    required this.clienteHttp,
    required this.padron,
    required this.rvie,
    required this.rce,
    required this.tickets,
  });

  /// Crea un nuevo cliente SIRE a partir de la [configuracion] suministrada.
  factory SireCliente({
    required SireConfiguracion configuracion,
    http.Client? clienteHttp,
    SireServicioAutenticacion? servicioAutenticacion,
  }) {
    final clienteCompartido = clienteHttp ?? http.Client();

    final auth = servicioAutenticacion ??
        SireServicioAutenticacionImpl(
          configuracion,
          clienteHttp: clienteCompartido,
        );

    final httpHelper = SireClienteHttp(
      configuracion: configuracion,
      servicioAutenticacion: auth,
      clienteHttp: clienteCompartido,
    );

    return SireCliente._(
      configuracion: configuracion,
      autenticacion: auth,
      clienteHttp: httpHelper,
      padron: SirePadronServicioImpl(httpHelper),
      rvie: SireRvieServicioImpl(httpHelper),
      rce: SireRceServicioImpl(httpHelper),
      tickets: SireTicketServicioImpl(httpHelper),
    );
  }

  /// Constructor de conveniencia para inicializar un cliente en entorno de **Producción**.
  factory SireCliente.produccion({
    required SireCredenciales credenciales,
    Duration tiempoEspera = const Duration(seconds: 60),
    Map<String, String> encabezadosPersonalizados = const {},
    String? urlBaseSirePersonalizada,
    String? urlSeguridadPersonalizada,
    http.Client? clienteHttp,
  }) {
    final config = SireConfiguracion(
      credenciales: credenciales,
      entorno: SireEntorno.produccion,
      tiempoEspera: tiempoEspera,
      encabezadosPersonalizados: encabezadosPersonalizados,
      urlBaseSirePersonalizada: urlBaseSirePersonalizada,
      urlSeguridadPersonalizada: urlSeguridadPersonalizada,
    );
    return SireCliente(configuracion: config, clienteHttp: clienteHttp);
  }

  /// Constructor de conveniencia para inicializar un cliente en entorno de **Pruebas (Beta)**.
  factory SireCliente.pruebas({
    required SireCredenciales credenciales,
    Duration tiempoEspera = const Duration(seconds: 60),
    Map<String, String> encabezadosPersonalizados = const {},
    String? urlBaseSirePersonalizada,
    String? urlSeguridadPersonalizada,
    http.Client? clienteHttp,
  }) {
    final config = SireConfiguracion(
      credenciales: credenciales,
      entorno: SireEntorno.pruebas,
      tiempoEspera: tiempoEspera,
      encabezadosPersonalizados: encabezadosPersonalizados,
      urlBaseSirePersonalizada: urlBaseSirePersonalizada,
      urlSeguridadPersonalizada: urlSeguridadPersonalizada,
    );
    return SireCliente(configuracion: config, clienteHttp: clienteHttp);
  }

  /// Libera recursos y conexiones activas.
  void cerrar() {
    clienteHttp.cerrar();
  }
}
