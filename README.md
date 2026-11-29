# Quest 3 → TOX3 Cast

Short English summary: stream the **left-eye** view from a Meta Quest 3 to a weak Amlogic Android TV box (TOX3) over Wi-Fi ADB, using free [ScrcpyForAndroid](https://github.com/Miuzarte/ScrcpyForAndroid). The box cannot decode the full 4128×2208 stereo frame, so we crop a 1600×1600 square from the left-eye center and scale it to ~1280×1280 at 6 Mbps / 60 fps, H.264, no audio. This repo is a config + notes dump, not an app.

---

Трансляция картинки с **одного глаза** Meta Quest 3 на слабую Android-приставку TOX3. Бесплатно, без Google Cast и без AirScreen.

Идея простая: шлем отдаёт экран по **ADB** (Android Debug Bridge — утилита, через которую комп или приставка управляет Android-устройством по USB или Wi-Fi). На приставке крутится **scrcpy** (Screen Copy — программа, которая забирает картинку с экрана Android и показывает её у себя). Обрезаем кадр до левого глаза, уменьшаем разрешение — и слабый декодер TOX3 успевает тянуть поток с нормальной задержкой.

## Железо

| Устройство | Что важно |
|---|---|
| **Meta Quest 3** | Экран 4128×2208 (два глаза рядом). Левый глаз — левая половина, 2064×2208. Пример IP в этой сети: `192.168.1.36`. |
| **TOX3** | Android 11 (SDK 30), только `armeabi-v7a` (32-битная архитектура ARM — APK должен быть именно под неё). Пример IP: `192.168.1.43`. |
| Декодер TOX3 | `OMX.amlogic.avc.decoder.awesome2`. Максимум 3840×2160, поэтому полный кадр шлема **не декодируется**. |

IP выше — примеры из домашней LAN. Если у тебя другие, подставь свои в скриптах и в приложении.

## Какое приложение стоит на TOX3

Рабочее: **[ScrcpyForAndroid v0.7.2](https://github.com/Miuzarte/ScrcpyForAndroid)** (`io.github.miuzarte.scrcpyforandroid`), APK именно под **armeabi-v7a**.

Пробовали и отложили:

- **[Screen-Remote 4.4.3.19](https://github.com/XRSec/Screen-Remote)** (`com.screen.remote.android`) — коннект есть, **обрезки кадра нет**, для одного глаза не подходит.
- **AirScreen** — на бесплатном тарифе картинка живёт ~3 секунды и зависает (звук ещё идёт). Платный тариф из нашего региона не оплатить. Не используем.

Почему не Google Cast: это закрытый протокол Google, открытого ресивера под встроенный Cast шлема нет. Поэтому scrcpy по ADB.

## Профиль scrcpy (то, что работает)

В ScrcpyForAndroid: Global-профиль **All Parameters**, кодек **H.264** (не HEVC/H.265).

```
video_bit_rate=6000000
audio=false
max_size=1280
max_fps=60
crop=1600:1600:232:304
```

Тот же набор лежит в [`config/scrcpy-params.txt`](config/scrcpy-params.txt).

Что это значит:

- **`crop=W:H:X:Y`** — вырезать из кадра прямоугольник шириной W, высотой H, с левого верхнего угла со сдвигом X вправо и Y вниз.
- `1600:1600:232:304` — квадрат 1600×1600 ровно из **центра левого глаза**. Считается так: левый глаз начинается в x=0 и имеет размер 2064×2208, центр квадрата совпадает с центром этой половины (`X = 2064/2 − 800 = 232`, `Y = 2208/2 − 800 = 304`). Края с линзовыми искажениями отрезаются.
- **`max_size=1280`** — длинная сторона результата не больше 1280, на выходе примерно **1280×1280**.
- **`video_bit_rate=6000000`** — 6 мегабит в секунду, объём видеопотока. Больше — чётче, но Wi-Fi и декодер тяжелее.
- **`max_fps=60`** — не больше 60 кадров/с. По факту бывает 40–60.
- **`audio=false`** — звук с шлема не гоним, меньше нагрузка и меньше шансов, что поток поедет.

## Как поднять трансляцию

### 1. Шлем: режим разработчика и ADB по Wi-Fi

1. Включи **Developer Mode** на Quest (режим разработчика — без него ADB не работает).
2. Подключи шлем **по USB** к ПК (у нас это машина с `adb` в `C:\platform-tools\adb.exe`).
3. В шлеме нажми **Allow USB debugging** (разрешить отладку).
4. Включи ADB по Wi-Fi и подключись:

```bat
adb tcpip 5555
adb connect 192.168.1.36:5555
```

Или одним скриптом: [`scripts/quest-adb-wifi.ps1`](scripts/quest-adb-wifi.ps1) (Windows) / [`scripts/quest-adb-wifi.sh`](scripts/quest-adb-wifi.sh) (Linux/macOS).

USB после этого можно вынуть. Команда `adb tcpip 5555` **сбрасывается после перезагрузки шлема** — тогда опять воткни USB и повтори.

### 2. Приставка: поставить APK

С ПК, если TOX3 тоже в ADB (порт 5555):

```bat
adb -s 192.168.1.43:5555 install ScrcpyForAndroid-...-armeabi-v7a.apk
```

APK бери с релизов [Miuzarte/ScrcpyForAndroid](https://github.com/Miuzarte/ScrcpyForAndroid), вариант **armeabi-v7a**.

### 3. В приложении на TOX3

1. **Direct connect** на IP шлема, порт `5555` (пример: `192.168.1.36:5555`).
2. В шлеме снова нажми **Allow USB debugging**. У каждого клиента свой RSA-ключ (это «паспорт» этой копии adb) — разрешение, выданное ПК, на приставку не распространяется.
3. **Start**, потом **Fullscreen**.

## Если что-то отвалилось

| Симптом | Что это и что делать |
|---|---|
| После ребута шлема приставка больше не коннектится | `adb tcpip 5555` живёт только до перезагрузки. Воткни USB в ПК и снова запусти скрипт / `adb tcpip 5555`. |
| `Failed to connect` / LAN как будто нет | На TOX3 поднят VPN (у нас это **AmneziaVPN**, полный туннель `0.0.0.0/0` — весь трафик уходит в VPN и локальная сеть пропадает). **Выключи VPN на приставке**. |
| `Connection handshake failed` | Шлем не подтвердил отладку для этого клиента. Надень шлем и нажми Allow. |
| Поток завис после того, как шлем уснул; в логе `releaseOutputBuffer` / `Released state` | Энкодер шлема отвалился. **Stop → Start**, если не помогло — **Direct connect → Start**. |
| Обрыв на ~14 секунд, потом само оживает | Роутер Keenetic по **band steering** (автоперекидывание между диапазонами Wi-Fi) сдёргивает TOX3 с 5 ГГц на 2.4 ГГц. Лечится Ethernet-кабелем в приставку или отдельной 5 ГГц сетью (SSID) без стиринга. |
| Большая задержка | Понизь `max_fps` до 30–45 или битрейт до 4M (`video_bit_rate=4000000`). |
| Картинка мыльная | Подними `max_size` до 1600 — если декодер и Wi-Fi держат. |
| Вообще не тянет | Запасной путь: scrcpy на ПК и картинка на телевизор по HDMI. Пример: [`config/desktop-scrcpy.cmd`](config/desktop-scrcpy.cmd). |

## Файлы в репо

- `config/scrcpy-params.txt` — параметры профиля.
- `config/desktop-scrcpy.cmd` — тот же кроп, но scrcpy с компьютера.
- `scripts/quest-adb-wifi.ps1` / `scripts/quest-adb-wifi.sh` — включить ADB по Wi-Fi и законнектиться к шлему.
