import 'dart:async';
import 'dart:developer' show log;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:el_karma_ph/features/current_orders_view/manager/cubit/current_orders_state.dart';
import 'package:el_karma_ph/features/current_orders_view/models/order_item.dart';
import 'package:el_karma_ph/features/current_orders_view/repos/current_orders_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CurrentOrdersCubit extends Cubit<CurrentOrdersState> {
  CurrentOrdersCubit({CurrentOrdersRepo? repo})
    : _repo = repo ?? CurrentOrdersRepo(),
      super(const CurrentOrdersState(status: CurrentOrdersStatus.loading));

  final CurrentOrdersRepo _repo;
  StreamSubscription<List<OrderItem>>? _sub;
  Future<void> _loadPhones() async {
    try {
      final phones = await _repo.getPhones();
      if (isClosed) return;
      emit(state.copyWith(phones: phones));
    } catch (e) {
      log('Failed to load phones: $e');
    }
  }

  void start() {
    _sub?.cancel();
    emit(state.copyWith(status: CurrentOrdersStatus.loading));
    _sub = _repo.watchOrders().listen(
      (orders) {
        if (isClosed) return;
        emit(
          state.copyWith(status: CurrentOrdersStatus.success, orders: orders),
        );
      },
      onError: (Object e) {
        log('Orders stream error: $e');
        if (isClosed) return;
        emit(
          state.copyWith(
            status: CurrentOrdersStatus.failure,
            message: e is FirebaseException && e.code == 'unavailable'
                ? 'error.no_internet'
                : 'orders.load_orders_failed',
          ),
        );
      },
    );
    _loadPhones();
  }

  Future<String?> markSuccess(OrderItem order) => _finish(order, success: true);

  Future<String?> markFailed(OrderItem order, String reason) =>
      _finish(order, success: false, failureReason: reason);

  Future<String?> deleteOrder(OrderItem order) async {
    _setProcessing(order.id, true);
    try {
      await _repo.deleteOrder(order.id);
      return null;
    } on FirebaseException catch (e) {
      log('Failed to delete order: ${e.code}');
      return e.code == 'unavailable'
          ? 'error.no_internet'
          : 'orders.delete_failed';
    } catch (e) {
      log('Unexpected error deleting order: $e');
      return 'orders.delete_failed';
    } finally {
      _setProcessing(order.id, false);
    }
  }

  Future<String?> _finish(
    OrderItem order, {
    required bool success,
    double? returnedAmount,
    String? failureReason,
  }) async {
    _setProcessing(order.id, true);
    try {
      await _repo.finishOrder(
        order,
        success: success,
        returnedAmount: returnedAmount,
        failureReason: failureReason,
      );
      return null;
    } on OrderAlreadyProcessedException {
      return 'orders.already_processed';
    } on FirebaseException catch (e) {
      log('Failed to finish order: ${e.code}');
      return e.code == 'unavailable'
          ? 'error.no_internet'
          : 'orders.complete_failed';
    } catch (e) {
      log('Unexpected error finishing order: $e');
      return 'orders.complete_failed';
    } finally {
      _setProcessing(order.id, false);
    }
  }

  void _setProcessing(String id, bool busy) {
    if (isClosed) return;
    final ids = {...state.processingIds};
    busy ? ids.add(id) : ids.remove(id);
    emit(state.copyWith(processingIds: ids));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
