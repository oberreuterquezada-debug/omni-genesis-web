// =============================================================================
// OMNI-GÉNESIS 37 — Puente de Red / Zero-Trust HTTP Client
//
// Cliente HTTP hacia el backend GCP Cloud Run del Arquitecto.
// Sella cada request con la llave de seguridad X-Omni-Key (Zero-Trust).
// Timeouts médicos (no esperamos eternamente ante una crisis metabólica).
// =============================================================================
//
//   Endpoint : POST /api/v1/biometria/ingesta
//   Host     : api-omnigenesis-app-991542780202.us-central1.run.app
//   Headers  : Content-Type: application/json
//              X-Omni-Key : OMNI-GENESIS-PROTOCOL-2026-ALPHA
//
// =============================================================================

import 'dart:developer' as dev;

import 'package:dio/dio.dart';

import '../models/biometric_ingestion_request.dart';
import '../models/rescue_ticket_response.dart';

/// Excepción tipada de la capa data (traducida a Failure por el repositorio).
class OmniApiException implements Exception {
  const OmniApiException({required this.message, this.statusCode, this.raw});

  final String message;
  final int? statusCode;
  final dynamic raw;

  @override
  String toString() => 'OmniApiException($statusCode): $message';
}

class OmniGenesisApiService {
  OmniGenesisApiService({Dio? dio}) : _dio = dio ?? _buildDefaultClient();

  final Dio _dio;

  // -------- Coordenadas militares del backend ---------------------------
  static const String _baseUrl =
      'https://api-omnigenesis-app-991542780202.us-central1.run.app';
  static const String _ingestPath = '/api/v1/biometria/ingesta';
  static const String _omniKey = 'OMNI-GENESIS-PROTOCOL-2026-ALPHA';

  // ----------------------------------------------------------------------

  static Dio _buildDefaultClient() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 8),
        sendTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 15),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-Omni-Key': _omniKey,
          'User-Agent': 'OmniGenesis37-Flutter/1.0 (+INAPI-2026-01041)',
        },
        // Acepta 2xx y deja 4xx/5xx para manejarlos explícitamente.
        validateStatus: (code) => code != null && code < 500,
      ),
    );

    // Interceptor de bitácora — sin loguear secretos.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          dev.log(
            '[OMNI-BRIDGE] ▶ ${o.method} ${o.uri}',
            name: 'OmniGenesisApiService',
          );
          h.next(o);
        },
        onResponse: (r, h) {
          dev.log(
            '[OMNI-BRIDGE] ◀ ${r.statusCode} ${r.requestOptions.path}',
            name: 'OmniGenesisApiService',
          );
          h.next(r);
        },
        onError: (e, h) {
          dev.log(
            '[OMNI-BRIDGE] ✖ ${e.type} · ${e.message}',
            name: 'OmniGenesisApiService',
            error: e,
          );
          h.next(e);
        },
      ),
    );

    return dio;
  }

  /// Dispara el payload biométrico al Cerebro Gemini.
  /// Retorna el ticket de rescate con la justificación médica.
  Future<RescueTicketResponse> ingestBiometry(
    BiometricIngestionRequest request,
  ) async {
    final payload = request.toJson();
    dev.log('[OMNI-BRIDGE] → payload: $payload', name: 'OmniGenesisApiService');

    try {
      final Response<dynamic> response = await _dio.post(
        _ingestPath,
        data: payload,
      );

      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw OmniApiException(
          message:
              _extractErrorMessage(response.data) ??
              'El backend respondió con estado $status.',
          statusCode: status,
          raw: response.data,
        );
      }

      final body = _coerceMap(response.data);
      final ticket = RescueTicketResponse.fromJson(body);

      dev.log(
        '[OMNI-BRIDGE] ✓ Ticket Rational recibido: ${ticket.ticketRational}\n'
        '   Justificación: ${ticket.justificacionMedica}',
        name: 'OmniGenesisApiService',
      );

      return ticket;
    } on DioException catch (e) {
      throw OmniApiException(
        message: _humanizeDioError(e),
        statusCode: e.response?.statusCode,
        raw: e.response?.data,
      );
    } catch (e) {
      if (e is OmniApiException) rethrow;
      throw OmniApiException(message: 'Fallo inesperado: $e');
    }
  }

  // -------- helpers -----------------------------------------------------

  Map<String, dynamic> _coerceMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return {'raw_body': data};
  }

  String? _extractErrorMessage(dynamic data) {
    if (data is Map) {
      for (final k in ['error', 'message', 'detail', 'mensaje']) {
        final v = data[k];
        if (v is String && v.trim().isNotEmpty) return v;
      }
    }
    return null;
  }

  String _humanizeDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Timeout con la bóveda WORM · revise conectividad.';
      case DioExceptionType.badResponse:
        return 'Backend rechazó la ingesta (${e.response?.statusCode}).';
      case DioExceptionType.connectionError:
        return 'Sin ruta al gateway Cloud Run.';
      case DioExceptionType.badCertificate:
        return 'Certificado TLS inválido · Zero-Trust abortado.';
      case DioExceptionType.cancel:
        return 'Operación cancelada.';
      case DioExceptionType.unknown:
        return e.message ?? 'Fallo de red desconocido.';
    }
  }
}
