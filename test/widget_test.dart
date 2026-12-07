import 'package:buscador_cep/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mostra os campos da tela', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Buscador de CEP'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(5));
    expect(find.text('Logradouro'), findsOneWidget);
    expect(find.text('Bairro'), findsOneWidget);
    expect(find.text('Localidade'), findsOneWidget);
    expect(find.text('UF'), findsOneWidget);
  });
}
