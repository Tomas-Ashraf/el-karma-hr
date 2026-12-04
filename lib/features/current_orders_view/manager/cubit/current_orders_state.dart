import 'package:el_karma_ph/features/current_orders_view/models/order_item.dart';

enum CurrentOrdersStatus { loading, success, failure }

class CurrentOrdersState {
  const CurrentOrdersState({
    required this.status,
    this.orders = const [],
    this.processingIds = const {},
    this.phones = const {},
    this.message,
  });

  final CurrentOrdersStatus status;
  final List<OrderItem> orders;

  final Set<String> processingIds;

  /// id المندوب ← رقم موبايله.
  final Map<String, String> phones;
  final String? message;

  CurrentOrdersState copyWith({
    CurrentOrdersStatus? status,
    List<OrderItem>? orders,
    Set<String>? processingIds,
    Map<String, String>? phones,
    String? message,
  }) => CurrentOrdersState(
    status: status ?? this.status,
    orders: orders ?? this.orders,
    processingIds: processingIds ?? this.processingIds,
    phones: phones ?? this.phones,
    message: message,
  );
}
