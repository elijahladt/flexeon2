import 'package:flutter/material.dart';

enum BodyView { front, back }

class BodySelector extends StatefulWidget {
  const BodySelector({
    super.key,
    required this.selectedParts,
    required this.onChanged,
  });

  final List<String> selectedParts;
  final ValueChanged<List<String>> onChanged;

  @override
  State<BodySelector> createState() => _BodySelectorState();
}

class _BodySelectorState extends State<BodySelector> {
  BodyView _bodyView = BodyView.front;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = widget.selectedParts.toSet();
    final hotspots = _bodyView == BodyView.front
        ? _frontHotspots
        : _backHotspots;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Affected body regions', style: theme.textTheme.titleMedium),
            Text(
              '${selected.length} selected',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SegmentedButton<BodyView>(
          selected: <BodyView>{_bodyView},
          showSelectedIcon: false,
          onSelectionChanged: (selection) {
            setState(() => _bodyView = selection.first);
          },
          segments: const [
            ButtonSegment<BodyView>(
              value: BodyView.front,
              label: Text('Front'),
              icon: Icon(Icons.accessibility_new_rounded),
            ),
            ButtonSegment<BodyView>(
              value: BodyView.back,
              label: Text('Back'),
              icon: Icon(Icons.directions_walk_rounded),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.25),
            ),
          ),
          child: AspectRatio(
            aspectRatio: 0.82,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _SilhouettePainter(
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    for (final hotspot in hotspots)
                      Positioned(
                        left: constraints.maxWidth * hotspot.x - 40,
                        top: constraints.maxHeight * hotspot.y - 18,
                        child: FilterChip(
                          label: Text(hotspot.label),
                          selected: selected.contains(hotspot.key),
                          onSelected: (_) => _togglePart(hotspot.key),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _togglePart(String part) {
    final next = widget.selectedParts.toSet();
    if (next.contains(part)) {
      next.remove(part);
    } else {
      next.add(part);
    }
    widget.onChanged(next.toList()..sort());
  }
}

class _Hotspot {
  const _Hotspot({
    required this.key,
    required this.label,
    required this.x,
    required this.y,
  });

  final String key;
  final String label;
  final double x;
  final double y;
}

class _SilhouettePainter extends CustomPainter {
  const _SilhouettePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final centerX = size.width / 2;

    canvas.drawCircle(
      Offset(centerX, size.height * 0.13),
      size.width * 0.09,
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, size.height * 0.38),
          width: size.width * 0.26,
          height: size.height * 0.34,
        ),
        const Radius.circular(30),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX - size.width * 0.18, size.height * 0.33),
          width: size.width * 0.10,
          height: size.height * 0.24,
        ),
        const Radius.circular(20),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX + size.width * 0.18, size.height * 0.33),
          width: size.width * 0.10,
          height: size.height * 0.24,
        ),
        const Radius.circular(20),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX - size.width * 0.08, size.height * 0.72),
          width: size.width * 0.10,
          height: size.height * 0.28,
        ),
        const Radius.circular(20),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX + size.width * 0.08, size.height * 0.72),
          width: size.width * 0.10,
          height: size.height * 0.28,
        ),
        const Radius.circular(20),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SilhouettePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

const List<_Hotspot> _frontHotspots = <_Hotspot>[
  _Hotspot(key: 'neck', label: 'Neck', x: 0.50, y: 0.16),
  _Hotspot(key: 'left-shoulder', label: 'L Shoulder', x: 0.22, y: 0.26),
  _Hotspot(key: 'right-shoulder', label: 'R Shoulder', x: 0.78, y: 0.26),
  _Hotspot(key: 'chest', label: 'Chest', x: 0.50, y: 0.27),
  _Hotspot(key: 'left-elbow', label: 'L Elbow', x: 0.16, y: 0.43),
  _Hotspot(key: 'right-elbow', label: 'R Elbow', x: 0.84, y: 0.43),
  _Hotspot(key: 'hips', label: 'Hips', x: 0.50, y: 0.50),
  _Hotspot(key: 'left-knee', label: 'L Knee', x: 0.33, y: 0.74),
  _Hotspot(key: 'right-knee', label: 'R Knee', x: 0.67, y: 0.74),
  _Hotspot(key: 'left-ankle', label: 'L Ankle', x: 0.31, y: 0.92),
  _Hotspot(key: 'right-ankle', label: 'R Ankle', x: 0.69, y: 0.92),
];

const List<_Hotspot> _backHotspots = <_Hotspot>[
  _Hotspot(key: 'upper-back', label: 'Upper Back', x: 0.50, y: 0.24),
  _Hotspot(key: 'left-scapula', label: 'L Scapula', x: 0.27, y: 0.28),
  _Hotspot(key: 'right-scapula', label: 'R Scapula', x: 0.73, y: 0.28),
  _Hotspot(key: 'lower-back', label: 'Lower Back', x: 0.50, y: 0.44),
  _Hotspot(key: 'left-glute', label: 'L Glute', x: 0.36, y: 0.56),
  _Hotspot(key: 'right-glute', label: 'R Glute', x: 0.64, y: 0.56),
  _Hotspot(key: 'left-hamstring', label: 'L Hamstring', x: 0.27, y: 0.72),
  _Hotspot(key: 'right-hamstring', label: 'R Hamstring', x: 0.73, y: 0.72),
  _Hotspot(key: 'left-calf', label: 'L Calf', x: 0.31, y: 0.90),
  _Hotspot(key: 'right-calf', label: 'R Calf', x: 0.69, y: 0.90),
];
