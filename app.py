from flask import Flask, jsonify, request
from flask_cors import CORS 
import mysql.connector

app = Flask(__name__)
CORS(app) 

# دالة لإنشاء الاتصال بقاعدة البيانات
def get_db_connection():
    return mysql.connector.connect(
        host="localhost",
        user="root",          
        password="123456",    
        database="compliance_db"
    )

# دالة حساب المخاطر
def calculate_risk_score(answers, cursor):
    total_actual_risk = 0
    max_possible_risk = 0

    for answer in answers:
        q_id = answer['question_id']
        is_compliant = answer['is_compliant']

        cursor.execute("SELECT RiskWeight FROM Questions WHERE QuestionID = %s", (q_id,))
        result = cursor.fetchone()
        
        if result:
            weight = result['RiskWeight']
            max_possible_risk += weight
            if not is_compliant:
                total_actual_risk += weight

    if max_possible_risk == 0:
        return 0.0, "غير محدد"

    risk_percentage = (total_actual_risk / max_possible_risk) * 100
    risk_percentage = round(risk_percentage, 2)

    if risk_percentage == 0:
        risk_level = "ممتثل كلياً (آمن)"
    elif risk_percentage <= 25:
        risk_level = "مخاطرة منخفضة (Low Risk)"
    elif risk_percentage <= 60:
        risk_level = "مخاطرة متوسطة (Medium Risk)"
    elif risk_percentage <= 80:
        risk_level = "مخاطرة عالية (High Risk)"
    else:
        risk_level = "مخاطرة حرجة (Critical Risk)"

    return risk_percentage, risk_level

# مسار جلب الأسئلة
@app.route('/api/questions', methods=['GET'])
def get_questions():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True) 
    
    cursor.execute("""
        SELECT q.QuestionID, q.QuestionText, q.RiskWeight, c.CategoryName 
        FROM Questions q
        JOIN Categories c ON q.CategoryID = c.CategoryID
    """)
    
    questions = cursor.fetchall()
    cursor.close()
    conn.close()
    
    return jsonify(questions)

# مسار حفظ التقييم وإرجاع النتيجة
@app.route('/api/assessments', methods=['POST'])
def submit_assessment():
    data = request.json
    org_id = data.get('org_id', 1)
    conducted_by = data.get('user_id', 1)
    answers = data.get('answers')
    
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True) 
    
    try:
        final_score, risk_level = calculate_risk_score(answers, cursor)
        
        cursor.execute(
            "INSERT INTO Assessments (OrgID, ConductedBy, TotalRiskScore) VALUES (%s, %s, %s)",
            (org_id, conducted_by, final_score)
        )
        assessment_id = cursor.lastrowid
        
        for answer in answers:
            cursor.execute(
                """INSERT INTO Assessment_Answers 
                   (AssessmentID, QuestionID, IsCompliant, EngineerNotes) 
                   VALUES (%s, %s, %s, %s)""",
                (assessment_id, answer['question_id'], answer['is_compliant'], answer['notes'])
            )
            
        conn.commit()
        return jsonify({
            "message": "تم حفظ التقييم بنجاح وتحليل النتائج!", 
            "assessment_id": assessment_id,
            "risk_score": f"{final_score}%",
            "risk_level": risk_level
        }), 201
        
    except Exception as e:
        conn.rollback() 
        return jsonify({"error": str(e)}), 500
        
    finally:
        cursor.close()
        conn.close()

if __name__ == '__main__':
    app.run(debug=True, port=5000)