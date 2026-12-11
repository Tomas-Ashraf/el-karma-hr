import 'package:el_karma_ph/constants.dart';
import 'package:el_karma_ph/core/utils/app_localization/app_localizations.dart';
import 'package:el_karma_ph/core/utils/money_format.dart';
import 'package:el_karma_ph/core/utils/styles.dart';
import 'package:el_karma_ph/features/current_orders_view/manager/cubit/current_orders_cubit.dart';
import 'package:el_karma_ph/features/current_orders_view/manager/cubit/current_orders_state.dart';
import 'package:el_karma_ph/features/current_orders_view/models/order_item.dart';
import 'package:el_karma_ph/features/current_orders_view/presentation/widgets/empty_state.dart';
import 'package:el_karma_ph/features/current_orders_view/presentation/widgets/order_card.dart';
import 'package:el_karma_ph/features/current_orders_view/presentation/widgets/order_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:el_karma_ph/features/employee_details_view/presentation/widgets/edit_dialogs_widget.dart';

class _DeliveryGroup {
  const _DeliveryGroup(this.id, this.name, this.orders);

  final String id;
  final String name;
  final List<OrderItem> orders;

  double get total => orders.fold(0.0, (sum, o) => sum + o.amount);
}

List<_DeliveryGroup> _buildGroups(List<OrderItem> orders) {
  final byKey = <String, List<OrderItem>>{};
  for (final order in orders) {
    final key = order.deliveryManId.isNotEmpty
        ? order.deliveryManId
        : order.deliveryMan;
    byKey.putIfAbsent(key, () => []).add(order);
  }

  final groups = [
    for (final entry in byKey.entries)
      _DeliveryGroup(entry.key, entry.value.first.deliveryMan, entry.value),
  ];
  groups.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return groups;
}

class CurrentOrdersViewBody extends StatefulWidget {
  const CurrentOrdersViewBody({super.key});

  @override
  State<CurrentOrdersViewBody> createState() => _CurrentOrdersViewBodyState();
}

class _CurrentOrdersViewBodyState extends State<CurrentOrdersViewBody> {
  ({String id, String name})? _selected;

