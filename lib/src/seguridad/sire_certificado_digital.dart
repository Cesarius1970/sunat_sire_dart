// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:convert';
import '../config/sire_entorno.dart';

/// Excepción lanzada cuando ocurre un error en la validación o uso de certificados digitales.
class SireExcepcionCertificado implements Exception {
  /// Mensaje descriptivo del error.
  final String mensaje;

  const SireExcepcionCertificado(this.mensaje);

  @override
  String toString() => 'SireExcepcionCertificado: $mensaje';
}

/// Representa el certificado digital X.509 / PKCS#12 opcional para validación por entorno.
class SireCertificadoDigital {
  /// Contenido del certificado en Base64 o PEM.
  final String certificadoBase64;

  /// Clave privada en formato PEM (opcional).
  final String? clavePrivadaPem;

  /// Contraseña del certificado para archivos PKCS#12 (.pfx / .p12).
  final String? clave;

  /// Datos binarios brutos del certificado (si fue cargado desde archivo).
  final List<int>? bytesCertificado;

  /// Indica si es un certificado simulado (Mock) exclusivo para entornos de Pruebas.
  final bool esMock;

  const SireCertificadoDigital({
    required this.certificadoBase64,
    this.clavePrivadaPem,
    this.clave,
    this.bytesCertificado,
    this.esMock = false,
  });

  /// Crea una instancia a partir de bytes binarios (.pfx o .p12).
  factory SireCertificadoDigital.desdeBytes(
    List<int> bytes, {
    String? clave,
    String? clavePrivadaPem,
  }) {
    return SireCertificadoDigital(
      certificadoBase64: base64Encode(bytes),
      clave: clave,
      clavePrivadaPem: clavePrivadaPem,
      bytesCertificado: bytes,
      esMock: false,
    );
  }

  /// Certificado Mock para desarrollo y pruebas en entorno Beta de SUNAT.
  ///
  /// **Advertencia:** Su uso explícito en Producción arrojará una [SireExcepcionCertificado].
  factory SireCertificadoDigital.mockPruebas() {
    return const SireCertificadoDigital(
      certificadoBase64:
          'MIIE+zCCA+OgAwIBAgIUQWEzREVG...CERTIFICADO_MOCK_SUNAT_SIRE_BETA...',
      esMock: true,
    );
  }

  /// Valida que el certificado sea admisible en el [entorno] especificado.
  ///
  /// Lanza [SireExcepcionCertificado] si se intenta utilizar un certificado Mock en Producción.
  void validarParaEntorno(SireEntorno entorno) {
    if (entorno.esProduccion && esMock) {
      throw const SireExcepcionCertificado(
        'El certificado Mock está terminantemente prohibido en el entorno de Producción. '
        'Proporcione un certificado digital válido o omita el parámetro en SIRE.',
      );
    }
  }
}
