import numpy as np
import pandas as pd
import pickle
import joblib
from tensorflow.keras.models import load_model

# ===============================
# Load trained models
# ===============================
dnn_model = load_model("Models/dnn_model.keras")
rf_model = joblib.load("Models/rf_model.pkl")
xgb_model = joblib.load("Models/xgb_model.pkl")
encoder = joblib.load("Models/label_encoder.pkl")


precautions_df = pd.read_csv("datasets/precautions_df.csv")
workout_df = pd.read_csv("datasets/workout_df.csv")
description_df = pd.read_csv("datasets/description.csv")
medications_df = pd.read_csv("datasets/medications.csv")
diets_df = pd.read_csv("datasets/diets.csv")
# ===============================
# Load symptom list (ORDER MATTERS)
# ===============================
symptom_list = pd.read_csv(
    "datasets/Training.csv"
).drop('prognosis', axis=1).columns.tolist()

#============================================================
# custome and helping functions
#==========================helper funtions================
def helper(dis):
    desc = description_df[description_df['Disease'] == dis]['Description']
    desc = " ".join([w for w in desc])

    pre = precautions_df[precautions_df['Disease'] == dis][['Precaution_1', 'Precaution_2', 'Precaution_3', 'Precaution_4']]
    pre = [col for col in pre.values]

    med = medications_df[medications_df['Disease'] == dis]['Medication']
    med = [med for med in med.values]

    die = diets_df[diets_df['Disease'] == dis]['Diet']
    die = [die for die in die.values]

    wrkout = workout_df[workout_df['disease'] == dis] ['workout']
    
    return desc,pre,med,die,wrkout




def predict(s1,s2,s3):
    # -------------------------------
    # 1. Get symptom text
    # -------------------------------

    user_symptoms = [
        s1.strip(),s2.strip(),s3.strip()
    ]
    print(f"Parsed symptoms: {user_symptoms}")

    # -------------------------------
    # 2. Create binary input vector
    # -------------------------------
    input_vector = [
        1 if symptom.lower() in user_symptoms else 0
        for symptom in symptom_list
    ]
    input_vector = np.array(input_vector).reshape(1, -1)

    results = {}

    # -------------------------------
    # 3. DNN Prediction
    # -------------------------------
    dnn_probs = dnn_model.predict(input_vector)
    dnn_class = np.argmax(dnn_probs)
    results["Deep Neural Network"] = {
        "disease": encoder.inverse_transform([dnn_class])[0],
    }

    # -------------------------------
    # 4. Random Forest Prediction
    # -------------------------------
    rf_probs = rf_model.predict_proba(input_vector)
    rf_class = np.argmax(rf_probs)
    results["Random Forest"] = {
        "disease": encoder.inverse_transform([rf_class])[0],
    }

    # -------------------------------
    # 5. XGBoost Prediction
    # -------------------------------
    xgb_probs = xgb_model.predict_proba(input_vector)
    xgb_class = np.argmax(xgb_probs)
    results["XGBoost"] = {
        "disease": encoder.inverse_transform([xgb_class])[0],
    }
    print("hi")
    description, precautions, medication, diet, workout = helper(results["Deep Neural Network"]["disease"])
    #results["Deep Neural Network"]["description"] = description
    # -------------------------------
    # 6. Return results to UI
    print("check",results)
    return results["Deep Neural Network"]["disease"],description, precautions, medication, diet, workout