@echo off
setlocal enabledelayedexpansion

if "%~1"=="" (
  echo Error: Please provide the path to the text file containing the Gutenberg HTML blocks.
  echo Usage: %~nx0 ^<path-to-html-txt-file^> [port]
  exit /b 1
)

set "INPUT_FILE=%~f1"
set "PORT=%~2"
if "%PORT%"=="" set "PORT=8080"

if not exist "%INPUT_FILE%" (
  echo Error: File not found at %INPUT_FILE%
  exit /b 1
)

set "THEME_DIR=.playground-preview-theme"

:: Clean up any existing preview theme in the current directory
if exist "%THEME_DIR%" rmdir /s /q "%THEME_DIR%"

:: Create theme layout
mkdir "%THEME_DIR%\templates"

:: Create minimal required theme files
(
echo /*
echo Theme Name: Playground Preview Theme
echo */
) > "%THEME_DIR%\style.css"

(
echo {
echo     "version": 2,
echo     "settings": {
echo         "layout": {
echo             "contentSize": "840px",
echo             "wideSize": "1200px"
echo         }
echo     }
echo }
) > "%THEME_DIR%\theme.json"

:: Auto-generate index.html for the theme based on the input text file
(
echo ^<!-- wp:template-part {"slug":"header","tagName":"header"} /--^>
echo.
echo ^<main class="wp-block-group" style="margin-top:0;"^>
) > "%THEME_DIR%\templates\index.html"

type "%INPUT_FILE%" >> "%THEME_DIR%\templates\index.html"

(
echo ^</main^>
echo.
echo ^<!-- wp:template-part {"slug":"footer","tagName":"footer"} /--^>
) >> "%THEME_DIR%\templates\index.html"

echo Starting WordPress Playground on port %PORT%...
echo Previewing file: %INPUT_FILE%
npx -y @wp-playground/cli@latest server --auto-mount="./%THEME_DIR%" --port=%PORT% --login=1
