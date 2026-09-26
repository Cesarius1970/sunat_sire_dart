// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:convert';
import 'package:archive/archive.dart';

/// Utilidad para empaquetar y desempaquetar archivos ZIP requeridos por la API SIRE.
class SireEmpaquetadorZip {
  /// Comprime un contenido de texto plano [contenidoTexto] con el nombre interno [nombreArchivoTxt]
  /// devolviendo los bytes del archivo ZIP resultante.
  static List<int> comprimirTexto({
    required String contenidoTexto,
    required String nombreArchivoTxt,
  }) {
    final bytesTexto = utf8.encode(contenidoTexto);
    final archive = Archive();
    archive.addFile(ArchiveFile(nombreArchivoTxt, bytesTexto.length, bytesTexto));
    final encoder = ZipEncoder();
    return encoder.encode(archive);
  }

  /// Descomprime un archivo ZIP binario y extrae el contenido de texto del primer archivo `.txt` encontrado.
  static String? extraerPrimerTxt(List<int> bytesZip) {
    if (bytesZip.isEmpty) return null;
    final decoder = ZipDecoder();
    final archive = decoder.decodeBytes(bytesZip);
    for (final file in archive) {
      if (file.isFile && file.name.toLowerCase().endsWith('.txt')) {
        final content = file.content;
        return utf8.decode(content, allowMalformed: true);
      }
    }
    return null;
  }

}
