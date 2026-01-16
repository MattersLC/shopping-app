import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping_list_app/core/presentation/widgets/user_avatar.dart';
import '../../../../core/di/locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/shopping_item.dart';
import '../bloc/add_edit_item_bloc.dart';

class AddEditItemScreen extends StatefulWidget {
  final String listId;
  final ShoppingItem? item;

  const AddEditItemScreen({required this.listId, this.item, super.key});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  int _quantity = 1;
  String? _selectedStoreKey;
  String? _selectedStoreLabel;
  String _assignedUserId = 'me'; // Default to 'Me' currently, will map to actual ID

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      _titleController.text = widget.item!.title;
      _quantity = widget.item!.quantity;
      _noteController.text = widget.item!.notes ?? '';
      _selectedStoreKey = widget.item!.preferredStoreKey;
      _selectedStoreLabel = widget.item!.preferredStoreLabel;
      _assignedUserId = widget.item!.preferredBuyerUserId ?? 'me';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.item != null;
    return BlocProvider(
      create: (context) => locator<AddEditItemBloc>()..add(LoadAddEditData(widget.listId)),
      child: Stack(
        children: [
          BlocConsumer<AddEditItemBloc, AddEditItemState>(
            listener: (context, state) async {
              if (state.status == AddEditItemStatus.success) {
                   // Introduce a small delay to show the success animation before popping
                    await Future.delayed(const Duration(milliseconds: 1000));
                    if (context.mounted) {
                      Navigator.pop(context, true);
                    }
              } else if (state.status == AddEditItemStatus.failure) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage ?? "Error")));
              }
            },
            builder: (context, state) {
              final isSuccess = state.status == AddEditItemStatus.success;
              return Stack(
                children: [
                   // Main Content
                   Scaffold(
                     // ... (keep existing scaffold content but disable interaction if success)
                     backgroundColor: AppColors.darkBackground, 
                     appBar: AppBar(
                       // ... (existing app bar)
                        title: Text(isEditing ? "Edit Item" : "Add New Item", style: const TextStyle(fontWeight: FontWeight.bold)),
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                     ),
                     // Wrap body in IgnorePointer if success to prevent interaction
                     body: IgnorePointer(
                       ignoring: isSuccess,
                       child: SingleChildScrollView(
                         // ... (rest of body)

              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name Input
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      hintText: "What do you need to buy?",
                      hintStyle: TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: AppColors.darkSurface,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(color: AppColors.darkSurface, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(color: AppColors.actionGreen, width: 1.5),
                      ),
                      suffixIcon: Icon(Icons.history, color: Colors.grey),
                    ),
                    onTapOutside: (event) => FocusScope.of(context).unfocus(),
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  const SizedBox(height: 24),

                  // Quantity Section
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.darkSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppColors.softGreen,
                          child: Icon(Icons.shopping_basket, color: AppColors.actionGreen),
                        ),
                        const SizedBox(width: 12),
                        const Text("Quantity", style: TextStyle(color: Colors.white, fontSize: 16)),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: AppColors.darkBackground,
                          ),
                          child: Row(
                            children: [
                              _buildQuantityButton(Icons.remove, () {
                                if (_quantity > 1) setState(() => _quantity--);
                              }),
                              const SizedBox(width: 16),
                              Text("$_quantity", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 16),
                              _buildQuantityButton(Icons.add, () {
                                setState(() => _quantity++);
                              }, isAdd: true),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Preferred Store
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("PREFERRED STORE", style: _sectionHeaderStyle),
                      const Text("Edit List", style: TextStyle(color: AppColors.actionGreen, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (state.stores.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text("No stores available", style: TextStyle(color: Colors.grey)),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2.5,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: state.stores.length + 1, // +1 for "Any Store" or "New"
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          // "Any Store" option
                           return _buildStoreCard(
                             label: "Any Store",
                             icon: Icons.store,
                             isSelected: _selectedStoreKey == null || _selectedStoreKey == 'any',
                             onTap: () {
                               setState(() {
                                 _selectedStoreKey = 'any';
                                 _selectedStoreLabel = 'Any Store';
                               });
                             },
                           );
                        }
                        final store = state.stores[index - 1]; // Adjust index
                        final isSelected = _selectedStoreKey == store.id;
                        return _buildStoreCard(
                          label: store.name,
                          icon: Icons.location_on, // Or custom icon if available
                          isSelected: isSelected,
                          onTap: () {
                            setState(() {
                              _selectedStoreKey = store.id;
                              _selectedStoreLabel = store.name;
                            });
                          },
                        );
                      },
                    ),
                  const SizedBox(height: 24),

                  // Assign To
                  Text("ASSIGN TO", style: _sectionHeaderStyle),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (state.members.isEmpty)
                         const Padding(padding: EdgeInsets.only(right: 16), child: Text("No members", style: TextStyle(color: Colors.grey))),
                      ...state.members.map((member) {
                        final isSelected = _assignedUserId == member.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: GestureDetector(
                            onTap: () => setState(() => _assignedUserId = member.id),
                            child: Column(
                              children: [
                                Stack(
                                  children: [
                                    UserAvatar(
                                      name: member.name,
                                      lastName: member.lastName,
                                      radius: 24,
                                      backgroundColor: AppColors.deepNavy,
                                      textColor: AppColors.pureWhite,
                                    ),
                                    if (isSelected)
                                      const Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: CircleAvatar(
                                          radius: 8,
                                          backgroundColor: AppColors.actionGreen,
                                          child: Icon(Icons.check, size: 10, color: Colors.black),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  member.name, 
                                  style: TextStyle(
                                    color: isSelected ? AppColors.actionGreen : Colors.grey, 
                                    fontSize: 12
                                  )
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Notes
                  Row(
                    children: [
                      Text("NOTES", style: _sectionHeaderStyle),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: const Color(0xFF2C2C2C), borderRadius: BorderRadius.circular(4)),
                        child: const Text("Optional", style: TextStyle(color: Colors.grey, fontSize: 10)),
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: "Any specific details? e.g. 'Get the organic one'",
                      hintStyle: TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: AppColors.darkSurface,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(color: AppColors.darkSurface, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(color: AppColors.actionGreen, width: 1.5),
                      ),
                    ),
                    onTapOutside: (event) => FocusScope.of(context).unfocus(),
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  const SizedBox(height: 32),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.actionGreen,
                        foregroundColor: Colors.black, // Dark text on green button as per design
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: () => _submit(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(isEditing ? Icons.save : Icons.add_shopping_cart, color: Colors.black),
                          const SizedBox(width: 8),
                          Text(
                            isEditing ? "Save Changes" : "Add to List",
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  ),
          // Success Overlay
          BlocBuilder<AddEditItemBloc, AddEditItemState>(
            builder: (context, state) {
              if (state.status != AddEditItemStatus.success) return const SizedBox.shrink();
              return Container(
                color: Colors.black54,
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: AppColors.actionGreen,
                            size: 64,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  TextStyle get _sectionHeaderStyle => const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.0);

  Widget _buildQuantityButton(IconData icon, VoidCallback onPressed, {bool isAdd = false}) {
    return IconButton(
      color: isAdd ? Colors.black : Colors.white,
      style: IconButton.styleFrom(
        backgroundColor: isAdd ? AppColors.actionGreen : AppColors.darkSurface,
        shape: const CircleBorder(),
      ),
      icon: Icon(icon, size: 20),
      onPressed: onPressed,
      padding: EdgeInsets.zero,
    );
  }

  Widget _buildStoreCard({required String label, required IconData icon, required bool isSelected, required VoidCallback onTap, bool isNew = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: AppColors.actionGreen, width: 2) : (isNew ? Border.all(color: Colors.grey, width: 1) : null),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: isSelected ? AppColors.actionGreen : (isNew ? Colors.grey : Colors.white70)),
                const SizedBox(height: 4),
                Text(label, style: const TextStyle(color: Colors.white, fontSize: 12), textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
              ],
            ),
            if (isSelected)
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.check_circle, color: AppColors.actionGreen, size: 16),
              ),
          ],
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    if (_titleController.text.isEmpty) return;
    
    final bloc = context.read<AddEditItemBloc>(); 

    if (widget.item != null) {
        final updatedItem = widget.item!.copyWith(
          title: _titleController.text,
          quantity: _quantity,
          notes: _noteController.text.isNotEmpty ? _noteController.text : null,
          preferredStoreKey: _selectedStoreKey,
          preferredStoreLabel: _selectedStoreLabel,
          preferredBuyerUserId: _assignedUserId,
          listId: widget.listId,
        );
        bloc.add(EditItemSubmitted(updatedItem));
    } else {
        bloc.add(AddItemSubmitted(
          listId: widget.listId,
          title: _titleController.text,
          quantity: _quantity,
          preferredStoreKey: _selectedStoreKey,
          preferredStoreLabel: _selectedStoreLabel,
          preferredBuyerUserId: _assignedUserId,
          note: _noteController.text.isNotEmpty ? _noteController.text : null,
        ));
    }
  }
}
