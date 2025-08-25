typedef FromJsonCallback<T> = T Function(Map<String, dynamic> json);

/// A generic in-memory store for managing model instances by type and ID.
///
/// The [Store] class provides CRUD operations for any model type, using the model's type as a key.
/// Each type is stored in its own map, with integer IDs auto-incremented per type.
///
/// - Use [Store.instance] or the [store] getter for a global singleton in your app.
/// - When using in a package, create and provide your own [Store] instance to avoid conflicts with the host application's store.
///
/// Example:
/// ```dart
/// final id = store.put<MyModel>(myModel);
/// final model = store.getById<MyModel>(id);
/// ```
class Store {
  final Map<Type, int> _ids = {};
  final Map<Type, Map<int, dynamic>> _stores = {};

  /// The global singleton instance of [Store].
  ///
  /// Main applications can use this, but package authors should create their own instance to avoid conflicts.
  static final Store instance = Store();

  /// Returns all models of type [T] in the store.
  ///
  /// Example:
  /// ```dart
  /// final users = store.getAll<User>();
  /// ```
  List<T> getAll<T>() {
    _autoRegister<T>();
    return List<T>.from(_stores[T]!.values.toList());
  }

  /// Returns all models of type [T] that satisfy the [test] condition.
  ///
  /// Example:
  /// ```dart
  /// final active = store.where<User>((u) => u.isActive);
  /// ```
  List<T> where<T>(bool Function(T model) test) {
    _autoRegister<T>();
    return getAll<T>().where(test).toList();
  }

  /// Returns the model of type [T] with the given [id].
  ///
  /// Example:
  /// ```dart
  /// final user = store.getById<User>(5);
  /// ```
  T getById<T>(int id) {
    _autoRegister<T>();
    return _stores[T]![id] as T;
  }

  /// Checks if the given [model] of type [T] exists in the store.
  ///
  /// Example:
  /// ```dart
  /// if (store.exists(user)) { ... }
  /// ```
  bool exists<T>(T model) {
    _autoRegister<T>();
    return _stores[T]!.values.any((i) => i == model);
  }

  /// Checks if a model of type [T] with the given [id] exists in the store.
  ///
  /// Example:
  /// ```dart
  /// if (store.existsById<User>(3)) { ... }
  /// ```
  bool existsById<T>(int id) {
    _autoRegister<T>();
    return _stores[T]!.containsKey(id);
  }

  /// Checks if any models of type [T] exist in the store.
  ///
  /// Example:
  /// ```dart
  /// if (store.existsType<User>()) { ... }
  /// ```
  bool existsType<T>() {
    _autoRegister<T>();
    return _stores.containsKey(T) && _stores[T]!.isNotEmpty;
  }

  /// Adds a [model] of type [T] to the store and returns its assigned ID.
  ///
  /// Example:
  /// ```dart
  /// final id = store.put(user);
  /// ```
  int put<T>(T model) {
    _autoRegister<T>();
    int id = _getId<T>();
    _stores[T]![id] = model;
    return id;
  }

  /// Updates the model of type [T] with the given [id].
  ///
  /// Example:
  /// ```dart
  /// store.update<User>(id, updatedUser);
  /// ```
  void update<T>(int id, T model) {
    _autoRegister<T>();
    _stores[model.runtimeType]![id] = model;
  }

  /// Runs [action] for each model of type [T] in the store.
  ///
  /// Example:
  /// ```dart
  /// store.forEach<User>((u) => print(u.name));
  /// ```
  void forEach<T>(void Function(T model) action) {
    _autoRegister<T>();
    List<T>.from(_stores[T]!.values).forEach(action);
  }

  /// Removes the given [model] of type [T] from the store.
  ///
  /// Example:
  /// ```dart
  /// store.remove(user);
  /// ```
  void remove<T>(T model) {
    _autoRegister<T>();
    assert(exists(model), "Model $model does not exist.");
    _stores[T]!.removeWhere((id, i) => identical(i, model));
  }

  /// Removes the model of type [T] with the given [id] from the store.
  ///
  /// Example:
  /// ```dart
  /// store.removeById<User>(id);
  /// ```
  void removeById<T>(int id) {
    _autoRegister<T>();
    _stores[T]!.remove(id);
  }

  /// Removes all models of type [T] that satisfy the [test].
  ///
  /// Example:
  /// ```dart
  /// store.removeWhere<User>((u) => u.isInactive);
  /// ```
  void removeWhere<T>(bool Function(T model) test) {
    _autoRegister<T>();
    _stores[T]!.removeWhere((id, model) => test(model as T));
  }

  /// Removes all models of type [T] from the store.
  ///
  /// Example:
  /// ```dart
  /// store.removeAll<User>();
  /// ```
  void removeAll<T>() {
    _autoRegister<T>();
    _stores[T]!.clear();
    _ids[T] = -1;
  }

  int _getId<T>() {
    _autoRegister<T>();
    return _ids[T] = _ids[T]! + 1;
  }

  void _autoRegister<T>() {
    if (_stores.containsKey(T)) return;
    _stores[T] = {};
    _ids[T] = -1;
  }
}

/// A shorthand getter for the default [Store.instance].
Store get store => Store.instance;
