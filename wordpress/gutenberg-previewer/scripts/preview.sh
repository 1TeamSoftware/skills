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

THEME_DIR=".playground-preview-theme"

# Clean up any existing preview theme in the current directory
rm -rf "$THEME_DIR"

# Create theme layout
mkdir -p "$THEME_DIR/templates"

# Create minimal required theme files
cat << 'EOF' > "$THEME_DIR/style.css"
/*
Theme Name: Playground Preview Theme
*/
EOF

cat << 'EOF' > "$THEME_DIR/theme.json"
{
    "version": 2,
    "settings": {
        "layout": {
            "contentSize": "840px",
            "wideSize": "1200px"
        }
    }
}
EOF

# Auto-generate index.html for the theme based on the input text file
cat << EOF > "$THEME_DIR/templates/index.html"
<!-- wp:template-part {"slug":"header","tagName":"header"} /-->

<main class="wp-block-group" style="margin-top:0;">
EOF
cat "$INPUT_FILE" >> "$THEME_DIR/templates/index.html"
cat << EOF >> "$THEME_DIR/templates/index.html"
</main>

<!-- wp:template-part {"slug":"footer","tagName":"footer"} /-->
EOF

echo "Starting WordPress Playground on port $PORT..."
echo "Previewing file: $INPUT_FILE"
npx -y @wp-playground/cli@latest server --auto-mount="./$THEME_DIR" --port=$PORT --login=1
