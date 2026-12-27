#!/bin/bash
# Установщик YouTube (окно Chromium). Запуск: bash youtube-installer.sh
set -e
if [[ $EUID -eq 0 ]]; then
    BIN=/usr/local/bin; SHARE=/usr/local/share
else
    BIN="$HOME/.local/bin"; SHARE="$HOME/.local/share"
fi

if ! command -v chromium-browser chromium google-chrome-stable google-chrome brave-browser >/dev/null; then
    echo "Устанавливаю Chromium..."
    if [[ $EUID -eq 0 ]]; then dnf install -y chromium; else sudo dnf install -y chromium; fi
fi

mkdir -p "$BIN" "$SHARE/applications" "$SHARE/icons"
rm -rf "$SHARE/YouTube-linux-x64"   # старая версия на Electron

cat > "$BIN/youtube-desktop" <<'LAUNCHER'
#!/bin/sh
# Открывает YouTube отдельным окном в настоящем браузере
for b in chromium-browser chromium google-chrome-stable google-chrome brave-browser; do
    command -v "$b" >/dev/null 2>&1 && exec "$b" --app=https://www.youtube.com/ "$@"
done
msg="Не найден Chromium. Установите: sudo dnf install chromium"
command -v notify-send >/dev/null 2>&1 && notify-send YouTube "$msg"
echo "$msg" >&2
exit 1
LAUNCHER
chmod +x "$BIN/youtube-desktop"
base64 -d > "$SHARE/icons/youtube-desktop.png" <<'ICON'
iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAMAAACdt4HsAAAAIGNIUk0AAHomAACAhAAA+gAAAIDoAAB1MAAA6mAAADqYAAAXcJy6UTwAAAA/UExURUdwTP8AM/8AM/8AM/8AM/8AM/8AM/8AM/8AM/8AM/8AM/8AM/8MRP8fSf/O1/9EY/8AIv////+ntv/r7/93jLmtKlcAAAALdFJOUwAVK0FffZCqw9/y4gcJlwAAAAFiS0dEEeK1PboAAAAHdElNRQfqDBsLFSOgZNdcAAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDI2LTEyLTI3VDExOjIxOjM1KzAwOjAwbfurPwAAACV0RVh0ZGF0ZTptb2RpZnkAMjAyNi0xMi0yN1QxMToyMTozNSswMDowMBymE4MAAAAodEVYdGRhdGU6dGltZXN0YW1wADIwMjYtMTItMjdUMTE6MjE6MzUrMDA6MDBLszJcAAABT0lEQVRYw+2W3W6DMAyFQ+wktkMZgb7/s06sGmJr46R4F7vg3KHqfEr979ylS/9KgwfAEGJKRMwsIvkgEWFmopRiQATwwy97IOYfDl3CTOFo77cetSPiOX/O0ej/fsN5f87GBzyeQBYAOefZAuDB+TfS/yzxDiz+nMGhDYD1JIxjDyC4VPvpNn3MbUCsZ3EsZWkjSAWU9T7PLQBrgA2hA7gFKGUaZxUgLUApy62OkB6AFgqpN/MBUMp0rxE6Adv/MALKNJsA1XT2AZQodmVBKWlpF1JRm6pdies965WoNlNZl0Y3NbqxPRKoPlDGsnZMlFQfaTeth3ZFZTN32LeZaJ7K5r1g3kyDaTfSYNzOyTlbFGG7MAxBkK8TB04TBB5X1ulMwn6lphOPkOQPpyZgoncuVUoI7oUG7wERQwgxxph2bV8hBEQE/3QmX7r0B/oEv5h31QZFJiIAAAAASUVORK5CYII=
ICON
cat > "$SHARE/applications/youtube.desktop" <<DESKTOP
[Desktop Entry]
Name=YouTube
Comment=YouTube в отдельном окне
Exec="$BIN/youtube-desktop"
Icon=$SHARE/icons/youtube-desktop.png
Terminal=false
Type=Application
Categories=AudioVideo;Video;Network;
StartupWMClass=chrome-www.youtube.com__-Default
DESKTOP
update-desktop-database "$SHARE/applications" 2>/dev/null || true
echo "Готово! Найдите YouTube в меню приложений."
