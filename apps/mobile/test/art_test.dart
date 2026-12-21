import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:star_rescue/art/art.dart';

void main() {
  test('every Art path has 1x, 2x and 3x files', () {
    for (final path in Art.all) {
      final name = path.split('/').last;
      for (final dir in ['assets/art', 'assets/art/2.0x', 'assets/art/3.0x']) {
        expect(File('$dir/$name').existsSync(), isTrue, reason: '$dir/$name');
      }
    }
  });
}
