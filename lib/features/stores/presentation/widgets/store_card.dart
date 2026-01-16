import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/store.dart';

class StoreCard extends StatelessWidget {
  final Store store;
  final VoidCallback onDelete;

  const StoreCard({
    super.key,
    required this.store,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.store, color: AppColors.actionGreen),
        title: Text(store.name),
        subtitle: Text(store.address),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
