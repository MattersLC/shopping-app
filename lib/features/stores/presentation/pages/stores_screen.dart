import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../core/di/locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/stores_bloc.dart';
import '../widgets/store_card.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => locator<StoresBloc>()..add(LoadStores()),
      child: Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context)!.myStores)),
        body: BlocConsumer<StoresBloc, StoresState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            }
          },
          builder: (context, state) {
            if (state.status == StoresStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.stores.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.store_mall_directory_outlined, size: 64, color: AppColors.softSlate),
                    const SizedBox(height: 16),
                    Text(AppLocalizations.of(context)!.noStoresYet, style: const TextStyle(color: AppColors.softSlate)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _showAddStoreDialog(context),
                      child: Text(AppLocalizations.of(context)!.addStore),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.stores.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final store = state.stores[index];
                return StoreCard(
                  store: store,
                  onDelete: () {
                     context.read<StoresBloc>().add(DeleteStoreRequested(store.id));
                  },
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddStoreDialog(context),
          child: const Icon(Icons.add_location),
          backgroundColor: AppColors.actionGreen,
        ),
      ),
    );
  }

  void _showAddStoreDialog(BuildContext context) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final latController = TextEditingController();
    final lngController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return BlocProvider.value(
          value: context.read<StoresBloc>(), // Use the existing bloc
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom, left: 16, right: 16, top: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppLocalizations.of(context)!.addStore, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(controller: nameController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.storeName)),
                TextField(controller: addressController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.address)),
                Row(
                  children: [
                    Expanded(child: TextField(controller: latController, decoration: InputDecoration(labelText: "${AppLocalizations.of(context)!.latitude} (e.g. 37.7)"))),
                    const SizedBox(width: 16),
                    Expanded(child: TextField(controller: lngController, decoration: InputDecoration(labelText: "${AppLocalizations.of(context)!.longitude} (e.g. -122.4)"))),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                     final name = nameController.text;
                     final address = addressController.text;
                     final lat = double.tryParse(latController.text) ?? 0.0;
                     final lng = double.tryParse(lngController.text) ?? 0.0;
                     
                     if (name.isNotEmpty) {
                        context.read<StoresBloc>().add(AddStoreRequested(
                          name: name,
                          address: address,
                          latitude: lat,
                          longitude: lng,
                        ));
                        Navigator.pop(sheetContext);
                     }
                  },
                  child: Text(AppLocalizations.of(context)!.addStore),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      }
    );
  }
}
