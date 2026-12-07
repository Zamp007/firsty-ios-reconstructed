import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/firsty_models.dart';
import '../../core/state/firsty_store.dart';
import '../../core/theme/firsty_theme.dart';

/// Profile, eSIM Provisioning Manager, Referral Program & 12-Language Settings (`app/pages/profile`).
class FirstyProfilePage extends StatelessWidget {
  final FirstyStore store;

  const FirstyProfilePage({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final user = store.user;
        final esim = store.esim;

        return Scaffold(
          appBar: AppBar(title: const Text('Perfil & Gerenciador eSIM')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // User Card
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: FirstyTheme.brandCoral,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(user.displayName,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${user.email} • ${user.firstyCoins} Firsty Coins'),
                  trailing: FilledButton.tonal(
                    onPressed: () {
                      if (user.isSignedIn) {
                        store.signOut();
                      } else {
                        store.signIn('Viajante Firsty', 'viajante@firsty.app');
                      }
                    },
                    child: Text(user.isSignedIn ? 'Sair' : 'Entrar'),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Native eSIM Details & Provisioning Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Meu eSIM Global (esim_connect)',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: FirstyTheme.brandCoral),
                      ),
                      const SizedBox(height: 8),
                      Text('Status: ${esim.status.name.toUpperCase()}',
                          style: const TextStyle(fontSize: 13)),
                      Text('Operadora Base: ${esim.mccMnc}',
                          style: const TextStyle(fontSize: 12, color: Colors.white70)),
                      Text('ICCID: ${esim.iccid}',
                          style: const TextStyle(fontSize: 12, color: Colors.white70)),
                      Text('SM-DP+: ${esim.smdpAddress}',
                          style: const TextStyle(fontSize: 12, color: Colors.white70)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () async {
                              final st = await store.installOrActivateEsim(
                                  method: 'universalLink');
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Apple eSIM Link: $st')),
                              );
                            },
                            icon: const Icon(Icons.sim_card_download, size: 16),
                            label: const Text('Instalar 1-Toque (iOS)'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: esim.lpaActivationCode));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Código LPA copiado!')),
                              );
                            },
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text('Copiar LPA'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Share with Friends / Referral Program
              Card(
                child: ListTile(
                  leading: const Icon(Icons.card_giftcard,
                      color: FirstyTheme.coinGold, size: 30),
                  title: const Text('Convidar Amigos (Ganhe +100 Coins)'),
                  subtitle: Text('Código: ${user.referralCode}'),
                  trailing: FilledButton.tonal(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                          text:
                              'https://1firsty.onelink.me/invite?code=${user.referralCode}'));
                      store.claimReferralReward();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Link de convite copiado! +100 Firsty Coins creditados.'),
                        ),
                      );
                    },
                    child: const Text('Compartilhar'),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // App Preferences
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Tema Escuro'),
                      value: store.darkMode,
                      onChanged: (_) => store.toggleTheme(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Idioma (12 idiomas oficiais Firsty)'),
                      trailing: DropdownButton<String>(
                        value: store.localeCode,
                        items: FirstyCatalog.supportedLocales
                            .map((code) => DropdownMenuItem(
                                  value: code,
                                  child: Text(code.toUpperCase()),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) store.setLocale(v);
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      title: Text('Firsty Reconstruído (com.firsty.app)'),
                      subtitle: Text('Baseado na inspeção estática REA do Firsty.ipa'),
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
