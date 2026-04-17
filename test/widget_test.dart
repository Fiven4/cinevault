import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pr6/main.dart'; // Убедитесь, что путь к вашему main.dart правильный
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Группа тестов для HomeScreen
  group('HomeScreen Tests', () {

    // Инициализируем Hive и SharedPreferences перед выполнением тестов
    setUpAll(() async {
      // Для тестов лучше использовать временную директорию
      await Hive.initFlutter('test');
      await Hive.openBox('moviesBox');

      // Устанавливаем начальные значения для SharedPreferences в памяти
      SharedPreferences.setMockInitialValues({});
    });

    // Тест: проверяем, что главный экран отображается корректно
    testWidgets('HomeScreen displays title and initial message', (WidgetTester tester) async {
      // Создаем виджет приложения с необходимыми провайдерами
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => MoviesProvider()),
            ChangeNotifierProvider(create: (_) => ThemeProvider(false)),
          ],
          child: const MyApp(),
        ),
      );

      // Проверяем, что заголовок AppBar правильный
      expect(find.text('Мои фильмы'), findsOneWidget);

      // Проверяем, что отображается сообщение об отсутствии фильмов
      expect(find.text('Нет фильмов. Добавьте первый фильм!'), findsOneWidget);

      // Проверяем наличие плавающей кнопки "добавить"
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    // Тест: проверяем переход на экран добавления фильма
    testWidgets('Tapping add button navigates to AddMovieScreen', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => MoviesProvider()),
            ChangeNotifierProvider(create: (_) => ThemeProvider(false)),
          ],
          child: const MyApp(),
        ),
      );

      // Нажимаем на плавающую кнопку
      await tester.tap(find.byIcon(Icons.add));
      // Ждем завершения анимации перехода на новый экран
      await tester.pumpAndSettle();

      // Проверяем, что мы перешли на экран добавления фильма,
      // найдя его заголовок
      expect(find.text('Добавить фильм'), findsOneWidget);
    });
  });
}