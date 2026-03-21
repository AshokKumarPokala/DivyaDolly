import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/mock_admin_data.dart';
import '../../../models/order_model.dart';
import '../../../providers/order_provider.dart';
import '../../../theme/app_colors.dart';

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  String _filter = 'All';
  String _search = '';

  static const _filters = ['All', 'Active', 'Delivered', 'Cancelled', 'Processing'];

  @override
  Widget build(BuildContext context) {
    final realOrders = context.watch<OrderProvider>().orders;
    final useMock = realOrders.isEmpty;

    final rows = useMock
        ? kAdminMockOrders
            .where((o) {
              if (_filter == 'All') return true;
              return _filterMatch(o.status, _filter);
            })
            .where((o) => o.orderNumber.toLowerCase().contains(_search) ||
                o.customerName.toLowerCase().contains(_search) ||
                o.service.toLowerCase().contains(_search))
            .toList()
        : <AdminMockOrder>[];

    final realFiltered = useMock
        ? <OrderModel>[]
        : realOrders
            .where((o) {
              if (_filter == 'All') return true;
              return _filterMatch(o.status.name, _filter);
            })
            .where((o) =>
                o.orderNumber.toLowerCase().contains(_search) ||
                o.serviceName.toLowerCase().contains(_search))
            .toList();

    return Column(
      children: [
        // ── Search + filter ──────────────────────────────────────────────
        Container(
          color: AppColors.cardBackground,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => setState(() => _search = v.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search by order ID, customer or service…',
                  hintStyle: const TextStyle(
                      fontSize: 13, color: AppColors.textHint),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 18, color: AppColors.textHint),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 32,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final f = _filters[i];
                    final selected = _filter == f;
                    return GestureDetector(
                      onTap: () => setState(() => _filter = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.textPrimary
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? AppColors.textPrimary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          f,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),

        // ── List ────────────────────────────────────────────────────────
        Expanded(
          child: useMock
              ? (rows.isEmpty
                  ? _emptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final o = rows[i];
                        return _OrderCard(
                          orderNumber: o.orderNumber,
                          customer: o.customerName,
                          service: o.service,
                          serviceEmoji: o.serviceEmoji,
                          date: o.date,
                          status: o.status,
                          amount: o.amount,
                        );
                      },
                    ))
              : (realFiltered.isEmpty
                  ? _emptyState()
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: realFiltered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final o = realFiltered[i];
                        return _OrderCard(
                          orderNumber: o.orderNumber,
                          customer: 'User',
                          service: o.serviceName,
                          serviceEmoji: o.serviceEmoji,
                          date: _fmtDate(o.createdAt),
                          status: o.status.name,
                          amount: o.total ?? 0,
                        );
                      },
                    )),
        ),
      ],
    );
  }

  bool _filterMatch(String status, String filter) {
    switch (filter) {
      case 'Active': return status == 'ordered';
      case 'Delivered': return status == 'delivered';
      case 'Cancelled': return status == 'cancelled';
      case 'Processing': return status == 'processing';
      default: return true;
    }
  }

  Widget _emptyState() => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('📋', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text('No orders found',
                style:
                    TextStyle(fontSize: 16, color: AppColors.textSecondary)),
          ],
        ),
      );

  static String _fmtDate(DateTime dt) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${m[dt.month - 1]}, ${dt.year}';
  }
}

class _OrderCard extends StatelessWidget {
  final String orderNumber;
  final String customer;
  final String service;
  final String serviceEmoji;
  final String date;
  final String status;
  final double amount;

  const _OrderCard({
    required this.orderNumber,
    required this.customer,
    required this.service,
    required this.serviceEmoji,
    required this.date,
    required this.status,
    required this.amount,
  });

  static Color _statusColor(String s) {
    switch (s) {
      case 'ordered': return AppColors.success;
      case 'delivered': return const Color(0xFF2196F3);
      case 'cancelled': return AppColors.error;
      default: return const Color(0xFFFF9800);
    }
  }

  static String _statusLabel(String s) {
    switch (s) {
      case 'ordered': return 'Active';
      case 'delivered': return 'Delivered';
      case 'cancelled': return 'Cancelled';
      case 'processing': return 'Processing';
      default: return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(status);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(serviceEmoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      orderNumber,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      service,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(status),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          Row(
            children: [
              _InfoChip(Icons.person_outline_rounded, customer),
              const SizedBox(width: 16),
              _InfoChip(Icons.calendar_today_rounded, date),
              const Spacer(),
              if (amount > 0)
                Text(
                  '₹${amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textHint),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
