@echo off
REM PathFinder ML Models: Setup and Training Script (Windows)
REM Automates installation and training of all ML models

setlocal enabledelayedexpansion

echo ===============================================================================
echo PathFinder ML Models: Setup and Training (Windows)
echo ===============================================================================
echo.

REM Check Python installation
echo Checking Python installation...
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python is not installed or not in PATH
    echo Please install Python 3.8 or later from https://www.python.org/
    exit /b 1
)

for /f "tokens=*" %%i in ('python --version') do set PYTHON_VERSION=%%i
echo [OK] Found %PYTHON_VERSION%
echo.

REM Set paths
set SCRIPT_DIR=%~dp0
set VENV_DIR=%SCRIPT_DIR%venv

REM Create virtual environment (optional but recommended)
echo Setting up Python environment...
if not exist "%VENV_DIR%" (
    echo Creating virtual environment...
    python -m venv "%VENV_DIR%"
    echo [OK] Virtual environment created
) else (
    echo [OK] Virtual environment already exists
)
echo.

REM Activate virtual environment
call "%VENV_DIR%\Scripts\activate.bat"
echo [OK] Virtual environment activated
echo.

REM Install dependencies
echo Installing Python dependencies...
pip install --upgrade pip setuptools wheel >nul 2>&1
pip install -r "%SCRIPT_DIR%requirements.txt"
echo [OK] Dependencies installed
echo.

REM Verify imports
echo Verifying package imports...
python -c "import numpy; import pandas; import sklearn; import matplotlib; print('[OK] All required packages available')" || (
    echo [ERROR] Error importing packages
    exit /b 1
)
echo.

REM Create data and models directories
echo Creating output directories...
if not exist "%SCRIPT_DIR%data" mkdir "%SCRIPT_DIR%data"
if not exist "%SCRIPT_DIR%models" mkdir "%SCRIPT_DIR%models"
echo [OK] Directories created
echo.

REM Run training pipeline
echo Starting ML model training pipeline...
echo -----------------------------------------------------------------------
python "%SCRIPT_DIR%train_all_models.py"
echo -----------------------------------------------------------------------
echo.

REM Export Flutter configuration
echo Exporting Flutter configuration...
python "%SCRIPT_DIR%model_utils.py"
echo.

REM Summary
echo ===============================================================================
echo [OK] SETUP AND TRAINING COMPLETE
echo ===============================================================================
echo.

echo Generated Files:
echo   Data:
echo     * %SCRIPT_DIR%data\career_training_data.csv
echo     * %SCRIPT_DIR%data\readiness_training_data.csv
echo.
echo   Models:
echo     * %SCRIPT_DIR%models\career_classifier.pkl
echo     * %SCRIPT_DIR%models\career_scaler.pkl
echo     * %SCRIPT_DIR%models\career_classifier_metadata.json
echo     * %SCRIPT_DIR%models\readiness_predictor.pkl
echo     * %SCRIPT_DIR%models\readiness_scaler.pkl
echo     * %SCRIPT_DIR%models\readiness_predictor_metadata.json
echo     * %SCRIPT_DIR%flutter_models_config.json
echo.

echo Next Steps:
echo   1. Copy flutter_models_config.json to Flutter assets/models/
echo   2. Integrate model inference into career_service.dart
echo   3. Test predictions with sample student data
echo   4. Deploy to Flutter app
echo.

echo To deactivate virtual environment:
echo   deactivate
echo.

pause
