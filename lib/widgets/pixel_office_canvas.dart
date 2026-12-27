import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

class PixelOfficeCanvas extends StatefulWidget {
  const PixelOfficeCanvas({
    super.key,
    required this.agents,
    required this.selectedAgentId,
    required this.killSwitchActive,
    required this.onAgentTap,
  });

  final List<AgentModel> agents;
  final String selectedAgentId;
  final bool killSwitchActive;
  final ValueChanged<AgentModel> onAgentTap;

  @override
  State<PixelOfficeCanvas> createState() => _PixelOfficeCanvasState();
}

class _PixelOfficeCanvasState extends State<PixelOfficeCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  static List<Offset> _positionsForCount(int count) {
    if (count <= 5) {
      return const [
        Offset(0.50, 0.36), // Leader
        Offset(0.22, 0.62),
        Offset(0.78, 0.62),
        Offset(0.22, 0.85),
        Offset(0.78, 0.85),
      ];
    }
    final list = <Offset>[const Offset(0.50, 0.33)];
    final rest = count - 1;
    final cols = rest <= 4 ? 2 : 3;
    final rows = (rest / cols).ceil();
    for (int i = 0; i < rest; i++) {
      final r = i ~/ cols;
      final c = i % cols;
      final x = cols == 2 ? (c == 0 ? 0.25 : 0.75) : (0.20 + c * 0.30);
      final y = 0.56 + (rows == 1 ? 0.14 : (r / (rows - 1)) * 0.30);
      list.add(Offset(x, y));
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _handleTap(TapUpDetails details, Size size) {
    final tap = details.localPosition;
    final positions = _positionsForCount(widget.agents.length);
    for (int i = 0; i < widget.agents.length && i < positions.length; i++) {
      final pos = positions[i];
      final center = Offset(pos.dx * size.width, pos.dy * size.height - 16);
      if ((tap - center).distance < 44) {
        widget.onAgentTap(widget.agents[i]);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0E1525),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.emerald.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, 276);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _handleTap(d, size),
            child: AnimatedBuilder(
              animation: _anim,
              builder: (context, _) {
                return CustomPaint(
                  size: size,
                  painter: _OfficePainter(
                    agents: widget.agents,
                    selectedAgentId: widget.selectedAgentId,
                    killSwitchActive: widget.killSwitchActive,
                    phase: _anim.value,
                    deskPositions: _positionsForCount(widget.agents.length),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _OfficePainter extends CustomPainter {
  _OfficePainter({
    required this.agents,
    required this.selectedAgentId,
    required this.killSwitchActive,
    required this.phase,
    required this.deskPositions,
  });

  final List<AgentModel> agents;
  final String selectedAgentId;
  final bool killSwitchActive;
  final double phase;
  final List<Offset> deskPositions;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Floor background with crisp pixel tiles
    final floorPaint = Paint()..color = const Color(0xFF131C2E);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), floorPaint);

    const tileSize = 18.0;
    final altTilePaint = Paint()..color = const Color(0xFF162136);
    for (double y = 44; y < h; y += tileSize) {
      for (double x = 0; x < w; x += tileSize) {
        final odd = (((x / tileSize).floor() + (y / tileSize).floor()) % 2) == 0;
        if (odd) {
          canvas.drawRect(Rect.fromLTWH(x, y, tileSize, tileSize), altTilePaint);
        }
      }
    }

    // 2. Back wall
    final wallPaint = Paint()..color = const Color(0xFF0B111E);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, 46), wallPaint);
    canvas.drawRect(
      Rect.fromLTWH(0, 44, w, 3),
      Paint()..color = const Color(0xFF283856),
    );

    // 3. Window panels on wall
    final winFrame = Paint()..color = const Color(0xFF1E2B44);
    final winGlass = Paint()..color = const Color(0xFF0F2540);
    final starPaint = Paint()..color = AppColors.cyan.withValues(alpha: 0.45);
    for (final wx in [w * 0.14, w * 0.68]) {
      final rect = Rect.fromLTWH(wx, 10, w * 0.18, 24);
      canvas.drawRect(rect, winFrame);
      canvas.drawRect(rect.deflate(2), winGlass);
      canvas.drawRect(Rect.fromLTWH(wx + 6, 15, 2, 2), starPaint);
      canvas.drawRect(Rect.fromLTWH(wx + 18, 22, 2, 2), starPaint);
      canvas.drawRect(Rect.fromLTWH(wx + 32, 14, 2, 2), starPaint);
    }

    // 4. Center neon sign
    final signRect = Rect.fromCenter(center: Offset(w * 0.5, 22), width: 108, height: 18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(signRect, const Radius.circular(4)),
      Paint()..color = const Color(0xFF141E30),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(signRect, const Radius.circular(4)),
      Paint()
        ..color = killSwitchActive ? AppColors.red : AppColors.emerald
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    _drawText(
      canvas,
      killSwitchActive ? 'KAPALI' : 'AGENTSPACE',
      Offset(w * 0.5, 22),
      TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.4,
        color: killSwitchActive ? AppColors.red : AppColors.emerald,
      ),
      centered: true,
    );

    // 5. Center office rug
    final rugRect = Rect.fromCenter(center: Offset(w * 0.5, h * 0.66), width: w * 0.28, height: 108);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rugRect, const Radius.circular(8)),
      Paint()..color = const Color(0xFF1A2540).withValues(alpha: 0.75),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rugRect.deflate(5), const Radius.circular(6)),
      Paint()
        ..color = AppColors.violet.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 6. Server rack (top left) & Coffee corner (top right)
    _drawServerRack(canvas, Offset(18, 52));
    _drawPlant(canvas, Offset(w - 28, 56));
    _drawPlant(canvas, Offset(18, h - 32));
    _drawCoffeeMachine(canvas, Offset(w - 40, h - 42));

    // 7. Draw each desk + pixel agent
    for (int i = 0; i < agents.length && i < deskPositions.length; i++) {
      final agent = agents[i];
      final pos = deskPositions[i];
      final center = Offset(pos.dx * w, pos.dy * h);
      final isSelected = agent.id == selectedAgentId;
      _drawDeskAndAgent(canvas, center, agent, isSelected, i);
    }
  }

