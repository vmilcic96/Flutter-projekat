import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MaterialApp(
    debugShowCheckedModeBanner: false, home: Zmijica()));

class Zmijica extends StatefulWidget {
  const Zmijica({super.key});
  @override
  State<Zmijica> createState() => _ZmijicaState();
}

class _ZmijicaState extends State<Zmijica> {
  static const n = 15; // velicina table
  List<Point<int>> zmija = [];
  Point<int> hrana = const Point(10, 7);
  Point<int> smer = const Point(1, 0);
  Point<int> poslednji = const Point(1, 0);
  Timer? tajmer;
  bool kraj = false;

  int get poeni => zmija.length - 3;

  @override
  void initState() {
    super.initState();
    start();
  }

  @override
  void dispose() {
    tajmer?.cancel();
    super.dispose();
  }

  void start() {
    tajmer?.cancel();
    setState(() {
      zmija = const [Point(4, 7), Point(3, 7), Point(2, 7)].toList();
      smer = poslednji = const Point(1, 0);
      hrana = const Point(10, 7);
      kraj = false;
    });
    tajmer = Timer.periodic(const Duration(milliseconds: 220), (_) => korak());
  }

  void korak() {
    final glava = zmija.first + smer;
    poslednji = smer;
    final jede = glava == hrana;
    // rep se pomera, osim kad zmija jede
    final telo = jede ? zmija : zmija.sublist(0, zmija.length - 1);
    setState(() {
      if (glava.x < 0 || glava.y < 0 || glava.x >= n || glava.y >= n ||
          telo.contains(glava)) {
        kraj = true;
        tajmer?.cancel();
        return;
      }
      zmija = [glava, ...telo];
      if (jede) novaHrana();
    });
  }

  void novaHrana() {
    final slobodna = [
      for (var x = 0; x < n; x++)
        for (var y = 0; y < n; y++)
          if (!zmija.contains(Point(x, y))) Point(x, y)
    ];
    if (slobodna.isEmpty) {
      kraj = true;
      tajmer?.cancel();
    } else {
      hrana = slobodna[Random().nextInt(slobodna.length)];
    }
  }

  void okreni(int x, int y) {
    // zabranjen okret unazad
    if (x != -poslednji.x || y != -poslednji.y) smer = Point(x, y);
  }

  KeyEventResult taster(FocusNode cvor, KeyEvent dogadjaj) {
    final smerovi = {
      LogicalKeyboardKey.arrowUp: const Point(0, -1),
      LogicalKeyboardKey.arrowDown: const Point(0, 1),
      LogicalKeyboardKey.arrowLeft: const Point(-1, 0),
      LogicalKeyboardKey.arrowRight: const Point(1, 0),
    };
    final s = smerovi[dogadjaj.logicalKey];
    if (s == null) return KeyEventResult.ignored;
    if (dogadjaj is KeyDownEvent) okreni(s.x, s.y);
    return KeyEventResult.handled;
  }

  Widget dugme(IconData ikona, int x, int y) => Padding(
        padding: const EdgeInsets.all(4),
        child: IconButton.filled(
            iconSize: 32, onPressed: () => okreni(x, y), icon: Icon(ikona)),
      );

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: taster,
      child: Scaffold(
      appBar: AppBar(title: Text('Zmijica - poeni: $poeni')),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.count(
                  crossAxisCount: n,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var i = 0; i < n * n; i++)
                      Container(
                        margin: const EdgeInsets.all(1),
                        color: zmija.contains(Point(i % n, i ~/ n))
                            ? Colors.green
                            : hrana == Point(i % n, i ~/ n)
                                ? Colors.red
                                : Colors.grey.shade200,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (kraj)
            FilledButton(onPressed: start, child: const Text('Igraj ponovo')),
          dugme(Icons.keyboard_arrow_up, 0, -1),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            dugme(Icons.keyboard_arrow_left, -1, 0),
            dugme(Icons.keyboard_arrow_down, 0, 1),
            dugme(Icons.keyboard_arrow_right, 1, 0),
          ]),
        ]),
      ),
      ),
    );
  }
}
