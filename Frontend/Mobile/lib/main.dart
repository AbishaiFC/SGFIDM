import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: SgfidmApp()));
}

class SgfidmApp extends StatelessWidget {
  const SgfidmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SGFIDM',
      theme: AppTheme.light(),
      routerConfig: appRouter,
    );
  }
}
