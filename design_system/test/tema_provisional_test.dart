import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el tema provisional existe en claro y en oscuro', () {
    expect(TemaProvisional.claro().brightness, Brightness.light);
    expect(TemaProvisional.oscuro().brightness, Brightness.dark);
  });
}
