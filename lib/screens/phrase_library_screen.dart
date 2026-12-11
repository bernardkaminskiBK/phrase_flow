import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../repositories/flashcard_repository.dart';
import '../theme/app_theme.dart';

class PhraseLibraryScreen extends StatefulWidget {
  const PhraseLibraryScreen({
    super.key,
    required this.repository,
    required this.onEdit,
    required this.onDeleted,
  });

  final FlashcardRepository repository;
  final Future<bool?> Function(Flashcard phrase) onEdit;
  final Future<void> Function(int id) onDeleted;

  @override
  State<PhraseLibraryScreen> createState() => _PhraseLibraryScreenState();
}

class _PhraseLibraryScreenState extends State<PhraseLibraryScreen> {
  List<Flashcard> _all = [];
  String _query = '';
  PhraseGroup? _groupFilter;
  bool _loading = true;

  List<Flashcard> get _visible {
    final query = _query.trim().toLowerCase();
    return _all
        .where(
          (phrase) =>
              (_groupFilter == null || phrase.group == _groupFilter) &&
              (query.isEmpty ||
                  phrase.hungarian.toLowerCase().contains(query) ||
                  phrase.english.toLowerCase().contains(query)),
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final phrases = await widget.repository.getAll();
    if (!mounted) return;
    setState(() {
      _all = phrases;
      _loading = false;
    });
  }

  Future<void> _edit(Flashcard phrase) async {
    if (await widget.onEdit(phrase) == true) await _load();
  }

  Future<void> _delete(Flashcard phrase) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text('Delete phrase?'),
            content: Text(
              '“${phrase.hungarian}” will be removed from your library. This cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (confirmed != true) return;
    await widget.repository.delete(phrase.id!);
    await widget.onDeleted(phrase.id!);
    await _load();
  }

  Future<void> _move(Flashcard phrase, PhraseGroup group) async {
    if (group == PhraseGroup.learning &&
        phrase.group != group &&
        _all.where((item) => item.group == PhraseGroup.learning).length >= 5) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceRaised,
          behavior: SnackBarBehavior.floating,
          content: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.accent),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Learning can contain at most 5 phrases.',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }
    await widget.repository.updateGroup(phrase.id!, group);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final phrases = _visible;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        title: const Text('Phrase Library'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _groupFilter == null && _query.trim().isEmpty
                        ? '${_all.length} stored phrases'
                        : '${phrases.length} of ${_all.length} phrases',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      hintText: 'Search Hungarian or English',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PhraseGroup?>(
                    value: _groupFilter,
                    decoration: const InputDecoration(
                      labelText: 'Filter by category',
                      prefixIcon: Icon(Icons.filter_list_rounded),
                    ),
                    items: [
                      const DropdownMenuItem<PhraseGroup?>(
                        value: null,
                        child: Text('All categories'),
                      ),
                      ...PhraseGroup.values.map(
                        (group) => DropdownMenuItem<PhraseGroup?>(
                          value: group,
                          child: Text(group.label),
                        ),
                      ),
                    ],
                    onChanged: (group) => setState(() => _groupFilter = group),
                  ),
                ],
              ),
            ),
            Expanded(
              child:
                  _loading
                      ? const Center(child: CircularProgressIndicator())
                      : phrases.isEmpty
                      ? Center(
                        child: Text(
                          _all.isEmpty
                              ? 'Your phrase library is empty.'
                              : 'No matching phrases found.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      )
                      : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                        itemCount: phrases.length,
                        itemBuilder: (context, index) {
                          final phrase = phrases[index];
                          return _PhraseTile(
                            phrase: phrase,
                            onEdit: () => _edit(phrase),
                            onDelete: () => _delete(phrase),
                            onGroupChanged: (group) => _move(phrase, group),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _PhraseAction { edit, delete }

class _PhraseTile extends StatelessWidget {
  const _PhraseTile({
    required this.phrase,
    required this.onEdit,
    required this.onDelete,
    required this.onGroupChanged,
  });
  final Flashcard phrase;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<PhraseGroup> onGroupChanged;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                phrase.hungarian,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                phrase.english,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (phrase.pattern?.isNotEmpty == true) ...[
                const SizedBox(height: 10),
                Text(
                  phrase.pattern!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              DropdownButtonFormField<PhraseGroup>(
                value: phrase.group,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  isDense: true,
                ),
                items:
                    PhraseGroup.values
                        .map(
                          (group) => DropdownMenuItem(
                            value: group,
                            child: Text(group.label),
                          ),
                        )
                        .toList(),
                onChanged: (group) {
                  if (group != null) onGroupChanged(group);
                },
              ),
            ],
          ),
        ),
        PopupMenuButton<_PhraseAction>(
          tooltip: 'Phrase actions',
          color: AppColors.surfaceRaised,
          onSelected: (action) {
            if (action == _PhraseAction.edit) {
              onEdit();
            } else {
              onDelete();
            }
          },
          itemBuilder:
              (context) => const [
                PopupMenuItem(
                  value: _PhraseAction.edit,
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Edit'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: _PhraseAction.delete,
                  child: ListTile(
                    leading: Icon(
                      Icons.delete_outline,
                      color: AppColors.danger,
                    ),
                    title: Text(
                      'Delete',
                      style: TextStyle(color: AppColors.danger),
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
        ),
      ],
    ),
  );
}
