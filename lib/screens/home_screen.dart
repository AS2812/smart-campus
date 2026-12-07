// ignore_for_file: deprecated_member_use, Flutter material widgets are used throughout this screen.
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../models/announcement.dart';
import '../widgets/page_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _announcements = FirebaseDatabase.instance
      .ref('announcements')
      .orderByChild('timestamp')
      .onValue;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final date = MaterialLocalizations.of(context);
    return StreamBuilder<DatabaseEvent>(
      stream: _announcements,
      builder: (context, snapshot) {
        final announcements = snapshot.data?.snapshot.children
            .map((child) => Announcement.fromValue(child.value))
            .whereType<Announcement>()
            .toList()
            .reversed;
        return PageList(
          children: [
            Text('Campus announcements', style: textTheme.headlineSmall),
            const SizedBox(height: 16),
            if (snapshot.hasError)
              const Text('Announcements could not be loaded.')
            else if (announcements == null)
              const Center(child: CircularProgressIndicator())
            else if (announcements.isEmpty)
              const Text('No campus announcements yet.')
            else
              for (final announcement in announcements)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(announcement.title, style: textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text(announcement.body),
                        const SizedBox(height: 10),
                        Text(
                          '${date.formatMediumDate(announcement.timestamp)} · '
                          '${date.formatTimeOfDay(TimeOfDay.fromDateTime(announcement.timestamp))}',
                          style: textTheme.bodySmall,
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
