import 'package:flutter/material.dart';
import '../../core/state/firsty_store.dart';
import '../../core/theme/firsty_theme.dart';

/// International VoIP Calling Suite (`app/pages/call`, `call_navigation_shell`,
/// `sip.firsty.app` / WebRTC / CallKit UI).
class FirstyCallingPage extends StatefulWidget {
  final FirstyStore store;

  const FirstyCallingPage({super.key, required this.store});

  @override
  State<FirstyCallingPage> createState() => _FirstyCallingPageState();
}

class _FirstyCallingPageState extends State<FirstyCallingPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _dialed = '+55 ';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  String _fmtDuration(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        if (widget.store.inCall) {
          return _buildActiveCallScreen();
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Chamadas Internacionais'),
            actions: [
              TextButton.icon(
                onPressed: () => _showTopUpDialog(context),
                icon: const Icon(Icons.add_circle_outline,
                    color: FirstyTheme.successGreen),
                label: Text(
                  '€${widget.store.user.callCreditEur.toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: FirstyTheme.successGreen,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ],
            bottom: TabBar(
              controller: _tabs,
              tabs: const [
                Tab(icon: Icon(Icons.dialpad), text: 'Teclado'),
                Tab(icon: Icon(Icons.contacts), text: 'Contatos'),
                Tab(icon: Icon(Icons.history), text: 'Recentes'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabs,
            children: [
              _buildDialpad(),
              _buildContacts(),
              _buildRecents(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDialpad() {
    const keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['*', '0', '#'],
    ];
    return Column(
      children: [
        const SizedBox(height: 18),
        Text(
          'Tarifa ${widget.store.selectedCountry.flag} ${widget.store.selectedCountry.name}: €${widget.store.selectedCountry.callRateEurPerMin.toStringAsFixed(2)}/min (SIP/WebRTC)',
          style: const TextStyle(fontSize: 12, color: Colors.white60),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _dialed,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.backspace_outlined),
                onPressed: () {
                  if (_dialed.isNotEmpty) {
                    setState(() =>
                        _dialed = _dialed.substring(0, _dialed.length - 1));
                  }
                },
              ),
            ],
          ),
        ),
        const Spacer(),
        ...keys.map((row) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row
                    .map((k) => InkWell(
                          borderRadius: BorderRadius.circular(36),
                          onTap: () => setState(() => _dialed += k),
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: FirstyTheme.cardDark,
                              border: Border.all(color: FirstyTheme.borderDark),
                            ),
                            child: Center(
                              child: Text(k,
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ))
                    .toList(),
              ),
            )),
        const SizedBox(height: 16),
        FloatingActionButton.large(
          backgroundColor: FirstyTheme.successGreen,
          onPressed: () => widget.store.startVoipCall(_dialed),
          child: const Icon(Icons.call, color: Colors.white, size: 34),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildContacts() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: widget.store.contacts
          .map((c) => Card(
                child: ListTile(
                  leading: Text(c.countryFlag, style: const TextStyle(fontSize: 24)),
                  title: Text(c.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(c.phoneNumber),
                  trailing: IconButton(
                    icon: const Icon(Icons.call, color: FirstyTheme.successGreen),
                    onPressed: () =>
                        widget.store.startVoipCall(c.phoneNumber, name: c.name),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildRecents() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: widget.store.callHistory
          .map((r) => Card(
                child: ListTile(
                  leading: Text(r.countryFlag, style: const TextStyle(fontSize: 24)),
                  title: Text(r.contactName),
                  subtitle: Text(
                      '${r.phoneNumber} • ${_fmtDuration(r.durationSeconds)} • €${r.costEur.toStringAsFixed(2)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.call, color: FirstyTheme.successGreen),
                    onPressed: () => widget.store
                        .startVoipCall(r.phoneNumber, name: r.contactName),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildActiveCallScreen() {
    return Scaffold(
      backgroundColor: FirstyTheme.deepNavy,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(height: 24),
            Column(
              children: [
                const CircleAvatar(
                  radius: 46,
                  backgroundColor: FirstyTheme.cardDark,
                  child: Icon(Icons.person, size: 48, color: Colors.white70),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.store.activeCallName,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  '${widget.store.activeCallNumber} • sip.firsty.app',
                  style: const TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 10),
                Text(
                  _fmtDuration(widget.store.activeCallSeconds),
                  style: const TextStyle(
                    fontSize: 20,
                    color: FirstyTheme.successGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton.filledTonal(
                  iconSize: 30,
                  onPressed: () => widget.store.toggleMute(),
                  icon: Icon(widget.store.callMuted ? Icons.mic_off : Icons.mic),
                ),
                FloatingActionButton.large(
                  backgroundColor: Colors.redAccent,
                  onPressed: () => widget.store.endVoipCall(),
                  child: const Icon(Icons.call_end, color: Colors.white),
                ),
                IconButton.filledTonal(
                  iconSize: 30,
                  onPressed: () => widget.store.toggleSpeaker(),
                  icon: Icon(widget.store.callSpeaker
                      ? Icons.volume_up
                      : Icons.volume_down),
                ),
              ],
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  void _showTopUpDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Adicionar Crédito de Chamadas'),
        content: Wrap(
          spacing: 10,
          children: [5.0, 10.0, 20.0]
              .map((v) => FilledButton.tonal(
                    onPressed: () {
                      widget.store.topUpCallCredit(v);
                      Navigator.pop(ctx);
                    },
                    child: Text('+ €${v.toStringAsFixed(0)}'),
                  ))
              .toList(),
        ),
      ),
    );
  }
}
