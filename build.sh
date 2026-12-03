
#!/usr/bin/env bash

set -e

echo "Menginstall Flutter SDK..."

git clone https://github.com/flutter/flutter.git \
  --depth 1 \
  -b stable \
  /tmp/flutter

export PATH="/tmp/flutter/bin:$PATH"

echo "Memeriksa Flutter..."
flutter --version

echo "Mengambil dependencies..."
flutter pub get

echo "Build aplikasi FloraCraft..."
flutter build web --release

echo "Build FloraCraft berhasil!"
