import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/l10n/app_localizations.dart';
import 'package:flutter_application_1/models/training.dart';
import 'package:flutter_application_1/widgets/custom_button.dart';
import 'package:flutter_application_1/widgets/language_switch_button.dart';

class TrainingFormScreen extends StatefulWidget {
  const TrainingFormScreen({super.key, this.session});

  final Training? session;

  @override
  State<TrainingFormScreen> createState() => _TrainingFormScreenState();
}

class _TrainingFormScreenState extends State<TrainingFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _focusAreaController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _durationController;
  late final TextEditingController _dateController;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final session = widget.session;
    _selectedDate = session?.date ?? DateTime.now();
    _titleController = TextEditingController(text: session?.title);
    _focusAreaController = TextEditingController(text: session?.focusArea);
    _descriptionController = TextEditingController(text: session?.description);
    _durationController = TextEditingController(
      text: session == null ? '' : '${session.durationMinutes}',
    );
    _dateController = TextEditingController(text: _formatDate(_selectedDate));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _focusAreaController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required'.tr(context);
    }
    return null;
  }

  String? _durationValidator(String? value) {
    final duration = int.tryParse(value?.trim() ?? '');
    if (duration == null || duration <= 0) {
      return 'Enter a positive duration'.tr(context);
    }
    return null;
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (!mounted || pickedDate == null) return;

    setState(() {
      _selectedDate = pickedDate;
      _dateController.text = _formatDate(pickedDate);
    });
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final existingSession = widget.session;
    final session = Training(
      id: existingSession?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      focusArea: _focusAreaController.text.trim(),
      date: _selectedDate,
      description: _descriptionController.text.trim(),
      durationMinutes: int.parse(_durationController.text.trim()),
    );
    Navigator.of(context).pop(session);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.session != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          (isEditing ? 'Edit Training Session' : 'Add Training Session').tr(
            context,
          ),
        ),
        actions: const <Widget>[LanguageSwitchButton()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Title'.tr(context),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      validator: _requiredValidator,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _focusAreaController,
                      decoration: InputDecoration(
                        labelText: 'Focus area'.tr(context),
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      validator: _requiredValidator,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: () => _pickDate(),
                      decoration: InputDecoration(
                        labelText: 'Date'.tr(context),
                        suffixIcon: const Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _durationController,
                      decoration: InputDecoration(
                        labelText: 'Duration (minutes)'.tr(context),
                      ),
                      keyboardType: TextInputType.number,
                      validator: _durationValidator,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description (optional)'.tr(context),
                      ),
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      label: isEditing ? 'Update Session' : 'Create Session',
                      icon: isEditing ? Icons.save_outlined : Icons.add_task,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
