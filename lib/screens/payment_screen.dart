import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/cash_numpad.dart';
import '../theme/app_theme.dart';
import 'receipt_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _showCashPad = false;
  bool _processingCard = false;
  double _cashGiven = 0;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final total = cart.total;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        title: const Text('Payment', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _processingCard
            ? _buildProcessingView()
            : _showCashPad
                ? _buildCashView(total)
                : _buildMethodSelection(total),
      ),
    );
  }

  Widget _buildMethodSelection(double total) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Total display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Total Amount',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),

            const Text(
              'How would you like to pay?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 32),

            // Payment method buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildPaymentMethodButton(
                  emoji: '\u{1F4B3}',
                  label: 'Card',
                  subtitle: 'Tap to Pay',
                  color: AppTheme.secondary,
                  onTap: () => _handleCardPayment(total),
                ),
                const SizedBox(width: 32),
                _buildPaymentMethodButton(
                  emoji: '\u{1F4B5}',
                  label: 'Cash',
                  subtitle: 'Pay with Cash',
                  color: AppTheme.successGreen,
                  onTap: () => setState(() => _showCashPad = true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodButton({
    required String emoji,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 14, color: color.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('\u{1F4B3}', style: TextStyle(fontSize: 72)),
          SizedBox(height: 24),
          CircularProgressIndicator(color: AppTheme.secondary),
          SizedBox(height: 24),
          Text(
            'Processing payment...',
            style: TextStyle(fontSize: 22, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildCashView(double total) {
    return Row(
      children: [
        // Cash numpad
        Expanded(
          child: CashNumpad(
            totalDue: total,
            onAmountChanged: (amount) {
              setState(() => _cashGiven = amount);
            },
          ),
        ),

        // Done button area
        SizedBox(
          width: 200,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _cashGiven >= total ? '\u{2705}' : '\u{274C}',
                  style: const TextStyle(fontSize: 64),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _cashGiven >= total
                        ? () => _navigateToReceipt(
                              paymentMethod: 'Cash',
                              cashGiven: _cashGiven,
                              change: _cashGiven - total,
                            )
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Done', style: TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: TextButton(
                    onPressed: () => setState(() {
                      _showCashPad = false;
                      _cashGiven = 0;
                    }),
                    child: const Text('Back', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleCardPayment(double total) async {
    setState(() => _processingCard = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    _navigateToReceipt(paymentMethod: 'Card', cashGiven: 0, change: 0);
  }

  void _navigateToReceipt({
    required String paymentMethod,
    required double cashGiven,
    required double change,
  }) {
    final cart = context.read<CartProvider>();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ReceiptScreen(
          orderNumber: cart.orderNumber,
          items: cart.items,
          total: cart.total,
          paymentMethod: paymentMethod,
          cashGiven: cashGiven,
          change: change,
        ),
      ),
    );
  }
}
