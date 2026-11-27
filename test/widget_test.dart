import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meerkats/main.dart';

void main() {
  testWidgets('abre el menú y muestra los repartidores', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MeerkatsApp());

    expect(find.text('Tu mandado,\nen buenas manos.'), findsOneWidget);
    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Repartidores').first);
    await tester.pumpAndSettle();

    expect(find.text('Luis Pérez'), findsOneWidget);
    expect(find.text('Ana López'), findsOneWidget);
    expect(find.text('Carlos Ruiz'), findsOneWidget);
  });

  testWidgets('avisa cuando faltan datos al iniciar sesión', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MeerkatsApp());

    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Entrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Completa este campo'), findsNWidgets(2));
  });

  testWidgets('abre solicitud y valida los campos vacíos', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MeerkatsApp());

    await tester.tap(find.text('Solicitar servicio').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Jorge');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.ensureVisible(find.text('Entrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Cuéntanos qué necesitas'), findsOneWidget);
    await tester.ensureVisible(find.text('Enviar solicitud'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar solicitud'));
    await tester.pumpAndSettle();

    expect(find.text('Completa este campo'), findsWidgets);
  });
}
