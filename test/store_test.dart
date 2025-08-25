import 'package:flutter_test/flutter_test.dart';
import 'package:idht/idht.dart';

class Todo extends ArgumentError {
  String title, description;
  bool isDone;
  
  Todo({required this.title, required this.description, required this.isDone});
}

void main(){
  var todo = Todo(title: "Buy groceries", description: "Milk, Bread, Eggs", isDone: false);
  late int id;

  test("put", (){
    id = store.put(todo);
  });

  test("getAll", (){
    expect(store.getAll<Todo>()[0], todo);
  });

  test("where", (){
    expect(store.where<Todo>((model) => !model.isDone), [todo]);
  });

  test("getById", (){
    expect(store.getById<Todo>(0), todo);
  });

  test("exists", (){
    expect(store.exists<Todo>(todo), true);
  });
  
  test("existsById", (){
    expect(store.existsById<Todo>(id), true);
  });

  test("update", (){
    var newTodo = Todo(title: "Buy groceries", description: "Milk, Bread, Eggs", isDone: true);
    store.update(id, newTodo);
    expect(store.getById<Todo>(id), newTodo);
  });

  test("forEach", (){
    store.forEach<Todo>((model) => model.isDone = true);
    expect(store.getAll<Todo>().any((i)=>!i.isDone), false);
  });

  test("remove", (){
    var before = store.getAll<Todo>();
    store.put(todo);
    store.remove(todo);
    expect(store.getAll<Todo>(), before);
  });

  test("removeById", (){
    var before = store.getAll<Todo>();
    var id = store.put(todo);
    store.removeById<Todo>(id);
    expect(store.getAll<Todo>(), before);
  });

  test("removeWhere", (){
    var before = store.getAll<Todo>();
    store.put(Todo(title: "remove-me", description: "remove-me", isDone: true));
    store.removeWhere<Todo>((model) => model.title == "remove-me");
    expect(store.getAll<Todo>(), before);
  });

  test("removeAll", (){
    store.removeAll<Todo>();
    expect(store.getAll<Todo>(), []);
  });
}