import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/palette.dart';

class QrScannerPainter extends CustomPainter {
  final double animationValue;
  QrScannerPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final cutOut = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 240,
      height: 240,
    );

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRRect(RRect.fromRectAndRadius(cutOut, const Radius.circular(16))),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.75),
    );

    final laserY = cutOut.top + (cutOut.height * animationValue);
    canvas.drawLine(
      Offset(cutOut.left, laserY),
      Offset(cutOut.right, laserY),
      Paint()
        ..color = Palette.alertCoral
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant QrScannerPainter oldDelegate) => true;
}

class QrScannerModal extends StatefulWidget {
  final RideRequest trip;
  final VoidCallback onValidated;
  const QrScannerModal({super.key, required this.trip, required this.onValidated});

  @override
  State<QrScannerModal> createState() => _QrScannerModalState();
}

class _QrScannerModalState extends State<QrScannerModal> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scanner le Pass'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) => CustomPaint(
              size: Size.infinite,
              painter: QrScannerPainter(animationValue: _ctrl.value),
            ),
          ),
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.brandAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                widget.onValidated();
                Navigator.pop(context);
              },
              child: const Text('Simuler Scan Valide'),
            ),
          ),
        ],
      ),
    );
  }
}

class FictionalQrPainter extends CustomPainter {
  final String code;
  FictionalQrPainter({required this.code});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = Colors.white);

    void drawEye(double x, double y) {
      canvas.drawRect(Rect.fromLTWH(x, y, 36, 36), Paint()..color = Colors.black);
      canvas.drawRect(Rect.fromLTWH(x + 6, y + 6, 24, 24), Paint()..color = Colors.white);
      canvas.drawRect(Rect.fromLTWH(x + 12, y + 12, 12, 12), Paint()..color = Colors.black);
    }

    drawEye(10, 10);
    drawEye(size.width - 46, 10);
    drawEye(10, size.height - 46);
  }

  @override
  bool shouldRepaint(covariant FictionalQrPainter oldDelegate) => false;
}

class QrPassModal extends StatelessWidget {
  final RideRequest trip;
  const QrPassModal({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pass Montée Sécurisé', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 150,
              height: 150,
              child: CustomPaint(painter: FictionalQrPainter(code: trip.tripCode)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Palette.brandPrimary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                trip.tripCode,
                style: const TextStyle(
                  color: Palette.brandPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Passager(s) : ${trip.children.map((c) => c.firstName).join(", ")}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}