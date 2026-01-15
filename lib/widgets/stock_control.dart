import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Premium stock control widget with gradient buttons
class StockControl extends StatelessWidget {
  final int currentStock;
  final Function(int) onStockChange;
  final bool isCompact;

  const StockControl({
    super.key,
    required this.currentStock,
    required this.onStockChange,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: EdgeInsets.all(isCompact ? 12 : 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrement Button
          _buildButton(
            icon: Icons.remove_rounded,
            gradient: AppTheme.dangerGradient,
            onPressed: currentStock > 0 
                ? () => onStockChange(-1) 
                : null,
          ),
          // Stock Display
          Container(
            constraints: BoxConstraints(minWidth: isCompact ? 80 : 100),
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 16 : 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$currentStock',
                  style: TextStyle(
                    fontSize: isCompact ? 32 : 42,
                    fontWeight: FontWeight.w800,
                    color: _getStockColor(currentStock),
                    letterSpacing: -1,
                  ),
                ),
                if (!isCompact)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStockColor(currentStock).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getStockLabel(currentStock),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _getStockColor(currentStock),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Increment Button
          _buildButton(
            icon: Icons.add_rounded,
            gradient: AppTheme.successGradient,
            onPressed: () => onStockChange(1),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required Gradient gradient,
    VoidCallback? onPressed,
  }) {
    final isEnabled = onPressed != null;
    
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(isCompact ? 12 : 16),
        decoration: BoxDecoration(
          gradient: isEnabled ? gradient : null,
          color: isEnabled ? null : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(isCompact ? 12 : 14),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: (gradient.colors.first).withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: isCompact ? 24 : 28,
        ),
      ),
    );
  }

  Color _getStockColor(int stock) {
    if (stock <= 0) return AppTheme.errorColor;
    if (stock < 10) return AppTheme.warningColor;
    return AppTheme.successColor;
  }

  String _getStockLabel(int stock) {
    if (stock <= 0) return 'Out of Stock';
    if (stock < 10) return 'Low Stock';
    return 'In Stock';
  }
}
