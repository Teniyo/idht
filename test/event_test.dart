import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:idht/idht.dart';

void main(){
  late Event<int> event;
  bool detected = false;

  test("define event", (){
    event = Event<int>(value: 0);
  });

  test("register with DI", (){
    var event = Event.register(value: 0, key: "counter");
    expect(Event.get("counter"), event);
  });

  test("send & listen", (){
    var expected = 0;
    event.addListener((value){
      expect(value, expected);
      detected = true;
    });

    for (int i=0; i < 10; i++){
      expected = Random().nextInt(1000);
      event.send(expected);
    }
  });

  test("remove all listeners", (){
    detected = false;
    event.removeAllListeners();
    event.send(1000);
    expect(detected, false);
  });

  test("use custom DI", (){
    final di = DI();
    var event = Event.register(value: 1, key: "counter_di", di: di);
    expect(Event.get<int>("counter_di", di: di), event);
  });
}