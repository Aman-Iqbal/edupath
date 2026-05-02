#!/usr/bin/env python3
"""
PathFinder ML Models: Complete Training Pipeline
Orchestrates data generation and model training for both classifiers.
"""

import sys
import os
from pathlib import Path

def main():
    """
    Main training pipeline.
    Run this script to generate data and train all models.
    """
    
    script_dir = Path(__file__).parent
    
    print("=" * 80)
    print("PathFinder ML Models: Complete Training Pipeline")
    print("=" * 80)
    print()
    
    # Step 1: Generate training data
    print("STEP 1: Generating Training Data")
    print("-" * 80)
    try:
        from generate_training_data import save_datasets
        career_df, readiness_df = save_datasets()
        print("✓ Training data generated successfully!\n")
    except ImportError as e:
        print(f"✗ Error importing data generator: {e}")
        print("  Make sure pandas and numpy are installed:")
        print("  pip install -r requirements.txt\n")
        sys.exit(1)
    except Exception as e:
        print(f"✗ Error generating training data: {e}\n")
        sys.exit(1)
    
    # Step 2: Train career classifier
    print("STEP 2: Training Career Classifier (Logistic Regression)")
    print("-" * 80)
    try:
        from train_career_classifier import train_career_classifier, save_model as save_career_model
        model, scaler, features, metrics = train_career_classifier()
        save_career_model(model, scaler, features, metrics)
        print("✓ Career classifier trained successfully!\n")
    except ImportError as e:
        print(f"✗ Error importing career classifier: {e}")
        print("  Make sure scikit-learn is installed:")
        print("  pip install -r requirements.txt\n")
        sys.exit(1)
    except Exception as e:
        print(f"✗ Error training career classifier: {e}\n")
        import traceback
        traceback.print_exc()
        sys.exit(1)
    
    # Step 3: Train readiness predictor
    print("STEP 3: Training Readiness Predictor (Linear Regression)")
    print("-" * 80)
    try:
        from train_readiness_predictor import train_readiness_predictor, save_model as save_readiness_model
        model, scaler, features, metrics = train_readiness_predictor()
        save_readiness_model(model, scaler, features, metrics)
        print("✓ Readiness predictor trained successfully!\n")
    except ImportError as e:
        print(f"✗ Error importing readiness predictor: {e}")
        sys.exit(1)
    except Exception as e:
        print(f"✗ Error training readiness predictor: {e}\n")
        import traceback
        traceback.print_exc()
        sys.exit(1)
    
    # Summary
    print("=" * 80)
    print("TRAINING PIPELINE COMPLETE")
    print("=" * 80)
    print()
    print("Generated Outputs:")
    print(f"  Data:      {script_dir / 'data'}")
    print(f"    ├─ career_training_data.csv ({len(career_df)} profiles)")
    print(f"    └─ readiness_training_data.csv ({len(readiness_df)} records)")
    print()
    print(f"  Models:    {script_dir / 'models'}")
    print(f"    ├─ career_classifier.pkl (Logistic Regression)")
    print(f"    ├─ career_scaler.pkl")
    print(f"    ├─ career_classifier_metadata.json")
    print(f"    ├─ readiness_predictor.pkl (Linear Regression)")
    print(f"    ├─ readiness_scaler.pkl")
    print(f"    └─ readiness_predictor_metadata.json")
    print()
    print("Next Steps:")
    print("  1. Export trained models to mobile-compatible format (ONNX, CoreML, etc.)")
    print("  2. Integrate model inference into Flutter app")
    print("  3. Test on-device predictions with sample data")
    print()


if __name__ == "__main__":
    main()
