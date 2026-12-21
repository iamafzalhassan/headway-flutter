import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/presentation/cubits/settings_cubit.dart';
import 'package:headway/presentation/cubits/settings_state.dart';

class AddSourceSheet extends StatefulWidget {
  const AddSourceSheet({super.key});

  @override
  State<AddSourceSheet> createState() => _AddSourceSheetState();
}

class _AddSourceSheetState extends State<AddSourceSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();

  bool _isSaving = false;

  NewsCategory _category = NewsCategory.values.first;

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final added = await context.read<SettingsCubit>().addSource(_nameController.text, _urlController.text, _category);
    if (!mounted) return;
    if (added) {
      Navigator.of(context).pop();
    } else {
      setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.none, AppSpacing.lg, MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xxl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Add source', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleLarge),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(hintText: 'Name, e.g. Kotaku'),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          autocorrect: false,
          controller: _urlController,
          decoration: const InputDecoration(hintText: 'Feed link, e.g. https://site.com/feed'),
          keyboardType: TextInputType.url,
          onSubmitted: (_) => _isSaving ? null : _save(),
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          runSpacing: AppSpacing.sm,
          spacing: AppSpacing.sm,
          children: [
            for (final category in NewsCategory.values)
              ChoiceChip(
                label: Text(category.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                onSelected: (_) => setState(() => _category = category),
                selected: _category == category,
              ),
          ],
        ),
        BlocSelector<SettingsCubit, SettingsState, String?>(
          selector: (state) => state.errorMessage,
          builder: (context, errorMessage) => errorMessage == null
              ? const SizedBox(height: AppSpacing.lg)
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Text(errorMessage, style: context.text.bodySmall?.copyWith(color: context.colors.error)),
                ),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          child: const Text('Add source', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );
}
