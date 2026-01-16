import 'package:flutter/material.dart';
import 'package:shopping_list_app/core/presentation/widgets/user_avatar.dart';
import 'package:shopping_list_app/core/presentation/widgets/relative_time_label.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/shopping_list.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ShoppingListCard extends StatelessWidget {
  final ShoppingList list;
  final VoidCallback onTap;

  const ShoppingListCard({
    super.key, 
    required this.list, 
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final progress = list.totalItemsCount == 0 
        ? 0.0 
        : list.completedItemsCount / list.totalItemsCount;
        
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.darkSurface,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RelativeTimeLabel(
              date: list.createdAt,
              prefix: localizations.created,
              style: const TextStyle(fontSize: 10, color: AppColors.softSlate, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              list.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(localizations.progress, style: TextStyle(color: AppColors.softSlate)),
                Text(
                  "${list.completedItemsCount}/${list.totalItemsCount} done",
                  style: const TextStyle(color: AppColors.actionGreen, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.actionGreen.withValues(alpha: 0.2),
              color: AppColors.actionGreen,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Avatars overlap
                SizedBox(
                  height: 32,
                  width: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: list.members.length,
                    itemBuilder: (context, index) {
                      final member = list.members[index];
                      return Padding(
                        padding: EdgeInsets.only(right: index < list.members.length - 1 ? 5.0 : 0.0),
                        child: UserAvatar(
                          name: member.name,
                          lastName: member.lastName,
                          radius: 16,
                          backgroundColor: AppColors.actionGreen.withValues(alpha: 0.2),
                          textColor: AppColors.pureWhite,
                          fontSize: 10,
                        ),
                      );
                    },
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.actionGreen.withValues(alpha: 0.2),
                    foregroundColor: AppColors.actionGreen,
                    elevation: 0,
                    //side: const BorderSide(color: AppColors.actionGreen),
                  ),
                  child: Text(localizations.viewList),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
