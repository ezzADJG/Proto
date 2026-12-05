import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'state.dart';

enum DashboardMetric {
  approvals('aprobaciones'),
  lowStock('stock_bajo'),
  payable('saldo_por_pagar'),
  inventoryAccuracy('exactitud_inventario');

  const DashboardMetric(this.id);

  final String id;
}

class MetricsReply {
  const MetricsReply(this.text, this.metric);

  final String text;
  final DashboardMetric? metric;
}

class MetricsAssistantException implements Exception {
  const MetricsAssistantException(this.message);

  final String message;
}

class MetricsAssistant {
  static final _endpoint = Uri.tryParse(
    const String.fromEnvironment('METRICS_ASSISTANT_URL'),
  );

  static bool get isConfigured {
    final url = _endpoint;
    if (url == null || url.host.isEmpty || url.userInfo.isNotEmpty) {
      return false;
    }
    return url.scheme == 'https' ||
        (kDebugMode &&
            url.scheme == 'http' &&
            const {'localhost', '127.0.0.1', '10.0.2.2'}.contains(url.host));
  }

  static Future<MetricsReply> ask(String question, AppState state) async {
    if (!isConfigured) {
      throw const MetricsAssistantException(
        'El asistente no está configurado en esta versión.',
      );
    }

    final authUser = FirebaseAuth.instance.currentUser;
    if (state.currentUser?.isManager != true || authUser == null) {
      throw const MetricsAssistantException(
        'Inicia sesión con una cuenta de Gerencia para consultar.',
      );
    }

    final inventoryCount = state.stats['inventoryCount'] as int?;
    final snapshot = {
      'pending_requests': state.pendingRequestsForMe,
      'pending_purchases': state.pendingPurchasesForMe,
      'low_stock_count': state.stats['lowStock'],
      'low_stock_examples': [
        for (final product in state.lowStock.take(5))
          {
            'name': product['name'],
            'stock': product['stock'],
            'minimum': product['minStock'],
          },
      ],
      'payable': state.financeSummary['payable'],
      'inventory_accuracy': (inventoryCount ?? 0) > 0
          ? (state.stats['inventoryPct'] as num?)?.round()
          : null,
    };

    final client = http.Client();
    try {
      final token = await authUser.getIdToken().timeout(
        const Duration(seconds: 10),
      );
      if (token == null) {
        throw const MetricsAssistantException(
          'Tu sesión no está disponible. Vuelve a iniciar sesión.',
        );
      }

      final request = http.Request('POST', _endpoint!)
        ..followRedirects = false
        ..headers.addAll({
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        })
        ..body = jsonEncode({'question': question, 'snapshot': snapshot});
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 25));

      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          if (data case {'text': final String text, 'metric': final id}) {
            return MetricsReply(
              text,
              DashboardMetric.values
                  .where((metric) => metric.id == id)
                  .firstOrNull,
            );
          }
          throw const FormatException('Respuesta sin texto');
        case 401:
          throw const MetricsAssistantException(
            'Tu sesión no se pudo verificar. Vuelve a iniciar sesión.',
          );
        case 403:
          throw const MetricsAssistantException(
            'Esta cuenta no está autorizada para usar el asistente.',
          );
        case 429:
          throw const MetricsAssistantException(
            'El asistente está ocupado. Espera un momento y vuelve a intentar.',
          );
        case 504:
          throw const MetricsAssistantException(
            'La consulta tardó demasiado. Vuelve a intentar.',
          );
        default:
          throw const MetricsAssistantException(
            'El asistente no está disponible por el momento.',
          );
      }
    } on TimeoutException {
      throw const MetricsAssistantException(
        'La consulta tardó demasiado. Vuelve a intentar.',
      );
    } on http.ClientException {
      throw const MetricsAssistantException(
        'No se pudo conectar al asistente. Verifica tu conexión.',
      );
    } on FirebaseAuthException {
      throw const MetricsAssistantException(
        'No se pudo verificar tu sesión. Comprueba tu conexión.',
      );
    } on FormatException {
      throw const MetricsAssistantException(
        'El asistente devolvió una respuesta no válida.',
      );
    } finally {
      client.close();
    }
  }
}
