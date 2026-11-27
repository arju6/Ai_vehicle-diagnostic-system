import soundfile as sf
import numpy as np
import librosa
import joblib
import os
from datetime import datetime

# === Configuration ===
DURATION = 5  # seconds
SAMPLE_RATE = 44100
THRESHOLD_AMPLITUDE = 0.005
SAVE_DIR = "recordings"
os.makedirs(SAVE_DIR, exist_ok=True)

# === Model Paths ===
MODEL_PATH = r"C:\Users\ashwi\OneDrive\Desktop\New folder (2)\EXHAUST AI\vehicleds\vehicleds\myapp\engine_model.pkl"
SCALER_PATH = r"C:\Users\ashwi\OneDrive\Desktop\New folder (2)\EXHAUST AI\vehicleds\vehicleds\myapp\scaler.pkl"
ENCODER_PATH = r"C:\Users\ashwi\OneDrive\Desktop\New folder (2)\EXHAUST AI\vehicleds\vehicleds\myapp\label_encoder.pkl"

# === Validate Audio by Amplitude ===
def is_valid_audio(audio_data):
    avg_amp = np.mean(np.abs(audio_data))
    db_level = 20 * np.log10(avg_amp + 1e-6)
    print(f"🔍 Average Amplitude: {avg_amp:.4f} (~{db_level:.2f} dB)")
    return avg_amp >= THRESHOLD_AMPLITUDE

# # === Record Audio from Microphone ===
# def record_audio():
#     print("🎤 Recording started. Play your engine sound near the mic...")
#     try:
#         audio = sd.rec(int(DURATION * SAMPLE_RATE), samplerate=SAMPLE_RATE, channels=1, dtype='float32')
#         sd.wait()
#
#         # Normalize to prevent overflow
#         max_amp = np.max(np.abs(audio))
#         if max_amp > 0:
#             audio = audio / max_amp
#
#         if is_valid_audio(audio):
#             timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
#             file_path = os.path.join(SAVE_DIR, f"engine_audio_{timestamp}.wav")
#             sf.write(file_path, audio, SAMPLE_RATE)
#             print(f"✅ Recording saved to: {file_path}")
#             return file_path
#         else:
#             print("❌ Audio too quiet. Not saved.")
#             return None
#     except Exception as e:
#         print(f"❌ Recording error: {e}")
#         return None

# === Feature Extraction from Audio File ===
def extract_features(file_path):
    try:
        audio, sr = librosa.load(file_path, sr=22050)

        if np.mean(np.abs(audio)) < 0.001:
            print("❌ Silent or invalid audio. Please re-record.")
            return None

        # Feature extraction
        mfccs = np.mean(librosa.feature.mfcc(y=audio, sr=sr, n_mfcc=13).T, axis=0)
        chroma = np.mean(librosa.feature.chroma_stft(y=audio, sr=sr).T, axis=0)
        zcr = np.mean(librosa.feature.zero_crossing_rate(y=audio).T, axis=0)
        rms = np.mean(librosa.feature.rms(y=audio).T, axis=0)
        spec_centroid = np.mean(librosa.feature.spectral_centroid(y=audio, sr=sr).T, axis=0)

        features = np.hstack([mfccs, chroma, zcr, rms, spec_centroid])
        print(f"🧬 Extracted {len(features)} features.")
        return features
    except Exception as e:
        print(f"❌ Feature extraction error: {e}")
        return None

# === Load Model, Scaler, and Label Encoder ===
def load_models():
    try:
        model = joblib.load(r"C:\Users\ashwi\OneDrive\Desktop\New folder (2)\EXHAUST AI\vehicleds\vehicleds\myapp\engine_model.pkl")
        scaler = joblib.load(r"C:\Users\ashwi\OneDrive\Desktop\New folder (2)\EXHAUST AI\vehicleds\vehicleds\myapp\scaler.pkl")
        encoder = joblib.load(r"C:\Users\ashwi\OneDrive\Desktop\New folder (2)\EXHAUST AI\vehicleds\vehicleds\myapp\label_encoder.pkl ")
        print("✅ Model, Scaler, and Encoder loaded successfully.")
        return model, scaler, encoder
    except Exception as e:
        print(f"❌ Failed to load model/scaler/encoder: {e}")
        return None, None, None

# === Predict Label from Features ===
def predict_engine_condition(features, model, scaler, encoder):
    try:
        features = np.array(features).reshape(1, -1)
        if features.shape[1] != scaler.mean_.shape[0]:
            print(f"❌ Feature mismatch: Got {features.shape[1]} features, expected {scaler.mean_.shape[0]}")
            return None

        features_scaled = scaler.transform(features)
        prediction = model.predict(features_scaled)[0]
        probabilities = model.predict_proba(features_scaled)[0]
        label = encoder.inverse_transform([prediction])[0]

        print("\n📊 Prediction Probabilities:")
        fprob=0
        for cls, prob in zip(encoder.classes_, probabilities):
            if(prob>fprob):
                fprob=prob
            print(f"   {cls}: {prob:.3f}")

        return label,fprob
    except Exception as e:
        print(f"❌ Prediction error: {e}")
        return None
def predict_audio_fn(fname):



    recorded_file=fname
    features = extract_features(recorded_file)
    if features is None:
        return "na"

    # Step 3: Load Model
    model, scaler, encoder = load_models()
    if not all([model, scaler, encoder]):
        print("1111111111111111111111")
        return "na"

    # Step 4: Predict
    label = predict_engine_condition(features, model, scaler, encoder)
    print(label)
    if label:
        return label
    else:
        return "na"

