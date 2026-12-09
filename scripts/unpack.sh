#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob
# Не запрашиваем ввод при запуске без консоли.
exec </dev/null

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"

# Проверка корня репозитория
if [[ ! -d "$ROOT/.git" || "$(basename "$ROOT")" != "nano-wisp" ]]; then
    echo "Invalid project directory: $ROOT" >&2
    exit 1
fi

ARCHIVE=""
LATEST=0

# Поиск самого нового архива
for FILE in "$HOME/Загрузки"/nano-wisp* "$HOME/Downloads"/nano-wisp*; do
    [[ -f "$FILE" ]] || continue

    case "$FILE" in
        *.tar.gz|*.tar.bz2|*.tar.xz|*.tar.zst|*.tar|*.tgz|*.zip|*.7z) ;;
        *) continue ;;
    esac

    TIME="$(stat -c %W "$FILE")"
    # Если файловая система не хранит дату создания
    if (( TIME <= 0 )); then
        TIME="$(stat -c %Y "$FILE")"
    fi

    if [[ -z "$ARCHIVE" ]] || (( TIME > LATEST )) ||
       { (( TIME == LATEST )) && [[ "$FILE" -nt "$ARCHIVE" ]]; }; then
        ARCHIVE="$FILE"
        LATEST="$TIME"
    fi
done

if [[ -z "$ARCHIVE" ]]; then
    echo "Archive not found" >&2
    exit 1
fi

echo "Archive: $ARCHIVE"

# Распаковка во временную директорию
TEMP="$(mktemp -d)"
trap 'rm -rf -- "$TEMP"' EXIT

case "$ARCHIVE" in
    *.zip) unzip -q "$ARCHIVE" -d "$TEMP" ;;
    *.7z) 7z x -y "-o$TEMP" "$ARCHIVE" ;;
    *) tar -xf "$ARCHIVE" -C "$TEMP" ;;
esac

# Не синхронизируем пустой архив или архив с чужой структурой.
if [[ ! -f "$TEMP/README.md" || ! -d "$TEMP/specs" || ! -d "$TEMP/scripts" ]]; then
    echo "Invalid archive structure: $ARCHIVE" >&2
    exit 1
fi

# Синхронизация содержимого репозитория
rsync -a --delete \
    --exclude='/.git' \
    --exclude='/LICENSE' \
    -- "$TEMP/" "$ROOT/"

echo "Repository updated: $ROOT"
