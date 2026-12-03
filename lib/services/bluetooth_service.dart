import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// Araç komut protokolü (araç tarafındaki firmware ile eşleşmeli)
/// Her yazımda tek ASCII karakter gönderilir (bkz. control_screen.dart):
/// "1" = ileri, "4" = geri, "3" = sol, "2" = sağ, "0" = dur
class BtService {
  static final BtService _instance = BtService._internal();
  factory BtService() => _instance;
  BtService._internal();

  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _writeCharacteristic;
  StreamSubscription? _scanSub;

  final _scanCtrl = StreamController<List<ScanResult>>.broadcast();
  final _connCtrl = StreamController<bool>.broadcast();

  Stream<List<ScanResult>> get scanResults => _scanCtrl.stream;
  Stream<bool> get connectionStream => _connCtrl.stream;

  BluetoothDevice? get connectedDevice => _connectedDevice;
  bool get isConnected => _connectedDevice != null;

  /// Bluetooth taraması başlat
  Future<void> startScan({Duration timeout = const Duration(seconds: 10)}) async {
    await FlutterBluePlus.stopScan();
    final results = <ScanResult>[];

    _scanSub = FlutterBluePlus.scanResults.listen((list) {
      for (var r in list) {
        if (r.device.platformName.isNotEmpty) {
          final i = results.indexWhere(
              (x) => x.device.remoteId == r.device.remoteId);
          if (i >= 0) {
            results[i] = r;
          } else {
            results.add(r);
          }
          _scanCtrl.add(List.from(results));
        }
      }
    });

    await FlutterBluePlus.startScan(timeout: timeout);
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    _scanSub?.cancel();
  }

  /// Cihaza bağlan ve yazılabilir characteristic bul
  Future<bool> connect(BluetoothDevice device) async {
    try {
      await device.connect(timeout: const Duration(seconds: 10));
      _connectedDevice = device;

      final services = await device.discoverServices();
      for (var svc in services) {
        for (var ch in svc.characteristics) {
          if (ch.properties.write || ch.properties.writeWithoutResponse) {
            _writeCharacteristic = ch;
            break;
          }
        }
        if (_writeCharacteristic != null) break;
      }

      device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _connectedDevice = null;
          _writeCharacteristic = null;
          _connCtrl.add(false);
        }
      });

      _connCtrl.add(true);
      return true;
    } catch (e) {
      _connectedDevice = null;
      _connCtrl.add(false);
      return false;
    }
  }

  Future<void> disconnect() async {
    await _connectedDevice?.disconnect();
    _connectedDevice = null;
    _writeCharacteristic = null;
    _connCtrl.add(false);
  }

  /// Araca komut gönder
  Future<void> sendCommand(String command) async {
    if (_writeCharacteristic == null) return;
    try {
      await _writeCharacteristic!.write(
        utf8.encode(command),
        withoutResponse: _writeCharacteristic!.properties.writeWithoutResponse,
      );
    } catch (e) {
      _connCtrl.add(false);
    }
  }

  void dispose() {
    _scanSub?.cancel();
    _scanCtrl.close();
    _connCtrl.close();
  }
}
