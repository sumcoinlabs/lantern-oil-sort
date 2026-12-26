import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prototype_services/prototype_services.dart';

import 'progress_store.dart';
import 'rules/oil_sort_rules.dart';
import 'ui/lantern_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const LanternOilSortApp());
}

class LanternOilSortApp extends StatelessWidget {
  const LanternOilSortApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lantern Oil Sort',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE09F3E),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: AgeGateGate(
        loadAnswered: () => LanternProgressStore().hasAnsweredAgeGate(),
        saveAnswer: (sixteenOrOlder) => LanternProgressStore().saveAgeAnswer(
          sixteenOrOlder: sixteenOrOlder,
        ),
        child: const StartScreen(),
      ),
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  final _store = LanternProgressStore();
  LanternProgress? _progress;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final progress = await _store.load();
    if (mounted) setState(() => _progress = progress);
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return Scaffold(
      body: NightFestivalBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                const Text(
                  'Lantern Oil Sort',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFE8B0),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Night festival stall. Pour glowing oil until each paper lantern holds one color.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, height: 1.35),
                ),
                const Spacer(),
                if (progress?.completed == true)
                  const Text(
                    'Level one lanterns are sorted.',
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: progress == null
                      ? null
                      : () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PlayScreen(
                                resume: progress.board,
                                coins: progress.coins,
                              ),
                            ),
                          );
                          await _reload();
                        },
                  child: Text(
                    progress?.board == null
                        ? 'Open level one'
                        : 'Continue level one',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  PrototypeLabels.simulationNote,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Color(0xFFD9CBB2)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.resume, required this.coins});

  final List<Lantern>? resume;
  final int coins;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  final _store = LanternProgressStore();
  final _ads = const SimulatedAds();
  final _shop = const SimulatedStore();
  late List<Lantern> _board;
  final List<List<Lantern>> _history = [];
  int? _selected;
  PourMove? _hint;
  late int _coins;
  String _note = 'Tap one lantern, then another, to pour the top oil.';

  @override
  void initState() {
    super.initState();
    _coins = widget.coins;
    _board = widget.resume == null
        ? levelOneBoard()
        : copyBoard(widget.resume!);
  }

  Future<void> _persist() => _store.saveBoard(_board);

  Future<void> _onLanternTap(int index) async {
    final selected = _selected;
    if (selected == null) {
      if (_board[index].isEmpty) {
        setState(() => _note = 'That lantern is empty. Choose one with oil.');
        return;
      }
      setState(() {
        _selected = index;
        _hint = null;
        _note = 'Now tap the lantern that should receive the oil.';
      });
      return;
    }
    if (selected == index) {
      setState(() {
        _selected = null;
        _note = 'Selection cleared.';
      });
      return;
    }

    final before = copyBoard(_board);
    final moved = pour(_board[selected], _board[index]);
    if (moved == 0) {
      setState(() {
        _selected = null;
        _note = 'That pour does not work. Match the top color, or use an empty lantern with room.';
      });
      return;
    }

    _history.add(before);
    setState(() {
      _selected = null;
      _hint = null;
      _note = 'Poured $moved.';
    });
    await _persist();
    if (isSolved(_board) && mounted) {
      await _store.markCompleted();
      if (!mounted) return;
      // Interstitial slot exists, and level one never presents it.
      await InterstitialSlot(_ads).showAfterLevel(context, completedLevel: 1);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const WinScreen()),
      );
    }
  }

  Future<void> _undo() async {
    if (_history.isEmpty) return;
    setState(() {
      _board = _history.removeLast();
      _selected = null;
      _hint = null;
      _note = 'Last pour undone.';
    });
    await _persist();
  }

  Future<void> _restart() async {
    setState(() {
      _board = levelOneBoard();
      _history.clear();
      _selected = null;
      _hint = null;
      _note = 'Level one restarted.';
    });
    await _store.clearBoard();
    await _persist();
  }

  void _applyHint() {
    final hint = findHint(_board);
    setState(() {
      _hint = hint;
      _note = hint == null
          ? 'No hint is available.'
          : 'Hint: pour from lantern ${hint.from + 1} into lantern ${hint.to + 1}.';
    });
  }

  Future<void> _rewardedHint() async {
    final earned = await _ads.showRewarded(
      context,
      placement: 'lantern_hint',
      rewardLabel: 'one free hint',
    );
    if (earned && mounted) _applyHint();
  }

  Future<void> _rewardedLantern() async {
    if (_board.length >= 4) {
      setState(() => _note = 'The extra lantern is already on the stall.');
      return;
    }
    final earned = await _ads.showRewarded(
      context,
      placement: 'lantern_extra',
      rewardLabel: 'one extra empty lantern',
    );
    if (!earned || !mounted) return;
    setState(() {
      _history.add(copyBoard(_board));
      _board = [..._board, Lantern(capacity: 4)];
      _note = 'An extra empty lantern was added.';
    });
    await _persist();
  }

  Future<void> _buyCoins() async {
    final bought = await _shop.buy(
      context,
      const StoreProduct(
        id: 'coin_pack',
        title: 'Coin pack',
        priceLabel: '\$1.99',
      ),
    );
    if (!bought || !mounted) return;
    setState(() {
      _coins += 50;
      _note = 'Test purchase added 50 coins.';
    });
    await _store.setCoins(_coins);
  }

  Future<void> _spendCoinHint() async {
    if (_coins <= 0) {
      setState(
        () => _note = 'No coins left. The coin pack is a test purchase.',
      );
      return;
    }
    setState(() => _coins -= 1);
    await _store.setCoins(_coins);
    _applyHint();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NightFestivalBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const Expanded(
                      child: Text(
                        'Level one',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text('Coins $_coins'),
                  ],
                ),
                Text(_note, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Expanded(
                  child: Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 16,
                      children: [
                        for (var i = 0; i < _board.length; i++)
                          LanternView(
                            lantern: _board[i],
                            selected: _selected == i,
                            hinted: _hint?.from == i || _hint?.to == i,
                            onTap: () => _onLanternTap(i),
                          ),
                      ],
                    ),
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(onPressed: _undo, child: const Text('Undo')),
                    OutlinedButton(
                      onPressed: _restart,
                      child: const Text('Restart'),
                    ),
                    OutlinedButton(
                      onPressed: _applyHint,
                      child: const Text('Hint'),
                    ),
                    OutlinedButton(
                      onPressed: _spendCoinHint,
                      child: const Text('Hint for 1 coin'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonal(
                      onPressed: _rewardedHint,
                      child: const Text('Test ad: free hint'),
                    ),
                    FilledButton.tonal(
                      onPressed: _rewardedLantern,
                      child: const Text('Test ad: extra lantern'),
                    ),
                    FilledButton(
                      onPressed: _buyCoins,
                      child: const Text('Test purchase: \$1.99 coin pack'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WinScreen extends StatelessWidget {
  const WinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NightFestivalBackdrop(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Text(
                  'The lanterns are sorted',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFE8B0),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Every paper lantern is empty or holds a single glowing oil.',
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () async {
                    final progress = await LanternProgressStore().load();
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            PlayScreen(resume: null, coins: progress.coins),
                      ),
                    );
                  },
                  child: const Text('Replay level one'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  child: const Text('Back to start'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
