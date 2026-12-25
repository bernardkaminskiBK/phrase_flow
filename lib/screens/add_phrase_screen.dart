import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../repositories/flashcard_repository.dart';
import '../theme/app_theme.dart';
import 'phrase_library_screen.dart';

class AddPhraseScreen extends StatefulWidget {
  const AddPhraseScreen({
    super.key,
    required this.repository,
    required this.onPhraseDeleted,
    required this.onPhraseUpdated,
    this.initialPhrase,
  });
  final FlashcardRepository repository;
  final Future<void> Function(int id) onPhraseDeleted;
  final ValueChanged<Flashcard> onPhraseUpdated;
  final Flashcard? initialPhrase;

  @override
  State<AddPhraseScreen> createState() => _AddPhraseScreenState();
}

class _AddPhraseScreenState extends State<AddPhraseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _hungarianController;
  late final TextEditingController _englishController;
  late final TextEditingController _patternController;
  bool _isSaving = false;

  bool get _isEditing => widget.initialPhrase != null;

  @override
  void initState() {
    super.initState();
    _hungarianController = TextEditingController(
      text: widget.initialPhrase?.hungarian,
    );
    _englishController = TextEditingController(
      text: widget.initialPhrase?.english,
    );
    _patternController = TextEditingController(
      text: widget.initialPhrase?.pattern,
    );
  }

  @override
  void dispose() {
    _hungarianController.dispose();
    _englishController.dispose();
    _patternController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final pattern = _patternController.text.trim();
    final original = widget.initialPhrase;
    final phrase = Flashcard(
      id: original?.id,
      hungarian: _hungarianController.text.trim(),
      english: _englishController.text.trim(),
      pattern: pattern.isEmpty ? null : pattern,
      createdAt: original?.createdAt ?? DateTime.now(),
      lastReviewedAt: original?.lastReviewedAt,
      nextReviewAt: original?.nextReviewAt,
      reviewLevel: original?.reviewLevel ?? 0,
      correctCount: original?.correctCount ?? 0,
      incorrectCount: original?.incorrectCount ?? 0,
      group: original?.group ?? PhraseGroup.unassigned,
    );
    final result =
        _isEditing
            ? await widget.repository.update(phrase)
            : await widget.repository.add(phrase);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (result == AddFlashcardResult.duplicate) {
      _showMessage('This phrase is already in your library.', isError: true);
      return;
    }

    if (_isEditing) {
      widget.onPhraseUpdated(phrase);
      Navigator.pop(context, true);
      return;
    }

    _formKey.currentState!.reset();
    _hungarianController.clear();
    _englishController.clear();
    _patternController.clear();
    FocusScope.of(context).unfocus();
    _showMessage('Phrase saved to your library.');
  }

  Future<void> _openLibrary() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder:
            (context) => PhraseLibraryScreen(
              repository: widget.repository,
              onDeleted: widget.onPhraseDeleted,
              onEdit:
                  (phrase) => Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => AddPhraseScreen(
                            repository: widget.repository,
                            onPhraseDeleted: widget.onPhraseDeleted,
                            onPhraseUpdated: widget.onPhraseUpdated,
                            initialPhrase: phrase,
                          ),
                    ),
                  ),
            ),
      ),
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Icons.info_outline_rounded : Icons.check_rounded,
                color: isError ? AppColors.danger : AppColors.success,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.surfaceRaised,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.background,
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (_isEditing) ...[
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          tooltip: 'Back',
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          _isEditing ? 'Edit phrase' : 'Add phrase',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      if (!_isEditing)
                        IconButton(
                          onPressed: _openLibrary,
                          tooltip: 'Phrase library',
                          icon: const Icon(
                            Icons.library_books_outlined,
                            color: AppColors.accent,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isEditing
                        ? 'Update the phrase without losing its learning history.'
                        : 'Build your personal language library.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PhraseField(
                          controller: _hungarianController,
                          label: 'Hungarian',
                          hint: 'Inkább itthon maradnék.',
                          textInputAction: TextInputAction.next,
                          validator: _required,
                        ),
                        const SizedBox(height: 20),
                        _PhraseField(
                          controller: _englishController,
                          label: 'English',
                          hint: "I'd rather stay home.",
                          textInputAction: TextInputAction.next,
                          validator: _required,
                        ),
                        const SizedBox(height: 20),
                        _PhraseField(
                          controller: _patternController,
                          label: 'Pattern',
                          optional: true,
                          hint: "I'd rather...",
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _save(),
                        ),
                        const SizedBox(height: 28),
                        FilledButton.icon(
                          onPressed: _isSaving ? null : _save,
                          icon:
                              _isSaving
                                  ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : Icon(
                                    _isEditing
                                        ? Icons.check_rounded
                                        : Icons.add_rounded,
                                  ),
                          label: Text(
                            _isSaving
                                ? 'Saving...'
                                : _isEditing
                                ? 'Save changes'
                                : 'Save phrase',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;
}

class _PhraseField extends StatelessWidget {
  const _PhraseField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.textInputAction,
    this.optional = false,
    this.validator,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputAction textInputAction;
  final bool optional;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          if (optional) ...[
            const SizedBox(width: 6),
            Text('(optional)', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
      const SizedBox(height: 9),
      TextFormField(
        controller: controller,
        validator: validator,
        textInputAction: textInputAction,
        onFieldSubmitted: onSubmitted,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: hint),
      ),
    ],
  );
}
