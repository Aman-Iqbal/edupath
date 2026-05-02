#!/bin/bash

# PathFinder ML Models: Setup and Training Script
# Automates installation and training of all ML models

set -e  # Exit on error

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}PathFinder ML Models: Setup and Training${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════════${NC}"
echo ""

# Check Python installation
echo -e "${YELLOW}Checking Python installation...${NC}"
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}✗ Python 3 is not installed${NC}"
    echo "  Please install Python 3.8 or later from https://www.python.org/"
    exit 1
fi

PYTHON_VERSION=$(python3 --version)
echo -e "${GREEN}✓ Found ${PYTHON_VERSION}${NC}"
echo ""

# Create virtual environment (optional but recommended)
echo -e "${YELLOW}Setting up Python environment...${NC}"
if [ ! -d "$SCRIPT_DIR/venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv "$SCRIPT_DIR/venv"
    echo -e "${GREEN}✓ Virtual environment created${NC}"
else
    echo -e "${GREEN}✓ Virtual environment already exists${NC}"
fi
echo ""

# Activate virtual environment
source "$SCRIPT_DIR/venv/bin/activate"
echo -e "${GREEN}✓ Virtual environment activated${NC}"
echo ""

# Install dependencies
echo -e "${YELLOW}Installing Python dependencies...${NC}"
pip install --upgrade pip setuptools wheel > /dev/null 2>&1
pip install -r "$SCRIPT_DIR/requirements.txt"
echo -e "${GREEN}✓ Dependencies installed${NC}"
echo ""

# Verify imports
echo -e "${YELLOW}Verifying package imports...${NC}"
python3 -c "
import numpy
import pandas
import sklearn
import matplotlib
print('✓ All required packages available')
" || {
    echo -e "${RED}✗ Error importing packages${NC}"
    exit 1
}
echo ""

# Create data and models directories
echo -e "${YELLOW}Creating output directories...${NC}"
mkdir -p "$SCRIPT_DIR/data"
mkdir -p "$SCRIPT_DIR/models"
echo -e "${GREEN}✓ Directories created${NC}"
echo ""

# Run training pipeline
echo -e "${YELLOW}Starting ML model training pipeline...${NC}"
echo -e "${BLUE}───────────────────────────────────────────────────────────────────────────${NC}"
python3 "$SCRIPT_DIR/train_all_models.py"
echo -e "${BLUE}───────────────────────────────────────────────────────────────────────────${NC}"
echo ""

# Export Flutter configuration
echo -e "${YELLOW}Exporting Flutter configuration...${NC}"
python3 "$SCRIPT_DIR/model_utils.py"
echo ""

# Summary
echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ SETUP AND TRAINING COMPLETE${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════════${NC}"
echo ""

echo -e "${GREEN}Generated Files:${NC}"
echo "  Data:"
echo "    • $SCRIPT_DIR/data/career_training_data.csv"
echo "    • $SCRIPT_DIR/data/readiness_training_data.csv"
echo ""
echo "  Models:"
echo "    • $SCRIPT_DIR/models/career_classifier.pkl"
echo "    • $SCRIPT_DIR/models/career_scaler.pkl"
echo "    • $SCRIPT_DIR/models/career_classifier_metadata.json"
echo "    • $SCRIPT_DIR/models/readiness_predictor.pkl"
echo "    • $SCRIPT_DIR/models/readiness_scaler.pkl"
echo "    • $SCRIPT_DIR/models/readiness_predictor_metadata.json"
echo "    • $SCRIPT_DIR/flutter_models_config.json"
echo ""

echo -e "${YELLOW}Next Steps:${NC}"
echo "  1. Copy flutter_models_config.json to Flutter assets/models/"
echo "  2. Integrate model inference into career_service.dart"
echo "  3. Test predictions with sample student data"
echo "  4. Deploy to Flutter app"
echo ""

echo -e "${YELLOW}To deactivate virtual environment:${NC}"
echo "  deactivate"
echo ""
