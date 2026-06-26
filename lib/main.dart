import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/local_store.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.create();
  final controller = AppController(store);
  await controller.initialize();

  ErrorWidget.builder = (details) {
    return ColoredBox(
      color: const Color(0xFFFFFCFA),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.sentiment_dissatisfied_rounded,
                color: Color(0xFFF0442F),
                size: 44,
              ),
              SizedBox(height: 12),
              Text(
                'Something did not load correctly',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Please return to the previous page and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF7F7774),
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  };

  runApp(
    ChangeNotifierProvider.value(
      value: controller,
      child: const FoodDeliveryApp(),
    ),
  );
}
