// Ticket FL-F4-03 — INICIO-02 Primeros pasos.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/presentation/pages/cash/open_cash_page.dart';
import 'package:sgfidm_mobile/presentation/pages/home/first_steps_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

Widget _wiredApp(Future<FirstStepsData> data) => ProviderScope(
      overrides: [
        firstStepsProvider.overrideWith((ref) => data),
        shellContextProvider.overrideWith(
          (ref) => Future.value(
            const ShellContext(
              nameNegocio: '',
              nameUser: '',
              rol: 'Administrador',
              mode: 'solo',
              unreadCount: 0,
            ),
          ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: '/home/first-steps'),
      ),
    );

void main() {
  testWidgets('FirstStepsPage renderiza pasos', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FirstStepsPage(
          steps: ['Configurar negocio', 'Agregar productos', 'Primera venta'],
          completedCount: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Configurar negocio'), findsOneWidget);
    expect(find.text('Agregar productos'), findsOneWidget);
    expect(find.text('Primera venta'), findsOneWidget);
    expect(find.text('1 de 3 pasos completados'), findsOneWidget);
  });

  testWidgets('FirstStepsPage sin pasos', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FirstStepsPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 de 0 pasos completados'), findsOneWidget);
  });

  group('deriveFirstSteps (variantes 0..4)', () {
    test('sin datos reales: 0 de 4', () {
      final data = deriveFirstSteps(
        hasProduct: false,
        hasCashSession: false,
        firstSaleDone: false,
        hasExpense: false,
      );
      expect(data.steps, hasLength(4));
      expect(data.done, <bool>[false, false, false, false]);
    });

    test('avance no secuencial: solo el gasto', () {
      final data = deriveFirstSteps(
        hasProduct: false,
        hasCashSession: false,
        firstSaleDone: false,
        hasExpense: true,
      );
      expect(data.done, <bool>[false, false, false, true]);
    });

    test('primera venta hecha (operational): paso 3 completo', () {
      final data = deriveFirstSteps(
        hasProduct: true,
        hasCashSession: true,
        firstSaleDone: true,
        hasExpense: false,
      );
      expect(data.done, <bool>[true, true, true, false]);
    });
  });

  group('cableado desde repositorios', () {
    testWidgets('muestra el progreso derivado y navega al paso', (tester) async {
      await tester.pumpWidget(
        _wiredApp(
          Future<FirstStepsData>.value(
            (
              steps: firstStepTitles,
              done: const <bool>[true, false, false, false],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 de 4 pasos completados'), findsOneWidget);
      expect(find.text('Agrega tu primer producto'), findsOneWidget);

      await tester.tap(find.text('Abre tu cash'));
      await tester.pumpAndSettle();

      expect(find.byType(OpenCashPage), findsOneWidget);
    });

    testWidgets('error de repositorios muestra reintento visible', (tester) async {
      final failing = Completer<FirstStepsData>();
      await tester.pumpWidget(_wiredApp(failing.future));
      failing.completeError(StateError('sin conexión'));
      await tester.pumpAndSettle();

      expect(find.text('No se pudieron cargar los datos.'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });
  });
}
