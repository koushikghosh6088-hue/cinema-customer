import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/providers/orders_provider.dart';
import '../../../core/models/order_model.dart';
import '../../shared/widgets/custom_bottom_nav_bar.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final orders = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: colorScheme.background,
      body: Column(
        children: [
          _buildAppBar(context, theme, colorScheme, orders.length),
          Expanded(
            child: orders.isEmpty
                ? _buildEmptyState(context, theme, colorScheme)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 8),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return _buildOrderCard(context, theme, colorScheme, order);
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildAppBar(BuildContext context, ThemeData theme, ColorScheme colorScheme, int count) {
    return AppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded,
            color: colorScheme.onSurface, size: 20),
        onPressed: () {
          if (Navigator.of(context).canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
      ),
      title: Text('My Orders',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
      centerTitle: true,
      actions: [
        if (count > 0)
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 24),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.receipt_long_rounded,
                size: 80, color: colorScheme.primary.withOpacity(0.3)),
          ),
          const SizedBox(height: 32),
          Text('No orders yet', 
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Text('Your premium dining experience is just an order away.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () => context.go('/menu'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('EXPLORE MENU'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, ThemeData theme, ColorScheme colorScheme, OrderModel order) {
    final isProcessing = order.status != OrderStatus.DELIVERED &&
        order.status != OrderStatus.CANCELLED;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.onSurface.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Column(
          children: [
            _buildOrderHeader(theme, colorScheme, order),
            _buildOrderDetails(theme, colorScheme, order),
            if (isProcessing) ...[
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(0.03),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                ),
                child: Column(
                  children: [
                    _buildTrackingTimeline(context, theme, colorScheme, order.status),
                    const SizedBox(height: 24),
                    _buildTrackButton(context, theme, colorScheme, order),
                  ],
                ),
              ),
            ] else 
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.push('/menu'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('REORDER'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderHeader(ThemeData theme, ColorScheme colorScheme, OrderModel order) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ORDER ${order.id.toUpperCase()}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('MMM dd • hh:mm a').format(order.timestamp),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ],
          ),
          _buildStatusChip(theme, colorScheme, order.status),
        ],
      ),
    );
  }

  Widget _buildOrderDetails(ThemeData theme, ColorScheme colorScheme, OrderModel order) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.location_on_rounded,
                  size: 16, color: colorScheme.primary.withOpacity(0.5)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  order.location,
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${item.quantity}x',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.foodItem.name,
                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      '₹${(item.foodItem.price * item.quantity).toInt()}',
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 12),
          Divider(color: colorScheme.outline.withOpacity(0.1)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Amount Paid',
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '₹${order.totalAmount.toInt()}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrackButton(BuildContext context, ThemeData theme, ColorScheme colorScheme, OrderModel order) {
    return ElevatedButton(
      onPressed: () => _showTrackingSheet(context, order),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        'LIVE TRACKING',
        style: theme.textTheme.labelLarge?.copyWith(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildStatusChip(ThemeData theme, ColorScheme colorScheme, OrderStatus status) {
    Color color = colorScheme.outline;
    String label = status.name;

    switch (status) {
      case OrderStatus.PENDING:
        color = Colors.orange;
        break;
      case OrderStatus.PREPARING:
        color = Colors.blue;
        break;
      case OrderStatus.READY:
        color = Colors.green;
        break;
      case OrderStatus.DELIVERED:
        color = colorScheme.outline;
        label = 'DELIVERED';
        break;
      case OrderStatus.CANCELLED:
        color = colorScheme.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 10,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildTrackingTimeline(BuildContext context, ThemeData theme, ColorScheme colorScheme, OrderStatus status) {
    final steps = <_TrackStep>[
      const _TrackStep(
          label: 'Order Placed', icon: Icons.receipt_long_rounded, isActive: true),
      _TrackStep(
          label: 'Preparing',
          icon: Icons.restaurant_rounded,
          isActive: status != OrderStatus.PENDING),
      _TrackStep(
          label: 'Ready to Serve',
          icon: Icons.stars_rounded,
          isActive: status == OrderStatus.READY),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          _timelineItem(theme, colorScheme, steps[i]),
          if (i < steps.length - 1)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      steps[i].isActive ? colorScheme.primary : colorScheme.outline.withOpacity(0.2),
                      steps[i+1].isActive ? colorScheme.primary : colorScheme.outline.withOpacity(0.2),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _timelineItem(ThemeData theme, ColorScheme colorScheme, _TrackStep step) {
    final color = step.isActive ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.2);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: step.isActive ? colorScheme.primary.withOpacity(0.1) : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(step.icon, size: 16, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          step.label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: step.isActive ? FontWeight.w900 : FontWeight.normal,
            fontSize: 8,
          ),
        ),
      ],
    );
  }

  void _showTrackingSheet(BuildContext context, OrderModel order) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 30,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 60,
                height: 6,
                margin: const EdgeInsets.only(bottom: 32),
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.delivery_dining_rounded, color: colorScheme.primary),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Live Tracking',
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                      Text('Order ID: ${order.id.toUpperCase()}', 
                          style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.5))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 48),
            _buildTrackingTimeline(context, theme, colorScheme, order.status),
            const SizedBox(height: 48),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withOpacity(0.03),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: colorScheme.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your order is being handled with care by our gourmet chefs.',
                      style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(64),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('CLOSE'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackStep {
  final String label;
  final IconData icon;
  final bool isActive;
  const _TrackStep(
      {required this.label, required this.icon, required this.isActive});
}
