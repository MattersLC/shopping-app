import 'package:flutter/material.dart';
import 'package:shopping_list_app/core/presentation/widgets/user_avatar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/list_member.dart';

class ListMembersHeader extends StatelessWidget {
  final List<ListMember> members;
  final VoidCallback? onInvite;

  const ListMembersHeader({
    super.key,
    required this.members,
    this.onInvite,
  });

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      // Show just invite button if no members (unlikely for a shared list but possible for solo list)
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            _buildInviteButton(context),
          ],
        ),
      );
    }
    
    final displayMembers = members.take(3).toList();
    final remainingCount = members.length - 3;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            height: 40,
            width: 32.0 * displayMembers.length + (remainingCount > 0 ? 32.0 : 0.0) + 16, // Approximate width calculation, but Stack is better
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: displayMembers.length,
              itemBuilder: (context, index) {
                final member = displayMembers[index];
                return Padding(
                  padding: EdgeInsets.only(right: index < displayMembers.length - 1 ? 5.0 : 0.0),
                  child: UserAvatar(
                    name: member.name,
                    lastName: member.lastName,
                    radius: 16,
                    backgroundColor: AppColors.deepNavy,
                    textColor: AppColors.pureWhite,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
          const Spacer(),
          _buildInviteButton(context),
        ],
      ),
    );
  }

  Widget _buildInviteButton(BuildContext context) {
    return TextButton(
      onPressed: onInvite,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.actionGreen,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
      child: const Text("Invite"),
    );
  }
}
