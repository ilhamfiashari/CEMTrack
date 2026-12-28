import '../../imports.dart';

/// From where to where, one above the other on a small line: an open mark at
/// the start, a filled one at the end.
class TripRoute extends StatelessWidget {
  const TripRoute({super.key, required this.from, required this.to});

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget place(String name, {required bool end}) => Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: end ? p.ink : p.inkSoft,
        fontSize: 14.5,
        height: 1.35,
        fontWeight: end ? FontWeight.w700 : FontWeight.w500,
      ),
    );
    return Semantics(
      container: true,
      label: '$from → $to',
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 12,
              child: CustomPaint(
                painter: _RoutePainter(line: p.lineStrong, mark: p.accent),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  place(from, end: false),
                  const SizedBox(height: 5),
                  place(to, end: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({required this.line, required this.mark});

  final Color line;
  final Color mark;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    // The marks stand in the middle of the first and the last line.
    final top = Offset(x, (size.height - 5) / 4);
    final foot = Offset(x, size.height - (size.height - 5) / 4);
    final dots = Paint()..color = line;
    for (var y = top.dy + 7.5; y < foot.dy - 6; y += 4.2) {
      canvas.drawCircle(Offset(x, y), .95, dots);
    }
    canvas
      ..drawCircle(
        top,
        3.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = mark,
      )
      ..drawCircle(foot, 4.8, Paint()..color = mark);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.line != line || old.mark != mark;
}

/// A small fact with its sign, for the last line of a row.
class AppFact extends StatelessWidget {
  const AppFact({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: p.inkFaint),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.inkSoft,
              fontSize: 12.5,
              height: 1.4,
              fontFeatures: AppPalette.figures,
            ),
          ),
        ),
      ],
    );
  }
}
