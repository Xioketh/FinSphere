import pandas as pd
import joblib
import os
from sklearn.tree import DecisionTreeClassifier
from sklearn.preprocessing import LabelEncoder

def train_and_export():
    # 1. Load the data
    df = pd.read_csv('ml_pipeline/data/synthetic_profiles.csv')
    
    # 2. Encode categorical text into numbers
    # We save the encoders so our FastAPI server can use them later to format incoming mobile data
    goal_encoder = LabelEncoder()
    risk_encoder = LabelEncoder()
    
    df['goal_encoded'] = goal_encoder.fit_transform(df['savings_goal'])
    df['risk_encoded'] = risk_encoder.fit_transform(df['risk_preference'])
    
    # 3. Define Features (X) and Target (y)
    X = df[['income_lkr', 'goal_encoded', 'risk_encoded']]
    y = df['target_profile']
    
    # 4. Initialize and train the Decision Tree
    # Setting max_depth prevents the model from overfitting to our synthetic heuristics
    clf = DecisionTreeClassifier(max_depth=5, random_state=42)
    clf.fit(X, y)
    
    # 5. Export the model and encoders
    os.makedirs('ml_pipeline/saved_models', exist_ok=True)
    
    joblib.dump(clf, 'ml_pipeline/saved_models/decision_tree.pkl')
    joblib.dump(goal_encoder, 'ml_pipeline/saved_models/goal_encoder.pkl')
    joblib.dump(risk_encoder, 'ml_pipeline/saved_models/risk_encoder.pkl')
    
    print("Model and encoders successfully trained and saved!")

if __name__ == "__main__":
    train_and_export()