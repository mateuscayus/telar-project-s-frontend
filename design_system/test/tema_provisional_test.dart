import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el tema provisional es claro', () {
    expect(TemaProvisional.crear().brightness, Brightness.light);
  });
}
