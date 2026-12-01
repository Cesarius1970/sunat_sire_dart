// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import '../comunicacion/sire_cliente_http.dart';
import '../modelos/sire_periodo.dart';
import '../modelos/sire_respuesta_api.dart';
import '../seguridad/sire_certificado_digital.dart';

/// Contrato para la consulta del padrón de omisos y periodos tributarios habilitados en SIRE.
abstract class SirePadronServicio {
  /// Consulta los ejercicios y periodos tributarios habilitados para el [codLibro]
  /// (`140000` para RVIE o `080000` para RCE).
  Future<SireRespuestaApi<List<SireEjercicio>>> consultarPeriodos({
    required String codLibro,
    SireCertificadoDigital? certificado,
  });
}

/// Implementación concreta del servicio de padrón y periodos del SIRE.
class SirePadronServicioImpl implements SirePadronServicio {
  final SireClienteHttp _clienteHttp;

  SirePadronServicioImpl(this._clienteHttp);

  @override
  Future<SireRespuestaApi<List<SireEjercicio>>> consultarPeriodos({
    required String codLibro,
    SireCertificadoDigital? certificado,
  }) async {
    final codLimpio = codLibro.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(codLimpio)) {
      throw ArgumentError.value(
        codLibro,
        'codLibro',
        'El código de libro debe tener 6 dígitos (ej. 140000 o 080000).',
      );
    }

    final ruta = '/libros/rvierce/padron/web/omisos/$codLimpio/periodos';
    final respuesta = await _clienteHttp.get(ruta, certificado: certificado);

    if (respuesta.statusCode == 200) {
      final json = SireClienteHttp.decodificarJsonSeguro(respuesta.body);
      if (json == null) {
        return SireRespuestaApi.fallida(
          'Respuesta inválida (no JSON) al consultar periodos del padrón SIRE.',
          codigoEstadoHttp: respuesta.statusCode,
          cuerpoOriginal: respuesta.body,
        );
      }

      final lista = <SireEjercicio>[];
      final rawLista = json is List
          ? json
          : (json is Map ? (json['ejercicios'] ?? json['registros'] ?? []) : []);

      if (rawLista is List) {
        for (final item in rawLista) {
          if (item is Map<String, dynamic>) {
            lista.add(SireEjercicio.desdeJson(item));
          }
        }
      }

      return SireRespuestaApi.exitosa(
        lista,
        codigoEstadoHttp: respuesta.statusCode,
        cuerpoOriginal: json,
      );
    }

    return SireRespuestaApi.fallida(
      'Error al consultar periodos del padrón SIRE: ${respuesta.body}',
      codigoEstadoHttp: respuesta.statusCode,
      cuerpoOriginal: respuesta.body,
    );
  }
}
