# ESP32-S3 AP + USB CDC (ESP-IDF)

Gotowy projekt dla **Freenove ESP32-S3 WROOM Board**, który działa lokalnie i równolegle udostępnia:

- **Wi-Fi Access Point (AP)**
- **USB CDC (Serial over USB)**

ESP32-S3 co sekundę wysyła po USB przykładowy JSON:

```json
{"temp":25,"hum":60}
```

## 1. Struktura projektu

```text
.
├── CMakeLists.txt
├── sdkconfig.defaults
├── main
│   ├── CMakeLists.txt
│   └── main.c
└── tools
    └── create_project_zip.sh
```

## 2. Wymagania

- Debian 13 (lub kompatybilny Linux)
- ESP-IDF zainstalowany i aktywowany (`export.sh`)
- Python oraz narzędzia ESP-IDF

Przykład aktywacji środowiska ESP-IDF:

```bash
source ~/esp/esp-idf/export.sh
```

## 3. Budowanie i flashowanie

W katalogu projektu:

```bash
idf.py set-target esp32s3
idf.py build
idf.py -p /dev/ttyACM0 flash monitor
```

> Port może być inny, np. `/dev/ttyUSB0`.

## 4. Zachowanie po uruchomieniu

### Wi-Fi AP

ESP32-S3 tworzy sieć:

- SSID: `ESP32S3-LOCAL-AP`
- Hasło: `esp32s3pass`
- Kanał: `6`

Konfigurację można zmienić w `main/main.c`.

### USB CDC

Po podłączeniu USB do miniPC pojawi się urządzenie szeregowe (np. `/dev/ttyACM0`), na którym co sekundę lecą dane JSON.

Podgląd danych:

```bash
cat /dev/ttyACM0
```

## 5. Rozbudowa o HTTP server

Projekt jest przygotowany tak, aby łatwo dodać lokalny serwer HTTP (np. `esp_http_server`) działający wewnątrz AP i udostępniający podgląd/sterywanie przez przeglądarkę.

## 6. Generowanie kopii projektu i ZIP

Skrypt tworzy kopię projektu i archiwum ZIP:

```bash
./tools/create_project_zip.sh
```

Opcjonalnie:

```bash
./tools/create_project_zip.sh nazwa_projektu /ścieżka/docelowa
```

Wynik domyślnie trafia do katalogu `dist/`.

## 7. Założenia projektu

- 100% lokalnie (bez chmury)
- Równoczesna praca AP + USB CDC
- ESP-IDF (pełna kontrola)
- Plug & play dla dalszej integracji z miniPC
