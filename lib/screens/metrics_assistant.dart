import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../metrics_assistant.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class MetricsAssistantScreen extends StatefulWidget {
  const MetricsAssistantScreen({super.key, required this.openMetric});

  final void Function(BuildContext, DashboardMetric) openMetric;

  @override
  State<MetricsAssistantScreen> createState() => _MetricsAssistantScreenState();
}

class _MetricsAssistantScreenState extends State<MetricsAssistantScreen> {
  static const _suggestions = [
    '¿Qué falta aprobar?',
    '¿Qué productos tienen stock bajo?',
    '¿Cuánto queda por pagar?',
    '¿Cuál es la exactitud del inventario?',
  ];

  final _question = TextEditingController();
  final _scroll = ScrollController();
  final _history = <({String question, MetricsReply reply})>[];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _question.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _ask(String input) async {
    final question = input.trim();
    if (question.isEmpty || _loading) return;
    final state = context.read<AppState>();
    _question.text = question;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final reply = await MetricsAssistant.ask(question, state);
      if (!mounted) return;
      setState(() {
        _history.add((question: question, reply: reply));
        _question.clear();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(_scroll.position.maxScrollExtent);
        }
      });
    } on MetricsAssistantException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    final available = MetricsAssistant.isConfigured && user?.isManager == true;
    return AppPage(
      title: 'Consultar métricas',
      userName: user?.name,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              children: [
                const AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle('Asistente del Dashboard'),
                      SizedBox(height: 8),
                      Text(
                        'Responde con los datos que muestra este equipo. '
                        'Actualiza el Dashboard para consultar los cambios compartidos.',
                        style: AppText.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (!available)
                  EmptyState(
                    icon: Icons.cloud_off_outlined,
                    message: user?.isManager == true
                        ? 'El asistente no está configurado en esta versión.'
                        : 'El asistente está disponible para Gerencia.',
                  )
                else if (_history.isEmpty)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final suggestion in _suggestions)
                        ActionChip(
                          label: Text(suggestion),
                          backgroundColor: AppColors.primarySoft,
                          disabledColor: AppColors.background,
                          labelStyle: AppText.label.copyWith(
                            color: _loading
                                ? AppColors.textSecondary
                                : AppColors.navy,
                          ),
                          side: BorderSide(
                            color: _loading
                                ? AppColors.border
                                : AppColors.primary,
                          ),
                          onPressed: _loading ? null : () => _ask(suggestion),
                        ),
                    ],
                  ),
                for (final exchange in _history) ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          exchange.question,
                          style: AppText.bodySmall,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Asistente', style: AppText.label),
                        const SizedBox(height: 6),
                        Text(exchange.reply.text, style: AppText.body),
                        if (exchange.reply.metric case final metric?)
                          TextButton(
                            onPressed: () => widget.openMetric(context, metric),
                            child: Text(switch (metric) {
                              DashboardMetric.approvals => 'Abrir Aprobaciones',
                              DashboardMetric.lowStock => 'Abrir Inventario',
                              DashboardMetric.payable => 'Abrir Finanzas',
                              DashboardMetric.inventoryAccuracy =>
                                'Ver Dashboard',
                            }),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          if (available)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error case final error?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          error,
                          style: AppText.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    TextField(
                      controller: _question,
                      enabled: !_loading,
                      maxLength: 240,
                      textInputAction: TextInputAction.send,
                      decoration: const InputDecoration(
                        labelText: 'Pregunta sobre una métrica',
                      ),
                      onSubmitted: _ask,
                    ),
                    PrimaryButton(
                      text: 'Preguntar',
                      icon: Icons.send_outlined,
                      loading: _loading,
                      onPressed: () => _ask(_question.text),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
