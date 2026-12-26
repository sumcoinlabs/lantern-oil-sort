import 'package:flutter_test/flutter_test.dart';
import 'package:lantern_oil_sort/rules/oil_sort_rules.dart';

void main() {
  test('pour onto the same top color moves the contiguous run', () {
    final from = Lantern(
      capacity: 4,
      layers: [OilColor.amber, OilColor.teal, OilColor.teal],
    );
    final to = Lantern(capacity: 4, layers: [OilColor.teal]);

    expect(canPour(from, to), isTrue);
    expect(pour(from, to), 2);
    expect(from.layers, [OilColor.amber]);
    expect(to.layers, [OilColor.teal, OilColor.teal, OilColor.teal]);
  });

  test('pour into an empty lantern with room is allowed', () {
    final from = Lantern(capacity: 4, layers: [OilColor.amber, OilColor.amber]);
    final to = Lantern(capacity: 4);

    expect(canPour(from, to), isTrue);
    expect(pour(from, to), 2);
    expect(from.isEmpty, isTrue);
    expect(to.layers, [OilColor.amber, OilColor.amber]);
  });

  test('pour onto a different color is rejected', () {
    final from = Lantern(capacity: 4, layers: [OilColor.amber]);
    final to = Lantern(capacity: 4, layers: [OilColor.teal]);

    expect(canPour(from, to), isFalse);
    expect(pour(from, to), 0);
    expect(from.layers, [OilColor.amber]);
    expect(to.layers, [OilColor.teal]);
  });

  test('pour into a full lantern is rejected', () {
    final from = Lantern(capacity: 4, layers: [OilColor.teal]);
    final to = Lantern(
      capacity: 4,
      layers: [OilColor.teal, OilColor.teal, OilColor.teal, OilColor.teal],
    );

    expect(canPour(from, to), isFalse);
    expect(pour(from, to), 0);
  });

  test('pour stops when the destination runs out of room', () {
    final from = Lantern(
      capacity: 4,
      layers: [OilColor.amber, OilColor.amber, OilColor.amber],
    );
    final to = Lantern(
      capacity: 4,
      layers: [OilColor.teal, OilColor.amber, OilColor.amber],
    );

    expect(pour(from, to), 1);
    expect(from.layers, [OilColor.amber, OilColor.amber]);
    expect(to.layers.length, 4);
  });

  test('win when every lantern is empty or a single color', () {
    final solved = [
      Lantern(capacity: 4, layers: [OilColor.amber, OilColor.amber]),
      Lantern(
        capacity: 4,
        layers: [OilColor.teal, OilColor.teal, OilColor.teal, OilColor.teal],
      ),
      Lantern(capacity: 4),
    ];
    expect(isSolved(solved), isTrue);

    final mixed = levelOneBoard();
    expect(isSolved(mixed), isFalse);
  });

  test('level one can be finished with legal pours', () {
    final board = levelOneBoard();
    expect(board, hasLength(3));
    expect(pour(board[0], board[2]), 2);
    expect(pour(board[1], board[0]), 2);
    expect(isSolved(board), isTrue);
  });

  test('hint returns a legal opening pour for level one', () {
    final board = levelOneBoard();
    final hint = findHint(board);
    expect(hint, isNotNull);
    expect(canPour(board[hint!.from], board[hint.to]), isTrue);
  });
}
