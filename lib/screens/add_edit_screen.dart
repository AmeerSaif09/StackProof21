import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../db/database_helper.dart';
import '../models/project.dart';

class AddEditScreen extends StatefulWidget {
  final Project? existing;

  const AddEditScreen({super.key, this.existing});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _roleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _techCtrl;
  late final TextEditingController _linkCtrl;
  late final TextEditingController _achievementsCtrl;

  ProjectStatus _status = ProjectStatus.planning;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _titleCtrl = TextEditingController(text: p?.title ?? '');
    _roleCtrl = TextEditingController(text: p?.role ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _techCtrl = TextEditingController(text: p?.techStack ?? '');
    _linkCtrl = TextEditingController(text: p?.link ?? '');
    _achievementsCtrl = TextEditingController(text: p?.achievements ?? '');
    _status = p?.status ?? ProjectStatus.planning;
    _startDate = p?.startDate ?? DateTime.now();
    _endDate = p?.endDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _roleCtrl.dispose();
    _descCtrl.dispose();
    _techCtrl.dispose();
    _linkCtrl.dispose();
    _achievementsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : (_endDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final project = Project(
      id: widget.existing?.id ?? const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      role: _roleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      techStack: _techCtrl.text.trim(),
      status: _status,
      startDate: _startDate,
      endDate: _endDate,
      link: _linkCtrl.text.trim(),
      achievements: _achievementsCtrl.text.trim(),
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );

    if (_isEditing) {
      await DatabaseHelper.instance.updateProject(project);
    } else {
      await DatabaseHelper.instance.insertProject(project);
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('MMM d, yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Project' : 'New Project'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Project title *',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _roleCtrl,
              decoration: const InputDecoration(
                labelText: 'Your role (e.g. Lead Developer)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _techCtrl,
              decoration: const InputDecoration(
                labelText: 'Tech stack (comma separated)',
                hintText: 'Flutter, SQLite, Dart',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<ProjectStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: ProjectStatus.values
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v!),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(isStart: true),
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text('Start: ${dateFmt.format(_startDate)}'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(isStart: false),
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      _endDate == null
                          ? 'End: Present'
                          : 'End: ${dateFmt.format(_endDate!)}',
                    ),
                  ),
                ),
              ],
            ),
            if (_endDate != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _endDate = null),
                  child: const Text('Clear end date (mark as ongoing)'),
                ),
              ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _linkCtrl,
              decoration: const InputDecoration(
                labelText: 'Link (repo / demo / portfolio)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _achievementsCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Achievements / professional notes',
                hintText: 'Impact, metrics, awards, lessons learned...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(_isEditing ? 'Save changes' : 'Add project'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
