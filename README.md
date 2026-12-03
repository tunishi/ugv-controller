# UGV Controller

Flutter app for driving a small ground vehicle (UGV) from a phone over Bluetooth Low Energy.
It scans for nearby BLE devices, connects to the vehicle and sends single-character drive
commands while a direction button is held.

<!-- TODO: screenshots of the connection and control screens -->
<!-- TODO: GIF/video of the vehicle being driven -->

The vehicle side (STM32F103 + L298N motor driver) is not part of this repository.

## How it works

- **Connection screen** — BLE scan via `flutter_blue_plus`; lists named devices and connects to
  the selected one.
- **Characteristic discovery** — after connecting, the app walks the device's GATT services and
  uses the first characteristic that supports write (with or without response). This avoids
  hard-coding a service UUID for a specific BLE module.
- **Control screen** — four direction buttons plus a stop button. A command is sent on press and
  a stop command on release or cancel, so the vehicle only moves while a button is held.
- **Disconnect handling** — the connection state is watched, and the UI drops back when the link
  is lost.

### Command protocol

One ASCII character per write:

| Command | Action |
|---|---|
| `1` | forward |
| `4` | backward |
| `3` | left |
| `2` | right |
| `0` | stop |

## Run

```bash
flutter pub get
flutter run            # Android device with Bluetooth enabled
flutter build apk      # release APK
```

Android needs Bluetooth scan/connect and location permissions (declared in `AndroidManifest.xml`,
requested at runtime via `permission_handler`).

## Stack

`Dart` · `Flutter` · `flutter_blue_plus` · `permission_handler` · `Android`
