"""
Linear Regression Readiness Prediction Model.
Predicts weeks until job readiness based on study habits and progress.
"""

import numpy as np
import pandas as pd
from pathlib import Path
import pickle
import json

from sklearn.linear_model import LinearRegression
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import mean_squared_error, r2_score, mean_absolute_error

def train_readiness_predictor():
    """
    Train linear regression model for readiness prediction.
    
    Returns:
        tuple: (model, scaler, feature_names, metrics)
    """
    
    # Load training data
    data_dir = Path(__file__).parent / 'data'
    csv_path = data_dir / 'readiness_training_data.csv'
    
    if not csv_path.exists():
        raise FileNotFoundError(f"Training data not found at {csv_path}")
    
    print("Loading readiness training data...")
    df = pd.read_csv(csv_path)
    
    # Separate features and target
    X = df.drop('weeks_to_readiness', axis=1)
    y = df['weeks_to_readiness']
    
    feature_names = list(X.columns)
    print(f"Features ({len(feature_names)}): {feature_names}")
    print(f"Target: weeks_to_readiness\n")
    
    # Split data
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42
    )
    
    print(f"Training set: {len(X_train)} samples")
    print(f"Test set: {len(X_test)} samples\n")
    
    # Scale features
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)
    
    # Train linear regression
    print("Training Linear Regression model...")
    model = LinearRegression()
    model.fit(X_train_scaled, y_train)
    
    # Evaluate
    y_pred = model.predict(X_test_scaled)
    
    mse = mean_squared_error(y_test, y_pred)
    rmse = np.sqrt(mse)
    mae = mean_absolute_error(y_test, y_pred)
    r2 = r2_score(y_test, y_pred)
    
    print(f"\n✓ Model trained successfully!")
    print(f"R² Score: {r2:.4f}")
    print(f"Mean Absolute Error: {mae:.4f} weeks")
    print(f"Root Mean Squared Error: {rmse:.4f} weeks")
    
    print(f"\nModel Coefficients:")
    for fname, coef in zip(feature_names, model.coef_):
        print(f"  {fname}: {coef:.4f}")
    print(f"  Intercept: {model.intercept_:.4f}")
    
    # Sample predictions
    print(f"\nSample Predictions (test set):")
    for i in range(min(5, len(y_test))):
        print(f"  Actual: {y_test.iloc[i]:.1f} weeks → Predicted: {y_pred[i]:.1f} weeks")
    
    # Prepare metrics
    metrics = {
        'r2_score': float(r2),
        'rmse': float(rmse),
        'mae': float(mae),
        'model_type': 'LinearRegression',
        'n_features': len(feature_names),
        'feature_names': feature_names
    }
    
    return model, scaler, feature_names, metrics


def save_model(model, scaler, feature_names, metrics):
    """
    Save model, scaler, and metadata.
    
    Args:
        model: Trained LinearRegression model
        scaler: StandardScaler object
        feature_names: List of feature names
        metrics: Dictionary of training metrics
    """
    
    output_dir = Path(__file__).parent / 'models'
    output_dir.mkdir(exist_ok=True)
    
    # Save model
    model_path = output_dir / 'readiness_predictor.pkl'
    with open(model_path, 'wb') as f:
        pickle.dump(model, f)
    print(f"\n✓ Model saved: {model_path}")
    
    # Save scaler
    scaler_path = output_dir / 'readiness_scaler.pkl'
    with open(scaler_path, 'wb') as f:
        pickle.dump(scaler, f)
    print(f"✓ Scaler saved: {scaler_path}")
    
    # Save metadata as JSON
    metadata = {
        'model_type': 'LinearRegression',
        'version': '1.0',
        'r2_score': metrics['r2_score'],
        'rmse': metrics['rmse'],
        'mae': metrics['mae'],
        'n_features': len(feature_names),
        'feature_names': feature_names,
        'coefficients': model.coef_.tolist(),
        'intercept': float(model.intercept_),
        'feature_scales_mean': scaler.mean_.tolist(),
        'feature_scales_std': scaler.scale_.tolist()
    }
    
    metadata_path = output_dir / 'readiness_predictor_metadata.json'
    with open(metadata_path, 'w') as f:
        json.dump(metadata, f, indent=2)
    print(f"✓ Metadata saved: {metadata_path}")
    
    return model_path, scaler_path, metadata_path


if __name__ == "__main__":
    print("=" * 70)
    print("PathFinder: Readiness Predictor Model Training")
    print("=" * 70)
    print()
    
    try:
        # Train model
        model, scaler, feature_names, metrics = train_readiness_predictor()
        
        # Save model and metadata
        model_path, scaler_path, metadata_path = save_model(model, scaler, feature_names, metrics)
        
        print("\n" + "=" * 70)
        print("Training complete!")
        print("=" * 70)
        
    except Exception as e:
        print(f"\n✗ Error: {e}")
        import traceback
        traceback.print_exc()
