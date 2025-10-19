import 'package:test/test.dart';
import 'dart:math';
import 'package:dart_application_1/dart_application_1.dart';

void main() {
  group('Поле и расстановка', () {
    test('Ручная расстановка без пересечений и выхода за границы', () {
      final b = Board(5);
      final ok1 = b.placeShipManual(0, 0, 2, true);
      final ok2 = b.placeShipManual(2, 2, 3, false);
      expect(ok1, isTrue);
      expect(ok2, isTrue);
      expect(b.ships.length, equals(2));
    });

    test('Запрет соседства кораблей', () {
      final b = Board(5);
      expect(b.placeShipManual(0, 0, 2, true), isTrue);
      expect(b.placeShipManual(0, 2, 2, true), isFalse);
      expect(b.placeShipManual(1, 1, 2, true), isFalse);
    });

    test('Случайная расстановка заполняет нужное количество клеток', () {
      final b = Board(10);
      final lengths = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1];
      b.placeShipsRandom(lengths, Random(1));
      final occupied = b.grid
          .expand((r) => r)
          .where((v) => v == 1 || v == 2)
          .length;
      expect(occupied, equals(lengths.reduce((a, b) => a + b)));
      expect(b.ships.length, equals(lengths.length));
    });
  });

  group('Выстрелы и победа', () {
    test('Попадание, потопление, промах и ошибки ввода', () {
      final b = Board(5);
      b.placeShipManual(0, 0, 2, true);
      final hit = b.shoot(Point2D(0, 0));
      final sunk = b.shoot(Point2D(0, 1));
      final miss = b.shoot(Point2D(4, 4));
      final repeat = b.shoot(Point2D(4, 4));
      final out = b.shoot(Point2D(10, 10));
      expect(hit.isHit, isTrue);
      expect(sunk.isSunk, isTrue);
      expect(miss.isMiss, isTrue);
      expect(repeat.isInvalid, isTrue);
      expect(out.isInvalid, isTrue);
    });

    test('Проверка победы при потоплении всех кораблей', () {
      final b = Board(5);
      b.placeShipManual(0, 0, 1, true);
      expect(b.allSunk, isFalse);
      b.shoot(Point2D(0, 0));
      expect(b.allSunk, isTrue);
    });
  });

  group('Парсер ввода', () {
    test('Корректные координаты', () {
      final p1 = InputParser.parseCoordinate('A1');
      final p2 = InputParser.parseCoordinate('J10');
      expect(p1!.row, equals(0));
      expect(p1.col, equals(0));
      expect(p2!.row, equals(9));
      expect(p2.col, equals(9));
    });

    test('Некорректные координаты', () {
      expect(InputParser.parseCoordinate(''), isNull);
      expect(InputParser.parseCoordinate('AA'), isNull);
      expect(InputParser.parseCoordinate('A0'), isNotNull);
    });
  });

  group('ИИ стрельбы', () {
    test('После попадания ИИ целится по соседним клеткам', () {
      final ai = ComputerPlayer('AI', Board(5), Board(5));
      final enemy = Board(5);
      final p = Point2D(2, 2);
      ai.onShotFeedback(p, ShotResult.hit(), enemy);
      final shot = ai.getShot(enemy, Random(1));
      final dr = (shot.row - p.row).abs();
      final dc = (shot.col - p.col).abs();
      final isAdjacent = (dr + dc) == 1;
      expect(isAdjacent, isTrue);
    });
  });

  group('Статистика', () {
    test('Подсчет выстрелов и попаданий', () {
      final s = Stats();
      s.recordPlayer(ShotResult.miss());
      s.recordPlayer(ShotResult.hit());
      s.recordAI(ShotResult.hit());
      expect(s.playerShots, equals(2));
      expect(s.playerHits, equals(1));
      expect(s.aiShots, equals(1));
      expect(s.aiHits, equals(1));
      expect(s.render().isNotEmpty, isTrue);
    });
  });
}
