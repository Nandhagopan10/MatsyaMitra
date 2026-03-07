"""
Random Forest Model Training Script for Fish Availability Prediction

This script generates synthetic training data and trains a Random Forest classifier
to predict fish availability based on environmental factors.

Features:
- SST (Sea Surface Temperature)
- Wind Speed
- Atmospheric Pressure
- Tide Level
- Moon Phase

Target: Availability Level (High, Medium, Low)
"""

import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split, cross_val_score
from sklearn.metrics import classification_report, confusion_matrix, accuracy_score
from sklearn.preprocessing import LabelEncoder
import pickle
import json
from datetime import datetime

# Set random seed for reproducibility
np.random.seed(42)

def generate_synthetic_data(n_samples=10000):
    """
    Generate synthetic training data based on domain knowledge
    
    Rules:
    - High availability: Optimal SST (24-30°C), low wind (<10 km/h), 
      full/new moon, rising tide
    - Medium availability: Moderate conditions
    - Low availability: Poor SST, high wind, unfavorable moon/tide
    """
    
    data = []
    
    for _ in range(n_samples):
        # Generate environmental features
        sst = np.random.normal(26, 5)  # Mean 26°C, std 5°C
        wind_speed = np.random.gamma(2, 5)  # Skewed distribution, mean ~10 km/h
        pressure = np.random.normal(1013, 10)  # Mean 1013 hPa, std 10
        tide = np.random.uniform(-2, 2)  # -2 to 2 meters
        
        # Moon phases
        moon_phases = ['New Moon', 'Waxing Crescent', 'First Quarter', 
                      'Waxing Gibbous', 'Full Moon', 'Waning Gibbous', 
                      'Last Quarter', 'Waning Crescent']
        moon_phase = np.random.choice(moon_phases)
        
        # Calculate availability based on rules
        score = 0
        
        # SST score (optimal 24-30°C)
        if 24 <= sst <= 30:
            score += 3
        elif 20 <= sst < 24 or 30 < sst <= 34:
            score += 2
        elif 15 <= sst < 20 or 34 < sst <= 38:
            score += 1
        
        # Wind score (calm is better)
        if wind_speed < 10:
            score += 2
        elif wind_speed < 20:
            score += 1
        
        # Moon phase score
        if moon_phase in ['Full Moon', 'New Moon']:
            score += 2
        elif moon_phase in ['Waxing Gibbous', 'Waning Gibbous']:
            score += 1
        
        # Tide score (positive tide is better)
        if tide > 0:
            score += 1
        
        # Determine availability level based on score
        if score >= 6:
            availability = 'High'
        elif score >= 3:
            availability = 'Medium'
        else:
            availability = 'Low'
        
        # Add some randomness (10% noise)
        if np.random.random() < 0.1:
            availability = np.random.choice(['High', 'Medium', 'Low'])
        
        data.append({
            'sst': round(sst, 2),
            'wind_speed': round(wind_speed, 2),
            'pressure': round(pressure, 2),
            'tide': round(tide, 2),
            'moon_phase': moon_phase,
            'availability_level': availability
        })
    
    return pd.DataFrame(data)

def encode_moon_phase(moon_phase):
    """Encode moon phase as numerical value (0-7)"""
    phases = {
        'New Moon': 0,
        'Waxing Crescent': 1,
        'First Quarter': 2,
        'Waxing Gibbous': 3,
        'Full Moon': 4,
        'Waning Gibbous': 5,
        'Last Quarter': 6,
        'Waning Crescent': 7
    }
    return phases.get(moon_phase, 0)

def prepare_features(df):
    """Prepare features for training"""
    X = df.copy()
    
    # Encode moon phase
    X['moon_phase_encoded'] = X['moon_phase'].apply(encode_moon_phase)
    
    # Drop original moon_phase column
    X = X.drop('moon_phase', axis=1)
    
    # Separate features and target
    y = X['availability_level']
    X = X.drop('availability_level', axis=1)
    
    return X, y

