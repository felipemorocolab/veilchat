import 'package:flutter/material.dart';
import '../../core/crypto/session_manager.dart';
import '../../core/crypto/safety_number.dart';
import '../../core/storage/message_service.dart';

class ChatPage extends StatefulWidget {
  final SessionManager session;
  final String remoteId;
  final String? localIdentityB64;
  final String? remoteIdentityB64;
  final MessageService? messageService;

  const ChatPage({
    super.key,
    required this.session,
    required this.remoteId,
    this.localIdentityB64,
    this.remoteIdentityB64,
    this.messageService,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  String? _safetyNumber;
  int _ttlSeconds = 30;

  @override
  void initState() {
    super.initState();
    _loadSafetyNumber();
    _loadMessages();
  }

  void _loadSafetyNumber() {
    if (widget.localIdentityB64 != null && widget.remoteIdentityB64 != null) {
      _safetyNumber = SafetyNumber.generate(
        widget.localIdentityB64!,
        widget.remoteIdentityB64!,
      );
    }
  }

  Future<void> _loadMessages() async {
    if (widget.messageService == null) return;
    final msgs = await widget.messageService!.getMessages(widget.remoteId);
    if (!mounted) return;
    setState(() {
      _messages.clear();
      for (final m in msgs.reversed) {
        _messages.add({
          'text': m.isOutgoing ? 'Você: ${m.content}' : m.content,
          'ephemeral': m.isEphemeral,
        });
      }
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    try {
      final encrypted = await widget.session.encrypt(widget.remoteId, text);
      final decrypted = await widget.session.decrypt(widget.remoteId, encrypted);

      if (widget.messageService != null) {
        await widget.messageService!.saveMessage(
          remoteId: widget.remoteId,
          content: text,
          isOutgoing: true,
          ttlSeconds: _ttlSeconds,
        );
      }

      setState(() {
        _messages.add({'text': 'Você: $text (TTL: ${_ttlSeconds}s)', 'ephemeral': true});
        _messages.add({'text': 'Decifrado: $decrypted', 'ephemeral': true});
      });
      _controller.clear();
    } catch (e) {
      setState(() {
        _messages.add({'text': 'Erro: $e', 'ephemeral': false});
      });
    }
  }

  void _showSafetyNumber() {
    if (_safetyNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Safety Number disponível após sessão estabelecida')),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Safety Number'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Compare este número com o da outra pessoa.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            SelectableText(
              _safetyNumber!,
              style: const TextStyle(fontSize: 28, letterSpacing: 3, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.remoteId),
        actions: [
          IconButton(
            icon: const Icon(Icons.verified_user_outlined),
            tooltip: 'Safety Number',
            onPressed: _showSafetyNumber,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const Center(child: Text('Nenhuma mensagem ainda'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) {
                      final msg = _messages[i];
                      return Align(
                        alignment: (msg['text'] as String).startsWith('Você')
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(msg['text'] as String),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Text('TTL: '),
                DropdownButton<int>(
                  value: _ttlSeconds,
                  items: const [
                    DropdownMenuItem(value: 15, child: Text('15s')),
                    DropdownMenuItem(value: 30, child: Text('30s')),
                    DropdownMenuItem(value: 60, child: Text('1min')),
                    DropdownMenuItem(value: 300, child: Text('5min')),
                    DropdownMenuItem(value: 0, child: Text('Permanente')),
                  ],
                  onChanged: (v) => setState(() => _ttlSeconds = v ?? 30),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Mensagem efêmera...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: _send, icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
