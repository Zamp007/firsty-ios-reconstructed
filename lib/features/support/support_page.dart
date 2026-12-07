import 'package:flutter/material.dart';
import '../../core/state/firsty_store.dart';
import '../../core/theme/firsty_theme.dart';

/// Support & Network Troubleshooting (`app/pages/support` + `app/pages/network_troubleshooting`)
/// with live `firsty.network/ping` check and authentic troubleshooting screen assets (1.png to 5.png).
class FirstySupportPage extends StatefulWidget {
  final FirstyStore store;

  const FirstySupportPage({super.key, required this.store});

  @override
  State<FirstySupportPage> createState() => _FirstySupportPageState();
}

class _FirstySupportPageState extends State<FirstySupportPage> {
  bool _checking = false;

  Future<void> _runPing() async {
    setState(() => _checking = true);
    await widget.store.runDiagnostics();
    if (mounted) setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final diag = widget.store.lastDiagnostic;
        return Scaffold(
          appBar: AppBar(title: const Text('Suporte & Diagnóstico de Rede')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Diagnóstico Automático Firsty (firsty.network/ping)',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      if (diag != null)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            diag.pingReachable
                                ? Icons.check_circle
                                : Icons.error_outline,
                            color: diag.pingReachable
                                ? FirstyTheme.successGreen
                                : FirstyTheme.coinGold,
                          ),
                          title: Text(diag.summary,
                              style: const TextStyle(fontSize: 13)),
                        )
                      else
                        const Text(
                          'Execute o teste para verificar conectividade e latência na rede global Firsty.',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: _checking ? null : _runPing,
                            icon: _checking
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.network_ping),
                            label: const Text('Testar Conexão'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                widget.store.esimService.openCellularSettings(),
                            icon: const Icon(Icons.settings_cell),
                            label: const Text('Ajustes Celular iOS'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Guia Visual de Correção de eSIM no iOS',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 5,
                  itemBuilder: (_, idx) {
                    final step = idx + 1;
                    return Container(
                      width: 170,
                      margin: const EdgeInsets.only(right: 10),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            Expanded(
                              child: Image.asset(
                                'assets/troubleshooting/screens/$step.png',
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.image_outlined),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(6),
                              child: Text('Passo $step',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Perguntas Frequentes & Chat 24/7',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Card(
                child: Column(
                  children: [
                    ExpansionTile(
                      title: Text('Meu eSIM instalou mas está sem internet'),
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                          child: Text(
                            '1. Abra Ajustes → Celular → Dados Celulares e selecione a linha Firsty.\n'
                            '2. Entre na linha Firsty e ative "Roaming de Dados".\n'
                            '3. Ative e desative o Modo Avião por 10 segundos.',
                            style: TextStyle(fontSize: 12, color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                    ExpansionTile(
                      title: Text('Preciso trocar de eSIM ao mudar de país?'),
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                          child: Text(
                            'Não! O Firsty usa um único eSIM global (MCC 206 / MNC 01) que se reconecta automaticamente às operadoras parceiras em mais de 160 países.',
                            style: TextStyle(fontSize: 12, color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