  void _drawServerRack(Canvas canvas, Offset origin) {
    final rack = Rect.fromLTWH(origin.dx, origin.dy, 22, 34);
    canvas.drawRect(rack, Paint()..color = const Color(0xFF1E293B));
    canvas.drawRect(
      rack,
      Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final blink = sin(phase * pi * 2) > 0;
    for (int i = 0; i < 4; i++) {
      final y = origin.dy + 6 + i * 7;
      canvas.drawRect(Rect.fromLTWH(origin.dx + 4, y, 14, 3), Paint()..color = const Color(0xFF0F172A));
      final ledColor = killSwitchActive
          ? AppColors.red
          : (i.isEven ? (blink ? AppColors.emerald : AppColors.cyan) : AppColors.emerald);
      canvas.drawRect(Rect.fromLTWH(origin.dx + 14, y + 0.5, 2.5, 2), Paint()..color = ledColor);
    }
  }

  void _drawPlant(Canvas canvas, Offset origin) {
    canvas.drawRect(Rect.fromLTWH(origin.dx, origin.dy + 10, 12, 10), Paint()..color = const Color(0xFF92400E));
    canvas.drawRect(Rect.fromLTWH(origin.dx - 2, origin.dy + 8, 16, 3), Paint()..color = const Color(0xFFB45309));
    canvas.drawRect(Rect.fromLTWH(origin.dx + 1, origin.dy, 10, 9), Paint()..color = const Color(0xFF059669));
    canvas.drawRect(Rect.fromLTWH(origin.dx - 2, origin.dy + 3, 5, 5), Paint()..color = const Color(0xFF10B981));
    canvas.drawRect(Rect.fromLTWH(origin.dx + 9, origin.dy + 2, 5, 5), Paint()..color = const Color(0xFF34D399));
  }

  void _drawCoffeeMachine(Canvas canvas, Offset origin) {
    canvas.drawRect(Rect.fromLTWH(origin.dx, origin.dy, 22, 22), Paint()..color = const Color(0xFF334155));
    canvas.drawRect(Rect.fromLTWH(origin.dx + 4, origin.dy + 4, 14, 8), Paint()..color = const Color(0xFF1E293B));
    canvas.drawRect(Rect.fromLTWH(origin.dx + 8, origin.dy + 14, 6, 5), Paint()..color = const Color(0xFFF8FAFC));
    final steam = sin(phase * pi * 4) * 1.5;
    canvas.drawRect(
      Rect.fromLTWH(origin.dx + 10, origin.dy + 10 + steam, 2, 3),
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );
  }

  void _drawDeskAndAgent(
    Canvas canvas,
    Offset center,
    AgentModel agent,
    bool isSelected,
    int index,
  ) {
    final isWorking = agent.status == AgentStatus.working && !killSwitchActive;
    final isWaiting = agent.status == AgentStatus.waitingApproval;
    final bob = isWorking ? sin(phase * pi * 6 + index) * 1.8 : sin(phase * pi * 2 + index) * 0.6;

    // Selection halo
    if (isSelected) {
      final halo = Rect.fromCenter(center: center + const Offset(0, -4), width: 92, height: 56);
      canvas.drawRRect(
        RRect.fromRectAndRadius(halo, const Radius.circular(10)),
        Paint()
          ..color = AppColors.emerald.withValues(alpha: 0.10)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(halo, const Radius.circular(10)),
        Paint()
          ..color = AppColors.emerald.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    // Desk shadow & wood top
    final deskW = agent.isLeader ? 78.0 : 66.0;
    const deskH = 18.0;
    final deskRect = Rect.fromCenter(center: center + const Offset(0, 6), width: deskW, height: deskH);
    canvas.drawRect(deskRect.shift(const Offset(0, 4)), Paint()..color = Colors.black.withValues(alpha: 0.35));
    canvas.drawRect(deskRect, Paint()..color = agent.isLeader ? const Color(0xFF5B3A29) : const Color(0xFF3E4C63));
    canvas.drawRect(
      Rect.fromLTWH(deskRect.left, deskRect.top, deskW, 4),
      Paint()..color = agent.isLeader ? const Color(0xFF7C4F38) : const Color(0xFF526480),
    );

    // Pixel agent head/body sitting behind desk
    final px = center.dx;
    final py = center.dy - 14 + bob;

    // Shoulders / shirt
    canvas.drawRect(Rect.fromLTWH(px - 10, py + 2, 20, 14), Paint()..color = agent.shirtColor);
    // Head
    canvas.drawRect(Rect.fromLTWH(px - 8, py - 12, 16, 14), Paint()..color = const Color(0xFFF3C6A5));
    // Hair
    canvas.drawRect(Rect.fromLTWH(px - 9, py - 15, 18, 6), Paint()..color = agent.hairColor);
    canvas.drawRect(Rect.fromLTWH(px - 9, py - 11, 3, 7), Paint()..color = agent.hairColor);
    canvas.drawRect(Rect.fromLTWH(px + 6, py - 11, 3, 7), Paint()..color = agent.hairColor);
    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF0F172A);
    canvas.drawRect(Rect.fromLTWH(px - 4, py - 6, 2.5, 2.5), eyePaint);
    canvas.drawRect(Rect.fromLTWH(px + 2, py - 6, 2.5, 2.5), eyePaint);

    // Leader crown pixel accent
    if (agent.isLeader) {
      final crown = Paint()..color = AppColors.amber;
      canvas.drawRect(Rect.fromLTWH(px - 6, py - 19, 12, 3), crown);
      canvas.drawRect(Rect.fromLTWH(px - 6, py - 21, 2.5, 2), crown);
      canvas.drawRect(Rect.fromLTWH(px - 1.2, py - 22, 2.5, 3), crown);
      canvas.drawRect(Rect.fromLTWH(px + 3.5, py - 21, 2.5, 2), crown);
    }

    // Monitor on desk
    final screenColor = killSwitchActive
        ? const Color(0xFF1F2937)
        : isWaiting
            ? AppColors.amber
            : isWorking
                ? (agent.isLeader ? AppColors.violet : AppColors.emerald)
                : const Color(0xFF334155);
    final monRect = Rect.fromCenter(center: center + const Offset(0, -1), width: 22, height: 12);
    canvas.drawRect(monRect, Paint()..color = const Color(0xFF0F172A));
    canvas.drawRect(monRect.deflate(2), Paint()..color = screenColor.withValues(alpha: isWorking || isWaiting ? 0.85 : 0.45));
    if (isWorking) {
      canvas.drawRect(
        monRect.inflate(3),
        Paint()
          ..color = screenColor.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }

    // Status dot + name tag pill below desk
    final dotColor = killSwitchActive
        ? AppColors.red
        : isWaiting
            ? AppColors.amber
            : isWorking
                ? AppColors.emerald
                : AppColors.textMuted;

    final labelY = center.dy + 22;
    _drawText(
      canvas,
      agent.name,
      Offset(px + 4, labelY),
      const TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
      centered: true,
    );
    canvas.drawCircle(Offset(px - 15, labelY), 3, Paint()..color = dotColor);

    // Floating speech bubble
    if (agent.speechBubble != null && agent.speechBubble!.isNotEmpty) {
      final bubbleY = py - (agent.isLeader ? 36 : 29);
      final textStyle = TextStyle(
        fontSize: 8.5,
        fontWeight: FontWeight.w600,
        color: isWaiting ? const Color(0xFF451A03) : AppColors.textPrimary,
      );
      final tp = TextPainter(
        text: TextSpan(text: agent.speechBubble, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final bw = tp.width + 12;
      const bh = 16.0;
      final bRect = Rect.fromCenter(center: Offset(px, bubbleY), width: bw, height: bh);
      canvas.drawRRect(
        RRect.fromRectAndRadius(bRect, const Radius.circular(6)),
        Paint()
          ..color = isWaiting ? AppColors.amber : const Color(0xFF1E293B),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(bRect, const Radius.circular(6)),
        Paint()
          ..color = isWaiting ? AppColors.amber : dotColor.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
      tp.paint(canvas, Offset(bRect.left + 6, bRect.top + (bh - tp.height) / 2));
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset pos,
    TextStyle style, {
    bool centered = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = centered
        ? Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2)
        : pos;
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _OfficePainter oldDelegate) => true;
}
