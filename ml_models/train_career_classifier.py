"""
Logistic Regression Career Classification Model.
Trains a multi-class logistic regression model to predict career track.
Exports to TensorFlow Lite for on-device inference in Flutter app.
"""

import numpy as np
import pandas as pd
from pathlib import Path
import pickle
import json

from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import classification_report, confusion_matrix, accuracy_score

# Career track names
CAREER_TRACKS = {
    0: "Technology",
    1: "Healthcare",
    2: "Education",
    3: "Business",
    4: "Skilled Trades"
}

def train_career_classifier():
    """
    Train logistic regression model for career classification.
    
    Returns:
        tuple: (model, scaler, feature_names, metrics)
    """
    
    # Load training data
    data_dir = Path(__file__).parent / 'data'
    csv_path = data_dir / 'career_training_data.csv'
    
    if not csv_path.exists():
        raise FileNotFoundError(f"Training data not found at {csv_path}")
    
    print("Loading training data...")
    df = pd.read_csv(csv_path)
    
    # Separate features and target
    X = df.drop('career_track', axis=1)
    y = df['career_track']
    
    feature_names = list(X.columns)
    print(f"Features ({len(feature_names)}): {feature_names}\n")
    
    # Split data
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )
    
    print(f"Training set: {len(X_train)} samples")
    print(f"Test set: {len(X_test)} samples\n")
    
    # Scale features
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    # Train logistic regression
    print("Training Logistic Regression model...")
    model = LogisticRegression(
        max_iter=1000,
        solver='lbfgs',
        random_state=42,
        verbose=1
    )
    model.fit(X_train_scaled, y_train)
    
    # Evaluate
    y_pred = model.predict(X_test_scaled)
    accuracy = accuracy_score(y_test, y_pred)
    
    print(f"\n✓ Model trained successfully!")
    print(f"Accuracy: {accuracy:.4f} ({accuracy*100:.2f}%)")
    print(f"\nClassification Report:")
    print(classification_report(y_test, y_pred, target_names=[CAREER_TRACKS[i] for i in range(5)]))
    
    print(f"\nConfusion Matrix:")
    cm = confusion_matrix(y_test, y_pred)
    print(cm)
    
    # Prepare metrics
    metrics = {
        'accuracy': float(accuracy),
        'model_type': 'LogisticRegression',
        'n_features': len(feature_names),
        'n_classes': 5,
        'feature_names': feature_names,
        'class_names': [CAREER_TRACKS[i] for i in range(5)],
        'confusion_matrix': cm.tolist()
    }
    
    return model, scaler, feature_names, metrics


def save_model(model, scaler, feature_names, metrics):
    """
    Save model, scaler, and metadata.
    
    Args:
        model: Trained LogisticRegression model
        scaler: StandardScaler object
        feature_names: List of feature names
        metrics: Dictionary of training metrics
    """
    
    output_dir = Path(__file__).parent / 'models'
    output_dir.mkdir(exist_ok=True)
    
    # Save model
    model_path = output_dir / 'career_classifier.pkl'
    with open(model_path, 'wb') as f:
        pickle.dump(model, f)
    print(f"\n✓ Model saved: {model_path}")
    
    # Save scaler
    scaler_path = output_dir / 'career_scaler.pkl'
    with open(scaler_path, 'wb') as f:
        pickle.dump(scaler, f)
    print(f"✓ Scaler saved: {scaler_path}")
    
    # Save metadata as JSON
    metadata = {
        'model_type': 'LogisticRegression',
        'version': '1.0',
        'accuracy': metrics['accuracy'],
        'n_features': len(feature_names),
        'feature_names': feature_names,
        'class_names': metrics['class_names'],
        'classes': list(range(5)),
        'coefficients_shape': model.coef_.shape,
        'intercepts': model.intercept_.tolist(),
        'feature_scales_mean': scaler.mean_.tolist(),
        'feature_scales_std': scaler.scale_.tolist()
    }
    
    metadata_path = output_dir / 'career_classifier_metadata.json'
    with open(metadata_path, 'w') as f:
        json.dump(metadata, f, indent=2)
    print(f"✓ Metadata saved: {metadata_path}")
    
    return model_path, scaler_path, metadata_path


def convert_to_tflite():
    """
    Convert model to TensorFlow Lite format for mobile deployment.
    Note: This requires tensorflow and tensorflow-lite conversion utilities.
    """
    
    print("\n" + "="*70)
    print("TensorFlow Lite Conversion")
    print("="*70)
    print("\nNote: TFLite conversion requires direct TensorFlow model training.")
    print("For scikit-learn → TFLite, we recommend:")
    print("  1. Export coefficients and intercepts as JSON metadata")
    print("  2. Implement inference in Flutter using exported parameters")
    print("  3. Or use TensorFlow/Keras for models that need TFLite conversion")
    print("\nMetadata exported for Flutter inference implementation.")


if __name__ == "__main__":
    print("=" * 70)
    print("PathFinder: Career Classifier Model Training")
    print("=" * 70)
    print()
    
    try:
        # Train model
        model, scaler, feature_names, metrics = train_career_classifier()
        
        # Save model and metadata
        model_path, scaler_path, metadata_path = save_model(model, scaler, feature_names, metrics)
        
        # TFLite conversion notes
        convert_to_tflite()
        
        print("\n" + "=" * 70)
        print("Training complete!")
        print("=" * 70)
        
    except Exception as e:
        print(f"\n✗ Error: {e}")
        import traceback
        traceback.print_exc()
