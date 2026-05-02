"""
Model Utilities: Helper functions for loading and using trained models.
This module provides utilities for both Python model development and
Flutter integration metadata export.
"""

import json
import pickle
from pathlib import Path
import numpy as np
from typing import Dict, List, Tuple, Optional


class ModelLoader:
    """Load trained models and their metadata."""
    
    @staticmethod
    def load_career_classifier() -> Tuple:
        """
        Load career classifier model and scaler.
        
        Returns:
            tuple: (model, scaler, metadata)
        """
        models_dir = Path(__file__).parent / 'models'
        
        with open(models_dir / 'career_classifier.pkl', 'rb') as f:
            model = pickle.load(f)
        
        with open(models_dir / 'career_scaler.pkl', 'rb') as f:
            scaler = pickle.load(f)
        
        with open(models_dir / 'career_classifier_metadata.json', 'r') as f:
            metadata = json.load(f)
        
        return model, scaler, metadata
    
    @staticmethod
    def load_readiness_predictor() -> Tuple:
        """
        Load readiness predictor model and scaler.
        
        Returns:
            tuple: (model, scaler, metadata)
        """
        models_dir = Path(__file__).parent / 'models'
        
        with open(models_dir / 'readiness_predictor.pkl', 'rb') as f:
            model = pickle.load(f)
        
        with open(models_dir / 'readiness_scaler.pkl', 'rb') as f:
            scaler = pickle.load(f)
        
        with open(models_dir / 'readiness_predictor_metadata.json', 'r') as f:
            metadata = json.load(f)
        
        return model, scaler, metadata


class CareerClassifier:
    """Wrapper for career classifier inference."""
    
    def __init__(self):
        self.model, self.scaler, self.metadata = ModelLoader.load_career_classifier()
    
    def predict(self, features: np.ndarray) -> Dict[str, float]:
        """
        Predict career track.
        
        Args:
            features: Input features array (15 values)
            
        Returns:
            dict: Career track probabilities {track_name: probability}
        """
        # Scale features
        scaled = self.scaler.transform([features])[0]
        
        # Get probability predictions
        probabilities = self.model.predict_proba([scaled])[0]
        
        # Map to class names
        result = {}
        for i, class_name in enumerate(self.metadata['class_names']):
            result[class_name] = float(probabilities[i])
        
        return result
    
    def predict_top_k(self, features: np.ndarray, k: int = 3) -> List[Tuple[str, float]]:
        """
        Get top K career track predictions.
        
        Args:
            features: Input features array
            k: Number of top predictions to return
            
        Returns:
            list: [(track_name, probability), ...] sorted by probability
        """
        predictions = self.predict(features)
        return sorted(predictions.items(), key=lambda x: x[1], reverse=True)[:k]


class ReadinessPredictor:
    """Wrapper for readiness predictor inference."""
    
    def __init__(self):
        self.model, self.scaler, self.metadata = ModelLoader.load_readiness_predictor()
    
    def predict(self, features: np.ndarray) -> float:
        """
        Predict weeks to readiness.
        
        Args:
            features: Input features array (4 values: hours/day, skills, quiz_avg, days_active)
            
        Returns:
            float: Weeks until job readiness
        """
        # Scale features
        scaled = self.scaler.transform([features])[0]
        
        # Get prediction
        weeks = self.model.predict([scaled])[0]
        
        # Clamp to realistic range
        return max(4, min(26, weeks))
    
    def predict_with_confidence(self, features: np.ndarray) -> Dict[str, float]:
        """
        Predict weeks to readiness with confidence interval.
        
        Args:
            features: Input features array
            
        Returns:
            dict: {weeks: float, confidence: float}
        """
        # Get prediction
        weeks = self.predict(features)
        
        # Calculate confidence based on residuals (simplified)
        # In production, use proper error estimation
        mae = self.metadata.get('mae', 1.2)
        confidence = 1.0 - (mae / 26.0)  # Normalized confidence
        
        return {
            'weeks': weeks,
            'confidence': max(0.0, min(1.0, confidence))
        }


