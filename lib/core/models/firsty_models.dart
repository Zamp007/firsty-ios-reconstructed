import 'package:flutter/foundation.dart';

enum FirstyPlanTier {
  firstyFree,
  comfortPlus,
  firstClass,
  monthly15Gb,
  monthly100Gb,
  worldMonthly,
}

enum EsimInstallStatus {
  notInstalled,
  provisioning,
  installed,
  active,
  upgradeRequired,
}

@immutable
class DataBundleOffer {
  final String id;
  final FirstyPlanTier tier;
  final String title;
  final String subtitle;
  final String speedLabel;
  final double priceEur;
  final String billingUnit; // 'Grátis (Anúncio)' | '/dia' | '/mês'
  final bool hotspotEnabled;
  final bool isPopular;
  final List<String> features;

  const DataBundleOffer({
    required this.id,
    required this.tier,
    required this.title,
    required this.subtitle,
    required this.speedLabel,
    required this.priceEur,
    required this.billingUnit,
    required this.hotspotEnabled,
    this.isPopular = false,
    required this.features,
  });
}

@immutable
class CountryCoverage {
  final String isoCode;
  final String flag;
  final String name;
  final String dialCode;
  final String region;
  final String carrierPartner;
  final String networkTech;
  final double callRateEurPerMin;

  const CountryCoverage({
    required this.isoCode,
    required this.flag,
    required this.name,
    required this.dialCode,
    required this.region,
    required this.carrierPartner,
    this.networkTech = '5G / LTE',
    this.callRateEurPerMin = 0.04,
  });
}

@immutable
class EsimProfile {
  final String iccid;
  final String eid;
  final String smdpAddress;
  final String matchingId;
  final String mccMnc;
  final EsimInstallStatus status;
  final bool dataRoamingEnabled;
  final bool isPrimaryDataLine;

  const EsimProfile({
    this.iccid = '8932060100008491027F',
    this.eid = '89049032005008882600012345678901',
    this.smdpAddress = 'smdp.firsty.app',
    this.matchingId = 'FIRSTY-GLOBAL-ESIM-01',
    this.mccMnc = '206-01 (Proximus Global)',
    this.status = EsimInstallStatus.notInstalled,
    this.dataRoamingEnabled = false,
    this.isPrimaryDataLine = true,
  });

  String get lpaActivationCode => 'LPA:1\$$smdpAddress\$$matchingId';

  EsimProfile copyWith({
    EsimInstallStatus? status,
    bool? dataRoamingEnabled,
    bool? isPrimaryDataLine,
  }) {
    return EsimProfile(
      iccid: iccid,
      eid: eid,
      smdpAddress: smdpAddress,
      matchingId: matchingId,
      mccMnc: mccMnc,
      status: status ?? this.status,
      dataRoamingEnabled: dataRoamingEnabled ?? this.dataRoamingEnabled,
      isPrimaryDataLine: isPrimaryDataLine ?? this.isPrimaryDataLine,
    );
  }
}

@immutable
class EsimHardwareCompatibility {
  final bool supported;
  final bool supportsCellularPlan;
  final bool supportsUniversalLink;
  final String modelIdentifier;
  final String osVersion;
  final String recommendedMethod;

  const EsimHardwareCompatibility({
    this.supported = true,
    this.supportsCellularPlan = true,
    this.supportsUniversalLink = true,
    this.modelIdentifier = 'iPhone17,1',
    this.osVersion = '27.2',
    this.recommendedMethod = 'universalLink',
  });

  factory EsimHardwareCompatibility.fromMap(Map<dynamic, dynamic> map) {
    return EsimHardwareCompatibility(
      supported: map['supported'] as bool? ?? true,
      supportsCellularPlan: map['supportsCellularPlan'] as bool? ?? true,
      supportsUniversalLink: map['supportsUniversalLink'] as bool? ?? true,
      modelIdentifier: map['modelIdentifier']?.toString() ?? 'iPhone',
      osVersion: map['osVersion']?.toString() ?? '27.2',
      recommendedMethod: map['recommendedMethod']?.toString() ?? 'universalLink',
    );
  }
}

@immutable
class CallRecord {
  final String id;
  final String contactName;
  final String phoneNumber;
  final String countryFlag;
  final int durationSeconds;
  final double costEur;
  final DateTime timestamp;
  final bool outgoing;

  const CallRecord({
    required this.id,
    required this.contactName,
    required this.phoneNumber,
    required this.countryFlag,
    required this.durationSeconds,
    required this.costEur,
    required this.timestamp,
    this.outgoing = true,
  });
}

