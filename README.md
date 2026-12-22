# Рецепти — лабораториска вежба 3

Надградена Flutter апликација која користи
[TheMealDB API](https://www.themealdb.com/api.php), Firebase Cloud Messaging и
локални известувања.

## Функционалности

- категории и јадења од TheMealDB со пребарување;
- детален рецепт со состојки, инструкции и YouTube линк;
- додавање и отстранување омилени рецепти преку копчето со срце;
- посебен екран со омилените рецепти;
- локално зачувување на омилените со `shared_preferences`;
- Firebase Cloud Messaging за push известувања;
- дневен локален потсетник во 10:00 часот за рандом рецепт;
- рандом рецепт преку копчето со коцка во AppBar.

## Организација

```text
lib/
├── controllers/ # Состојба и зачувување на омилените
├── models/      # Податочни модели
├── screens/     # Екрани
├── services/    # TheMealDB, Firebase и известувања
├── widgets/     # Повторно употребливи UI компоненти
├── app.dart     # MaterialApp и тема
└── main.dart    # Firebase иницијализација и стартување
```

## Стартување

```powershell
flutter pub get
flutter run
```

На Android 13 или понов уред, при првото стартување треба да се дозволат
известувањата. Уредот мора да има Google Play services за Firebase Cloud
Messaging.

## Проверки

```powershell
flutter analyze
flutter test
flutter build apk --debug
flutter build web
```
