import '../../dependency_injection/di.dart';

/// A callback function for handling events of type [T].
///
/// Returning `false` from the callback will stop the listener from receiving further events.
typedef EventCallback<T> = Function(T data);

/// A generic event class that allows subscribing to and emitting events of type [T].
///
/// Events can be registered with a [DI] container for global access or used independently.
/// Listeners can be added to receive event notifications.
///
/// Example:
/// ```dart
/// // Create an event
/// final counterEvent = Event<int>(value: 0);
///
/// // Add listeners
/// counterEvent.addListener((count) {
///   print('Count changed to $count');
/// });
///
/// // Send events
/// counterEvent.send(1); // Prints "Count changed to 1"
/// counterEvent.send(2); // Prints "Count changed to 2"
///
/// // Access current value
/// print(counterEvent.value); // Prints "2"
///
/// // Register with DI container
/// final registeredEvent = Event<int>.register(
///   value: 0,
///   key: 'counter',
/// );
///
/// // Retrieve from DI container
/// final eventFromDi = Event<int>.get('counter');
/// ```
class Event<T> {
  /// Creates an independent event with the given initial [value].
  ///
  /// This event is not registered with any DI container.
  Event({required T value})
      : _value = value,
        key = null;

  /// Creates an event and registers it with a DI container.
  ///
  /// [value]: The initial value of the event
  /// [key]: The key to register this event under in the DI container
  /// [di]: Optional DI container to register with (defaults to [DI.instance])
  Event.register({required T value, required this.key, DI? di})
      : _value = value {
    if (di == null) {
      DI.instance.registerEvent(this);
    } else {
      di.registerEvent(this);
    }
  }

  final List<EventCallback<T>> _listeners = [];

  /// The key this event is registered under in the DI container, if any.
  final dynamic key;

  T _value;

  /// The current value of the event.
  T get value => _value;

  bool _disposed = false;

  /// Sends a new value to all listeners.
  ///
  /// [value]: The new value to send
  ///
  /// Throws an [AssertionError] if the event has been disposed.
  void send(T value) {
    assert(_disposed == false, "Event is already disposed");
    _value = value;
    for (final listener in _listeners) {
      if (listener(value) == false) {
        _listeners.remove(listener);
      }
    }
  }

  /// Adds a listener callback that will be called when the event is sent.
  ///
  /// [listener]: The callback to add
  /// Returns the same listener for convenience
  ///
  /// Throws an [AssertionError] if the event has been disposed.
  EventCallback<T> addListener(EventCallback<T> listener) {
    assert(_disposed == false, "Event is already disposed");
    if (!_listeners.contains(listener)) _listeners.add(listener);

    return listener;
  }

  /// Removes a previously added listener.
  ///
  /// [listener]: The callback to remove
  ///
  /// Throws an [AssertionError] if:
  /// - The event has been disposed
  /// - The listener was not previously added
  void removeListener(EventCallback<T> listener) {
    assert(_disposed == false, "Event is already disposed");
    assert(_listeners.contains(listener), "Listener is not registered");
    _listeners.remove(listener);
  }

  /// Removes all listeners from this event.
  ///
  /// Throws an [AssertionError] if the event has been disposed.
  void removeAllListeners() {
    assert(_disposed == false, "Event is already disposed");
    _listeners.clear();
  }

  /// Disposes of this event, removing all listeners and preventing further use.
  ///
  /// After disposal, all methods will throw an [AssertionError].
  void dispose() {
    _disposed = true;
    _listeners.clear();
  }

  /// Gets an event of type [T] registered with the given [key] from a DI container.
  ///
  /// [key]: The key the event was registered under
  /// [di]: Optional DI container to use (defaults to [DI.instance])
  /// Returns the registered event
  static Event<T> get<T>(dynamic key, {DI? di}) {
    if (di != null) {
      return di.getEvent<T>(key);
    }
    return DI.instance.getEvent<T>(key);
  }
}
