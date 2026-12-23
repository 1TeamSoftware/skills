#!/bin/bash
# Usage: preview.sh <path-to-html-txt-file> [port]

if [ -z "$1" ]; then
  echo "Error: Please provide the path to the text file containing the Gutenberg HTML blocks."
  echo "Usage: $0 <path-to-html-txt-file> [port]"
  exit 1
fi

INPUT_FILE=$(realpath "$1")
PORT=${2:-8080}

if [ ! -f "$INPUT_FILE" ]; then
  echo "Error: File not found at $INPUT_FILE"
  exit 1
fi

THEME_DIR="$(dirname "$(realpath "$0")")/../assets/preview-theme"

echo "Starting WordPress Playground on port $PORT..."
echo "Previewing file: $INPUT_FILE"
echo "Edit the file and refresh the browser to see changes."
# The theme reads /preview/page.html on every request
npx -y @wp-playground/cli@latest server --auto-mount="$THEME_DIR" --mount-dir "$INPUT_FILE" /preview/page.html --port="$PORT" --login=1
