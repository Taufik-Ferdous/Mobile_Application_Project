import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/calendar_entry.dart';
import '../providers/media_provider.dart';

final calendarProvider = FutureProvider<List<CalendarEntry>>((ref) async {
  final api = ref.read(apiServiceProvider);
  return api.getCalendarEntries();
});

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({Key? key}) : super(key: key);

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<CalendarEntry> _getEventsForDay(List<CalendarEntry> allEntries, DateTime day) {
    return allEntries.where((entry) {
      final entryDate = DateTime.parse(entry.date);
      return isSameDay(entryDate, day);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final calendarAsync = ref.watch(calendarProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('We will impliment it in the future!')),
              );
            },
          )
        ],
      ),
      body: calendarAsync.when(
        data: (entries) {
          final selectedEvents = _getEventsForDay(entries, _selectedDay!);

          return Column(
            children: [
              TableCalendar<CalendarEntry>(
                firstDay: DateTime.utc(2020, 10, 16),
                lastDay: DateTime.utc(2030, 3, 14),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                eventLoader: (day) => _getEventsForDay(entries, day),
                calendarStyle: CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: selectedEvents.length,
                  itemBuilder: (context, index) {
                    final event = selectedEvents[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                        child: Icon(
                          event.status == 'watched' ? Icons.check : Icons.schedule,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Text(event.title ?? 'Unknown Media'),
                      subtitle: Text('${event.type?.toUpperCase()} - ${event.status.toUpperCase()}'),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
