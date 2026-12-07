import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/firsty_models.dart';
import '../services/esim_connect_service.dart';

/// Central reactive state manager mirroring Firsty's BLoC/Cubit domain layer
/// (`home`, `onboarding`, `esim_connect`, `plans`, `call`, `support`, `profile`).
class FirstyStore extends ChangeNotifier {
  final EsimConnectService esimService;

  bool _onboardingCompleted = false;
  bool _darkMode = true;
  String _localeCode = 'pt';
  FirstyUserProfile _user = const FirstyUserProfile();
  EsimProfile _esim = const EsimProfile();
  EsimHardwareCompatibility _compatibility = const EsimHardwareCompatibility();
  CountryCoverage _selectedCountry = FirstyCatalog.countries.first;
  FirstyPlanTier _activeTier = FirstyPlanTier.firstyFree;

  bool _dataPaused = false;
  bool _liveActivityRunning = false;
  int _remainingSeconds = 3600; // 60 minutes default for Firsty Free session
  int _paidDaysRemaining = 0;
  double _dataUsedMb = 42.6;
  NetworkDiagnosticResult? _lastDiagnostic;
  Timer? _countdownTimer;

  // VoIP / International Calling state (`app/pages/call`)
  bool _inCall = false;
  bool _callMuted = false;
  bool _callSpeaker = false;
  String _activeCallNumber = '';
  String _activeCallName = '';
  int _activeCallSeconds = 0;
  Timer? _callTimer;

  final List<VoipContact> _contacts = const [
    VoipContact(name: 'Suporte Firsty Global', phoneNumber: '+31 20 808 5500', countryFlag: '🇳🇱'),
    VoipContact(name: 'Hotel Lisboa Centro', phoneNumber: '+351 21 000 1234', countryFlag: '🇵🇹'),
    VoipContact(name: 'Escritório São Paulo', phoneNumber: '+55 11 4000 8899', countryFlag: '🇧🇷'),
    VoipContact(name: 'Airport Transfer NYC', phoneNumber: '+1 212 555 0199', countryFlag: '🇺🇸'),
  ];

