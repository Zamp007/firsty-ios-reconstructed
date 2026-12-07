import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/state/firsty_store.dart';
import '../../core/theme/firsty_theme.dart';

/// Multi-step Firsty Onboarding (`app/pages/onboarding` + `app/pages/login`):
/// Welcome -> eSIM Hardware Compatibility (`DeviceChecker`) -> Roaming Activation -> Sign In.
class OnboardingPage extends StatefulWidget {
  final FirstyStore store;

  const OnboardingPage({super.key, required this.store});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pageController = PageController();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  int _step = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _next() {
    if (_step < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.store.signIn(_nameController.text, _emailController.text);
      widget.store.completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final compat = widget.store.compatibility;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/logos/firsty-logo-white.svg',
                    height: 28,
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : FirstyTheme.deepNavy,
                      BlendMode.srcIn,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => widget.store.completeOnboarding(),
                    child: const Text('Pular'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _step = i),
                children: [
                  // Step 1: Welcome & Global eSIM Promise
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: FirstyTheme.brandCoral.withValues(alpha: 0.16),
                          ),
                          child: SvgPicture.asset(
                            'assets/logos/firsty-globe-white.svg',
                            height: 82,
                            colorFilter: const ColorFilter.mode(
                              FirstyTheme.brandCoral,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Text(
                          'Um único eSIM global.\nConectado em 160+ países.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Use o Firsty Free grátis para WhatsApp, mapas e Uber ou faça upgrade instantâneo para Comfort+ e First Class com 5G.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  // Step 2: Native eSIM Compatibility & Roaming Guide
                  ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const Text(
                        'Compatibilidade eSIM do Dispositivo',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 14),
                      Card(
                        child: ListTile(
                          leading: Icon(
                            compat.supported
                                ? Icons.verified
                                : Icons.warning_amber_rounded,
                            color: compat.supported
                                ? FirstyTheme.successGreen
                                : FirstyTheme.coinGold,
                            size: 32,
                          ),
                          title: Text(compat.supported
                              ? 'Dispositivo compatível com eSIM'
                              : 'Verifique suporte a eSIM'),
                          subtitle: Text(
                            'Modelo: ${compat.modelIdentifier} • iOS ${compat.osVersion}\nMétodo recomendado: ${compat.recommendedMethod}',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/activate_your_esim_4.png',
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox(height: 120),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Após instalar seu eSIM Firsty com 1 toque, ative o Roaming de Dados em Ajustes → Celular → Firsty para conexão automática ao viajar.',
                        style: TextStyle(fontSize: 13, color: Colors.white70),
                      ),
                    ],
                  ),
                  // Step 3: Login / Complete Profile
                  ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const Text(
                        'Crie ou acesse sua conta Firsty',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sincronize seu eSIM, saldo de Firsty Coins e créditos de ligações internacionais.',
                        style: TextStyle(fontSize: 13, color: Colors.white70),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nome',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'E-mail',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        onPressed: _next,
                        icon: const Icon(Icons.apple),
                        label: const Text('Continuar com Apple'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _next,
                        icon: const Icon(Icons.g_mobiledata, size: 26),
                        label: const Text('Continuar com Google'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  Row(
                    children: List.generate(
                      3,
                      (i) => Container(
                        width: _step == i ? 24 : 8,
                        height: 8,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: _step == i
                              ? FirstyTheme.brandCoral
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _next,
                    child: Text(_step < 2 ? 'Continuar' : 'Começar a Usar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
