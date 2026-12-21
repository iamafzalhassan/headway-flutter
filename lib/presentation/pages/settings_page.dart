import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/di/injection_container.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/domain/entities/feed_catalog.dart';
import 'package:headway/domain/entities/feed_source.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/presentation/cubits/settings_cubit.dart';
import 'package:headway/presentation/cubits/settings_state.dart';
import 'package:headway/presentation/widgets/add_source_sheet.dart';
import 'package:headway/presentation/widgets/section_label.dart';
import 'package:headway/presentation/widgets/settings_skeleton.dart';
import 'package:headway/presentation/widgets/snack_bars.dart';
import 'package:headway/presentation/widgets/source_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(create: (_) => serviceLocator<SettingsCubit>()..load(), child: const _SettingsView());
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  final TextEditingController _muteController = TextEditingController();

  Future<void> _addMuteWord() async {
    final word = _muteController.text;
    _muteController.clear();
    await context.read<SettingsCubit>().addMuteWord(word);
  }

  Future<void> _confirmRemove(FeedSource source) async {
    final cubit = context.read<SettingsCubit>();
    final confirmed = await showDialog<bool>(
      builder: (context) => AlertDialog(
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove', maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
        content: const Text('Its stories are removed too, except bookmarked ones.'),
        title: Text('Remove ${source.name}?', maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
      context: context,
    );
    if (confirmed == true && source.id != null) await cubit.removeSource(source.id!);
  }

  Future<void> _openAddSource() => showModalBottomSheet<void>(
    builder: (_) => BlocProvider.value(value: context.read<SettingsCubit>(), child: const AddSourceSheet()),
    context: context,
    isScrollControlled: true,
  );

  @override
  void dispose() {
    _muteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<SettingsCubit, SettingsState>(
    listener: (context, state) => context.showMessage(state.errorMessage!),
    listenWhen: (previous, current) => current.errorMessage != null && previous.errorMessage != current.errorMessage && ModalRoute.of(context)?.isCurrent == true,
    builder: (context, state) {
      final cubit = context.read<SettingsCubit>();
      return PopScope<bool>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) Navigator.of(context).pop(state.sourcesChanged);
        },
        child: Scaffold(
          appBar: AppBar(title: const Text('Settings', maxLines: 1, overflow: TextOverflow.ellipsis)),
          body: state.isLoading
              ? const SettingsSkeleton()
              : ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
                  children: [
                    const SectionLabel('Keep stories for'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: Wrap(
                        runSpacing: AppSpacing.sm,
                        spacing: AppSpacing.sm,
                        children: [
                          for (final days in FeedCatalog.retentionOptions)
                            ChoiceChip(
                              label: Text('$days days', maxLines: 1, overflow: TextOverflow.ellipsis),
                              onSelected: (_) => cubit.setRetentionDays(days),
                              selected: state.retentionDays == days,
                            ),
                        ],
                      ),
                    ),
                    const SectionLabel('Mute words'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: TextField(
                        controller: _muteController,
                        decoration: InputDecoration(
                          hintText: 'Hide stories that mention…',
                          suffixIcon: IconButton(icon: const Icon(Icons.add_rounded), onPressed: _addMuteWord, tooltip: 'Add mute word'),
                        ),
                        onSubmitted: (_) => _addMuteWord(),
                        textInputAction: TextInputAction.done,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Wrap(
                        runSpacing: AppSpacing.sm,
                        spacing: AppSpacing.sm,
                        children: [
                          for (final word in state.muteWords)
                            Chip(
                              label: Text(word, maxLines: 1, overflow: TextOverflow.ellipsis),
                              onDeleted: () => cubit.removeMuteWord(word),
                            ),
                        ],
                      ),
                    ),
                    for (final category in NewsCategory.values) ...[
                      SectionLabel(category.label),
                      for (final source in state.sources.where((source) => source.category == category && source.id != null))
                        SourceTile(onChanged: (enabled) => cubit.setSourceEnabled(source.id!, enabled), onDelete: source.isDefault ? null : () => _confirmRemove(source), source: source),
                    ],
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: ElevatedButton(
                        onPressed: _openAddSource,
                        child: const Text('Add source', maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
        ),
      );
    },
  );
}
