import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/models/firsty_models.dart';
import 'core/services/esim_connect_service.dart';
import 'core/state/firsty_store.dart';
import 'core/theme/firsty_theme.dart';
import 'features/calling/calling_page.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/plans/plans_page.dart';
import 'features/profile/profile_page.dart';
import 'features/support/support_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = FirstyStore(esimService: EsimConnectService());
  store.initialize();
  runApp(FirstyApp(store: store));
}

class FirstyApp extends StatelessWidget {
  final FirstyStore store;

  const FirstyApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return MaterialApp(
          title: 'Firsty',
          debugShowCheckedModeBanner: false,
          theme: FirstyTheme.lightTheme(),
          darkTheme: FirstyTheme.darkTheme(),
          themeMode: store.darkMode ? ThemeMode.dark : ThemeMode.light,
          locale: Locale(store.localeCode),
          supportedLocales:
              FirstyCatalog.supportedLocales.map(Locale.new).toList(),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: store.onboardingCompleted
              ? AppNavigationShell(store: store)
              : OnboardingPage(store: store),
        );
      },
    );
  }
}

/// 5-tab main navigation shell mirroring `app/app_navigation_shell`.
class AppNavigationShell extends StatefulWidget {
  final FirstyStore store;

  const AppNavigationShell({super.key, required this.store});

  @override
  State<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends State<AppNavigationShell> {
  int _tabIndex = 0;

  void _setTab(int index) {
    setState(() => _tabIndex = index.clamp(0, 4));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      FirstyHomePage(store: widget.store, onSwitchTab: _setTab),
      FirstyPlansPage(store: widget.store),
      FirstyCallingPage(store: widget.store),
      FirstySupportPage(store: widget.store),
      FirstyProfilePage(store: widget.store),
    ];

    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: _setTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt),
            label: 'Planos',
          ),
          NavigationDestination(
            icon: Icon(Icons.call_outlined),
            selectedIcon: Icon(Icons.call),
            label: 'Ligar',
          ),
          NavigationDestination(
            icon: Icon(Icons.support_agent_outlined),
            selectedIcon: Icon(Icons.support_agent),
            label: 'Suporte',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
