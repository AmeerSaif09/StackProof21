import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../db/database_helper.dart';
import '../models/project.dart';
import '../widgets/status_chip.dart';
import 'add_edit_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final Project project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  late Project _project;

  @override
  void initState() {
    super.initState();
    _project = widget.project;
  }

  Future<void> _edit() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddEditScreen(existing: _project)),
    );
    if (changed == true) {
      final refreshed = await DatabaseHelper.instance.getProjects();
      final match = refreshed.where((p) => p.id == _project.id);
      if (match.isNotEmpty && mounted) {
        setState(() => _project = match.first);
      }
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete project?'),
        content: Text('"${_project.title}" will be permanently removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await DatabaseHelper.instance.deleteProject(_project.id);
      if (mounted) Navigator.pop(context, true);
    }
  }

  Widget _section(String title, String content) {
    if (content.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                  letterSpacing: 0.5)),
          const SizedBox(height: 6),
          Text(content, style: const TextStyle(fontSize: 15, height: 1.4)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('MMM d, yyyy');
    final dateRange = _project.endDate != null
        ? '${dateFmt.format(_project.startDate)} - ${dateFmt.format(_project.endDate!)}'
        : '${dateFmt.format(_project.startDate)} - Present';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project details'),
        actions: [
          IconButton(onPressed: _edit, icon: const Icon(Icons.edit_outlined)),
          IconButton(
              onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(_project.title,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
              ),
              StatusChip(status: _project.status),
            ],
          ),
          if (_project.role.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(_project.role,
                style: TextStyle(fontSize: 15, color: Colors.grey.shade700)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade600),
              const SizedBox(width: 5),
              Text(dateRange,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 20),
          _section('DESCRIPTION', _project.description),
          if (_project.tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('TECH STACK',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade600,
                          letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _project.tags
                        .map((t) => Chip(
                              label: Text(t),
                              backgroundColor: Colors.indigo.shade50,
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          _section('ACHIEVEMENTS / NOTES', _project.achievements),
          if (_project.link.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('LINK',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade600,
                          letterSpacing: 0.5)),
                  const SizedBox(height: 6),
                  SelectableText(_project.link,
                      style: const TextStyle(
                          fontSize: 14,
                          color: Colors.indigo,
                          decoration: TextDecoration.underline)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
