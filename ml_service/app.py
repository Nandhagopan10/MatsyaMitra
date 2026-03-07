"""
FastAPI Service for Fish Availability Prediction

Lightweight API service that loads a trained Random Forest model
and provides predictions via REST endpoint.

Performance targets:
- Response time: <300ms
- Memory usage: <512MB
- Startup time: <5s
"""

from contextlib import asynccontextmanager
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field, field_validator
import pickle
import numpy as np
from typing import Dict
import time
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize FastAPI app with lifespan
@asynccontextmanager
async def lifespan(app: FastAPI):
    """Load the trained model on startup"""
    global model
    try:
        logger.info("Loading model...")
        start_time = time.time()
        with open('model.pkl', 'rb') as f:
            model = pickle.load(f)
        load_time = (time.time() - start_time) * 1000
        logger.info(f"Model loaded successfully in {load_time:.2f}ms")
    except FileNotFoundError:
        logger.error("Model file not found. Please train the model first.")
        raise RuntimeError("Model file not found. Run train_model.py first.")
    except Exception as e:
        logger.error(f"Error loading model: {e}")
        raise
    yield

app = FastAPI(
    title="Fish Availability Prediction API",
    description="ML-powered fish availability prediction based on environmental factors",
    version="1.0.0",
    lifespan=lifespan
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Global model variable
model = None

class PredictionRequest(BaseModel):
    """Request model for prediction endpoint"""
    sst: float = Field(..., description="Sea Surface Temperature in Celsius", ge=-5, le=45)
    wind_speed: float = Field(..., description="Wind speed in km/h", ge=0, le=200)
    pressure: float = Field(..., description="Atmospheric pressure in hPa", ge=900, le=1100)
    tide: float = Field(..., description="Tide level in meters", ge=-5, le=5)
    moon_phase: str = Field(..., description="Moon phase name")
    
    @field_validator('moon_phase')
    @classmethod
    def validate_moon_phase(cls, v):
        """Validate moon phase is one of the expected values"""
        valid_phases = [
            'New Moon', 'Waxing Crescent', 'First Quarter', 'Waxing Gibbous',
            'Full Moon', 'Waning Gibbous', 'Last Quarter', 'Waning Crescent'
        ]
        if v not in valid_phases:
            raise ValueError(f'moon_phase must be one of: {", ".join(valid_phases)}')
        return v
    
    model_config = {
        "json_schema_extra": {
            "example": {
                "sst": 28.4,
                "wind_speed": 9.2,
                "pressure": 1013.2,
                "tide": 1.3,
                "moon_phase": "Waxing Crescent"
            }
        }
    }

class PredictionResponse(BaseModel):
    """Response model for prediction endpoint"""
    availability_level: str = Field(..., description="Predicted availability level")
    probability_score: float = Field(..., description="Confidence score for prediction")
    confidence: Dict[str, float] = Field(..., description="Confidence scores for all classes")
    processing_time_ms: float = Field(..., description="Processing time in milliseconds")

def encode_moon_phase(moon_phase: str) -> int:
    """Encode moon phase as numerical value"""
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

@app.get("/")
async def root():
    """Root endpoint with API information"""
    return {
        "name": "Fish Availability Prediction API",
        "version": "1.0.0",
        "status": "running",
        "endpoints": {
            "predict": "/predict",
            "health": "/health",
            "docs": "/docs"
        }
    }

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "model_loaded": model is not None
    }

@app.post("/predict", response_model=PredictionResponse)
async def predict(request: PredictionRequest):
    """
    Predict fish availability based on environmental factors
    
    Returns:
    - availability_level: High, Medium, or Low
    - probability_score: Confidence score (0-1)
    - confidence: Probability distribution across all classes
    - processing_time_ms: Time taken for prediction
    """
    
    if model is None:
        raise HTTPException(status_code=503, detail="Model not loaded")
    
    start_time = time.time()
    
    try:
        # Prepare features
        moon_phase_encoded = encode_moon_phase(request.moon_phase)
        
        features = np.array([[
            request.sst,
            request.wind_speed,
            request.pressure,
            request.tide,
            moon_phase_encoded
        ]])
        
        # Make prediction
        prediction = model.predict(features)[0]
        probabilities = model.predict_proba(features)[0]
        
        # Get class probabilities
        classes = model.classes_
        confidence = {
            cls: float(prob) 
            for cls, prob in zip(classes, probabilities)
        }
        
        # Get probability score for predicted class
        predicted_idx = np.argmax(probabilities)
        probability_score = float(probabilities[predicted_idx])
        
        # Calculate processing time
        processing_time = (time.time() - start_time) * 1000
        
        logger.info(f"Prediction: {prediction} (confidence: {probability_score:.2f}, time: {processing_time:.2f}ms)")
        
        return PredictionResponse(
            availability_level=prediction,
            probability_score=round(probability_score, 4),
            confidence={k: round(v, 4) for k, v in confidence.items()},
            processing_time_ms=round(processing_time, 2)
        )
        
    except Exception as e:
        logger.error(f"Prediction error: {e}")
        raise HTTPException(status_code=500, detail=f"Prediction failed: {str(e)}")

@app.get("/model/info")
async def model_info():
    """Get information about the loaded model"""
    
    if model is None:
        raise HTTPException(status_code=503, detail="Model not loaded")
    
    try:
        import json
        with open('model_metadata.json', 'r') as f:
            metadata = json.load(f)
        return metadata
    except FileNotFoundError:
        return {
            "model_type": type(model).__name__,
            "n_estimators": model.n_estimators,
            "max_depth": model.max_depth,
            "classes": model.classes_.tolist()
        }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
