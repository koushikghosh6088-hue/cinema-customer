import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/providers/cart_provider.dart';
import '../../../core/providers/orders_provider.dart';
import '../../../core/models/order_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/seat_selection_provider.dart';
import 'widgets/location_popup.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.DEMO_UPI;
  bool _isPaying = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cart = ref.watch(cartProvider);
    final total = cart.fold<double>(
        0, (sum, item) => sum + (item.foodItem.price * item.quantity));
    const serviceFee = 4.5;
    final grandTotal = total + serviceFee;
    final auth = ref.watch(authProvider);
    final seatSelection = ref.watch(seatSelectionProvider);

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: colorScheme.onSurface, size: 20),
          onPressed: () => context.go('/cart'),
        ),
        title: Text('Checkout',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                color: colorScheme.primary.withOpacity(0.05),
                border: Border.all(color: colorScheme.primary.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.location_on_rounded,
                        color: colorScheme.primary, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DELIVERY LOCATION',
                            style: theme.textTheme.labelSmall?.copyWith(
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w900,
                              color: colorScheme.primary,
                            )),
                        const SizedBox(height: 4),
                        Text(
                          seatSelection.isComplete
                              ? seatSelection.displayLabel
                              : 'Select your seat before payment',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!seatSelection.isComplete)
                    Icon(Icons.warning_amber_rounded, color: colorScheme.error),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text('ORDER SUMMARY',
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 2,
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurface.withOpacity(0.5),
                )),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(24),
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
              child: Column(
                children: [
                  ...cart.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${item.quantity}x ${item.foodItem.name}',
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                            Text(
                                '₹${(item.foodItem.price * item.quantity).toInt()}',
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w900)),
                          ],
                        ),
                      )),
                  Divider(color: colorScheme.outline.withOpacity(0.1), height: 32),
                  _summaryRow(context, 'Subtotal', '₹${total.toStringAsFixed(0)}'),
                  const SizedBox(height: 12),
                  _summaryRow(context, 'Service & Tax', '₹${serviceFee.toStringAsFixed(0)}'),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Grand Total',
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                      Text('₹${grandTotal.toStringAsFixed(0)}',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w900,
                          )),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            Text('PAYMENT METHOD',
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: 2,
                  fontWeight: FontWeight.w900,
                  color: colorScheme.onSurface.withOpacity(0.5),
                )),
            const SizedBox(height: 16),
            _buildPaymentOption(context, Icons.account_balance_wallet_rounded,
                'UPI • Fast and secure', PaymentMethod.DEMO_UPI),
            const SizedBox(height: 12),
            _buildPaymentOption(context, Icons.credit_card_rounded, 'Card • Visa / MasterCard',
                PaymentMethod.DEMO_CARD),
            const SizedBox(height: 12),
            _buildPaymentOption(context, Icons.account_balance_rounded,
                'Wallet • Offers available', PaymentMethod.DEMO_WALLET),

            const SizedBox(height: 60),

            Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withOpacity(0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isPaying
                    ? null
                    : () async {
                        if (!seatSelection.isComplete) {
                          _showLocationSelectionPopup(context);
                          return;
                        }
                        setState(() => _isPaying = true);
                        try {
                          await Future.delayed(const Duration(milliseconds: 2000));
                          final orderItems = cart
                              .map((item) => OrderItem(
                                  foodItem: item.foodItem,
                                  quantity: item.quantity))
                              .toList();

                          final orderId =
                              'CE-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

                          await ref.read(ordersProvider.notifier).placeOrder(
                                orderItems,
                                grandTotal,
                                seatSelection.displayLabel,
                                paymentMethod: _selectedMethod,
                                customerPhone: auth.phone ?? 'guest',
                              );
                          ref.read(cartProvider.notifier).clearCart();
                          if (mounted) {
                            context.go('/success', extra: {
                              'orderId': orderId,
                              'total': grandTotal,
                              'location': seatSelection.displayLabel
                            });
                          }
                        } catch (error) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(error.toString()),
                              backgroundColor: colorScheme.error,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        } finally {
                          if (mounted) setState(() => _isPaying = false);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24)),
                  elevation: 0,
                ),
                child: Text(
                  _isPaying
                      ? 'PROCESSING...'
                      : 'PAY ₹${grandTotal.toInt()}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showLocationSelectionPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LocationSelectionPopup(
        onSelected: (hallId, hallName, screen, seat) {
          ref.read(seatSelectionProvider.notifier).updateSelection(
                hallId: hallId,
                hallName: hallName,
                screenName: screen,
                seatLabel: seat,
              );
        },
      ),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.5),
              fontWeight: FontWeight.bold,
            )),
        Text(value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            )),
      ],
    );
  }

  Widget _buildPaymentOption(
      BuildContext context, IconData icon, String label, PaymentMethod method) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = _selectedMethod == method;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = method),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary.withOpacity(0.05)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.outline.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary.withOpacity(0.1)
                    : colorScheme.onSurface.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(icon,
                  size: 20,
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurface.withOpacity(0.5)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? colorScheme.onSurface : colorScheme.onSurface.withOpacity(0.7)),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
