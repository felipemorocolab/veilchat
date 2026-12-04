import 'dart:async';
import 'message_service.dart';

class EphemeralCleaner {
  final MessageService messageService;
  Timer? _timer;

  EphemeralCleaner(this.messageService);

  void start({Duration interval = const Duration(minutes: 1)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) async {
      final deleted = await messageService.purgeExpired();
      if (deleted > 0) {
        print('Mensagens efêmeras removidas: $deleted');
      }
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
