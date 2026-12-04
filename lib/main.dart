import 'package:flutter/material.dart';
import 'core/crypto/identity_manager.dart';

void main() {
  runApp(const VeilChatApp());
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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final IdentityManager _identity = IdentityManager();
  String _status = 'Inicializando identidade...';

  @override
  void initState() {
    super.initState();
    _initIdentity();
  }

  Future<void> _initIdentity() async {
    await _identity.initialize();
    setState(() {
      _status = 'Identidade gerada localmente.\n'
          'Registration ID: ${_identity.registrationId}\n'
          'Pronto para criar convites.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VeilChat')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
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
                final link = _identity.createInviteLink();
                // TODO: mostrar QR ou copiar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Link: $link')),
                );
              },
              child: const Text('Gerar Convite'),
            ),
          ],
        ),
      ),
    );
  }
}
