# ESP32-S3 AP + USB (ESP-IDF) + HTTP

Projekt dla **Freenove ESP32-S3 WROOM Board** (100% lokalnie, bez chmury):

- ESP32-S3 uruchamia **Wi-Fi AP**.
- ESP32-S3 udostępnia prosty **HTTP panel** pod `/`.
- ESP32-S3 wysyła po USB (Serial/JTAG CDC) JSON heartbeat co 1 s.

## Pliki projektu

- `CMakeLists.txt`
- `sdkconfig.defaults`
- `main/CMakeLists.txt`
- `main/main.c`
- `tools/create_project_zip.sh`

## Domyślna konfiguracja

- SSID: `SIM`
- Hasło AP: `Lolunia1.`
- HTTP: `http://192.168.4.1/`
- USB JSON: `{"heartbeat":N}` co 1 sekundę

## Build i flash

```bash
source ~/esp/esp-idf/export.sh
idf.py set-target esp32s3
idf.py build
idf.py -p /dev/ttyACM0 flash monitor
```

## Odbiór JSON po USB

Po podłączeniu płytki do miniPC:

```bash
cat /dev/ttyACM0
```

## Test HTTP

1. Połącz się z AP ESP32-S3.
2. Otwórz `http://192.168.4.1/`.
3. Strona odświeża się co 2 sekundy i pokazuje licznik heartbeat.

## Automatyczne generowanie projektu i ZIP

Skrypt tworzy komplet plików projektu w `~/esp/<nazwa>` i archiwum ZIP obok katalogu projektu:

```bash
./tools/create_project_zip.sh
```

Opcjonalnie:

```bash
./tools/create_project_zip.sh moja_nazwa ~/esp/moja_nazwa
```
