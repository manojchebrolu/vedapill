from cs50 import SQL
from flask import Flask, request, jsonify
from flask_cors import CORS
from datetime import date, timedelta, datetime
import jwt
import json
from predict import predict
import numpy as np
import ast

# ---------------- CONFIG ----------------
app = Flask(__name__)
CORS(app)

app.config["SECRET_KEY"] = "345464"  # change in production

db = SQL("sqlite:///data.db")

def convert(obj):
    """
    Recursively convert numpy objects to pure Python types
    """
    if isinstance(obj, np.ndarray):
        return obj.tolist()

    if isinstance(obj, (np.integer, np.floating)):
        return obj.item()

    if isinstance(obj, np.str_):
        return str(obj)

    if isinstance(obj, dict):
        return {k: convert(v) for k, v in obj.items()}

    if isinstance(obj, list):
        return [convert(i) for i in obj]

    if isinstance(obj, tuple):
        return [convert(i) for i in obj]

    if isinstance(obj, set):
        return list(obj)

    return obj
def fix_list(data):
    if isinstance(data, list) and len(data) == 1 and isinstance(data[0], str):
        return ast.literal_eval(data[0])
    return data
def clean_numpy_list(data):
    if isinstance(data, list) and len(data) == 1 and isinstance(data[0], np.ndarray):
        return data[0].tolist()
    return data
# ---------------- HELPER ----------------
def create_token(user_id):
    payload = {
        "user_id": user_id,
        "exp": datetime.utcnow() + timedelta(days=1)
    }
    return jwt.encode(payload, app.config["SECRET_KEY"], algorithm="HS256")


def decode_token(token):
    try:
        decoded = jwt.decode(token, app.config["SECRET_KEY"], algorithms=["HS256"])
        return decoded["user_id"]
    except jwt.ExpiredSignatureError:
        return None
    except jwt.InvalidTokenError:
        return None


# ---------------- REGISTER ----------------
@app.route("/api/register", methods=["POST"])
def register():
    data = request.get_json()
    print("Received registration data:", data)

    db.execute(
        "INSERT INTO users (name, email, password) VALUES (?, ?, ?)",
        data["name"], data["email"], data["password"]
    )
    db.execute(
        "insert into profile(user_id,name,email,phone,age,blood,caretakeremail) values(?,?,?,?,?,?,?)",
        db.execute("SELECT id FROM users WHERE email = ?", data["email"])[0]["id"],
        data["name"],
        data["email"],
        data["phone"],
        data["age"],
        data["bloodGroup"],
        data["careTakerEmail"]
    ) 
    print("User registered successfully with email:", data["email"])

    return jsonify({
        "success": True,
        "msg": "Registration successful"
    }), 200


# ---------------- LOGIN ----------------
@app.route("/api/login", methods=["POST"])
def login():
    print("Login endpoint hit")
    data = request.get_json()

    rows = db.execute(
        "SELECT * FROM users WHERE email = ? AND password = ?",
        data["email"], data["password"]
    )
    profile =db.execute(
        "SELECT * FROM profile WHERE user_id = ?",
        rows[0]["id"]
    )
    print("Profile data:", profile)


    if len(rows) == 0:
        return jsonify({
            "success": False,
            "msg": "Invalid email or password",

        }), 401

    user_id = rows[0]["id"]
    token = create_token(user_id)

    return jsonify({
        "success": True,
        "token": token,
        "profile": profile[0]
    }), 200

# ------ get Profile (PROTECTED) ----------------
@app.route("/api/getProfile", methods=["GET"])
def get_profile():
    try:
        auth = request.headers.get("Authorization")
        token = auth.split(" ")[1]
        user_id = decode_token(token)
        print("Decoded user_id:", user_id)
        if user_id is None:
            return jsonify({"error": "Invalid or expired token"}), 401

        profile = db.execute(
            "SELECT * FROM profile WHERE user_id = ?",
            user_id
        )
        if len(profile) == 0:
            return jsonify({"error": "Profile not found"}), 404
        print("Fetched profile:", profile[0])
        return jsonify(profile[0]), 200

    except Exception as e:
        print("ERROR:", str(e))
        return jsonify({"error": str(e)}), 500


# ---------------- ADD MEDICINE (PROTECTED) ----------------
@app.route("/api/add_medicines", methods=["POST"])
def add_medicine():
    try:
        print("Add medicine endpoint hit")

        auth = request.headers.get("Authorization")
        token = auth.split(" ")[1]
        print("Token received:", token)

        user_id = decode_token(token)
        print("Decoded user_id:", user_id)

        data = request.get_json()
        print("Received data:", data)

        start_date = date.today()
        end_date = start_date + timedelta(days=int(data["duration"]))
        print("Calculated start_date:", start_date)
        print("Calculated end_date:", end_date)
        times = data["times"]
        if isinstance(times, list):
            times = json.dumps(times)
        print("Processed times:", times)
        db.execute(
            """INSERT INTO medicines
            (user_id, name, duration, times, type, description,
             startDate, endDate, completed, ignored)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0, 0)""",
            user_id,
            data["name"],
            data["duration"],
            times,
            data["type"],
            data["description"],
            start_date.isoformat(),
            end_date.isoformat()
        )
        print("Medicine added successfully to the database")
        return jsonify({"success": True}), 200

    except Exception as e:
        print("ERROR:", str(e))   # 🔥 THIS WILL SHOW REAL ISSUE
        return jsonify({"error": str(e)}), 500


