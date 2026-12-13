import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class PaperMark extends StatelessWidget {
  const PaperMark({super.key, this.size = 34});
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: PaperMarkPainter(Theme.of(context).colorScheme.primary),
    ),
  );
}

class PaperMarkPainter extends CustomPainter {
  PaperMarkPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.save();
    canvas.translate(s * .5, s * .5);
    canvas.rotate(-.14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: const Offset(-3, 1),
          width: s * .68,
          height: s * .82,
        ),
        Radius.circular(s * .13),
      ),
      Paint()..color = color.withValues(alpha: .22),
    );
    canvas.rotate(.24);
    final path = Path()
      ..moveTo(-s * .27, -s * .4)
      ..lineTo(s * .12, -s * .4)
      ..lineTo(s * .34, -s * .17)
      ..lineTo(s * .34, s * .32)
      ..quadraticBezierTo(s * .34, s * .4, s * .24, s * .4)
      ..lineTo(-s * .27, s * .4)
      ..quadraticBezierTo(-s * .34, s * .4, -s * .34, s * .3)
      ..lineTo(-s * .34, -s * .3)
      ..quadraticBezierTo(-s * .34, -s * .4, -s * .27, -s * .4)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      Path()
        ..moveTo(s * .12, -s * .4)
        ..lineTo(s * .12, -s * .17)
        ..lineTo(s * .34, -s * .17)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: .45),
    );
    for (var i = 0; i < 2; i++) {
      canvas.drawLine(
        Offset(-s * .18, s * (.03 + i * .14)),
        Offset(s * (i == 0 ? .15 : .06), s * (.03 + i * .14)),
        Paint()
          ..color = Colors.white.withValues(alpha: .8)
          ..strokeWidth = s * .045
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PaperMarkPainter oldDelegate) =>
      color != oldDelegate.color;
}

class PaperIllustration extends StatelessWidget {
  const PaperIllustration({super.key});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 240,
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 164,
            height: 164,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: .06),
              shape: BoxShape.circle,
            ),
          ),
          Transform.translate(
            offset: const Offset(-34, 5),
            child: Transform.rotate(
              angle: -.18,
              child: _paper(context, 1, Icons.notes_rounded),
            ),
          ),
          Transform.translate(
            offset: const Offset(35, -4),
            child: Transform.rotate(
              angle: .14,
              child: _paper(context, 2, Icons.checklist_rounded),
            ),
          ),
          Positioned(
            right: 20,
            top: 19,
            child: Transform.rotate(
              angle: math.pi / 8,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 25,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _paper(BuildContext context, int color, IconData icon) => Container(
    width: 100,
    height: 132,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: paperColorForIllustration(context, color),
      borderRadius: BorderRadius.circular(17),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .07),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF365C49), size: 24),
        const SizedBox(height: 17),
        for (final width in [58.0, 46.0, 53.0])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              width: width,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF365C49).withValues(alpha: .18),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
      ],
    ),
  );

  Color paperColorForIllustration(BuildContext context, int index) =>
      index == 1 ? const Color(0xFFFFF0BB) : const Color(0xFFDFEBDD);
}
