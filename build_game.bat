@echo off
REM Wortopia Game Build Script (Windows)
REM Builds and exports the Godot 4 project to HTML5

setlocal enabledelayedexpansion

echo.
echo ================================
echo Wortopia 3D Game Build
echo ================================
echo.

REM Configuration
set "PROJECT_DIR=godot_project"
set "EXPORT_DIR=docs"
set "GODOT_CMD=godot"

REM Check if Godot is available
where %GODOT_CMD% >nul 2>nul
if errorlevel 1 (
    echo Error: Godot not found in PATH
    echo Install from https://godotengine.org/
    exit /b 1
)

echo OK: Godot found

REM Step 1: Verify project structure
echo.
echo Step 1: Verifying project structure...

if not exist "%PROJECT_DIR%\project.godot" (
    echo Error: project.godot not found
    exit /b 1
)

echo OK: Project structure verified

REM Step 2: Create export presets if needed
echo.
echo Step 2: Checking export configuration...

if not exist "%PROJECT_DIR%\export_presets.cfg" (
    echo Creating export_presets.cfg...
    (
        echo [preset.0]
        echo name="Web"
        echo platform="Web"
        echo runnable=true
        echo export_path="../../docs/index.html"
        echo [preset.0.options]
        echo vram_texture_compression/for_desktop=true
        echo html/focus_canvas_on_start=true
        echo progressive_web_app/enabled=true
    ) > "%PROJECT_DIR%\export_presets.cfg"
)

REM Step 3: Create assets if needed
echo.
echo Step 3: Preparing assets...

if not exist "%PROJECT_DIR%\assets\3d\characters\Leo.gltf" (
    echo Creating procedural assets...
    python3 create_procedural_assets.py
)

echo OK: Assets ready

REM Step 4: Create export directory
echo.
echo Step 4: Preparing export directory...

if not exist "%EXPORT_DIR%" mkdir "%EXPORT_DIR%"

echo OK: Export directory ready

REM Step 5: Build the project
echo.
echo Step 5: Building Godot project...
echo Note: This may take 1-2 minutes...

%GODOT_CMD% --headless --export-release "Web" "%EXPORT_DIR%\index.html"

REM Step 6: Verify export
echo.
echo Step 6: Verifying export...

if exist "%EXPORT_DIR%\index.html" (
    echo OK: Export successful
    echo OK: Output: %EXPORT_DIR%\index.html

    REM Show file size
    for %%I in (%EXPORT_DIR%) do set "SIZE=%%~sI"
    echo OK: Build complete
) else (
    echo Warning: Export file not found
    echo Check error messages above
)

REM Step 7: Create build info
echo.
echo Step 7: Creating build information...

(
    echo Wortopia 3D Build Information
    echo =============================
    echo.
    echo Build Date: %date% %time%
    echo Platform: Web ^(HTML5^)
    echo Engine: Godot 4.3
    echo Optimization: Release
    echo.
    echo Export Format: HTML5 + WebGL
    echo Rendering: Forward+ ^(3D^)
    echo.
    echo Game Features:
    echo - Third-person 3D exploration
    echo - German language learning
    echo - NPC interactions
    echo - Save/load system
) > "%EXPORT_DIR%\BUILD_INFO.txt"

echo OK: Build info created

REM Complete
echo.
echo ================================
echo Build Complete!
echo ================================
echo.
echo Next steps:
echo 1. Test locally: python -m http.server --directory docs 8000
echo 2. Open: http://localhost:8000
echo 3. Push to GitHub: git push
echo.

pause
