import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/list_member.dart';
import '../../../../core/presentation/widgets/user_avatar.dart';

class ShareListScreen extends StatelessWidget {
  final String listName;
  final String inviteCode;
  final List<ListMember> members;

  const ShareListScreen({
    required this.listName,
    required this.inviteCode,
    required this.members,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Share List",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share, color: Colors.white),
            onPressed: () {
              // Share functionality placeholder
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // QR Placeholder
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.actionGreen.withValues(alpha: 0.2), // Updated to withValues
                        blurRadius: 20,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: Center(
                    // Grid-like placeholder logic or image
                     child: Stack(
                       alignment: Alignment.center,
                       children: [
                         // Simple grid visualization
                         GridView.builder(
                           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                             crossAxisCount: 5,
                             mainAxisSpacing: 2,
                             crossAxisSpacing: 2,
                           ),
                           itemCount: 25,
                           padding: const EdgeInsets.all(16),
                           physics: const NeverScrollableScrollPhysics(),
                           itemBuilder: (context, index) {
                             // Pattern logic: random-ish filled squares
                             final bool isFilled = (index * 7) % 3 == 0 || (index * 3) % 2 == 0;
                             if (index == 12) return const SizedBox.shrink(); // Center empty for logo
                             return Container(
                               decoration: BoxDecoration(
                                 color: isFilled ? AppColors.darkBackground : Colors.transparent,
                                 border: isFilled ? null : Border.all(color: Colors.grey.withValues(alpha: 0.2)), // Updated to withValues
                                 borderRadius: BorderRadius.circular(4),
                               ),
                             );
                           },
                         ),
                         // Center Logo/Icon
                         Container(
                           width: 60,
                           height: 60,
                           decoration: BoxDecoration(
                             color: AppColors.actionGreen,
                             borderRadius: BorderRadius.circular(16),
                             boxShadow: [
                               BoxShadow(
                                 color: Colors.black.withValues(alpha: 0.2), // Updated to withValues
                                 blurRadius: 8,
                               )
                             ],
                           ),
                           child: const Icon(Icons.shopping_basket, color: Colors.white, size: 30),
                         ),
                       ],
                     ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                const Text(
                  "Invite code",
                  style: TextStyle(color: AppColors.softSlate, fontSize: 14),
                ),
                
                const SizedBox(height: 12),
                
                // Invite Code Box
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: inviteCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Code copied to clipboard')),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurface, // Darker pill
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.softSlate.withValues(alpha: 0.1)), // Updated to withValues
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          inviteCode.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.actionGreen,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Icon(Icons.copy, color: AppColors.softSlate, size: 20),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Text(
                  "Scan to instantly join \"$listName\"\nshopping list", // Escaped listName
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.softSlate, fontSize: 13),
                ),
                
                const SizedBox(height: 40),
                
                // Members Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "List Members",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.actionGreen.withValues(alpha: 0.1), // Updated to withValues
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "${members.length} TOTAL",
                        style: const TextStyle(
                          color: AppColors.actionGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Members List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final isOwner = member.role.toLowerCase() == 'owner';
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12), // Spacing between rows
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          UserAvatar(
                            name: member.name,
                            lastName: member.lastName,
                            radius: 24,
                            backgroundColor: (index % 2 == 0) // Alternating colors for variety logic
                                ? const Color(0xFFFFD180) 
                                : const Color(0xFF80CBC4),
                            textColor: Colors.black87,
                            fontSize: 16,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      "${member.name} ${member.lastName}",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (isOwner) ...[
                                      const SizedBox(width: 8),
                                      const SizedBox(width: 4), // Spacer
                                    ]
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                     Text(
                                       member.role.toUpperCase(),
                                       style: const TextStyle(
                                         color: AppColors.softSlate,
                                         fontSize: 11,
                                         fontWeight: FontWeight.bold
                                       ),
                                     ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (isOwner)
                             Container(
                               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                               decoration: BoxDecoration(
                                 color: AppColors.actionGreen.withValues(alpha: 0.2), // Updated to withValues
                                 borderRadius: BorderRadius.circular(4),
                               ),
                               child: const Text(
                                 "OWNER",
                                 style: TextStyle(
                                   color: AppColors.actionGreen,
                                   fontSize: 10,
                                   fontWeight: FontWeight.bold,
                                 ),
                               ),
                             ),
                        ],
                      ),
                    );
                  },
                ),
                
                const SizedBox(height: 100), // Bottom padding for button
              ],
            ),
          ),
          
          // Bottom Button
          Positioned(
            left: 24,
            right: 24,
            bottom: 32,
            child: SizedBox(
               width: double.infinity,
               child: ElevatedButton.icon(
                 onPressed: () {
                   // Mock contact invite
                 },
                 icon: const Icon(Icons.person_add, color: Colors.black),
                 label: const Text(
                   "Invite via Contacts",
                   style: TextStyle(
                     color: Colors.black,
                     fontWeight: FontWeight.bold,
                     fontSize: 16
                   ),
                 ),
                 style: ElevatedButton.styleFrom(
                   backgroundColor: AppColors.actionGreen,
                   padding: const EdgeInsets.symmetric(vertical: 16),
                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                   elevation: 0,
                 ),
               ),
            ),
          ),
        ],
      ),
    );
  }
}
