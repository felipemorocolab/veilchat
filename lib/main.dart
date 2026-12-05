import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/crypto/identity_manager.dart';
import 'core/crypto/session_manager.dart';
import 'core/storage/database.dart';
import 'core/storage/message_service.dart';
import 'core/storage/ephemeral_cleaner.dart';
import 'core/storage/persistent_stores.dart';
import 'features/invite/invite_page.dart';
import 'features/invite/accept_invite_page.dart';
import 'features/contacts/contacts_page.dart';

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0088CC),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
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
  late final MessageService _messageService;
  late final EphemeralCleaner _cleaner;
  late final AppDatabase _db;
  String _status = 'Inicializando...';
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _identity.initialize();

    _db = AppDatabase();
    final persistent = PersistentSignalStores(_db);
    _messageService = MessageService(_db);
    _cleaner = EphemeralCleaner(_messageService);
    _cleaner.start();

    _session = SessionManager(_identity, persistentStores: persistent);
    await _session.initialize();

    setState(() {
      _status = 'Pronto';
      _ready = true;
    });
  }

  @override
  void dispose() {
    _cleaner.stop();
    _db.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VeilChat'),
        centerTitle: false,
      ),
      body: _ready
          ? ContactsPage(session: _session, database: _db)
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(_status),
                ],
              ),
            ),
      floatingActionButton: _ready
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton.small(
                  heroTag: 'invite',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => InvitePage(identity: _identity)),
                  ),
                  child: const Icon(Icons.qr_code),
                ),
                const SizedBox(height: 12),
                FloatingActionButton(
                  heroTag: 'accept',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AcceptInvitePage(session: _session, database: _db),
                    ),
                  ),
                  child: const Icon(Icons.person_add),
                ),
              ],
            )
          : null,
    );
  }
}
