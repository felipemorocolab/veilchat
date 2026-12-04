import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/crypto/identity_manager.dart';
import 'core/crypto/session_manager.dart';
import 'features/invite/invite_page.dart';
import 'features/invite/accept_invite_page.dart';
import 'features/chat/chat_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: VeilChatApp()));
}

class VeilChatApp extends StatelessWidget {
  const VeilChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VeilChat',
      theme: ThemeData.dark(useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final IdentityManager _identity = IdentityManager();
  late final SessionManager _session;
  String _status = 'Inicializando...';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _identity.initialize();
    _session = SessionManager(_identity);
    await _session.initialize();
    setState(() {
      _status = 'Pronto.\nRegistration ID: ${_identity.registrationId}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VeilChat')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chat com zero identidade',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(_status),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InvitePage(identity: _identity),
                  ),
                );
              },
              child: const Text('Gerar Convite (QR)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AcceptInvitePage(session: _session),
                  ),
                );
              },
              child: const Text('Aceitar Convite'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatPage(
                      session: _session,
                      remoteId: 'demo-peer',
                    ),
                  ),
                );
              },
              child: const Text('Abrir Chat Demo'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Fluxo completo de convite: gere o QR/link, cole no outro dispositivo e estabeleça a sessão.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
