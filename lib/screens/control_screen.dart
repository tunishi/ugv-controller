
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/bluetooth_service.dart';
import 'connection_screen.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({super.key});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen>
    with TickerProviderStateMixin {
  final _bt = BtService();
  String _cmd = '0';
  late AnimationController _glowCtrl;

  static const red = Color(0xFFFF1744);
  static const bg = Color(0xFF0D0D0D);

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _bt.connectionStream.listen((c) {
      if (mounted && !c) {
        _goBack();
      }
    });
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  void _goBack() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const ConnectionScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _sendDir(String c) {
    HapticFeedback.lightImpact();
    setState(() => _cmd = c);
    _bt.sendCommand(c);
  }

  void _stop() {
    setState(() => _cmd = '0');
    _bt.sendCommand('0');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              const Color(0xFF1A0808),
              bg,
              const Color(0xFF0A0A0A),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                // ═══ ÜST BAR: Başlık + Bağlantıyı Kes ═══
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: _headerRow()),
                    const SizedBox(width: 16),
                    SizedBox(width: 170, child: _disconnectBtn()),
                  ],
                ),
                // ═══ ORTA: D-Pad ═══
                Expanded(child: _dPad()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ───────────── HEADER ─────────────
  Widget _headerRow() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: red.withOpacity(0.12),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: red.withOpacity(0.2)),
          ),
          child: const Icon(Icons.precision_manufacturing_rounded,
              color: red, size: 18),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('UGV CONTROL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  )),
              Text('BLUETOOTH BAĞLI',
                  style: TextStyle(
                    color: Color(0xFF4CAF50),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  )),
            ],
          ),
        ),
        // Bağlantı LED
        AnimatedBuilder(
          animation: _glowCtrl,
          builder: (_, __) => Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF4CAF50),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4CAF50)
                      .withOpacity(0.3 + _glowCtrl.value * 0.4),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ───────────── D-PAD ─────────────
  Widget _dPad() {
    return LayoutBuilder(builder: (ctx, box) {
      final size = box.maxHeight.clamp(180.0, 360.0);
      final btnW = size * 0.32;
      final btnH = size * 0.28;

      return Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Arka plan çember
              Container(
                width: size * 0.98,
                height: size * 0.98,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      red.withOpacity(0.04),
                      Colors.transparent,
                    ],
                  ),
                  border: Border.all(color: red.withOpacity(0.08)),
                ),
              ),
              // İç çember
              Container(
                width: size * 0.55,
                height: size * 0.55,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: red.withOpacity(0.06)),
                ),
              ),

              // İLERİ (1)
              Positioned(
                top: 0,
                left: (size - btnW) / 2,
                child: _dBtn(Icons.keyboard_double_arrow_up_rounded, 'İLERİ',
                    '1', btnW, btnH),
              ),
              // GERİ (4)
              Positioned(
                bottom: 0,
                left: (size - btnW) / 2,
                child: _dBtn(Icons.keyboard_double_arrow_down_rounded, 'GERİ',
                    '4', btnW, btnH),
              ),
              // SOL (3)
              Positioned(
                left: 0,
                top: (size - btnH) / 2,
                child: _dBtn(Icons.keyboard_double_arrow_left_rounded, 'SOL',
                    '3', btnW, btnH),
              ),
              // SAĞ (2)
              Positioned(
                right: 0,
                top: (size - btnH) / 2,
                child: _dBtn(Icons.keyboard_double_arrow_right_rounded, 'SAĞ',
                    '2', btnW, btnH),
              ),

              // Orta DUR
              GestureDetector(
                onTap: _stop,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: size * 0.22,
                  height: size * 0.22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _cmd == '0'
                        ? red.withOpacity(0.2)
                        : Colors.white.withOpacity(0.03),
                    border: Border.all(
                      color:
                      _cmd == '0' ? red.withOpacity(0.5) : Colors.white10,
                      width: 2,
                    ),
                    boxShadow: _cmd == '0'
                        ? [
                      BoxShadow(
                          color: red.withOpacity(0.3), blurRadius: 12)
                    ]
                        : [],
                  ),
                  child: Icon(Icons.stop_rounded,
                      color: _cmd == '0' ? red : Colors.white24, size: 22),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _dBtn(
      IconData icon, String label, String cmd, double w, double h) {
    final active = _cmd == cmd;

    return GestureDetector(
      onTapDown: (_) => _sendDir(cmd),
      onTapUp: (_) => _stop(),
      onTapCancel: _stop,
      onLongPressStart: (_) => _sendDir(cmd),
      onLongPressEnd: (_) => _stop(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: w,
        height: h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: active
              ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [red.withOpacity(0.35), red.withOpacity(0.15)],
          )
              : null,
          color: active ? null : Colors.white.withOpacity(0.04),
          border: Border.all(
            color: active ? red.withOpacity(0.7) : Colors.white.withOpacity(0.08),
            width: active ? 2 : 1,
          ),
          boxShadow: active
              ? [
            BoxShadow(
                color: red.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: -4),
            BoxShadow(
                color: red.withOpacity(0.15),
                blurRadius: 40,
                spreadRadius: -8),
          ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: active ? Colors.white : Colors.white38,
                size: h * 0.4),
            Text(label,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white24,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                )),
          ],
        ),
      ),
    );
  }

  // ───────────── BAĞLANTI KES ─────────────
  Widget _disconnectBtn() {
    return SizedBox(
      width: double.infinity,
      height: 36,
      child: OutlinedButton.icon(
        onPressed: () async {
          await _bt.disconnect();
          if (mounted) _goBack();
        },
        icon: const Icon(Icons.link_off, size: 14),
        label: const Text('BAĞLANTIYI KES',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1)),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white30,
          side: BorderSide(color: Colors.white.withOpacity(0.08)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}