  final List<CallRecord> _callHistory = [
    CallRecord(
      id: 'c1',
      contactName: 'Hotel Lisboa Centro',
      phoneNumber: '+351 21 000 1234',
      countryFlag: '🇵🇹',
      durationSeconds: 185,
      costEur: 0.08,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    CallRecord(
      id: 'c2',
      contactName: 'Airport Transfer NYC',
      phoneNumber: '+1 212 555 0199',
      countryFlag: '🇺🇸',
      durationSeconds: 92,
      costEur: 0.04,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  FirstyStore({required this.esimService});

  bool get onboardingCompleted => _onboardingCompleted;
  bool get darkMode => _darkMode;
  String get localeCode => _localeCode;
  FirstyUserProfile get user => _user;
  EsimProfile get esim => _esim;
  EsimHardwareCompatibility get compatibility => _compatibility;
  CountryCoverage get selectedCountry => _selectedCountry;
  FirstyPlanTier get activeTier => _activeTier;
  bool get dataPaused => _dataPaused;
  bool get liveActivityRunning => _liveActivityRunning;
  int get remainingSeconds => _remainingSeconds;
  int get paidDaysRemaining => _paidDaysRemaining;
  double get dataUsedMb => _dataUsedMb;
  NetworkDiagnosticResult? get lastDiagnostic => _lastDiagnostic;

  bool get inCall => _inCall;
  bool get callMuted => _callMuted;
  bool get callSpeaker => _callSpeaker;
  String get activeCallNumber => _activeCallNumber;
  String get activeCallName => _activeCallName;
  int get activeCallSeconds => _activeCallSeconds;
  List<VoipContact> get contacts => List.unmodifiable(_contacts);
  List<CallRecord> get callHistory => List.unmodifiable(_callHistory);

  DataBundleOffer get activeBundle => FirstyCatalog.bundles.firstWhere(
        (b) => b.tier == _activeTier,
        orElse: () => FirstyCatalog.bundles.first,
      );

  Future<void> initialize() async {
    _compatibility = await esimService.checkHardwareCompatibility();
    try {
      final prefs = await SharedPreferences.getInstance();
      _onboardingCompleted = prefs.getBool('firsty_onboarded') ?? false;
      _darkMode = prefs.getBool('firsty_dark_mode') ?? true;
      _localeCode = prefs.getString('firsty_locale') ?? 'pt';
    } catch (_) {}
    _startSessionTicker();
    notifyListeners();
  }

  void _startSessionTicker() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_dataPaused && _remainingSeconds > 0 && _esim.status == EsimInstallStatus.active) {
        _remainingSeconds--;
        notifyListeners();
      }
    });
  }

  Future<void> completeOnboarding() async {
    _onboardingCompleted = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('firsty_onboarded', true);
    } catch (_) {}
    notifyListeners();
  }

  void toggleTheme() {
    _darkMode = !_darkMode;
    notifyListeners();
  }

  void setLocale(String code) {
    _localeCode = code;
    notifyListeners();
  }

  void selectCountry(CountryCoverage country) {
    _selectedCountry = country;
    notifyListeners();
  }

  Future<String> installOrActivateEsim({String? method}) async {
    _esim = _esim.copyWith(status: EsimInstallStatus.provisioning);
    notifyListeners();
    final res = await esimService.installEsim(
      _esim,
      installationMethod: method ?? _compatibility.recommendedMethod,
    );
    _esim = _esim.copyWith(
      status: EsimInstallStatus.active,
      dataRoamingEnabled: true,
    );
    _liveActivityRunning = await esimService.updateLiveActivity(
      tier: activeBundle.title,
      remainingSeconds: _remainingSeconds,
      country: _selectedCountry.name,
    );
    notifyListeners();
    return res;
  }

  void toggleDataRoaming(bool enabled) {
    _esim = _esim.copyWith(dataRoamingEnabled: enabled);
    notifyListeners();
  }

  Future<void> watchRewardedAdForFreeData() async {
    // Adds 60 minutes of Firsty Free data & +10 Firsty Coins after ad completion
    _activeTier = FirstyPlanTier.firstyFree;
    _remainingSeconds = (_remainingSeconds + 3600).clamp(0, 7200);
    _user = _user.copyWith(firstyCoins: _user.firstyCoins + 10);
    if (_esim.status == EsimInstallStatus.notInstalled) {
      _esim = _esim.copyWith(status: EsimInstallStatus.active, dataRoamingEnabled: true);
    }
    _liveActivityRunning = await esimService.updateLiveActivity(
      tier: 'Firsty Free',
      remainingSeconds: _remainingSeconds,
      country: _selectedCountry.name,
    );
    notifyListeners();
  }

  Future<void> activatePaidBundle(DataBundleOffer bundle, {int days = 3}) async {
    _activeTier = bundle.tier;
    if (bundle.billingUnit == '/dia') {
      _paidDaysRemaining += days;
      _remainingSeconds = _paidDaysRemaining * 86400;
    } else if (bundle.billingUnit == '/mês') {
      _paidDaysRemaining = 30;
      _remainingSeconds = 30 * 86400;
    } else {
      _remainingSeconds = 3600;
    }
    _esim = _esim.copyWith(status: EsimInstallStatus.active, dataRoamingEnabled: true);
    _user = _user.copyWith(firstyCoins: _user.firstyCoins + 50);
    _liveActivityRunning = await esimService.updateLiveActivity(
      tier: bundle.title,
      remainingSeconds: _remainingSeconds,
      country: _selectedCountry.name,
    );
    notifyListeners();
  }

  Future<void> togglePauseData() async {
    _dataPaused = !_dataPaused;
    if (_dataPaused) {
      await esimService.endLiveActivity();
      _liveActivityRunning = false;
    } else {
      _liveActivityRunning = await esimService.updateLiveActivity(
        tier: activeBundle.title,
        remainingSeconds: _remainingSeconds,
        country: _selectedCountry.name,
      );
    }
    notifyListeners();
  }

  Future<NetworkDiagnosticResult> runDiagnostics() async {
    _lastDiagnostic = await esimService.runNetworkPing();
    notifyListeners();
    return _lastDiagnostic!;
  }

  // MARK: - VoIP International Calling (`sip.firsty.app` / CallKit UI)

  void startVoipCall(String number, {String? name}) {
    if (number.trim().isEmpty) return;
    _inCall = true;
    _callMuted = false;
    _callSpeaker = false;
    _activeCallNumber = number.trim();
    _activeCallName = name ?? number.trim();
    _activeCallSeconds = 0;
    _callTimer?.cancel();
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _activeCallSeconds++;
      notifyListeners();
    });
    notifyListeners();
  }

  void toggleMute() {
    _callMuted = !_callMuted;
    notifyListeners();
  }

  void toggleSpeaker() {
    _callSpeaker = !_callSpeaker;
    notifyListeners();
  }

  void endVoipCall() {
    if (!_inCall) return;
    _callTimer?.cancel();
    final minutes = (_activeCallSeconds / 60.0).ceil().clamp(1, 999);
    final cost = minutes * _selectedCountry.callRateEurPerMin;
    _user = _user.copyWith(
      callCreditEur: (_user.callCreditEur - cost).clamp(0.0, 9999.0),
    );
    _callHistory.insert(
      0,
      CallRecord(
        id: 'call_${DateTime.now().millisecondsSinceEpoch}',
        contactName: _activeCallName,
        phoneNumber: _activeCallNumber,
        countryFlag: _selectedCountry.flag,
        durationSeconds: _activeCallSeconds,
        costEur: cost,
        timestamp: DateTime.now(),
      ),
    );
    _inCall = false;
    _activeCallSeconds = 0;
    notifyListeners();
  }

  void topUpCallCredit(double amountEur) {
    _user = _user.copyWith(callCreditEur: _user.callCreditEur + amountEur);
    notifyListeners();
  }

  void claimReferralReward() {
    _user = _user.copyWith(firstyCoins: _user.firstyCoins + 100);
    notifyListeners();
  }

  void signIn(String name, String email) {
    _user = _user.copyWith(
      displayName: name.isEmpty ? 'Viajante Firsty' : name,
      email: email.isEmpty ? 'viajante@firsty.app' : email,
      isSignedIn: true,
    );
    notifyListeners();
  }

  void signOut() {
    _user = _user.copyWith(isSignedIn: false);
    notifyListeners();
  }

  String formatRemainingTimer() {
    if (_remainingSeconds >= 86400) {
      final days = _remainingSeconds ~/ 86400;
      final hrs = (_remainingSeconds % 86400) ~/ 3600;
      return '${days}d ${hrs}h';
    }
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _callTimer?.cancel();
    super.dispose();
  }
}
