import 'package:flutter/material.dart';
import '../../core/crypto/session_manager.dart';
import '../../core/crypto/safety_number.dart';

class ChatPage extends StatefulWidget {
  final SessionManager session;
  final String remoteId;
  final String? localIdentityB64;
  final String? remoteIdentityB64;

  const ChatPage({
    super.key,
    required this.session,
    required this.remoteId,
    this.localIdentityB64,
    this.remoteIdentityB64,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  String? _safetyNumber;

  @override
  void initState() {
    super.initState();
    if (widget.localIdentityB64 != null && widget.remoteIdentityB64 != null) {
      _safetyNumber = SafetyNumber.generate(
        widget.localIdentityB64!,
        widget.remoteIdentityB64!,
      );
    }
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    try {
      final encrypted = await widget.session.encrypt(widget.remoteId, text);
      final decrypted = await widget.session.decrypt(widget.remoteId, encrypted);

      setState(() {
        _messages.add({
          'text': 'Você: $text',
          'ephemeral': true,
        });
        _messages.add({
          'text': 'Decifrado: $decrypted',
          'ephemeral': true,
        });
      });
      _controller.clear();

      Future.delayed(const Duration(seconds: 30), () {
        if (mounted) {
          setState(() {
            _messages.removeWhere((m) => m['ephemeral'] == true);
          });
        }
      });
    } catch (e) {
      setState(() {
        _messages.add({'text': 'Erro: $e', 'ephemeral': false});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat com ${widget.remoteId}'),
        actions: [
          if (_safetyNumber != null)
            IconButton(
              icon: const Icon(Icons.verified_user),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Safety Number'),
                    content: SelectableText(
                      _safetyNumber!,
                      style: const TextStyle(fontSize: 24, letterSpacing: 2),
                      textAlign: TextAlign.center,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.all(8),
                child: Text(_messages[i]['text'] as String),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Mensagem efêmera...'),
                  ),
                ),
                IconButton(onPressed: _send, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
