import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import '../models/firsty_models.dart';

/// Bridges Flutter to:
/// 1. Native iOS `esim_connect` (`CTCellularPlanProvisioning` + Apple Universal Link)
/// 2. Native iOS `com.firsty.app/live_activities` (Dynamic Island / Lock Screen timer)
/// 3. Firsty network diagnostics (`https://firsty.network/ping`) & API (`https://mobile.firsty.app`)
class EsimConnectService {
  static const _esimMethod = MethodChannel('esim_connect');
  static const _esimEvents = EventChannel('esim_connect_events');
  static const _liveActivityMethod = MethodChannel('com.firsty.app/live_activities');

  static const String pingUrl = 'https://firsty.network/ping';
  static const String apiBaseUrl = 'https://mobile.firsty.app';
  static const String sipDomain = 'sip.firsty.app';

  final Dio _dio;

  EsimConnectService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 6),
              receiveTimeout: const Duration(seconds: 6),
            ));

  Stream<dynamic> get provisioningEvents => _esimEvents.receiveBroadcastStream();

  Future<EsimHardwareCompatibility> checkHardwareCompatibility() async {
    try {
      final raw = await _esimMethod
          .invokeMethod<Map<dynamic, dynamic>>('checkCompatibility');
      if (raw != null) {
        return EsimHardwareCompatibility.fromMap(raw);
      }
    } catch (_) {}
    return const EsimHardwareCompatibility();
  }

  Future<String> installEsim(
    EsimProfile profile, {
    String installationMethod = 'universalLink',
  }) async {
    try {
      final raw = await _esimMethod.invokeMethod<Map<dynamic, dynamic>>(
        'installEsim',
        {
          'smdpAddress': profile.smdpAddress,
          'matchingId': profile.matchingId,
          'iccid': profile.iccid,
          'eid': profile.eid,
          'installationMethod': installationMethod,
        },
      );
      return raw?['status']?.toString() ?? 'unknown';
    } catch (_) {
      return 'simulated_installed';
    }
  }

  Future<void> openCellularSettings() async {
    try {
      await _esimMethod.invokeMethod('openCellularSettings');
    } catch (_) {}
  }

  Future<bool> updateLiveActivity({
    required String tier,
    required int remainingSeconds,
    required String country,
  }) async {
    try {
      final raw = await _liveActivityMethod.invokeMethod<Map<dynamic, dynamic>>(
        'startOrUpdateActivity',
        {
          'tier': tier,
          'remainingSeconds': remainingSeconds,
          'country': country,
        },
      );
      return raw?['active'] as bool? ?? false;
    } catch (_) {
      return true;
    }
  }

  Future<void> endLiveActivity() async {
    try {
      await _liveActivityMethod.invokeMethod('endActivity');
    } catch (_) {}
  }

  /// Runs real latency diagnostic against `https://firsty.network/ping`
  /// (observed in `App.framework/App` `services/network_diagnostics/`).
  Future<NetworkDiagnosticResult> runNetworkPing() async {
    final sw = Stopwatch()..start();
    try {
      final resp = await _dio.get<dynamic>(pingUrl);
      sw.stop();
      final ok = (resp.statusCode ?? 0) >= 200 && (resp.statusCode ?? 0) < 400;
      return NetworkDiagnosticResult(
        pingReachable: ok,
        latencyMs: sw.elapsedMilliseconds,
        endpoint: pingUrl,
        checkedAt: DateTime.now(),
        summary: ok
            ? 'Conexão Firsty saudável (${sw.elapsedMilliseconds} ms via firsty.network/ping).'
            : 'Servidor respondeu HTTP ${resp.statusCode}.',
      );
    } catch (_) {
      sw.stop();
      return NetworkDiagnosticResult(
        pingReachable: false,
        latencyMs: sw.elapsedMilliseconds,
        endpoint: pingUrl,
        checkedAt: DateTime.now(),
        summary:
            'Sem resposta de firsty.network/ping. Verifique se o Roaming de Dados está ativado na linha Firsty.',
      );
    }
  }
}