def train_model(X_train, y_train):
    """Train Random Forest classifier"""
    
    print("Training Random Forest model...")
    
    # Initialize Random Forest with optimized hyperparameters
    model = RandomForestClassifier(
        n_estimators=100,          # Number of trees
        max_depth=10,              # Maximum depth of trees
        min_samples_split=5,       # Minimum samples to split a node
        min_samples_leaf=2,        # Minimum samples in leaf node
        max_features='sqrt',       # Number of features for best split
        class_weight='balanced',   # Handle class imbalance
        random_state=42,
        n_jobs=-1                  # Use all CPU cores
    )
    
    # Train the model
    model.fit(X_train, y_train)
    
    print("Model training complete!")
    
    return model

def evaluate_model(model, X_train, X_test, y_train, y_test):
    """Evaluate model performance"""
    
    print("\n" + "="*60)
    print("MODEL EVALUATION")
    print("="*60)
    
    # Training accuracy
    train_pred = model.predict(X_train)
    train_accuracy = accuracy_score(y_train, train_pred)
    print(f"\nTraining Accuracy: {train_accuracy:.4f}")
    
    # Test accuracy
    test_pred = model.predict(X_test)
    test_accuracy = accuracy_score(y_test, test_pred)
    print(f"Test Accuracy: {test_accuracy:.4f}")
    
    # Cross-validation score
    cv_scores = cross_val_score(model, X_train, y_train, cv=5)
    print(f"Cross-Validation Accuracy: {cv_scores.mean():.4f} (+/- {cv_scores.std():.4f})")
    
    # Classification report
    print("\nClassification Report:")
    print(classification_report(y_test, test_pred))
    
    # Confusion matrix
    print("Confusion Matrix:")
    print(confusion_matrix(y_test, test_pred))
    
    # Feature importance
    feature_names = ['sst', 'wind_speed', 'pressure', 'tide', 'moon_phase_encoded']
    feature_importance = pd.DataFrame({
        'feature': feature_names,
        'importance': model.feature_importances_
    }).sort_values('importance', ascending=False)
    
    print("\nFeature Importance:")
    print(feature_importance.to_string(index=False))
    
    return {
        'train_accuracy': float(train_accuracy),
        'test_accuracy': float(test_accuracy),
        'cv_mean': float(cv_scores.mean()),
        'cv_std': float(cv_scores.std()),
        'feature_importance': feature_importance.to_dict('records')
    }

def save_model(model, metrics, filename='model.pkl'):
    """Save trained model and metadata"""
    
    # Save model
    with open(filename, 'wb') as f:
        pickle.dump(model, f)
    
    print(f"\nModel saved to {filename}")
    
    # Save metadata
    metadata = {
        'model_type': 'RandomForestClassifier',
        'n_estimators': model.n_estimators,
        'max_depth': model.max_depth,
        'features': ['sst', 'wind_speed', 'pressure', 'tide', 'moon_phase'],
        'classes': model.classes_.tolist(),
        'metrics': metrics,
        'trained_at': datetime.now().isoformat()
    }
    
    with open('model_metadata.json', 'w') as f:
        json.dump(metadata, f, indent=2)
    
    print(f"Model metadata saved to model_metadata.json")
    
    # Print model size
    import os
    model_size = os.path.getsize(filename) / (1024 * 1024)  # MB
    print(f"Model size: {model_size:.2f} MB")

def main():
    """Main training pipeline"""
    
    print("="*60)
    print("FISH AVAILABILITY PREDICTION MODEL TRAINING")
    print("="*60)
    
    # Generate synthetic data
    print("\nGenerating synthetic training data...")
    df = generate_synthetic_data(n_samples=10000)
    
    print(f"Generated {len(df)} samples")
    print(f"\nClass distribution:")
    print(df['availability_level'].value_counts())
    
    # Prepare features
    print("\nPreparing features...")
    X, y = prepare_features(df)
    
    print(f"Features: {list(X.columns)}")
    print(f"Target: availability_level")
    
    # Split data
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )
    
    print(f"\nTraining set: {len(X_train)} samples")
    print(f"Test set: {len(X_test)} samples")
    
    # Train model
    model = train_model(X_train, y_train)
    
    # Evaluate model
    metrics = evaluate_model(model, X_train, X_test, y_train, y_test)
    
    # Save model
    save_model(model, metrics)
    
    print("\n" + "="*60)
    print("TRAINING COMPLETE!")
    print("="*60)
    print("\nNext steps:")
    print("1. Review model_metadata.json for performance metrics")
    print("2. Test the model with: python test_model.py")
    print("3. Deploy the API with: uvicorn app:app --reload")

if __name__ == "__main__":
    main()
