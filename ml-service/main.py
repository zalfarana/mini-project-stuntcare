from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import pandas as pd
import joblib
from pathlib import Path

app = FastAPI(
    title="StuntCare ML API",
    version="1.0.0"
)

# ===============================
# Load Model
# ===============================

BASE_DIR = Path(__file__).resolve().parent

MODEL = joblib.load(BASE_DIR / "model_rf_stunting.pkl")
STATUS_ENCODER = joblib.load(BASE_DIR / "label_encoder_status_gizi.pkl")


# ===============================
# Request Schema
# ===============================

class PredictionRequest(BaseModel):
    umur: int
    jenis_kelamin: int
    tinggi_badan: float


# ===============================
# Health Check
# ===============================

@app.get("/")
def root():
    return {
        "message": "StuntCare ML Service Running"
    }


# ===============================
# Prediction Endpoint
# ===============================

@app.post("/predict")
def predict(data: PredictionRequest):

    try:

        input_df = pd.DataFrame([{
            "Umur (bulan)": data.umur,
            "Jenis Kelamin": data.jenis_kelamin,
            "Tinggi Badan (cm)": data.tinggi_badan
        }])

        prediction = MODEL.predict(input_df)

        status = STATUS_ENCODER.inverse_transform(prediction)[0]

        return {
            "success": True,
            "status": status
        }

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )