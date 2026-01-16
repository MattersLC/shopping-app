import 'package:flutter/material.dart';
import '../../../../core/di/locator.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:shopping_list_app/core/presentation/widgets/text_divider.dart';
import '../bloc/lists_bloc.dart';
import '../bloc/lists_event.dart';
import '../bloc/lists_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class JoinCreateScreen extends StatefulWidget {
  const JoinCreateScreen({super.key});

  @override
  State<JoinCreateScreen> createState() => _JoinCreateScreenState();
}

class _JoinCreateScreenState extends State<JoinCreateScreen> {
  final _joinCodeController = TextEditingController();
  final _createNameController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // Note: Bloc usage logic remains same as discussed in original file (should eventually be lifted)
    final localizations = AppLocalizations.of(context)!;
    
    return BlocProvider(
      create: (context) => locator<ListsBloc>(),
      child: BlocConsumer<ListsBloc, ListsState>(
        listener: (context, state) {
          if (state.actionStatus == ListsStatus.success) {
            Navigator.pop(context, true);
          } else if (state.actionStatus == ListsStatus.failure) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? "Error occurred")),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state.actionStatus == ListsStatus.loading;
          
          return Scaffold(
            appBar: AppBar(title: Text(localizations.joinOrCreateList)),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.welcomeAboard,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizations.welcomeCreateSubtitle,
                    style: const TextStyle(color: AppColors.softSlate, fontSize: 16),
                  ),
                  const SizedBox(height: 50),
                  
                  Row(
                    children: [
                      const Icon(Icons.group_add, color: AppColors.actionGreen),
                      const SizedBox(width: 8),
                      Text(
                        localizations.haveInviteCode,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(localizations.enterInviteCode, style: const TextStyle(color: AppColors.softSlate)),
                  const SizedBox(height: 16),
                  
                  _CodeInput(
                    controller: _joinCodeController,
                    onChanged: (value) {
                      context.read<ListsBloc>().add(JoinCodeChanged(value));
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (state.isJoinFormValid && !isLoading) ? () {
                        context.read<ListsBloc>().add(JoinListRequested());
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.actionGreen,
                        foregroundColor: AppColors.darkBackground,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isLoading && state.isJoinFormValid
                          ? const SizedBox(
                              height: 20, 
                              width: 20, 
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.darkBackground)
                            )
                          : Text(localizations.joinGroup, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 48),
                  TextDivider(text: localizations.or),
                  const SizedBox(height: 48), 
                  Text(
                    localizations.startFresh,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.darkElevated,
                          AppColors.darkElevated.withValues(alpha: 0.8), 
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.softSlate.withValues(alpha: 0.1)),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.actionGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.add_shopping_cart, color: Colors.black),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    localizations.createNewList,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  Text(
                                    localizations.createListSubtitle,
                                    style: const TextStyle(color: AppColors.softSlate, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _createNameController,
                          onChanged: (value) {
                             context.read<ListsBloc>().add(CreateNameChanged(value));
                          },
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: localizations.listNameHint,
                            hintStyle: const TextStyle(color: AppColors.softSlate),
                            filled: true,
                            fillColor: Colors.black.withValues(alpha: 0.3),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: (state.isCreateFormValid && !isLoading) ? () {
                              context.read<ListsBloc>().add(CreateListRequested());
                            } : null,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide(
                                color: state.isCreateFormValid 
                                  ? AppColors.actionGreen 
                                  : AppColors.softSlate.withValues(alpha: 0.3)
                              ),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              backgroundColor: Colors.transparent, 
                            ),
                            child: isLoading && state.isCreateFormValid
                                ? const SizedBox(
                                    height: 20, 
                                    width: 20, 
                                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.actionGreen)
                                  )
                                : Text(
                                    localizations.createNewList, 
                                    style: TextStyle(
                                      color: state.isCreateFormValid 
                                        ? AppColors.actionGreen 
                                        : AppColors.softSlate
                                    )
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CodeInput extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  const _CodeInput({required this.controller, this.onChanged});

  @override
  State<_CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<_CodeInput> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(_focusNode);
      },
      child: Stack(
        children: [
          // Hidden TextField to capture input
          Opacity(
            opacity: 0,
            child: TextField(
              controller: widget.controller,
              focusNode: _focusNode,
              maxLength: 6,
              keyboardType: TextInputType.number,
              onChanged: widget.onChanged,
              decoration: const InputDecoration(counterText: ""),
            ),
          ),
          // Visible Boxes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) {
              final text = widget.controller.text;
              final char = index < text.length ? text[index] : "";
              final isFocused = _focusNode.hasFocus && index == text.length;
              
              return Container(
                width: 45,
                height: 55,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.darkElevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isFocused ? AppColors.actionGreen : AppColors.softSlate.withOpacity(0.3),
                    width: isFocused ? 2 : 1,
                  ),
                ),
                child: Text(
                  char,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}