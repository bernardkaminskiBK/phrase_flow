import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../repositories/flashcard_repository.dart';
import '../theme/app_theme.dart';

class AddPhraseScreen extends StatefulWidget {
  const AddPhraseScreen({super.key, required this.repository});
  final FlashcardRepository repository;

  @override
  State<AddPhraseScreen> createState() => _AddPhraseScreenState();
}

class _AddPhraseScreenState extends State<AddPhraseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hungarianController = TextEditingController();
  final _englishController = TextEditingController();
  final _patternController = TextEditingController();
  bool _isSaving = false;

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
    final result = await widget.repository.add(
      Flashcard(
        hungarian: _hungarianController.text.trim(),
        english: _englishController.text.trim(),
        pattern: pattern.isEmpty ? null : pattern,
        createdAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (result == AddFlashcardResult.duplicate) {
      _showMessage('This phrase is already in your library.', isError: true);
      return;
    }

    _formKey.currentState!.reset();
    _hungarianController.clear();
    _englishController.clear();
    _patternController.clear();
    FocusScope.of(context).unfocus();
    _showMessage('Phrase saved to your library.');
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
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: AppColors.surfaceRaised,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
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
                Text(
                  'Add phrase',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Build your personal language library.',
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
                                : const Icon(Icons.add_rounded),
                        label: Text(_isSaving ? 'Saving...' : 'Save phrase'),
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
