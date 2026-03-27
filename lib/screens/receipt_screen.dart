import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';

class ReceiptScreen extends StatefulWidget {
  final int orderNumber;
  final List<CartItem> items;
  final double total;
  final String paymentMethod;
  final double cashGiven;
  final double change;

  const ReceiptScreen({
    super.key,
    required this.orderNumber,
    required this.items,
    required this.total,
    required this.paymentMethod,
    required this.cashGiven,
    required this.change,
  });

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;
  late List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _bounceAnimation = CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    );
    _bounceController.forward();

    final rng = Random();
    _particles = List.generate(30, (_) => _ConfettiParticle(rng));
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Confetti
            ..._particles.map((p) => _buildConfettiDot(p)),

            // Receipt content
            Center(
              child: ScaleTransition(
                scale: _bounceAnimation,
                child: Container(
                  width: 420,
                  margin: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Thank you header
                      const Text(
                        '\u{1F389} THANK YOU! \u{1F389}',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Receipt card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFFF5),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Receipt header
                            const Center(
                              child: Text(
                                '\u{2615} KIDS CAFE',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                            Center(
                              child: Text(
                                'Order #${widget.orderNumber}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildDashedDivider(),
                            const SizedBox(height: 12),

                            // Items
                            ...widget.items.map((ci) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    children: [
                                      Text(ci.menuItem.emoji, style: const TextStyle(fontSize: 18)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${ci.menuItem.title} x${ci.quantity}',
                                          style: const TextStyle(fontSize: 15),
                                        ),
                                      ),
                                      Text(
                                        '\$${ci.lineTotal.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                )),

                            const SizedBox(height: 12),
                            _buildDashedDivider(),
                            const SizedBox(height: 12),

                            // Total
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'TOTAL',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '\$${widget.total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Payment info
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Paid (${widget.paymentMethod}):',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  widget.paymentMethod == 'Cash'
                                      ? '\$${widget.cashGiven.toStringAsFixed(2)}'
                                      : '\$${widget.total.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),

                            if (widget.paymentMethod == 'Cash' && widget.change > 0) ...[
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'CHANGE:',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.successGreen,
                                    ),
                                  ),
                                  Text(
                                    '\$${widget.change.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.successGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // New Order button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.read<CartProvider>().clear();
                            Navigator.of(context).popUntil((route) => route.isFirst);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.add_shopping_cart, size: 24),
                          label: const Text(
                            'New Order',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashedDivider() {
    return Row(
      children: List.generate(
        30,
        (index) => Expanded(
          child: Container(
            height: 1,
            color: index.isEven ? Colors.grey.shade400 : Colors.transparent,
          ),
        ),
      ),
    );
  }

  Widget _buildConfettiDot(_ConfettiParticle p) {
    return Positioned(
      left: p.x,
      top: p.y,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 600 + p.delay),
        builder: (context, value, _) {
          return Opacity(
            opacity: value > 0.7 ? (1.0 - value) * 3.3 : value,
            child: Transform.translate(
              offset: Offset(0, -50 * value + 30),
              child: Container(
                width: p.size,
                height: p.size,
                decoration: BoxDecoration(
                  color: p.color,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ConfettiParticle {
  final double x;
  final double y;
  final double size;
  final int delay;
  final Color color;

  _ConfettiParticle(Random rng)
      : x = rng.nextDouble() * 500,
        y = rng.nextDouble() * 800,
        size = 6 + rng.nextDouble() * 10,
        delay = rng.nextInt(400),
        color = [
          AppTheme.primary,
          AppTheme.secondary,
          AppTheme.breakfastColor,
          AppTheme.lunchColor,
          AppTheme.drinksColor,
          const Color(0xFFFFD700),
          const Color(0xFFFF69B4),
        ][rng.nextInt(7)];
}
