import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../../core/api/api_exception.dart';
import 'data/meal_types.dart';
import 'data/plan_entry.dart';
import 'plan_form_args.dart';
import 'plan_notifier.dart';

class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({super.key, this.args = const PlanFormArgs()});

  final PlanFormArgs args;

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _servings;
  late final TextEditingController _notes;
  late String _mealType;
  late DateTime _day;
  late bool _done;
  bool _dirty = false;
  bool _saving = false;
  bool _saved = false;

  PlanEntry? get _editing => widget.args.entry;

  @override
  void initState() {
    super.initState();
    final entry = _editing;
    _name = TextEditingController(
      text: entry?.recipeName ?? widget.args.recipeName ?? '',
    );
    _servings = TextEditingController(text: '${entry?.servings ?? 1}');
    _notes = TextEditingController(text: entry?.notes ?? '');
    final type = entry?.mealType;
    _mealType = type != null && MealTypes.all.contains(type)
        ? type
        : MealTypes.all.first;
    _day = entry?.day.toLocal() ?? DateTime.now();
    _done = entry?.done ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _servings.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty || _saved,
      onPopInvokedWithResult: _onPopInvoked,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editing == null ? 'New meal' : 'Edit meal'),
        ),
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: _markDirty,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _nameField(),
                const SizedBox(height: 16),
                _servingsField(),
                const SizedBox(height: 16),
                _mealTypeField(),
                const SizedBox(height: 16),
                _dateField(),
                const SizedBox(height: 16),
                _notesField(),
                _doneSwitch(),
                const SizedBox(height: 8),
                _saveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _nameField() {
    return TextFormField(
      controller: _name,
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: const InputDecoration(
        labelText: 'Meal name',
        border: OutlineInputBorder(),
      ),
      validator: (value) => (value == null || value.trim().isEmpty)
          ? 'Enter the meal name'
          : null,
    );
  }

  Widget _servingsField() {
    return TextFormField(
      controller: _servings,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: const InputDecoration(
        labelText: 'Servings',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        final n = int.tryParse((value ?? '').trim());
        if (n == null || n < 1 || n > 20) return 'Enter a number from 1 to 20';
        return null;
      },
    );
  }

  Widget _mealTypeField() {
    return DropdownButtonFormField<String>(
      initialValue: _mealType,
      items: [
        for (final type in MealTypes.all)
          DropdownMenuItem(value: type, child: Text(type)),
      ],
      onChanged: (value) {
        if (value == null) return;
        setState(() {
          _mealType = value;
          _dirty = true;
        });
      },
      decoration: const InputDecoration(
        labelText: 'Meal',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _dateField() {
    return TextFormField(
      key: ValueKey(_day),
      readOnly: true,
      initialValue: PlanEntry.formatDay(_day),
      onTap: _pickDate,
      decoration: const InputDecoration(
        labelText: 'Day',
        border: OutlineInputBorder(),
        suffixIcon: Icon(Icons.calendar_today),
      ),
    );
  }

  Widget _notesField() {
    return TextFormField(
      controller: _notes,
      maxLines: 3,
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: const InputDecoration(
        labelText: 'Notes (optional)',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _doneSwitch() {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Done'),
      value: _done,
      onChanged: (value) => setState(() {
        _done = value;
        _dirty = true;
      }),
    );
  }

  Widget _saveButton() {
    return FilledButton(
      onPressed: _saving ? null : _submit,
      child: _saving
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Save'),
    );
  }

  void _markDirty() {
    if (_dirty) return;
    setState(() => _dirty = true);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _day = picked;
      _dirty = true;
    });
  }

  Future<void> _onPopInvoked(bool didPop, Object? result) async {
    if (didPop) return;
    final leave = await _askDiscard();
    if (leave && mounted) Navigator.of(context).pop();
  }

  Future<bool> _askDiscard() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  PlanEntry _build() {
    final base = _editing;
    final notes = _notes.text.trim();
    return PlanEntry(
      id: base?.id ?? '',
      recipeId: base?.recipeId ?? widget.args.recipeId ?? 'custom',
      recipeName: _name.text.trim(),
      thumbUrl: base?.thumbUrl ?? widget.args.thumbUrl,
      // Полдень по UTC: в любом часовом поясе дата остаётся той же.
      day: DateTime.utc(_day.year, _day.month, _day.day, 12),
      mealType: _mealType,
      servings: int.parse(_servings.text.trim()),
      done: _done,
      notes: notes.isEmpty ? null : notes,
    );
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    final notifier = context.read<PlanNotifier>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // Сразу, до await: второй тап не отправит второй запрос.
    setState(() => _saving = true);
    try {
      final saved = await notifier.save(_build());
      if (!mounted) return;
      _saved = true;
      navigator.pop(saved);
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorText(error))));
      if (mounted) setState(() => _saving = false);
    }
  }
}
