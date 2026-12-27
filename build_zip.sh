#!/bin/sh
set -eu
PROJECT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ARCHIVE="$PROJECT_DIR/Wexxxy.zip"
cd "$PROJECT_DIR"
/usr/bin/zip -qr "$ARCHIVE" Wexxxy.xcodeproj Wexxxy README.md build_zip.sh .gitignore codemagic.yaml .gitignore
printf 'created %s\n' "$ARCHIVE"
