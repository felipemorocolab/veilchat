import 'package:flutter/material.dart';
import '../../core/crypto/session_manager.dart';
import '../../core/storage/database.dart';
import '../chat/chat_page.dart';

class ContactsPage extends StatefulWidget {
  final SessionManager session;
  final AppDatabase? database;

  const ContactsPage({
    super.key,
    required this.session,
    this.database,
  });

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  List<Contact> _contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    if (widget.database == null) {
      setState(() {
        _contacts = [];
        _loading = false;
      });
      return;
    }
    final rows = await widget.database!.select(widget.database!.contacts).get();
    if (!mounted) return;
    setState(() {
      _contacts = rows;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_contacts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[600]),
              const SizedBox(height: 16),
              const Text(
                'Nenhuma conversa ainda',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text(
                'Aceite um convite para começar a conversar',
                style: TextStyle(color: Colors.grey[500]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: _contacts.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, index) {
        final c = _contacts[index];
        final name = c.displayName ?? c.remoteId;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ),
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
          subtitle: Text(
            'Toque para abrir',
            style: TextStyle(color: Colors.grey[500], fontSize: 13),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatPage(
                  session: widget.session,
                  remoteId: c.remoteId,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
