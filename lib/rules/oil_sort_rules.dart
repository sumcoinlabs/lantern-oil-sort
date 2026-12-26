/// Core lantern-sort rules. Layers are stored from bottom to top.
library;

enum OilColor { amber, teal, coral, indigo }

class Lantern {
  Lantern({required this.capacity, List<OilColor>? layers})
    : layers = List<OilColor>.of(layers ?? const []);

  final int capacity;
  final List<OilColor> layers;

  bool get isEmpty => layers.isEmpty;
  bool get hasRoom => layers.length < capacity;
  OilColor? get top => layers.isEmpty ? null : layers.last;

  /// Empty, or every layer is the same color. Height does not matter.
  bool get isSettled {
    if (layers.isEmpty) return true;
    final first = layers.first;
    return layers.every((color) => color == first);
  }

  int get topRun {
    if (layers.isEmpty) return 0;
    final color = layers.last;
    var count = 0;
    for (var i = layers.length - 1; i >= 0; i--) {
      if (layers[i] != color) break;
      count++;
    }
    return count;
  }

  Lantern copy() => Lantern(capacity: capacity, layers: layers);

  Map<String, Object> toJson() => {
    'capacity': capacity,
    'layers': layers.map((color) => color.name).toList(),
  };

  factory Lantern.fromJson(Map<String, dynamic> json) {
    final raw = (json['layers'] as List<dynamic>).cast<String>();
    return Lantern(
      capacity: json['capacity'] as int,
      layers: raw.map(OilColor.values.byName).toList(),
    );
  }
}

class PourMove {
  const PourMove(this.from, this.to, this.amount);

  final int from;
  final int to;
  final int amount;
}

/// A pour works onto the same top color, or into an empty lantern with room.
bool canPour(Lantern from, Lantern to) {
  if (identical(from, to)) return false;
  if (from.isEmpty || !to.hasRoom) return false;
  if (to.isEmpty) return true;
  return from.top == to.top;
}

/// Pours the contiguous top color, limited by free space. Returns units moved.
int pour(Lantern from, Lantern to) {
  if (!canPour(from, to)) return 0;
  final space = to.capacity - to.layers.length;
  final amount = from.topRun < space ? from.topRun : space;
  for (var i = 0; i < amount; i++) {
    to.layers.add(from.layers.removeLast());
  }
  return amount;
}

bool isSolved(List<Lantern> lanterns) => lanterns.every((lantern) => lantern.isSettled);

List<Lantern> copyBoard(List<Lantern> lanterns) =>
    lanterns.map((lantern) => lantern.copy()).toList();

String boardKey(List<Lantern> lanterns) {
  return lanterns
      .map((lantern) => lantern.layers.map((color) => color.index).join('.'))
      .join('|');
}

/// Shortest useful pour, or null when the board is already settled.
PourMove? findHint(List<Lantern> start) {
  if (isSolved(start)) return null;

  final queue = <List<Lantern>>[copyBoard(start)];
  final firstMove = <String, PourMove?>{boardKey(start): null};
  final seen = <String>{boardKey(start)};

  while (queue.isNotEmpty) {
    final board = queue.removeAt(0);
    final key = boardKey(board);
    for (var from = 0; from < board.length; from++) {
      for (var to = 0; to < board.length; to++) {
        if (from == to) continue;
        if (!canPour(board[from], board[to])) continue;
        // Emptying a settled lantern into another empty one does not help.
        if (board[from].isSettled && board[to].isEmpty) continue;

        final next = copyBoard(board);
        final amount = pour(next[from], next[to]);
        final nextKey = boardKey(next);
        if (!seen.add(nextKey)) continue;

        final origin = firstMove[key] ?? PourMove(from, to, amount);
        firstMove[nextKey] = origin;
        if (isSolved(next)) return origin;
        queue.add(next);
      }
    }
  }
  return null;
}

/// Level one: three lanterns, two oils, capacity four.
List<Lantern> levelOneBoard() {
  return [
    Lantern(
      capacity: 4,
      layers: [OilColor.amber, OilColor.amber, OilColor.teal, OilColor.teal],
    ),
    Lantern(
      capacity: 4,
      layers: [OilColor.teal, OilColor.teal, OilColor.amber, OilColor.amber],
    ),
    Lantern(capacity: 4),
  ];
}
