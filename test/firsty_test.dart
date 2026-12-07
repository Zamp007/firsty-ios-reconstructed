import 'package:flutter_test/flutter_test.dart';
import 'package:bamboo_connected/core/models/firsty_models.dart';
import 'package:bamboo_connected/core/services/esim_connect_service.dart';
import 'package:bamboo_connected/core/state/firsty_store.dart';

void main() {
  group('Firsty Models & eSIM LPA Formatting', () {
    test('generates valid LPA activation code and exposes all 6 bundle tiers', () {
      const profile = EsimProfile();
      expect(profile.lpaActivationCode,
          equals('LPA:1\$smdp.firsty.app\$FIRSTY-GLOBAL-ESIM-01'));
      expect(FirstyCatalog.bundles.length, equals(6));
      expect(FirstyCatalog.supportedLocales.length, equals(12));
    });
  });

  group('FirstyStore State Transitions', () {
    test('rewarded ad extends Firsty Free timer and credits Firsty Coins', () async {
      final store = FirstyStore(esimService: EsimConnectService());
      final initialCoins = store.user.firstyCoins;
      final initialSecs = store.remainingSeconds;

      await store.watchRewardedAdForFreeData();

      expect(store.activeTier, equals(FirstyPlanTier.firstyFree));
      expect(store.remainingSeconds, greaterThanOrEqualTo(initialSecs));
      expect(store.user.firstyCoins, equals(initialCoins + 10));
      store.dispose();
    });

    test('activating Comfort+ updates active tier and paid days remaining', () async {
      final store = FirstyStore(esimService: EsimConnectService());
      final comfort = FirstyCatalog.bundles
          .firstWhere((b) => b.tier == FirstyPlanTier.comfortPlus);

      await store.activatePaidBundle(comfort, days: 7);

      expect(store.activeTier, equals(FirstyPlanTier.comfortPlus));
      expect(store.paidDaysRemaining, equals(7));
      expect(store.esim.status, equals(EsimInstallStatus.active));
      store.dispose();
    });

    test('VoIP call records history and deducts call credit', () {
      final store = FirstyStore(esimService: EsimConnectService());
      final initialCredit = store.user.callCreditEur;
      final initialHistory = store.callHistory.length;

      store.startVoipCall('+351 21 000 1234', name: 'Hotel Lisboa');
      expect(store.inCall, isTrue);
      store.endVoipCall();

      expect(store.inCall, isFalse);
      expect(store.callHistory.length, equals(initialHistory + 1));
      expect(store.user.callCreditEur, lessThan(initialCredit));
      store.dispose();
    });
  });
}
