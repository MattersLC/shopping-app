import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/di/locator.dart';
import '../../../items/domain/entities/shopping_item.dart';
import '../../../items/presentation/pages/add_edit_item_screen.dart';
import '../bloc/detail/list_detail_bloc.dart';
import '../bloc/detail/list_detail_event.dart';
import '../bloc/detail/list_detail_state.dart';
import '../widgets/shopping_item_tile.dart';
import '../widgets/list_members_header.dart';
import 'share_list_screen.dart';

class ListDetailScreen extends StatefulWidget {
  final String listId;
  final String listName;

  const ListDetailScreen({required this.listId, required this.listName, super.key});

  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends State<ListDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => locator<ListDetailBloc>()..add(LoadListItems(widget.listId)),
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: AppColors.darkBackground,
            appBar: AppBar(
              title: Text(widget.listName),
            ),
            body: Stack(
              children: [
                BlocConsumer<ListDetailBloc, ListDetailState>(
                  listener: (context, state) {
                    if (state.errorMessage != null) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
                    }
                  },
                  builder: (context, state) {
                    if (state.status == ListDetailStatus.loading) {
                       return const Center(child: CircularProgressIndicator());
                    }
                    
                    final toBuy = state.items.where((i) => i.status == ItemStatus.pending).toList();
                    final bought = state.items.where((i) => i.status == ItemStatus.bought).toList();

                    return CustomScrollView(
                      slivers: [
                        // Invite / Header Section
                        SliverToBoxAdapter(
                          child: ListMembersHeader(
                            members: state.members,
                            onInvite: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ShareListScreen(
                                    listName: widget.listName,
                                    inviteCode: state.inviteCode,
                                    members: state.members,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        
                        // Pending Items
                        if (toBuy.isNotEmpty)
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final item = toBuy[index];
                                return ShoppingItemTile(
                                  item: item,
                                  onToggle: (val) {
                                    context.read<ListDetailBloc>().add(ToggleItemRequested(item.id, (val ?? false) ? ItemStatus.bought : ItemStatus.pending));
                                  },
                                  onTap: () => _navigateToEdit(context, item),
                                );
                              },
                              childCount: toBuy.length,
                            ),
                          ),
                          
                        // Completed Section Header
                        if (bought.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "COMPLETED (${bought.length})",
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: AppColors.softSlate,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      // Clear all action
                                    },
                                    child: Text(
                                      "Clear all",
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: AppColors.actionGreen,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                          
                        // Completed Items
                        if (bought.isNotEmpty)
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final item = bought[index];
                                return ShoppingItemTile(
                                  item: item,
                                  onToggle: (val) {
                                    context.read<ListDetailBloc>().add(ToggleItemRequested(item.id, (val ?? false) ? ItemStatus.bought : ItemStatus.pending));
                                  },
                                  onTap: () => _navigateToEdit(context, item),
                                );
                              },
                              childCount: bought.length,
                            ),
                          ),
                          
                        // Bottom Spacer
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 100),
                        ),
                      ],
                    );
                  },
                ),
                
                // Bottom Quick Add Bar
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _buildBottomBar(context),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: AppColors.darkBackground,
        border: Border(top: BorderSide(color: AppColors.darkSurface)),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: "Add item...",
          border: InputBorder.none,
          hintStyle: TextStyle(color: AppColors.softSlate),
          filled: true,
          fillColor: AppColors.darkSurface,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(50)),
            borderSide: BorderSide(color: AppColors.darkSurface, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(50)),
            borderSide: BorderSide(color: AppColors.actionGreen, width: 1.5),
          ),
          prefixIcon: Icon(Icons.shopping_cart_outlined, color: AppColors.softSlate),
          suffixIcon: IconButton(
            icon: Icon(controller.text.isNotEmpty ? Icons.arrow_upward : Icons.add, color: AppColors.darkBackground), // Icon color
            style: IconButton.styleFrom(
              backgroundColor: AppColors.actionGreen,
              padding: const EdgeInsets.all(8),
            ),
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<ListDetailBloc>().add(QuickAddItemRequested(controller.text));
                controller.clear();
              } else {
                  // Navigate to full add screen if empty?
                _navigateToAdd(context);
              }
            },
          ),
        ),
        style: const TextStyle(color: Colors.white),
        textInputAction: TextInputAction.done,
        onSubmitted: (value) {
          if (value.isNotEmpty) {
            context.read<ListDetailBloc>().add(QuickAddItemRequested(value));
            controller.clear();
          }
        },
      ),
    );
  }

  Future<void> _navigateToEdit(BuildContext context, ShoppingItem item) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddEditItemScreen(listId: widget.listId, item: item)),
    );
    if (result == true) {
      // ignore: use_build_context_synchronously
      context.read<ListDetailBloc>().add(LoadListItems(widget.listId));
    }
  }

  Future<void> _navigateToAdd(BuildContext context) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddEditItemScreen(listId: widget.listId)),
    );
    if (result == true) {
      // ignore: use_build_context_synchronously
      context.read<ListDetailBloc>().add(LoadListItems(widget.listId));
    }
  }
}
