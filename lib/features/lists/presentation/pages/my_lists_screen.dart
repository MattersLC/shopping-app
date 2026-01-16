import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../core/di/locator.dart';
import '../../../../core/presentation/widgets/app_drawer.dart';
import '../../../../core/presentation/widgets/user_avatar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/lists_bloc.dart';
import '../bloc/lists_event.dart';
import '../bloc/lists_state.dart';
import 'join_create_screen.dart';
import 'list_detail_screen.dart';
import '../widgets/shopping_list_card.dart';

class MyListsScreen extends StatelessWidget {
  const MyListsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (context) => locator<ListsBloc>()..add(LoadLists()),
      child: Builder(
        builder: (context) {
          return Scaffold(
            drawer: const AppDrawer(),
            appBar: AppBar(
              title: Text(localizations.myLists),
              actions: [
                /*IconButton(
                  icon: const Icon(Icons.store),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const StoresScreen()));
                  },
                ),*/
                Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: BlocBuilder<AuthBloc, dynamic>(
                    builder: (context, state) {
                      return UserAvatar(
                        name: state.user?.name,
                        lastName: state.user?.lastName,
                      );
                    },
                  ),
                )
              ],
            ),
            body: BlocBuilder<ListsBloc, ListsState>(
              builder: (context, state) {
                if (state.status == ListsStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == ListsStatus.failure) {
                  return Center(child: Text("Error: ${state.errorMessage}"));
                }
                
                if (state.lists.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.shopping_cart_outlined, size: 64, color: AppColors.softSlate),
                        const SizedBox(height: 16),
                        Text(localizations.noListsYet, style: const TextStyle(color: AppColors.softSlate)),
                      ],
                    ),
                  );
                }
    
                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<ListsBloc>().add(LoadLists());
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.lists.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final list = state.lists[index];
                      return ShoppingListCard(
                        list: list,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ListDetailScreen(listId: list.id, listName: list.name),
                            ),
                          ).then((_) {
                             context.read<ListsBloc>().add(LoadLists());
                          });
                        },
                      );
                    },
                  ),
                );
              },
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () async {
                final result = await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const JoinCreateScreen()),
                );
                if (result == true) {
                  context.read<ListsBloc>().add(LoadLists());
                }
              },
              child: Icon(Icons.add, color: AppColors.darkBackground),
            ),
          );
        }
      ),
    );
  }
}
