import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../providers/motion_controller.dart';
import '../providers/painting_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/premium_card.dart';

class _Stroke {
  const _Stroke({
    required this.color,
    required this.width,
    required this.points,
  });

  final Color color;
  final double width;
  final List<Offset> points; // normalized 0..1

  Map<String, dynamic> toJson() => <String, dynamic>{
        'color': color.toARGB32(),
        'width': width,
        'points': points.map((p) => <double>[p.dx, p.dy]).toList(),
      };

  static _Stroke fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'] is List ? json['points'] as List : const [];
    final points = <Offset>[
      for (final point in rawPoints)
        if (point is List && point.length >= 2 && point[0] is num && point[1] is num)
          Offset((point[0] as num).toDouble(), (point[1] as num).toDouble()),
    ];
    return _Stroke(
      color: Color(json['color'] is int ? json['color'] as int : 0xFF3A2E2B),
      width: json['width'] is num
          ? (json['width'] as num).toDouble()
          : 6.0,
      points: points,
    );
  }
}

/// Paints normalized strokes on any canvas size.
class _StrokePainter extends CustomPainter {
  const _StrokePainter(this.strokes);

  final List<_Stroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final path = Path();
      final first = stroke.points.first;
      path.moveTo(first.dx * size.width, first.dy * size.height);
      for (final point in stroke.points.skip(1)) {
        path.lineTo(point.dx * size.width, point.dy * size.height);
      }
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          Offset(first.dx * size.width, first.dy * size.height),
          stroke.width / 2,
          paint,
        );
      } else {
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StrokePainter oldDelegate) => oldDelegate.strokes != strokes;
}

/// Offline freehand Painting Studio (Prompt 13).
/// Artwork is stored as vector strokes on this device only ? no uploads.
class PaintingStudioScreen extends StatefulWidget {
  const PaintingStudioScreen({super.key});

  @override
  State<PaintingStudioScreen> createState() => _PaintingStudioScreenState();
}

class _PaintingStudioScreenState extends State<PaintingStudioScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  final List<_Stroke> _strokes = <_Stroke>[];
  _Stroke? _active;
  Color _color = EmotionId.happiness.color;
  double _brush = 6;
  EmotionId _mood = EmotionId.happiness;

  static const List<Color> _palette = <Color>[
    Color(0xFF3A2E2B),
    Color(0xFFFFC94A),
    Color(0xFFF26B5B),
    Color(0xFFFF9F43),
    Color(0xFF8FD3A6),
    Color(0xFF54D6C4),
    Color(0xFF5EB6F5),
    Color(0xFF9AA8E8),
    Color(0xFFB388EB),
    Colors.white,
  ];

  Offset? _normalized(Offset global) {
    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.width == 0 ||
        box.size.height == 0) {
      return null;
    }
    final local = box.globalToLocal(global);
    return Offset(
      (local.dx / box.size.width).clamp(0.0, 1.0),
      (local.dy / box.size.height).clamp(0.0, 1.0),
    );
  }

  void _down(Offset global) {
    final point = _normalized(global);
    if (point == null) return;
    setState(() {
      _active = _Stroke(color: _color, width: _brush, points: <Offset>[point]);
      _strokes.add(_active!);
    });
  }

  void _move(Offset global) {
    if (_active == null) return;
    final point = _normalized(global);
    if (point == null) return;
    setState(() => _active!.points.add(point));
  }

  void _up() {
    if (_active == null) return;
    setState(() => _active = null);
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(() => _strokes.removeLast());
  }

  void _clear() {
    if (_strokes.isEmpty) return;
    setState(() {
      _strokes.clear();
      _active = null;
    });
  }

  Future<void> _save() async {
    if (_strokes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Draw something first!')),
      );
      return;
    }
    final paintings = PaintingController.of(context);
    final progress = ProgressController.of(context);
    final encoded = _strokes.map((s) => s.toJson()).toList();
    await paintings.addPainting(emotion: _mood, strokes: encoded);
    await progress.completeGame('painting-studio');
    await progress.recordPainting();
    if (!mounted) return;
    _clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Painting saved on this device! ?')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paintings = PaintingController.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Painting Studio'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListenableBuilder(
              listenable: paintings,
              builder: (context, _) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Paint your feelings',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'There is no wrong way to paint. Your artwork stays '
                      'on this device only.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    PremiumCard(
                      color: _mood.softColor,
                      reducedMotion: reducedMotion,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Colours',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final swatch in _palette)
                                Semantics(
                                  button: true,
                                  label: 'Colour ${swatch.toARGB32().toRadixString(16)}',
                                  child: InkWell(
                                    onTap: () => setState(() => _color = swatch),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: swatch,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: _color == swatch
                                              ? theme.colorScheme.primary
                                              : theme.colorScheme.outlineVariant,
                                          width: _color == swatch ? 3 : 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text('Brush:',
                                  style: theme.textTheme.labelLarge),
                              for (final size in <double>[4, 8, 14])
                                ChoiceChip(
                                  label: Text(size == 4
                                      ? 'Fine'
                                      : size == 8
                                          ? 'Medium'
                                          : 'Bold'),
                                  selected: _brush == size,
                                  showCheckmark: false,
                                  onSelected: (_) =>
                                      setState(() => _brush = size),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              key: _canvasKey,
                              height: 240,
                              color: Colors.white,
                              child: GestureDetector(
                                onPanStart: (details) =>
                                    _down(details.globalPosition),
                                onPanUpdate: (details) =>
                                    _move(details.globalPosition),
                                onPanEnd: (_) => _up(),
                                onPanCancel: _up,
                                child: CustomPaint(
                                  painter: _StrokePainter(_strokes),
                                  size: Size.infinite,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _undo,
                                icon: const Icon(Icons.undo_rounded),
                                label: const Text('Undo'),
                              ),
                              OutlinedButton.icon(
                                onPressed: _clear,
                                icon: const Icon(Icons.delete_sweep_outlined),
                                label: const Text('Clear'),
                              ),
                              FilledButton.icon(
                                onPressed: _save,
                                icon: const Icon(Icons.save_outlined),
                                label: const Text('Save painting'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'This painting goes with:',
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final emotion in EmotionId.values)
                                ChoiceChip(
                                  avatar: Text(emotion.emoji),
                                  label: Text(emotion.shortLabel),
                                  selected: _mood == emotion,
                                  showCheckmark: false,
                                  onSelected: (_) =>
                                      setState(() => _mood = emotion),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'My saved paintings (${paintings.entries.length})',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (paintings.entries.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            'No paintings saved yet. Have a go above!',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                        ),
                        itemCount: paintings.entries.length,
                        itemBuilder: (context, index) {
                          final entry = paintings.entries[index];
                          final strokes = entry.strokes
                              .map(_Stroke.fromJson)
                              .toList();
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                Expanded(
                                  child: Container(
                                    color: entry.emotion.softColor,
                                    child: CustomPaint(
                                      painter: _StrokePainter(strokes),
                                      size: Size.infinite,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${entry.emotion.emoji} '
                                          '${entry.emotion.shortLabel}',
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelMedium,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            paintings.deletePainting(entry.id),
                                        tooltip: 'Delete painting',
                                        icon: const Icon(
                                            Icons.delete_outline, size: 18),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
