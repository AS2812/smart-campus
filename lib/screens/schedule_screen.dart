import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/campus_class.dart';
import '../widgets/page_list.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key, required this.uid, required this.box});

  final String uid;
  final Box<CampusClass> box;

  Future<void> _edit(
    BuildContext context, [
    MapEntry<dynamic, CampusClass>? entry,
  ]) async {
    try {
      final result = await Navigator.of(context).push<CampusClass>(
        MaterialPageRoute<CampusClass>(
          builder: (_) => _ClassForm(uid: uid, existing: entry?.value),
        ),
      );
      if (result == null) return;

      if (entry == null) {
        await box.add(result);
      } else {
        await box.put(entry.key, result);
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The class could not be saved.')),
      );
    }
  }

  Future<void> _delete(
    BuildContext context,
    MapEntry<dynamic, CampusClass> entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Delete class?'),
        content: Text(entry.value.courseName),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await box.delete(entry.key);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The class could not be deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<CampusClass>>(
      valueListenable: box.listenable(),
      builder: (context, schedule, _) {
        final entries =
            schedule
                .toMap()
                .entries
                .where((entry) => entry.value.ownerUid == uid)
                .toList()
              ..sort((a, b) {
                final dayOrder = a.value.day.compareTo(b.value.day);
                return dayOrder != 0
                    ? dayOrder
                    : a.value.time.compareTo(b.value.time);
              });

        return PageList(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: () => _edit(context),
                child: const Text('Add class'),
              ),
            ),
            if (entries.isEmpty) const Text('No classes added yet.'),
            for (final entry in entries)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.value.courseName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${classDays[entry.value.day]} · '
                        '${_formatTime(entry.value.time)}',
                      ),
                      Text('Room ${entry.value.room}'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: () => _edit(context, entry),
                            child: const Text('Edit'),
                          ),
                          TextButton(
                            onPressed: () => _delete(context, entry),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

String _formatTime(int minutes) {
  final hour = minutes ~/ 60;
  final minute = minutes % 60;
  return '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';
}

class _ClassForm extends StatefulWidget {
  const _ClassForm({required this.uid, this.existing});

  final String uid;
  final CampusClass? existing;

  @override
  State<_ClassForm> createState() => _ClassFormState();
}

class _ClassFormState extends State<_ClassForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _courseController;
  late final TextEditingController _timeController;
  late final TextEditingController _roomController;
  late int _day;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _courseController = TextEditingController(text: existing?.courseName);
    _timeController = TextEditingController(
      text: existing == null ? '' : _formatTime(existing.time),
    );
    _roomController = TextEditingController(text: existing?.room);
    _day = existing?.day ?? DateTime.now().weekday - 1;
  }

  @override
  void dispose() {
    _courseController.dispose();
    _timeController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final time = _timeController.text.trim().split(':');
    Navigator.of(context).pop(
      CampusClass(
        ownerUid: widget.uid,
        courseName: _courseController.text.trim(),
        day: _day,
        time: int.parse(time[0]) * 60 + int.parse(time[1]),
        room: _roomController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add class' : 'Edit class'),
      ),
      body: Form(
        key: _formKey,
        child: PageList(
          children: [
            TextFormField(
              controller: _courseController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Course name'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter the course name.'
                  : null,
            ),
            DropdownButtonFormField<int>(
              initialValue: _day,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Day'),
              items: [
                for (var day = 0; day < classDays.length; day++)
                  DropdownMenuItem(value: day, child: Text(classDays[day])),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _day = value);
              },
            ),
            TextFormField(
              controller: _timeController,
              keyboardType: TextInputType.datetime,
              decoration: const InputDecoration(
                labelText: 'Time',
                hintText: 'HH:MM',
                helperText: 'Use 24-hour time, for example 14:30.',
              ),
              validator: (value) {
                final time = value?.trim() ?? '';
                return RegExp(r'^([01]?\d|2[0-3]):[0-5]\d$').hasMatch(time)
                    ? null
                    : 'Enter a time from 00:00 to 23:59.';
              },
            ),
            TextFormField(
              controller: _roomController,
              decoration: const InputDecoration(labelText: 'Room'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter the room.'
                  : null,
              onFieldSubmitted: (_) => _save(),
            ),
            FilledButton(onPressed: _save, child: const Text('Save class')),
          ],
        ),
      ),
    );
  }
}