@immutable
class VoipContact {
  final String name;
  final String phoneNumber;
  final String countryFlag;

  const VoipContact({
    required this.name,
    required this.phoneNumber,
    required this.countryFlag,
  });
}

@immutable
class NetworkDiagnosticResult {
  final bool pingReachable;
  final int latencyMs;
  final String endpoint;
  final DateTime checkedAt;
  final String summary;

  const NetworkDiagnosticResult({
    required this.pingReachable,
    required this.latencyMs,
    required this.endpoint,
    required this.checkedAt,
    required this.summary,
  });
}

@immutable
class FirstyUserProfile {
  final String displayName;
  final String email;
  final String phoneNumber;
  final int firstyCoins;
  final double callCreditEur;
  final String referralCode;
  final bool isSignedIn;

  const FirstyUserProfile({
    this.displayName = 'Viajante Firsty',
    this.email = 'viajante@firsty.app',
    this.phoneNumber = '+55 11 99999-0000',
    this.firstyCoins = 120,
    this.callCreditEur = 5.00,
    this.referralCode = 'FIRSTY-GLOBAL-27',
    this.isSignedIn = false,
  });

  FirstyUserProfile copyWith({
    String? displayName,
    String? email,
    String? phoneNumber,
    int? firstyCoins,
    double? callCreditEur,
    bool? isSignedIn,
  }) {
    return FirstyUserProfile(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      firstyCoins: firstyCoins ?? this.firstyCoins,
      callCreditEur: callCreditEur ?? this.callCreditEur,
      referralCode: referralCode,
      isSignedIn: isSignedIn ?? this.isSignedIn,
    );
  }
}

class FirstyCatalog {
  static const List<DataBundleOffer> bundles = [
    DataBundleOffer(
      id: 'firsty_free',
      tier: FirstyPlanTier.firstyFree,
      title: 'Firsty Free',
      subtitle: 'Mensagens, mapas e Uber grátis assistindo anúncios curtos',
      speedLabel: 'Velocidade Essencial (300 Kbps)',
      priceEur: 0.0,
      billingUnit: 'Grátis',
      hotspotEnabled: false,
      features: [
        'WhatsApp, iMessage, e-mail e Uber em 160+ países',
        '+60 minutos de dados móveis por anúncio assistido',
        '1 único eSIM global para sempre',
      ],
    ),
    DataBundleOffer(
      id: 'comfort_plus',
      tier: FirstyPlanTier.comfortPlus,
      title: 'Comfort+',
      subtitle: 'Navegação rápida, redes sociais e músicas sem anúncios',
      speedLabel: 'Alta Velocidade (até 5 Mbps)',
      priceEur: 1.0,
      billingUnit: '/dia',
      hotspotEnabled: false,
      isPopular: true,
      features: [
        'Sem anúncios • Ativação instantânea',
        'Ideal para Instagram, Google Maps, Spotify e navegação',
        'Pause os dias não utilizados entre viagens',
      ],
    ),
    DataBundleOffer(
      id: 'first_class',
      tier: FirstyPlanTier.firstClass,
      title: 'First Class',
      subtitle: 'Velocidade máxima 5G, streaming HD e Hotspot liberado',
      speedLabel: 'Velocidade Máxima 5G / LTE',
      priceEur: 2.0,
      billingUnit: '/dia',
      hotspotEnabled: true,
      features: [
        'Hotspot / Compartilhamento de internet liberado',
        'Streaming de vídeo HD e chamadas de vídeo sem travar',
        'Suporte prioritário 24/7 no app',
      ],
    ),
    DataBundleOffer(
      id: 'monthly_15gb',
      tier: FirstyPlanTier.monthly15Gb,
      title: 'Firsty Mensal 15 GB',
      subtitle: 'Plano mensal de alta velocidade com renovação flexível',
      speedLabel: '5G / LTE • 15 GB',
      priceEur: 19.50,
      billingUnit: '/mês',
      hotspotEnabled: true,
      features: [
        '15 GB de dados em alta velocidade + Hotspot',
        'Cobertura multi-região sem trocar de eSIM',
      ],
    ),
    DataBundleOffer(
      id: 'monthly_100gb',
      tier: FirstyPlanTier.monthly100Gb,
      title: 'Firsty Mensal 100 GB',
      subtitle: 'Para trabalho remoto, nômades digitais e uso intenso',
      speedLabel: '5G / LTE • 100 GB',
      priceEur: 49.00,
      billingUnit: '/mês',
      hotspotEnabled: true,
      features: [
        '100 GB mensais em velocidade máxima + Hotspot ilimitado',
        'Prioridade na rede parceira local',
      ],
    ),
    DataBundleOffer(
      id: 'world_monthly',
      tier: FirstyPlanTier.worldMonthly,
      title: 'Firsty World',
      subtitle: 'Cobertura global contínua em mais de 160 países',
      speedLabel: '5G Global • Sem Fronteiras',
      priceEur: 59.00,
      billingUnit: '/mês',
      hotspotEnabled: true,
      features: [
        'Acesso automático ao pousar em 160+ destinos',
        'Inclui €5 de crédito mensal para chamadas internacionais',
      ],
    ),
  ];

