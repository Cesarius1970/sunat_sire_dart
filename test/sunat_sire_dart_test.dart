import 'package:sunat_sire_dart/sunat_sire_dart.dart';
import 'package:test/test.dart';

void main() {
  group('Pruebas base de sunat_sire_dart', () {
    final sireBase = SireBase();

    test('Verificar inicialización de SireBase', () {
      expect(sireBase.estaActivo, isTrue);
    });
  });
}

