import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../items/domain/entities/shopping_item.dart';

class ShoppingItemTile extends StatelessWidget {
  final ShoppingItem item;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onTap;

  const ShoppingItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isBought = item.status == ItemStatus.bought;
    
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            // Circular Checkbox
            InkWell(
              onTap: () => onToggle(!isBought),
              customBorder: const CircleBorder(),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isBought ? AppColors.actionGreen : AppColors.softSlate.withValues(alpha: 0.5),
                    width: 2.0,
                  ),
                  color: isBought ? AppColors.actionGreen : Colors.transparent,
                ),
                child: isBought 
                  ? const Icon(Icons.check, size: 16, color: AppColors.darkBackground)
                  : null,
              ),
            ),
            const SizedBox(width: 16),
            
            // Item Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: item.title,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: isBought ? AppColors.softSlate : Colors.white,
                            decoration: isBought ? TextDecoration.lineThrough : null,
                            decorationColor: AppColors.softSlate,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (item.quantity > 1)
                          TextSpan(
                            text: ' (x${item.quantity})',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.softSlate,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (item.notes != null && item.notes!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        item.notes!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.softSlate,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Store Pill (if exists and not bought - matching design preference generally, 
            // but might show even if bought? Design shows it on pending items)
            if (item.preferredStoreLabel != null && !isBought) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.preferredStoreLabel!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.actionGreen.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w500
                  ),
                ),
              ),
            ],
            
            // For bought items, maybe show who bought it? Design doesn't specify, sticking to simple list for bought.
             if (isBought) ...[
               // Optional: Show bought info
             ]
          ],
        ),
      ),
    );
  }
}
