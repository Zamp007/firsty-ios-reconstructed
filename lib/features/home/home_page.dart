import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/models/firsty_models.dart';
import '../../core/state/firsty_store.dart';
import '../../core/theme/firsty_theme.dart';

/// Main Firsty Home Screen (`app/pages/home`) featuring:
/// - Active country & partner roaming carrier pill
/// - Live connection gauge & timer (Firsty Free / Comfort+ / First Class / Monthly)
/// - Rewarded Ad flow (+60 min free mobile data + Firsty Coins)
/// - One-Tap eSIM installation (`esim_connect`) & Live Activity Dynamic Island toggle
class FirstyHomePage extends StatelessWidget {
  final FirstyStore store;
  final ValueChanged<int> onSwitchTab;

  const FirstyHomePage({
    super.key,
    required this.store,
    required this.onSwitchTab,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final country = store.selectedCountry;
        final bundle = store.activeBundle;
        final esimActive = store.esim.status == EsimInstallStatus.active;
        final isFree = store.activeTier == FirstyPlanTier.firstyFree;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                SvgPicture.asset(
                  'assets/logos/firsty-logo-white.svg',
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : FirstyTheme.deepNavy,
                    BlendMode.srcIn,
                  ),
                ),
                const Spacer(),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onSwitchTab(4),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: FirstyTheme.coinGold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: FirstyTheme.coinGold.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/credits/firsty_coin.png',
                          width: 18,
                          height: 18,
                          errorBuilder: (_, __, ___) => const Icon(
                              Icons.monetization_on,
                              size: 16,
                              color: FirstyTheme.coinGold),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${store.user.firstyCoins} Coins',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: FirstyTheme.coinGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Destination / Active Roaming Country Pill
              Card(
                child: ListTile(
                  leading: Text(country.flag, style: const TextStyle(fontSize: 28)),
                  title: Text(country.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    'Rede: ${country.carrierPartner} • ${country.networkTech}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.keyboard_arrow_down),
                  onTap: () => _showCountryPicker(context),
                ),
              ),
              const SizedBox(height: 14),

              // Main Connection Status & Timer Gauge Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: !esimActive
                                  ? FirstyTheme.coinGold
                                  : store.dataPaused
                                      ? Colors.grey
                                      : FirstyTheme.successGreen,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            !esimActive
                                ? 'eSIM Pronto para Ativação'
                                : store.dataPaused
                                    ? 'Dados Pausados'
                                    : '${bundle.title} • Conectado',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Circular Gauge
                      Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              (isFree
                                      ? FirstyTheme.brandCoral
                                      : FirstyTheme.brandBlue)
                                  .withValues(alpha: 0.28),
                              Colors.transparent,
                            ],
                          ),
                          border: Border.all(
                            color: isFree
                                ? FirstyTheme.brandCoral
                                : FirstyTheme.brandBlue,
                            width: 4,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              store.formatRemainingTimer(),
                              style: const TextStyle(
                                fontFamily: 'Avantt',
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bundle.speedLabel,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white70),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Usado: ${store.dataUsedMb.toStringAsFixed(1)} MB',
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (store.liveActivityRunning)
                        Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: FirstyTheme.brandBlue.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.bolt,
                                  size: 14, color: FirstyTheme.brandBlue),
                              SizedBox(width: 6),
                              Text(
                                'Dynamic Island / Live Activity ativa',
                                style: TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      // Primary Action Pills
                      if (!esimActive)
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () async {
                              final status =
                                  await store.installOrActivateEsim();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Provisionamento eSIM iniciado ($status). Ative o Roaming de Dados nos Ajustes.'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.sim_card_download),
                            label: const Text('Instalar e Ativar eSIM Global'),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _showRewardedAdModal(context),
                              icon: const Icon(Icons.play_circle_fill),
                              label: const Text('Assistir Anúncio (+60m)'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => store.togglePauseData(),
                              icon: Icon(store.dataPaused
                                  ? Icons.play_arrow
                                  : Icons.pause),
                              label: Text(
                                  store.dataPaused ? 'Retomar' : 'Pausar Dados'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => onSwitchTab(1),
                              icon: const Icon(Icons.rocket_launch),
                              label: const Text('Upgrade 5G'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Quick Actions Grid
              Row(
                children: [
                  Expanded(
                    child: _quickCard(
                      icon: Icons.phone_in_talk,
                      color: FirstyTheme.successGreen,
                      title: 'Ligar no Exterior',
                      subtitle:
                          '€${store.user.callCreditEur.toStringAsFixed(2)} em crédito',
                      onTap: () => onSwitchTab(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _quickCard(
                      icon: Icons.network_check,
                      color: FirstyTheme.brandBlue,
                      title: 'Diagnóstico',
                      subtitle: store.lastDiagnostic == null
                          ? 'Testar firsty.network'
                          : '${store.lastDiagnostic!.latencyMs} ms',
                      onTap: () => onSwitchTab(3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Partner Perks Banner (Uber / Grab observed in assets/partners)
              Card(
                child: ListTile(
                  leading: Image.asset(
                    'assets/partners/uber_lil_car.png',
                    width: 44,
                    height: 44,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.local_taxi, size: 32),
                  ),
                  title: const Text('Uber & Apps Essenciais Sempre Grátis',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: const Text(
                    'Mesmo sem plano pago, peça corridas e envie mensagens no aeroporto com o Firsty Free.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _quickCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 10),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.white60)),
            ],
          ),
        ),
      ),
    );
  }

  void _showCountryPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        builder: (_, scroll) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Selecionar País de Destino (160+ países)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            Expanded(
              child: ListView.builder(
                controller: scroll,
                itemCount: FirstyCatalog.countries.length,
                itemBuilder: (_, idx) {
                  final c = FirstyCatalog.countries[idx];
                  return ListTile(
                    leading: Text(c.flag, style: const TextStyle(fontSize: 24)),
                    title: Text(c.name),
                    subtitle: Text('${c.carrierPartner} • ${c.networkTech}'),
                    trailing: Text(c.dialCode),
                    onTap: () {
                      store.selectCountry(c);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRewardedAdModal(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Firsty Free — Ganhar +60 minutos'),
        content: const Text(
          'Assista a um anúncio curto para adicionar +60 minutos de dados móveis gratuitos e ganhar +10 Firsty Coins.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await store.watchRewardedAdForFreeData();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('+60 minutos de Firsty Free e +10 Firsty Coins adicionados!'),
                ),
              );
            },
            child: const Text('Concluir Anúncio (+60m)'),
          ),
        ],
      ),
    );
  }
}
