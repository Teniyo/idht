import 'package:flutter/widgets.dart';

import '../event.dart';

/// A widget that rebuilds its content when any of the provided [events] change.
///
/// This widget listens to all events in the [events] list and calls `setState`
/// when any event is triggered, causing the [builder] to rebuild.
///
/// The widget automatically manages event listener registration and cleanup.
///
/// Example:
/// ```dart
/// // Create an event
/// final counterEvent = Event<int>(values: 0);
///
/// // Use EventBuilder to rebuild when event is triggered
/// EventBuilder(
///   events: [counterEvent],
///   builder: (context) {
///     return Column(
///       children: [
///         Text('Counter: ${counterEvent.value}'),
///         ElevatedButton(
///           onPressed: () => counterEvent.send(counterEvent.value + 1),
///           child: const Text('Increment'),
///         ),
///       ],
///     );
///   },
/// )
/// ```
class EventBuilder extends StatefulWidget {
  /// Creates an [EventBuilder].
  ///
  /// [events]: The list of [Event] objects to listen to for changes
  /// [builder]: A function that returns the widget tree to build
  const EventBuilder({required this.events, required this.builder, super.key});

  /// The list of events that will trigger rebuilds when they change.
  final List<Event> events;

  /// A function that builds the widget tree.
  ///
  /// This function is called whenever the widget needs to build, including
  /// when any of the [events] are triggered.
  final Widget Function(BuildContext context) builder;

  @override
  State<EventBuilder> createState() => _EventBuilderState();
}

class _EventBuilderState extends State<EventBuilder> {
  /// List of listener callbacks registered with each event.
  List<EventCallback> listeners = [];

  @override
  void initState() {
    super.initState();

    // Register listeners for all events
    for (final event in widget.events) {
      var listener =
          event.addListener((data) => mounted ? setState(() {}) : null);
      listeners.add(listener);
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context);
  }

  @override
  void dispose() {
    // Clean up all event listeners when widget is disposed
    for (int i = 0; i < widget.events.length; i++) {
      widget.events[i].removeListener(listeners[i]);
    }

    super.dispose();
  }
}
