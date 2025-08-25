import 'package:flutter_test/flutter_test.dart';
import 'package:idht/idht.dart';

enum Langs {
  english, persian
}

void main(){
  var event = Event<Langs>(value: Langs.english);
  
  test("define", (){
    Localization(langs: Langs.values, event: event)
      ..byKey({
        "test": {
          Langs.english: "test",
          Langs.persian: "تست"
        },
        "name": {
          Langs.english: "my name is {name} {{name}}"
        }
      })
      ..byLanguage({
        Langs.english: {
          "hi": "Hello",
          "lang": "english"
        },
        Langs.persian: {
          "hi": "سلام",
          "lang": "persian"
        }
      });
  });

  test("use tr", (){
    expect("test".tr, "test");
    expect("hi".tr, "Hello");
    expect("name".trWith(values: {"name": "Robert"}), "my name is Robert {name}");
    event.send(Langs.persian);
    expect("test".tr, "تست");
    expect("hi".tr, "سلام");
    expect("name".trWith(values: {"name": "Robert"}), "my name is Robert {name}");
  });

  test("change language", (){
    var localization =  DI.instance.get<Localization>();

    event.send(Langs.english);
    expect("lang".tr, "english");

    event.send(Langs.persian);
    expect("lang".tr, "persian");
    
    localization.changeLanguage(Langs.english);
    expect("lang".tr, "english");
  });

  test("use custom DI", (){
    final di = DI();
    Localization(
      langs: Langs.values,
      di: di
    ).byLanguage({
      Langs.english: {
        "hello": "Hello"
      },
      Langs.persian: {
        "hello": "سلام"
      }
    });

    expect("hello".trWith(lang: Langs.english, di: di), "Hello");
    expect("hello".trWith(lang: Langs.persian, di: di), "سلام");
  });
}