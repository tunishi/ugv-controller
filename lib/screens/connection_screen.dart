import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/bluetooth_service.dart';
import 'control_screen.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key});

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen>
    with SingleTickerProviderStateMixin {
  final _bt = BtService();
  List<ScanResult> _devices = [];
  bool _isScanning = false;
  bool _isConnecting = false;
  String? _connectingId;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _bt.scanResults.listen((r) {
      if (mounted) setState(() => _devices = r);
    });

    _requestPermsAndScan();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestPermsAndScan() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();
    _startScan();
  }

  Future<void> _startScan() async {
    setState(() => _isScanning = true);
    await _bt.startScan(timeout: const Duration(seconds: 12));
    if (mounted) setState(() => _isScanning = false);
  }

  Future<void> _connect(BluetoothDevice device) async {
    setState(() {
      _isConnecting = true;
      _connectingId = device.remoteId.str;
    });

    final ok = await _bt.connect(device);
    if (!mounted) return;

    if (ok) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const ControlScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } else {
      setState(() {
        _isConnecting = false;
        _connectingId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Bağlantı başarısız!'),
          backgroundColor: Colors.red.shade900,
        ),
      );
    }
  }

  // Sadece debug modunda: bağlantı olmadan kontrol ekranını aç
  void _openControlForTest() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ControlScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFFF1744);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D0D0D), Color(0xFF1A0A0A), Color(0xFF0D0D0D)],
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              // ── SOL PANEL: Logo ve Başlık ──
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (_, __) => Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                red.withOpacity(0.15 + _pulseCtrl.value * 0.1),
                                Colors.transparent,
                              ],
                            ),
                            border: Border.all(
                              color: red.withOpacity(0.3 + _pulseCtrl.value * 0.2),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.precision_manufacturing_rounded,
                            color: red,
                            size: 42,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'UGV',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 8,
                          height: 1,
                        ),
                      ),
                      const Text(
                        'KUMANDA SİSTEMİ',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFFFF1744),
                          letterSpacing: 6,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Tarama butonu
                      SizedBox(
                        width: 200,
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _isScanning ? null : _startScan,
                          icon: _isScanning
                              ? const SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                              : const Icon(Icons.radar, size: 18),
                          label: Text(
                            _isScanning ? 'TARANIYOR...' : 'CİHAZ TARA',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                              fontSize: 12,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: red,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: red.withOpacity(0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      // Sadece debug: bağlantısız test girişi
                      if (kDebugMode) ...[
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: _openControlForTest,
                          icon: const Icon(Icons.bug_report_outlined,
                              size: 14, color: Colors.white38),
                          label: const Text(
                            'TEST: KONTROL EKRANI',
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Dikey çizgi
              Container(
                width: 1,
                height: double.infinity,
                margin: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      red.withOpacity(0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),

              // ── SAĞ PANEL: Cihaz Listesi ──
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.bluetooth, color: red, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'BULUNAN CİHAZLAR',
                            style: TextStyle(
                              color: red,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 3,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${_devices.length} CİHAZ',
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: _devices.isEmpty
                            ? Center(
                          child: Text(
                            _isScanning
                                ? 'Cihazlar aranıyor...'
                                : 'Cihaz bulunamadı\nTARA butonuna basın',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.15),
                              fontSize: 14,
                            ),
                          ),
                        )
                            : ListView.separated(
                          itemCount: _devices.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(height: 6),
                          itemBuilder: (_, i) {
                            final dev = _devices[i].device;
                            final rssi = _devices[i].rssi;
                            final connecting =
                                _connectingId == dev.remoteId.str;

                            return GestureDetector(
                              onTap: _isConnecting
                                  ? null
                                  : () => _connect(dev),
                              child: AnimatedContainer(
                                duration:
                                const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: connecting
                                      ? red.withOpacity(0.1)
                                      : Colors.white.withOpacity(0.03),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: connecting
                                        ? red.withOpacity(0.4)
                                        : Colors.white.withOpacity(0.06),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: red.withOpacity(0.1),
                                        borderRadius:
                                        BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.bluetooth,
                                        color: red,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            dev.platformName,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            '$rssi dBm',
                                            style: const TextStyle(
                                              color: Colors.white30,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (connecting)
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: red,
                                        ),
                                      )
                                    else
                                      Container(
                                        padding:
                                        const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 5),
                                        decoration: BoxDecoration(
                                          color: red.withOpacity(0.15),
                                          borderRadius:
                                          BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'BAĞLAN',
                                          style: TextStyle(
                                            color: red,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}