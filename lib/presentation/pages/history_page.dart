import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/usecases/search_orders.dart';
import '../bloc/order/order_cubit.dart';
import '../bloc/order/order_state.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/error_state_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/order_card.dart';
import 'order_detail_page.dart';

class HistoryPage extends StatefulWidget {
  final bool embedded;
  const HistoryPage({super.key, this.embedded = false});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  final _searchOrders = const SearchOrders();
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    context.read<OrderCubit>().loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final body = BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) {
        if (state is OrderLoading || state is OrderInitial) return const LoadingWidget();
        if (state is OrderFailure) {
          return ErrorStateWidget(message: state.message, onRetry: () => context.read<OrderCubit>().loadOrders());
        }
        if (state is OrdersLoaded) {
          final finished = state.orders.where((o) => o.status == OrderStatus.selesai).toList();
          final filtered = _searchOrders(orders: finished, query: _searchQuery);

          if (finished.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.history,
              title: 'Belum Ada Riwayat',
              subtitle: 'Pesanan yang sudah selesai akan tampil di sini.',
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Cari riwayat pesanan...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.search_off,
                        title: 'Riwayat pesanan tidak ditemukan',
                        subtitle: 'Coba gunakan kata kunci atau tanggal lain.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) => OrderCard(
                          order: filtered[i],
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => OrderDetailPage(orderId: filtered[i].id)),
                          ),
                        ),
                      ),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );

    if (widget.embedded) {
      return SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text('Riwayat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(appBar: AppBar(title: const Text('Riwayat')), body: body);
  }
}
