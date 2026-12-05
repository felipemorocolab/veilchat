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
          'text': m.content,
          'outgoing': m.isOutgoing,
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
        _messages.add({'text': text, 'outgoing': true, 'ephemeral': true});
        _messages.add({'text': decrypted, 'outgoing': false, 'ephemeral': true});
      });
      _controller.clear();
    } catch (e) {
      setState(() {
        _messages.add({'text': 'Erro: $e', 'outgoing': false, 'ephemeral': false});
      });
    }
  }

  void _showSafetyNumber() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Safety Number', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            const Text(
              'Compare com a outra pessoa para verificar a identidade.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Text(
              _safetyNumber ?? 'Disponível após sessão',
              style: const TextStyle(fontSize: 26, letterSpacing: 2, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.remoteId, style: const TextStyle(fontSize: 16)),
            const Text('online', style: TextStyle(fontSize: 12, color: Colors.green)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline),
            onPressed: _showSafetyNumber,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const Center(child: Text('Envie a primeira mensagem'))
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) {
                      final msg = _messages[_messages.length - 1 - i];
                      final outgoing = msg['outgoing'] as bool;
                      return Align(
                        alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                            color: outgoing
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[800],
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(outgoing ? 16 : 4),
                              bottomRight: Radius.circular(outgoing ? 4 : 16),
                            ),
                          ),
                          child: Text(
                            msg['text'] as String,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            color: Theme.of(context).colorScheme.surface,
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.timer_outlined),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const ListTile(title: Text('Tempo da mensagem')),
                            for (final item in [15, 30, 60, 300, 0])
                              ListTile(
                                title: Text(item == 0 ? 'Permanente' : '${item}s'),
                                trailing: _ttlSeconds == item ? const Icon(Icons.check) : null,
                                onTap: () {
                                  setState(() => _ttlSeconds = item);
                                  Navigator.pop(context);
                                },
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Mensagem...',
                        filled: true,
                        fillColor: Colors.grey[900],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    onPressed: _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
