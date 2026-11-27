import os
import numpy as np
import librosa
import joblib
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder, StandardScaler
from sklearn.metrics import classification_report, accuracy_score
from imblearn.over_sampling import SMOTE
from collections import Counter
import warnings

warnings.filterwarnings("ignore")

# === CONFIG ===
AUDIO_DIR = r"C:\Users\ashwi\OneDrive\Desktop\engine_exhaust_wav_dataset\engine_exhaust_wav_dataset"
MODEL_PATH = "engine_model.pkl"
SCALER_PATH = "scaler.pkl"
ENCODER_PATH = "label_encoder.pkl"

# === Feature Extraction ===
def extract_features(file_path):
    try:
        audio, sr = librosa.load(file_path, sr=22050, duration=10)
        mfccs = np.mean(librosa.feature.mfcc(y=audio, sr=sr, n_mfcc=13).T, axis=0)
        chroma = np.mean(librosa.feature.chroma_stft(y=audio, sr=sr).T, axis=0)
        zcr = np.mean(librosa.feature.zero_crossing_rate(y=audio).T, axis=0)
        rms = np.mean(librosa.feature.rms(y=audio).T, axis=0)
        spec_centroid = np.mean(librosa.feature.spectral_centroid(y=audio, sr=sr).T, axis=0)

        return np.hstack([mfccs, chroma, zcr, rms, spec_centroid])
    except Exception as e:
        print(f"❌ Error with {file_path} : {e}")
        return None

# === Load and Process Dataset ===
X, y = [], []

for filename in os.listdir(AUDIO_DIR):
    if filename.endswith(".wav"):
        label = filename.split("_")[0].lower()
        file_path = os.path.join(AUDIO_DIR, filename)
        features = extract_features(file_path)

        if features is not None:
            # print(f"📁 {filename} → Label: {label}")
            # print("🧬 Features:", features)

            X.append(features)
            y.append(label)

# Convert to numpy arrays
X = np.array(X)
y = np.array(y)

# === Show Label Distribution ===
print("\n📊 Label distribution in training set:")
print(Counter(y))

# === Encode Labels ===
encoder = LabelEncoder()
y_encoded = encoder.fit_transform(y)

# === Balance Data Using SMOTE ===
smote = SMOTE()
X_balanced, y_balanced = smote.fit_resample(X, y_encoded)

# === Scale Features ===
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X_balanced)

# === Train-Test Split ===
X_train, X_test, y_train, y_test = train_test_split(X_scaled, y_balanced, test_size=0.2, random_state=42)

# === Model Training ===
model = RandomForestClassifier(n_estimators=200, random_state=42)
model.fit(X_train, y_train)

# === Evaluation ===
y_pred = model.predict(X_test)
print("\n✅ Accuracy:", accuracy_score(y_test, y_pred))
print("🔍 Classification Report:\n", classification_report(y_test, y_pred, target_names=encoder.classes_))

# === Save Model & Tools ===
joblib.dump(model, MODEL_PATH)
joblib.dump(scaler, SCALER_PATH)
joblib.dump(encoder, ENCODER_PATH)
print("✅ Model, scaler, encoder saved.")