  static const List<CountryCoverage> countries = [
    CountryCoverage(isoCode: 'BR', flag: '🇧🇷', name: 'Brasil', dialCode: '+55', region: 'América do Sul', carrierPartner: 'Vivo / Claro', callRateEurPerMin: 0.03),
    CountryCoverage(isoCode: 'US', flag: '🇺🇸', name: 'Estados Unidos', dialCode: '+1', region: 'América do Norte', carrierPartner: 'AT&T / T-Mobile', callRateEurPerMin: 0.02),
    CountryCoverage(isoCode: 'PT', flag: '🇵🇹', name: 'Portugal', dialCode: '+351', region: 'Europa', carrierPartner: 'MEO / Vodafone', callRateEurPerMin: 0.02),
    CountryCoverage(isoCode: 'ES', flag: '🇪🇸', name: 'Espanha', dialCode: '+34', region: 'Europa', carrierPartner: 'Movistar / Orange', callRateEurPerMin: 0.02),
    CountryCoverage(isoCode: 'FR', flag: '🇫🇷', name: 'França', dialCode: '+33', region: 'Europa', carrierPartner: 'Orange / SFR', callRateEurPerMin: 0.02),
    CountryCoverage(isoCode: 'GB', flag: '🇬🇧', name: 'Reino Unido', dialCode: '+44', region: 'Europa', carrierPartner: 'EE / Vodafone', callRateEurPerMin: 0.02),
    CountryCoverage(isoCode: 'DE', flag: '🇩🇪', name: 'Alemanha', dialCode: '+49', region: 'Europa', carrierPartner: 'Telekom / O2', callRateEurPerMin: 0.02),
    CountryCoverage(isoCode: 'NL', flag: '🇳🇱', name: 'Países Baixos', dialCode: '+31', region: 'Europa', carrierPartner: 'KPN / Odido', callRateEurPerMin: 0.02),
    CountryCoverage(isoCode: 'BE', flag: '🇧🇪', name: 'Bélgica', dialCode: '+32', region: 'Europa', carrierPartner: 'Proximus (MCC 206-01)', callRateEurPerMin: 0.02),
    CountryCoverage(isoCode: 'IT', flag: '🇮🇹', name: 'Itália', dialCode: '+39', region: 'Europa', carrierPartner: 'TIM / Vodafone', callRateEurPerMin: 0.02),
    CountryCoverage(isoCode: 'JP', flag: '🇯🇵', name: 'Japão', dialCode: '+81', region: 'Ásia', carrierPartner: 'NTT Docomo / SoftBank', callRateEurPerMin: 0.04),
    CountryCoverage(isoCode: 'AE', flag: '🇦🇪', name: 'Emirados Árabes', dialCode: '+971', region: 'Oriente Médio', carrierPartner: 'Etisalat / du', callRateEurPerMin: 0.08),
    CountryCoverage(isoCode: 'AR', flag: '🇦🇷', name: 'Argentina', dialCode: '+54', region: 'América do Sul', carrierPartner: 'Claro / Personal', callRateEurPerMin: 0.04),
    CountryCoverage(isoCode: 'CL', flag: '🇨🇱', name: 'Chile', dialCode: '+56', region: 'América do Sul', carrierPartner: 'Entel / Movistar', callRateEurPerMin: 0.04),
    CountryCoverage(isoCode: 'MX', flag: '🇲🇽', name: 'México', dialCode: '+52', region: 'América do Norte', carrierPartner: 'Telcel / AT&T', callRateEurPerMin: 0.03),
    CountryCoverage(isoCode: 'CA', flag: '🇨🇦', name: 'Canadá', dialCode: '+1', region: 'América do Norte', carrierPartner: 'Rogers / Bell', callRateEurPerMin: 0.02),
  ];

  static const List<String> supportedLocales = [
    'pt', 'en', 'es', 'fr', 'de', 'it', 'nl', 'ru', 'tr', 'pl', 'ja', 'zh',
  ];
}
