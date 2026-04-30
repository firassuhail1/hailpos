import 'package:flutter/material.dart';
import 'package:pos/models/OrderType.dart';

class OrderTypeSelector extends StatelessWidget {
  final OrderType selected;
  final ValueChanged<OrderType> onChanged;

  const OrderTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _OrderTypeButton(
          label: 'DINE IN',
          icon: Icons.restaurant,
          isSelected: selected == OrderType.dineIn,
          onTap: () => onChanged(OrderType.dineIn),
        ),
        const SizedBox(width: 12),
        _OrderTypeButton(
          label: 'TAKE AWAY',
          icon: Icons.shopping_bag,
          isSelected: selected == OrderType.takeAway,
          onTap: () => onChanged(OrderType.takeAway),
        ),
      ],
    );
  }
}

class _OrderTypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _OrderTypeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? Colors.orange : Colors.grey.shade300;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? Colors.orange.shade50 : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 12),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
