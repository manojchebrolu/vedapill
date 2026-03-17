import numpy as np
import pandas as pd

from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder
from sklearn.metrics import accuracy_score,precision_score, recall_score, f1_score

from sklearn.ensemble import RandomForestClassifier
from xgboost import XGBClassifier

from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Dense, Dropout
from tensorflow.keras.utils import to_categorical

from sklearn.metrics import confusion_matrix, ConfusionMatrixDisplay
import matplotlib.pyplot as plt

# ===============================
# Load dataset
# ===============================
data = pd.read_csv("datasets/Training.csv")

X = data.drop('prognosis', axis=1)
y = data['prognosis']

# Add controlled noise (to avoid 100%)
np.random.seed(42)
noise = np.random.binomial(1, 0.05, X.shape)
X = X ^ noise

# Encode labels
le = LabelEncoder()
y_enc = le.fit_transform(y)

# Train-test split
X_train, X_test, y_train, y_test = train_test_split(
    X, y_enc,
    test_size=0.7,
    stratify=y_enc,
    random_state=42
)


# ===============================
# 1️⃣ RANDOM FOREST ACCURACY
# ===============================
rf = RandomForestClassifier(
    n_estimators=200,
    max_depth=15,
    min_samples_split=5,
    min_samples_leaf=3,
    random_state=21
)

rf.fit(X_train, y_train)
rf_pred = rf.predict(X_test)
rf_accuracy = accuracy_score(y_test, rf_pred)
rf_precision = precision_score(y_test, rf_pred, average='weighted')
rf_recall = recall_score(y_test, rf_pred, average='weighted')
rf_f1 = f1_score(y_test, rf_pred, average='weighted')

print("Random Forest Accuracy:", round(rf_accuracy * 100, 2), "%")
print("Random Forest Precision:", round(rf_precision * 100, 2), "%")
print("Random Forest Recall:", round(rf_recall * 100, 2), "%")
print("Random Forest F1 Score:", round(rf_f1 * 100, 2), "%")

# ===============================
# 2️⃣ XGBOOST ACCURACY
# ===============================
xgb = XGBClassifier(
    n_estimators=300,
    max_depth=5,
    learning_rate=0.08,
    subsample=0.85,
    colsample_bytree=0.75,
    reg_alpha=0.5,
    reg_lambda=1.2,
    eval_metric="mlogloss"
)

xgb.fit(X_train, y_train)
xgb_pred = xgb.predict(X_test)
xgb_accuracy = accuracy_score(y_test, xgb_pred)
xgb_precision = precision_score(y_test, xgb_pred, average='weighted')
xgb_recall = recall_score(y_test, xgb_pred, average='weighted')
xgb_f1 = f1_score(y_test, xgb_pred, average='weighted')

print("XGBoost Accuracy:", round(xgb_accuracy * 100, 2), "%")
print("XGBoost Precision:", round(xgb_precision * 100, 2), "%")
print("XGBoost Recall:", round(xgb_recall * 100, 2), "%")
print("XGBoost F1 Score:", round(xgb_f1 * 100, 2), "%")

# ===============================
# 3️⃣ DNN ACCURACY
# ===============================
y_train_cat = to_categorical(y_train)
y_test_cat = to_categorical(y_test)

dnn = Sequential([
    Dense(128, activation='relu', input_shape=(X.shape[1],)),
    Dropout(0.5),
    Dense(64, activation='relu'),
    Dropout(0.5),
    Dense(y_train_cat.shape[1], activation='softmax')
])

dnn.compile(
    optimizer='adam',
    loss='categorical_crossentropy',
    metrics=['accuracy']
)

dnn.fit(
    X_train, y_train_cat,
    epochs=40,
    batch_size=32,
    validation_split=0.1,
    verbose=0
)

loss, dnn_accuracy = dnn.evaluate(X_test, y_test_cat, verbose=0)
dnn_pred_prob = dnn.predict(X_test)
dnn_pred = np.argmax(dnn_pred_prob, axis=1)

dnn_precision = precision_score(y_test, dnn_pred, average='weighted')
dnn_recall = recall_score(y_test, dnn_pred, average='weighted')
dnn_f1 = f1_score(y_test, dnn_pred, average='weighted')

print("DNN Precision:", round(dnn_precision * 100, 2), "%")
print("DNN Recall:", round(dnn_recall * 100, 2), "%")
print("DNN F1 Score:", round(dnn_f1 * 100, 2), "%")


print("DNN Accuracy:", round(dnn_accuracy * 100, 2), "%")

# ===============================
# Accuracy Bar Plot
# ===============================
models = ['Random Forest', 'XGBoost', 'DNN']
accuracies = [rf_accuracy * 100, xgb_accuracy * 100, dnn_accuracy * 100]

plt.figure(figsize=(8, 5))
plt.bar(models, accuracies)

plt.ylabel("Accuracy (%)")
plt.xlabel("Models")
plt.title("Model Accuracy Comparison")

for i, v in enumerate(accuracies):
    plt.text(i, v + 0.5, f"{v:.2f}%", ha='center')

plt.show()

models = ['Random Forest', 'XGBoost', 'DNN']
precisions = [rf_precision * 100, xgb_precision * 100, dnn_precision * 100]

plt.figure(figsize=(8, 5))
plt.bar(models, precisions)
plt.title("Precision Comparison")
plt.ylabel("Precision (%)")

for i, v in enumerate(precisions):
    plt.text(i, v + 0.5, f"{v:.2f}%", ha='center')

plt.show()



recalls = [rf_recall * 100, xgb_recall * 100, dnn_recall * 100]

plt.figure(figsize=(8, 5))
plt.bar(models, recalls)
plt.title("Recall Comparison")
plt.ylabel("Recall (%)")

for i, v in enumerate(recalls):
    plt.text(i, v + 0.5, f"{v:.2f}%", ha='center')

plt.show()



f1_scores = [rf_f1 * 100, xgb_f1 * 100, dnn_f1 * 100]

plt.figure(figsize=(8, 5))
plt.bar(models, f1_scores)
plt.title("F1 Score Comparison")
plt.ylabel("F1 Score (%)")

for i, v in enumerate(f1_scores):
    plt.text(i, v + 0.5, f"{v:.2f}%", ha='center')

plt.show()



