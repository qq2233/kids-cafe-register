import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CashNumpad extends StatefulWidget {
  final double totalDue;
  final ValueChanged<double> onAmountChanged;

  const CashNumpad({
    super.key,
    required this.totalDue,
    required this.onAmountChanged,
  });

  @override
  State<CashNumpad> createState() => _CashNumpadState();
}

class _CashNumpadState extends State<CashNumpad> {
  String _digits = '';

  double get _cashAmount {
    if (_digits.isEmpty) return 0;
    return int.parse(_digits) / 100.0;
  }

  double get _change => _cashAmount - widget.totalDue;
  bool get _hasEnough => _cashAmount >= widget.totalDue;

  void _addDigit(String digit) {
    if (_digits.length >= 8) return;
    setState(() {
      _digits += digit;
      widget.onAmountChanged(_cashAmount);
    });
  }

  void _backspace() {
    if (_digits.isEmpty) return;
    setState(() {
      _digits = _digits.substring(0, _digits.length - 1);
      widget.onAmountChanged(_cashAmount);
    });
  }

  void _setQuickAmount(int dollars) {
    setState(() {
      _digits = '${dollars * 100}';
      widget.onAmountChanged(_cashAmount);
    });
  }

  void _clearAll() {
    setState(() {
      _digits = '';
      widget.onAmountChanged(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Display area
        Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              _buildDisplayRow('Total Due:', '\$${widget.totalDue.toStringAsFixed(2)}', Colors.black87),
              const SizedBox(height: 12),
              _buildDisplayRow(
                'Cash Given:',
                '\$${_cashAmount.toStringAsFixed(2)}',
                AppTheme.secondary,
                fontSize: 28,
              ),
              const SizedBox(height: 12),
              _buildDisplayRow(
                'Change:',
                _digits.isEmpty ? '---' : (_hasEnough ? '\$${_change.toStringAsFixed(2)}' : 'Not enough'),
                _hasEnough ? AppTheme.successGreen : AppTheme.dangerRed,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick amount buttons
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _buildQuickButton(5),
              const SizedBox(width: 8),
              _buildQuickButton(10),
              const SizedBox(width: 8),
              _buildQuickButton(20),
              const SizedBox(width: 8),
              _buildQuickButton(50),
              const SizedBox(width: 8),
              _buildQuickButton(100),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Numpad grid
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _buildNumRow(['1', '2', '3']),
                const SizedBox(height: 8),
                _buildNumRow(['4', '5', '6']),
                const SizedBox(height: 8),
                _buildNumRow(['7', '8', '9']),
                const SizedBox(height: 8),
                _buildNumRow(['C', '0', '\u{232B}']),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDisplayRow(String label, String value, Color valueColor, {double fontSize = 20}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickButton(int amount) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _setQuickAmount(amount),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.secondary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.3)),
          ),
          child: Text(
            '\$$amount',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.secondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumRow(List<String> keys) {
    return Expanded(
      child: Row(
        children: keys.map((key) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _buildNumButton(key),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNumButton(String key) {
    final isBackspace = key == '\u{232B}';
    final isClear = key == 'C';

    return GestureDetector(
      onTap: () {
        if (isBackspace) {
          _backspace();
        } else if (isClear) {
          _clearAll();
        } else {
          _addDigit(key);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isClear
              ? AppTheme.dangerRed.withValues(alpha: 0.1)
              : isBackspace
                  ? Colors.grey.shade100
                  : AppTheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            key,
            style: TextStyle(
              fontSize: isBackspace ? 24 : 26,
              fontWeight: FontWeight.bold,
              color: isClear
                  ? AppTheme.dangerRed
                  : isBackspace
                      ? Colors.grey.shade700
                      : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}
