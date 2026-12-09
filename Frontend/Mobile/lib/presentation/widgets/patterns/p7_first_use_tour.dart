// Ticket FL-F2-29 — Widget SfFirstUseTour.
// Refs: PWA patterns/p7-first-use-tour; ON1-ON12 opcional, por usuario; overlay a pantalla completa.

import 'package:flutter/material.dart';

/// Paso del tour de primer uso.
class SfTourStep {
  const SfTourStep({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;
}

/// Widget de tour de primer uso reutilizable con API declarativa y Material 3 móvil.
///
/// Overlay a pantalla completa con pasos, navegación anterior/siguiente, saltar y completar.
class SfFirstUseTour extends StatefulWidget {
  const SfFirstUseTour({
    super.key,
    required this.steps,
    this.initialStep = 0,
    this.onNext,
    this.onPrev,
    this.onSkip,
    this.onFinish,
  });

  /// Pasos del tour.
  final List<SfTourStep> steps;

  /// Índice inicial del paso.
  final int initialStep;

  /// Callback al avanzar.
  final ValueChanged<int>? onNext;

  /// Callback al retroceder.
  final ValueChanged<int>? onPrev;

  /// Callback al saltar el tour.
  final VoidCallback? onSkip;

  /// Callback al completar el tour.
  final VoidCallback? onFinish;

  @override
  State<SfFirstUseTour> createState() => _SfFirstUseTourState();
}

class _SfFirstUseTourState extends State<SfFirstUseTour> {
  late int _currentStep;

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep;
  }

  bool get _isLastStep => _currentStep >= widget.steps.length - 1;
  bool get _isFirstStep => _currentStep <= 0;

  SfTourStep? get _currentStepData {
    if (widget.steps.isEmpty) return null;
    if (_currentStep < 0 || _currentStep >= widget.steps.length) return null;
    return widget.steps[_currentStep];
  }

  void _onNext() {
    if (_isLastStep) {
      widget.onFinish?.call();
    } else {
      setState(() => _currentStep++);
      widget.onNext?.call(_currentStep);
    }
  }

  void _onPrev() {
    if (_isFirstStep) return;
    setState(() => _currentStep--);
    widget.onPrev?.call(_currentStep);
  }

  void _onSkip() {
    widget.onSkip?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final current = _currentStepData;

    if (current == null) return const SizedBox.shrink();

    return Semantics(
      label: 'Tour de primer uso',
      child: Material(
        color: colorScheme.surface.withValues(alpha: 0.95),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  current.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16.0),
                Text(
                  current.message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: _isFirstStep ? null : _onPrev,
                      child: const Text('Atrás'),
                    ),
                    const SizedBox(width: 16.0),
                    FilledButton(
                      onPressed: _onNext,
                      child: Text(_isLastStep ? 'Completar' : 'Siguiente'),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                TextButton(
                  onPressed: _onSkip,
                  child: const Text('Saltar tour'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
