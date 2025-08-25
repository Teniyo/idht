import 'package:flutter_test/flutter_test.dart';
import 'package:idht/idht.dart';

void main(){
  late Event<int> event;

  test("register", (){
    event = Event.register(value: 0, key: "counter");
    DI.instance.registerFactory<int>(()=>1);
    DI.instance.registerSingleton<String>("hello");
  });

  test("get", (){
    expect(Event.get("counter"), event);
    expect(DI.instance.get<int>(), 1);
    expect(DI.instance.get<String>(), "hello");
  });

  test("containe", (){
    expect(DI.instance.contains<int>(), true);
    expect(DI.instance.contains<String>(), true);
    expect(DI.instance.contains<Object>(), false);
    expect(DI.instance.containsEvent("counter"), true);
    expect(DI.instance.containsEvent("not_exist"), false);
  });

  test("remove", (){
    expect(DI.instance.contains<int>(), true);
    DI.instance.remove<int>();
    expect(DI.instance.contains<int>(), false);

    expect(DI.instance.contains<String>(), true);
    DI.instance.remove<String>();
    expect(DI.instance.contains<String>(), false);

    expect(DI.instance.containsEvent("counter"), true);
    DI.instance.removeEvent("counter");
    expect(DI.instance.containsEvent("counter"), false);
  });
}