import 'dart:math';
import 'package:flutter/material.dart';

enum MapDecor { clouds, stars, snow, waves }

/// One buyable game background. The index in [kMaps] is the map id.
class MapDef {
  final int id;
  final String name;
  final int price; // diamonds, 0 = free starter map
  final List<Color> sky; // top -> bottom gradient
  final MapDecor decor;
  final Color decorColor;

  const MapDef({
    required this.id,
    required this.name,
    required this.price,
    required this.sky,
    required this.decor,
    required this.decorColor,
  });
}

const kMaps = <MapDef>[
  MapDef(
    id: 0,
    name: 'Blue Sky',
    price: 0,
    sky: [Color(0xFF2D7FE0), Color(0xFF8CC8FF), Color(0xFFD9F0FF)],
    decor: MapDecor.clouds,
    decorColor: Colors.white,
  ),
  MapDef(
    id: 1,
    name: 'Sunset',
    price: 500,
    sky: [Color(0xFF3D2C8D), Color(0xFFE5506D), Color(0xFFFFC371)],
    decor: MapDecor.clouds,
    decorColor: Color(0xFFFFE0D0),
  ),
  MapDef(
    id: 2,
    name: 'Night Sky',
    price: 1000,
    sky: [Color(0xFF050A24), Color(0xFF0B1F4D), Color(0xFF16346B)],
    decor: MapDecor.stars,
    decorColor: Colors.white,
  ),
  MapDef(
    id: 3,
    name: 'Ocean',
    price: 2000,
    sky: [Color(0xFF0A7E8C), Color(0xFF16A5B5), Color(0xFF9BE7EE)],
    decor: MapDecor.waves,
    decorColor: Colors.white,
  ),
  MapDef(
    id: 4,
    name: 'Snow Land',
    price: 3000,
    sky: [Color(0xFF7FA9D6), Color(0xFFC9E0F5), Color(0xFFF4FAFF)],
    decor: MapDecor.snow,
    decorColor: Colors.white,
  ),
  MapDef(
    id: 5,
    name: 'Desert',
    price: 4000,
    sky: [Color(0xFFF08A24), Color(0xFFF7C46C), Color(0xFFFCE9B8)],
    decor: MapDecor.clouds,
    decorColor: Color(0xFFFFF3D6),
  ),
  MapDef(
    id: 6,
    name: 'Deep Space',
    price: 5000,
    sky: [Color(0xFF000000), Color(0xFF1B0B3B), Color(0xFF3B1466)],
    decor: MapDecor.stars,
    decorColor: Color(0xFFE8D9FF),
  ),
];

MapDef mapById(int id) => (id >= 0 && id < kMaps.length) ? kMaps[id] : kMaps[0];

/// Draws the whole background. Call it with the canvas in WORLD units
/// (width = [worldW], height = [worldH]). [t] is game time in seconds.
void paintMapBackground(
  Canvas canvas,
  MapDef m,
  double worldW,
  double worldH,
  double t,
) {
  final rect = Rect.fromLTWH(0, 0, worldW, worldH);
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: m.sky,
      ).createShader(rect),
  );

  switch (m.decor) {
    case MapDecor.clouds:
      _clouds(canvas, m, worldW, worldH, t);
      break;
    case MapDecor.stars:
      _stars(canvas, m, worldW, worldH, t);
      if (m.id == 6) _planet(canvas, worldW, worldH);
      break;
    case MapDecor.snow:
      _snow(canvas, m, worldW, worldH, t);
      break;
    case MapDecor.waves:
      _waves(canvas, m, worldW, worldH, t);
      break;
  }
}

void _clouds(Canvas canvas, MapDef m, double w, double h, double t) {
  final cp = Paint()..color = m.decorColor.withOpacity(0.55);
  final r = Random(7);
  for (int i = 0; i < 9; i++) {
    final x = r.nextDouble() * w;
    final y0 = r.nextDouble() * 1000;
    final k = 0.8 + r.nextDouble() * 1.0;
    final speed = 14 + r.nextDouble() * 18;
    final y = (y0 + t * speed) % (h + 200) - 100;
    canvas.drawCircle(Offset(x, y), 22 * k, cp);
    canvas.drawCircle(Offset(x + 26 * k, y + 6 * k), 18 * k, cp);
    canvas.drawCircle(Offset(x - 24 * k, y + 8 * k), 16 * k, cp);
    canvas.drawCircle(Offset(x + 8 * k, y + 12 * k), 20 * k, cp);
  }
}

void _stars(Canvas canvas, MapDef m, double w, double h, double t) {
  final r = Random(11);
  for (int i = 0; i < 70; i++) {
    final x = r.nextDouble() * w;
    final y0 = r.nextDouble() * 1200;
    final size = 0.8 + r.nextDouble() * 1.8;
    final speed = 8 + r.nextDouble() * 30;
    final tw = 0.45 + 0.55 * (0.5 + 0.5 * sin(t * 2 + i));
    final y = (y0 + t * speed) % (h + 20) - 10;
    canvas.drawCircle(
        Offset(x, y), size, Paint()..color = m.decorColor.withOpacity(tw));
  }
}

void _planet(Canvas canvas, double w, double h) {
  final c = Offset(w * 0.82, h * 0.16);
  canvas.drawCircle(c, 46, Paint()..color = const Color(0xFF7B3FE4));
  canvas.drawCircle(
      c.translate(-10, -10), 30, Paint()..color = const Color(0xFF9B6BFF));
  canvas.drawOval(
    Rect.fromCenter(center: c, width: 130, height: 22),
    Paint()
      ..color = const Color(0xFFFFD6FF).withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4,
  );
}

void _snow(Canvas canvas, MapDef m, double w, double h, double t) {
  final r = Random(5);
  for (int i = 0; i < 60; i++) {
    final x0 = r.nextDouble() * w;
    final y0 = r.nextDouble() * 1200;
    final size = 1.2 + r.nextDouble() * 2.4;
    final speed = 25 + r.nextDouble() * 45;
    final y = (y0 + t * speed) % (h + 20) - 10;
    final x = x0 + sin(t + i) * 10;
    canvas.drawCircle(Offset(x, y), size,
        Paint()..color = m.decorColor.withOpacity(0.9));
  }
}

void _waves(Canvas canvas, MapDef m, double w, double h, double t) {
  final p = Paint()
    ..color = m.decorColor.withOpacity(0.22)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  const gap = 90.0;
  final shift = (t * 40) % gap;
  for (double y = -gap + shift; y < h + gap; y += gap) {
    final path = Path()..moveTo(0, y);
    for (double x = 0; x <= w; x += 10) {
      path.lineTo(x, y + sin(x / 28 + y / 40) * 7);
    }
    canvas.drawPath(path, p);
  }
}
