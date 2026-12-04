import 'package:flutter/material.dart';
import '../../core/crypto/invite_parser.dart';
import '../../core/crypto/session_manager.dart';

class AcceptInvitePage extends StatefulWidget {
  final SessionManager session;

  const AcceptInvitePage({super.key, required this.session});

  @override
  State<AcceptInvitePage> createState() => _AcceptInvitePageState();
}

class _AcceptInvitePageState extends State<AcceptInvitePage> {
  final TextEditingController _controller = TextEditingController();
  String _status = 'Cole o link de convite abaixo';

  Future<void> _accept() async {
    final link = _controller.text.trim();
    if (link.isEmpty) return;

    final payload = InviteParser.parseLink(link);
    if (payload == null) {
      setState(() => _status = 'Link inválido');
      return;
    }

    final bundle = InviteParser.bundleFromPayload(payload);
    if (bundle == null) {
      setState(() => _status = 'Falha ao reconstruir PreKeyBundle');
      return;
    }

    try {
      // remoteId fictício derivado do regId
      final remoteId = 'peer-${payload['regId']}';
      await widget.session.establishSession(remoteId, bundle);
      setState(() => _status = 'Sessão estabelecida com $remoteId!');
    } catch (e) {
      setState(() => _status = 'Erro ao estabelecer sessão: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aceitar Convite')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Cole o link veilchat://invite?...',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _accept,
              child: const Text('Estabelecer Sessão'),
            ),
            const SizedBox(height: 24),
            Text(_status, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