def export_for_flutter() -> Dict:
    """
    Export all model metadata for Flutter integration.
    
    Returns:
        dict: Consolidated metadata for mobile app
    """
    _, _, career_meta = ModelLoader.load_career_classifier()
    _, _, readiness_meta = ModelLoader.load_readiness_predictor()
    
    flutter_config = {
        'version': '1.0',
        'models': {
            'career_classifier': {
                'type': 'LogisticRegression',
                'input_features': career_meta['n_features'],
                'output_classes': len(career_meta['classes']),
                'class_names': career_meta['class_names'],
                'accuracy': career_meta['accuracy'],
                'feature_means': career_meta['feature_scales_mean'],
                'feature_stds': career_meta['feature_scales_std'],
                'feature_names': career_meta['feature_names']
            },
            'readiness_predictor': {
                'type': 'LinearRegression',
                'input_features': readiness_meta['n_features'],
                'coefficients': readiness_meta['coefficients'],
                'intercept': readiness_meta['intercept'],
                'r2_score': readiness_meta['r2_score'],
                'mae': readiness_meta['mae'],
                'feature_means': readiness_meta['feature_scales_mean'],
                'feature_stds': readiness_meta['feature_scales_std'],
                'feature_names': readiness_meta['feature_names']
            }
        }
    }
    
    return flutter_config


def save_flutter_config():
    """Save Flutter configuration JSON file."""
    config = export_for_flutter()
    
    output_path = Path(__file__).parent / 'flutter_models_config.json'
    with open(output_path, 'w') as f:
        json.dump(config, f, indent=2)
    
    print(f"✓ Flutter configuration saved: {output_path}")
    print(f"  Size: {output_path.stat().st_size} bytes")
    
    return output_path


if __name__ == "__main__":
    print("=" * 70)
    print("Model Utilities Test")
    print("=" * 70)
    print()
    
    try:
        # Test career classifier
        print("Loading Career Classifier...")
        classifier = CareerClassifier()
        
        # Sample features (15 values)
        sample_features = np.array([
            3, 3, 4, 2, 2,  # Quiz scores
            2, 3, 1, 4, 2,  # Quiz scores continued
            1,               # Education level
            20,              # Age
            15,              # Hours studied
            75,              # Quiz score
            5                # Days active
        ], dtype=float)
        
        print("Sample input:", sample_features)
        predictions = classifier.predict(sample_features)
        print("Career predictions:")
        for track, prob in predictions.items():
            print(f"  {track}: {prob:.2%}")
        
        top_k = classifier.predict_top_k(sample_features, k=3)
        print("Top 3 careers:")
        for track, prob in top_k:
            print(f"  {track}: {prob:.2%}")
        
        print()
        
        # Test readiness predictor
        print("Loading Readiness Predictor...")
        predictor = ReadinessPredictor()
        
        # Sample features (4 values)
        sample_readiness = np.array([
            2.5,   # Hours per day
            5,     # Skills completed
            80,    # Quiz average
            6      # Days active per week
        ], dtype=float)
        
        print("Sample input:", sample_readiness)
        weeks = predictor.predict(sample_readiness)
        print(f"Weeks to readiness: {weeks:.1f}")
        
        prediction_with_conf = predictor.predict_with_confidence(sample_readiness)
        print(f"With confidence: {prediction_with_conf['weeks']:.1f} weeks (confidence: {prediction_with_conf['confidence']:.2%})")
        
        print()
        
        # Export Flutter config
        print("Exporting Flutter configuration...")
        save_flutter_config()
        
        print()
        print("=" * 70)
        print("All tests passed!")
        print("=" * 70)
        
    except Exception as e:
        print(f"✗ Error: {e}")
        import traceback
        traceback.print_exc()
