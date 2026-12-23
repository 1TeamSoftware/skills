@echo off
setlocal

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

for %%I in ("%~dp0..\assets\preview-theme") do set "THEME_DIR=%%~fI"

echo Starting WordPress Playground on port %PORT%...
echo Previewing file: %INPUT_FILE%
echo Edit the file and refresh the browser to see changes.
:: The theme reads /preview/page.html on every request
npx -y @wp-playground/cli@latest server --auto-mount="%THEME_DIR%" --mount-dir "%INPUT_FILE%" /preview/page.html --port=%PORT% --login=1
