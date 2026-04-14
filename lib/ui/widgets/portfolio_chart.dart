import 'package:flutter/material.dart';

class PortfolioChart extends StatelessWidget {
  const PortfolioChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: CustomPaint(
        painter: PortfolioChartPainter(),
        child: Container(
          height: 150,
        ),
      ),
    );
  }
}

class PortfolioChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.amber[400]!
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = Colors.amber.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    // Portfolio growth data
    final dataPoints = [
      Offset(0, size.height * 0.9),
      Offset(size.width * 0.15, size.height * 0.85),
      Offset(size.width * 0.3, size.height * 0.75),
      Offset(size.width * 0.45, size.height * 0.65),
      Offset(size.width * 0.6, size.height * 0.5),
      Offset(size.width * 0.75, size.height * 0.3),
      Offset(size.width * 0.9, size.height * 0.2),
      Offset(size.width, size.height * 0.15),
    ];

    // Draw filled area
    final fillPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.9);
    
    for (int i = 1; i < dataPoints.length; i++) {
      fillPath.lineTo(dataPoints[i].dx, dataPoints[i].dy);
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);

    // Draw line
    final path = Path()
      ..moveTo(dataPoints[0].dx, dataPoints[0].dy);
    
    for (int i = 1; i < dataPoints.length; i++) {
      path.lineTo(dataPoints[i].dx, dataPoints[i].dy);
    }

    canvas.drawPath(path, paint);

    // Draw gradient overlay
    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.amber.withValues(alpha: 0.3),
          Colors.amber.withValues(alpha: 0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      gradientPaint,
    );

    // Draw points
    final pointPaint = Paint()
      ..color = Colors.amber[600]!
      ..style = PaintingStyle.fill;

    for (final point in dataPoints) {
      canvas.drawCircle(point, 4, pointPaint);
      
      // Add glow effect
      final glowPaint = Paint()
        ..color = Colors.amber.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      
      canvas.drawCircle(point, 8, glowPaint);
    }

    // Draw grid lines
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= 4; i++) {
      final y = (size.height / 4) * i;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