# ------------------ GET MEDICINES (PROTECTED) ----------------
@app.route("/api/active_medicines", methods=["GET"])
def get_medicines():
    try:
        auth = request.headers.get("Authorization")
        print("Authorization header:", auth)
        token = auth.split(" ")[1]
        user_id = decode_token(token)
        if user_id is None:
            return jsonify({"error": "Invalid or expired token"}), 401

        medicines = db.execute(
            "SELECT * FROM medicines WHERE user_id = ? AND completed = 0",
            user_id
        )
        print("Fetched medicines:", medicines)
        return jsonify(medicines), 200

    except Exception as e:
        print("ERROR:", str(e))
        return jsonify({"error": str(e)}), 500

# ------------------ GET MEDICINES (PROTECTED) ----------------
@app.route("/api/completed_medicines", methods=["GET"])
def completed_medicines():
    try:
        auth = request.headers.get("Authorization")
        token = auth.split(" ")[1]
        user_id = decode_token(token)
        if user_id is None:
            return jsonify({"error": "Invalid or expired token"}), 401

        medicines = db.execute(
            "SELECT * FROM medicines WHERE user_id = ? AND completed = 1",
            user_id
        )

        return jsonify(medicines), 200

    except Exception as e:
        print("ERROR:", str(e))
        return jsonify({"error": str(e)}), 500

@app.route("/api/predict_medicine", methods=["POST"])
def predict_medicine():
    try:
        print("Predict medicine endpoint hit")
        data = request.get_json()
        print("Received data for prediction:", data)
        s1 = data["symptom1"]
        s2 = data["symptom2"]
        s3= data["symptom3"]
        print(s1,s2,s3)
        diease,description, precautions, medication, diet, workout = predict(s1, s2,s3)
        print("Predicted disease:", diease)
        print("des",type(description),"----",description)
        print("pre",type(precautions),"----",clean_numpy_list(precautions))
        print("med",type(medication),"----",fix_list(medication))
        print("diet",type(diet),"----",fix_list(diet))
       

        response = {
            "disease": str(diease),
            "description": str(description),
            "precautions": clean_numpy_list(precautions),
            "medication": fix_list(medication),
            "diet": fix_list(diet),
            
        }

        # 🔥 THIS LINE FIXES EVERYTHING
        return jsonify(response), 200

    except Exception as e:
        print("ERROR:", e)   # 👈 THIS WILL SHOW REAL ISSUE
        return jsonify({
            "error": str(e)
        }), 500





# ------ get Remainder of Medicines (PROTECTED) ----------------
@app.route("/api/getRemainder", methods=["GET"])
def get_remainder():
    try:
        auth = request.headers.get("Authorization")
        token = auth.split(" ")[1]
        print("Token received:", token)
        user_id = decode_token(token)
        print("Decoded user_id:", user_id)

        if user_id is None:
            return jsonify({"error": "Invalid or expired token"}), 401

        medicines = db.execute(
            '''
               SELECT *
               FROM medicines
               WHERE user_id = ? AND CURRENT_DATE BETWEEN startDate AND endDate;
            ''',
            user_id
        )
        print("Fetched medicines for remainder:", medicines)
        return jsonify(medicines), 200

    except Exception as e:
        print("ERROR:", str(e))
        return jsonify({"error": str(e)}), 500
    


# ---- update medicine as completed (PROTECTED) ----------------
@app.route("/api/updateStatus", methods=["POST"])
def update_medicine():
    try:
        auth = request.headers.get("Authorization")
        token = auth.split(" ")[1]
        user_id = decode_token(token)
        if user_id is None:
            return jsonify({"error": "Invalid or expired token"}), 401

        data = request.get_json()
        medicine_id = data["id"]
        ignored=db.execute(
            "select ignored from medicines where id = ? and user_id = ?",
            medicine_id, user_id
        )
        print("Ignored count:", ignored)
        db.execute(
            "UPDATE medicines SET   ignored = ? WHERE id = ? AND user_id = ?",
            ignored[0]['ignored']+1, medicine_id, user_id
        )

        

        return jsonify({"message": "Medicine updated successfully"}), 200

    except Exception as e:
        print("ERROR:", str(e))
        return jsonify({"error": str(e)}), 500

# ---------------- RUN ----------------
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=3000, debug=True)


