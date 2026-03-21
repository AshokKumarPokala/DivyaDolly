import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/mock_admin_data.dart';
import '../../../data/mock_data.dart';
import '../../../models/order_model.dart';
import '../../../providers/order_provider.dart';
import '../../../theme/app_colors.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;
    final activeOrders =
        orders.where((o) => o.status == OrderStatus.ordered).length;
    final revenue = orders.fold<double>(0, (sum, o) => sum + (o.total ?? 0));
    final displayRevenue = revenue > 0 ? revenue : kAdminRevenue;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Overview cards ─────────────────────────────────────────────
          const _SectionTitle('Overview'),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.45,
            children: [
              _StatCard(
                icon: Icons.receipt_long_rounded,
                label: 'Total Orders',
                value: '${orders.isEmpty ? 128 : orders.length}',
                badge: activeOrders > 0
                    ? '$activeOrders active'
                    : '+12% this month',
                badgePositive: true,
                color: const Color(0xFF6C63FF),
              ),
              _StatCard(
                icon: Icons.people_rounded,
                label: 'Active Users',
                value: '$kAdminActiveUsers',
                badge: '+${kAdminUsersGrowth.toStringAsFixed(1)}% this month',
                badgePositive: true,
                color: const Color(0xFF00BCD4),
              ),
              _StatCard(
                icon: Icons.store_rounded,
                label: 'Stores Listed',
                value: '${mockStores.length}',
                badge: 'All categories',
                badgePositive: true,
                color: AppColors.orange,
              ),
              _StatCard(
                icon: Icons.currency_rupee_rounded,
                label: 'Revenue',
                value: '₹${_fmt(displayRevenue)}',
                badge: '+${kAdminRevenueGrowth.toStringAsFixed(1)}% this month',
                badgePositive: true,
                color: AppColors.success,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Bar chart ──────────────────────────────────────────────────
          const _SectionTitle('Orders by Category'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const _CategoryBarChart(),
          ),

          const SizedBox(height: 24),

          // ── Recent orders table ────────────────────────────────────────
          const _SectionTitle('Recent Orders'),
          const SizedBox(height: 12),
          _RecentOrdersTable(orders: orders),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  static String _fmt(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}

// ── Stat Card ───────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String badge;
  final bool badgePositive;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.badge,
    required this.badgePositive,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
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
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const Spacer(),
              Icon(
                badgePositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                size: 14,
                color: badgePositive ? AppColors.success : AppColors.error,
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            badge,
            style: TextStyle(
              fontSize: 10,
              color: badgePositive ? AppColors.success : AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Category Bar Chart ─────────────────────────────────────────────────────────

class _CategoryBarChart extends StatelessWidget {
  const _CategoryBarChart();

  static const _barColors = [
    Color(0xFF6C63FF),
    Color(0xFF00BCD4),
    Color(0xFFF5A623),
    Color(0xFF4CAF50),
    Color(0xFFE63946),
    Color(0xFF9C27B0),
  ];

  @override
  Widget build(BuildContext context) {
    final data = kAdminCategoryStats;
    final maxValue = data.values.reduce(max).toDouble();
    const maxHeight = 90.0;

    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.entries.indexed.map((entry) {
          final idx = entry.$1;
          final e = entry.$2;
          final barHeight = (e.value / maxValue) * maxHeight;
          final color = _barColors[idx % _barColors.length];

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${e.value}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    e.key,
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Recent Orders Table ────────────────────────────────────────────────────────

class _RecentOrdersTable extends StatelessWidget {
  final List<OrderModel> orders;
  const _RecentOrdersTable({required this.orders});

  @override
  Widget build(BuildContext context) {
    final useMock = orders.isEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF5F5F5),
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: const Row(
              children: [
                Expanded(flex: 3, child: _ColHeader('Order ID')),
                Expanded(flex: 3, child: _ColHeader('Customer')),
                Expanded(flex: 3, child: _ColHeader('Service')),
                Expanded(flex: 2, child: _ColHeader('Date')),
                Expanded(flex: 3, child: _ColHeader('Status')),
              ],
            ),
          ),

          // Rows
          if (useMock)
            ...kAdminMockOrders.take(6).map((o) => _TableRow(
                  orderNumber: o.orderNumber,
                  customer: o.customerName,
                  service: '${o.serviceEmoji} ${o.service}',
                  date: o.date,
                  status: o.status,
                ))
          else
            ...orders.take(6).map((o) => _TableRow(
                  orderNumber: o.orderNumber,
                  customer: 'User',
                  service: '${o.serviceEmoji} ${o.serviceName}',
                  date: _fmtDate(o.createdAt),
                  status: o.status.name,
                )),
        ],
      ),
    );
  }

  static String _fmtDate(DateTime dt) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${m[dt.month - 1]}';
  }
}

class _ColHeader extends StatelessWidget {
  final String text;
  const _ColHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  final String orderNumber;
  final String customer;
  final String service;
  final String date;
  final String status;

  const _TableRow({
    required this.orderNumber,
    required this.customer,
    required this.service,
    required this.date,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              orderNumber,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              customer,
              style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              service,
              style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              date,
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            flex: 3,
            child: _StatusBadge(status),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge(this.status);

  static Color _color(String s) {
    switch (s) {
      case 'ordered': return AppColors.success;
      case 'delivered': return const Color(0xFF2196F3);
      case 'cancelled': return AppColors.error;
      default: return const Color(0xFFFF9800);
    }
  }

  static String _label(String s) {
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
    final c = _color(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: c.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label(status),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: c,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}
