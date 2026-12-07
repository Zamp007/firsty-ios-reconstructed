import 'package:flutter/material.dart';
import '../../core/models/firsty_models.dart';
import '../../core/state/firsty_store.dart';
import '../../core/theme/firsty_theme.dart';

/// Plans & Data Bundles Store (`data_bundle_prices_v2` + Adyen/Apple Pay checkout flow).
class FirstyPlansPage extends StatefulWidget {
  final FirstyStore store;

  const FirstyPlansPage({super.key, required this.store});

  @override
  State<FirstyPlansPage> createState() => _FirstyPlansPageState();
}

class _FirstyPlansPageState extends State<FirstyPlansPage> {
  int _selectedDays = 5;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final country = widget.store.selectedCountry;
        return Scaffold(
          appBar: AppBar(title: const Text('Planos & Pacotes de Dados')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${country.flag} Destino selecionado: ${country.name}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text('Duração para planos diários: $_selectedDays dia(s)'),
                          Expanded(
                            child: Slider(
                              value: _selectedDays.toDouble(),
                              min: 1,
                              max: 30,
                              divisions: 29,
                              onChanged: (v) =>
                                  setState(() => _selectedDays = v.round()),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...FirstyCatalog.bundles.map((bundle) {
                final isActive = widget.store.activeTier == bundle.tier;
                final totalEur = bundle.billingUnit == '/dia'
                    ? bundle.priceEur * _selectedDays
                    : bundle.priceEur;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                bundle.title,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (bundle.isPopular)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: FirstyTheme.brandCoral
                                      .withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text('POPULAR',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: FirstyTheme.brandCoral,
                                        fontWeight: FontWeight.w700)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(bundle.subtitle,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white70)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              bundle.priceEur == 0
                                  ? 'Grátis'
                                  : '€${bundle.priceEur.toStringAsFixed(2)}${bundle.billingUnit}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: FirstyTheme.brandCoral,
                              ),
                            ),
                            if (bundle.billingUnit == '/dia') ...[
                              const SizedBox(width: 10),
                              Text(
                                'Total $_selectedDays dias: €${totalEur.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.white70),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...bundle.features.map((f) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle,
                                      size: 16, color: FirstyTheme.successGreen),
                                  const SizedBox(width: 8),
                                  Expanded(
                                      child: Text(f,
                                          style: const TextStyle(fontSize: 12))),
                                ],
                              ),
                            )),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () =>
                                _openCheckoutSheet(context, bundle, totalEur),
                            child: Text(isActive
                                ? 'Plano Atual • Renovar / Adicionar'
                                : 'Escolher ${bundle.title}'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _openCheckoutSheet(
      BuildContext context, DataBundleOffer bundle, double totalEur) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resumo do Pedido — ${bundle.title}',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Velocidade: ${bundle.speedLabel}'),
            Text('Hotspot: ${bundle.hotspotEnabled ? "Incluído" : "Não incluído"}'),
            Text(
              'Total: ${totalEur == 0 ? "Grátis" : "€${totalEur.toStringAsFixed(2)}"}',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: FirstyTheme.brandCoral),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await widget.store
                      .activatePaidBundle(bundle, days: _selectedDays);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '${bundle.title} ativado com sucesso no seu eSIM Firsty!'),
                    ),
                  );
                },
                icon: const Icon(Icons.apple),
                label: Text(totalEur == 0
                    ? 'Ativar Firsty Free'
                    : 'Pagar com Apple Pay / Cartão (Adyen)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
