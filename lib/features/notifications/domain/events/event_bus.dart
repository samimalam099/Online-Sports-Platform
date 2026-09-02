import 'dart:async';
import 'package:sports_platform/features/notifications/domain/events/domain_event.dart';

typedef DomainEventHandler = FutureOr<void> Function(DomainEvent event);

class EventBus {
  static final EventBus _instance = EventBus._internal();
  factory EventBus() => _instance;
  EventBus._internal();

  final StreamController<DomainEvent> _controller =
      StreamController<DomainEvent>.broadcast();

  Stream<DomainEvent> get stream => _controller.stream;

  void publish(DomainEvent event) {
    _controller.add(event);
  }

  StreamSubscription<DomainEvent> subscribe(DomainEventHandler handler) {
    return _controller.stream.listen((event) async {
      await handler(event);
    });
  }

  StreamSubscription<DomainEvent> subscribeToType(
      String eventType, DomainEventHandler handler) {
    return _controller.stream
        .where((event) => event.type == eventType)
        .listen((event) async {
      await handler(event);
    });
  }
}
