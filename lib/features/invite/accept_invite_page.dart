import 'package:flutter/material.dart';
import '../../core/crypto/invite_parser.dart';
import '../../core/crypto/session_manager.dart';
import '../../core/storage/database.dart';
import 'qr_scanner_page.dart';

class AcceptInvitePage extends StatefulWidget {
  final SessionManager session;
  final AppDatabase? database;

  const AcceptInvitePage({
    super.key,
    required this.session,
    this.database,
  });

  @override
  State<AcceptInvitePage> createState() => _AcceptInvitePageState();
}

class _AcceptInvitePageState extends State<AcceptInvitePage> {
  final TextEditingController _controller = TextEditingController();
  String _status = 'Cole o link ou escaneie o QR';

  Future<void> _saveContact(String remoteId) async {
    if (widget.database == null) return;
    try {
      await widget.database!.into(widget.database!.contacts).insertOnConflictUpdate(
        ContactsCompanion.insert(
          remoteId: remoteId,
          identityKey: Uint8List(0),
        ),
      );
    } catch (_) {}
  }

  Future<void> _acceptFromText() async {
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
      final remoteId = 'peer-${payload['regId']}';
      await widget.session.establishSession(remoteId, bundle);
      await _saveContact(remoteId);
      setState(() => _status = 'Sessão estabelecida e contato salvo: $remoteId');
    } catch (e) {
      setState(() => _status = 'Erro ao estabelecer sessão: $e');
    }
  }

  Future<void> _scanQr() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => QrScannerPage(session: widget.session),
      ),
    );
    if (result != null && mounted) {
      await _saveContact(result);
      setState(() => _status = 'Sessão estabelecida e contato salvo: $result');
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
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _acceptFromText,
              child: const Text('Estabelecer via Link'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _scanQr,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Escanear QR Code'),
            ),
            const SizedBox(height: 24),
            Text(_status, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