  void _snack(ScaffoldMessengerState m, String text, bool ok) {
    m
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: ok ? Colors.green : Colors.red,
        ),
      );
  }

  Future<void> _onSuccess(BuildContext context, OrderItem order) async {
    final cubit = context.read<CurrentOrdersCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final error = await cubit.markSuccess(order);
    if (!context.mounted) return;
    _snack(messenger, context.tr(error ?? 'orders.completed'), error == null);
  }

  Future<void> _onFailed(BuildContext context, OrderItem order) async {
    final cubit = context.read<CurrentOrdersCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final reason = await showFailureReasonDialog(context);
    if (reason == null || !context.mounted) return;

    final error = await cubit.markFailed(order, reason);
    if (!context.mounted) return;
    _snack(messenger, context.tr(error ?? 'orders.completed'), error == null);
  }

  Future<void> _onDelete(BuildContext context, OrderItem order) async {
    final cubit = context.read<CurrentOrdersCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showConfirmDialog(
      context,
      title: context.tr('orders.delete_title'),
      message: context.tr(
        'orders.delete_message',
        args: {'reference': order.reference},
      ),
      confirmLabel: context.tr('common.delete'),
      destructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    final error = await cubit.deleteOrder(order);
    if (!context.mounted) return;
    _snack(messenger, context.tr(error ?? 'orders.deleted'), error == null);
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final sel = _selected;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenSize.width * 0.05,
              vertical: screenSize.height * 0.02,
            ),
            child: BlocBuilder<CurrentOrdersCubit, CurrentOrdersState>(
              builder: (context, state) {
                if (state.orders.isEmpty) {
                  if (state.status == CurrentOrdersStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.status == CurrentOrdersStatus.failure) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.tr(
                              state.message ?? 'orders.load_orders_failed',
                            ),
                            style: Styles.textStyle14,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () =>
                                context.read<CurrentOrdersCubit>().start(),
                            child: Text(context.tr('common.retry')),
                          ),
                        ],
                      ),
                    );
                  }
                  if (sel == null) return const EmptyState();
                }
                final groups = _buildGroups(state.orders);

                if (sel != null && !groups.any((g) => g.id == sel.id)) {
                  groups
                    ..add(_DeliveryGroup(sel.id, sel.name, const []))
                    ..sort(
                      (a, b) =>
                          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                    );
                }

                final selected = sel == null
                    ? null
                    : groups.firstWhere((g) => g.id == sel.id);

                final visible = selected?.orders ?? state.orders;
                final total =
                    selected?.total ??
                    state.orders.fold(0.0, (sum, o) => sum! + o.amount);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DeliveryTabs(
                      groups: groups,
                      phones: state.phones,
                      allCount: state.orders.length,
                      selectedId: selected?.id,
                      onSelect: (g) => setState(
                        () => _selected = g == null
                            ? null
                            : (id: g.id, name: g.name),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _TotalCard(
                      label: selected == null
                          ? context.tr('orders.total_all')
                          : context.tr(
                              'orders.total_with',
                              args: {'name': selected.name},
                            ),
                      phones: selected == null
                          ? const []
                          : state.phones[selected.id] ?? const [],
                      amount: formatAmount(context, total!),
                      count: context.tr(
                        'orders.count',
                        args: {'count': '${visible.length}'},
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: visible.isEmpty
                          ? _DoneMessage(name: selected?.name ?? '')
                          : RefreshIndicator(
                              onRefresh: () async =>
                                  context.read<CurrentOrdersCubit>().start(),
                              child: ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.only(bottom: 8),
                                itemCount: visible.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final order = visible[index];
                                  return OrderCard(
                                    order: order,
                                    busy: state.processingIds.contains(
                                      order.id,
                                    ),
                                    onSuccess: () => _onSuccess(context, order),
                                    onFailed: () => _onFailed(context, order),
                                    onDelete: () => _onDelete(context, order),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryTabs extends StatelessWidget {
  const _DeliveryTabs({
    required this.groups,
    required this.phones,
    required this.allCount,
    required this.selectedId,
    required this.onSelect,
  });

  final List<_DeliveryGroup> groups;
  final Map<String, List<String>> phones;
  final int allCount;
  final String? selectedId;
  final ValueChanged<_DeliveryGroup?> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    Widget tab({
      required String title,
      List<String> numbers = const [],
      required bool selected,
      required VoidCallback onTap,
    }) {
      final color = selected ? kPrimaryBlue : colors.onSurfaceVariant;
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: ChoiceChip(
          label: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.w600, color: color),
              ),
              for (final number in numbers)
                Text(
                  number,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(fontSize: 11, color: color),
                ),
            ],
          ),
          labelPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          selected: selected,
          onSelected: (_) => onTap(),
          selectedColor: kPrimaryBlue.withAlpha(31),
          showCheckmark: false,
          side: BorderSide(
            color: selected ? kPrimaryBlue : colors.outlineVariant,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          tab(
            title: '${context.tr('orders.filter_all')} ($allCount)',
            selected: selectedId == null,
            onTap: () => onSelect(null),
          ),
          for (final g in groups)
            tab(
              title: '${g.name} (${g.orders.length})',
              numbers: phones[g.id] ?? const [],
              selected: selectedId == g.id,
              onTap: () => onSelect(g),
            ),
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.label,
    required this.amount,
    required this.count,
    this.phones = const [],
  });

  final String label;
  final String amount;
  final String count;
  final List<String> phones;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryBlue, kDarkBlue],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: kPrimaryBlue.withAlpha(60),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(46),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.payments_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                ),
                for (final phone in phones)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.phone_rounded,
                          size: 13,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          phone,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  count,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DoneMessage extends StatelessWidget {
  const _DoneMessage({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: kBonusColor.withAlpha(31),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.task_alt_rounded,
              size: 34,
              color: kBonusColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('orders.none_with', args: {'name': name}),
            style: Styles.textStyle16,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
