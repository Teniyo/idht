import 'dart:collection';

import '../../event/event.dart';

/// A factory type definition for creating new instances of type [T].
///
/// Used in [DI] to register and retrieve factory-based dependencies.
typedef DiFactory<T> = T Function();

class DiException implements Exception {
  final String message;
  DiException(this.message);
}

/// A dependency injection container that manages singletons, factories, and events.
///
/// When using in a package, provide a [DI] instance to avoid conflicts with
/// the host application's DI container.
///
/// Example:
/// ```dart
/// // Using the default instance
/// di.registerSingleton<MyService>(MyService());
/// final service = di.get<MyService>();
///
/// // Registering a factory
/// di.registerFactory<ApiClient>(() => ApiClient());
/// final client1 = di.get<ApiClient>(); // New instance
/// final client2 = di.get<ApiClient>(); // Another new instance
///
/// // Using a custom instance in packages
/// final packageDi = DI();
/// packageDi.registerSingleton<PackageService>(PackageService());
/// ```
class DI {
  /// Internal storage for registered singletons and factories.
  final _states = HashMap<Type, dynamic>();

  /// Internal storage for registered events.
  final _events = HashMap<dynamic, Event>();

  /// The default instance of [DI].
  static final instance = DI();

  /// Registers a singleton instance of type [T].
  ///
  /// The [value] is stored and can be retrieved later using [get].
  /// Returns the registered [value].
  T registerSingleton<T>(T value) {
    return _states[T] = value;
  }

  /// Registers a factory function for type [T].
  ///
  /// The [factory] is stored and invoked each time [get] is called for type [T].
  /// Returns the registered [factory].
  DiFactory<T> registerFactory<T>(DiFactory<T> factory) {
    return _states[T] = factory;
  }

  /// Registers an event of type [T] with a specific [Event] object.
  ///
  /// The [value] is stored and can later be retrieved using [getEvent].
  Event<T> registerEvent<T>(Event<T> value) {
    return _events[value.key] = value;
  }

  /// Removes a registered dependency of type [T].
  void remove<T>() {
    _states.remove(T);
  }

  /// Removes a registered event with the given [key].
  void removeEvent(dynamic key) {
    _events.remove(key);
  }

  /// Checks whether a dependency of type [T] is registered.
  bool contains<T>() {
    return _states.containsKey(T);
  }

  /// Checks whether an event with the given [key] is registered.
  bool containsEvent(dynamic key) {
    return _events.containsKey(key);
  }

  /// Retrieves a registered dependency of type [T].
  ///
  /// If the dependency is a factory, it will invoke the factory and return a new instance.
  /// If not found, throws an exception.
  T get<T>() {
    if (contains<T>()) {
      var value = _states[T];
      if (value is DiFactory) return value();
      return value;
    }

    throw "Type $T not found in Di";
  }

  /// Retrieves a registered [Event] of type [T] with the given [key].
  ///
  /// If not found, throws an exception.
  Event<T> getEvent<T>(dynamic key) {
    if (containsEvent(key)) {
      return _events[key] as Event<T>;
    }

    throw "Event with key $key not found in Di";
  }
}

/// A shorthand getter for the default [DI.instance].
DI get di => DI.instance;
