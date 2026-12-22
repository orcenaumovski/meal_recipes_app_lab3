import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:meal_recipes_app/app.dart';
import 'package:meal_recipes_app/controllers/favorites_controller.dart';
import 'package:meal_recipes_app/firebase_options.dart';
import 'package:meal_recipes_app/services/notification_service.dart';
import 'package:material_ui/material_ui.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final FavoritesController favoritesController = FavoritesController();
  await favoritesController.load();

  runApp(MealRecipesApp(favoritesController: favoritesController));

  unawaited(_initializeNotifications());
}

Future<void> _initializeNotifications() async {
  try {
    await NotificationService().initialize();
  } catch (error) {
    debugPrint('Notification initialization failed: $error');
  }
}
