import joblib
import os

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH = os.path.join(BASE_DIR, 'saved_models')

# Load models into memory when the server starts
clf = joblib.load(f'{MODEL_PATH}/decision_tree.pkl')
goal_enc = joblib.load(f'{MODEL_PATH}/goal_encoder.pkl')
risk_enc = joblib.load(f'{MODEL_PATH}/risk_encoder.pkl')

PRODUCT_MAP = {
    'conservative_saver': {
        'savings': 'High-Yield Standard Savings (4% p.a.)',
        'fixed_deposits': '1-Year Standard FD',
        'investments': 'Government Treasury Bills',
        'loans': 'Not recommended currently'
    },
    'balanced_growth': {
        'savings': 'Goal-Based Bonus Savings (6% p.a.)',
        'fixed_deposits': '6-Month Short Term FD',
        'investments': 'Balanced Mutual Funds (50% Equity)',
        'loans': 'Standard Auto/Personal Loan'
    },
    'aggressive_investor': {
        'savings': 'Basic Operating Account',
        'fixed_deposits': 'Not recommended (Low ROI)',
        'investments': 'Direct Stock Market Portfolio & Equity Funds',
        'loans': 'Margin Lending / Investment Loans'
    },
    'long_term_growth': {
        'savings': 'Retirement Savings Account',
        'fixed_deposits': '5-Year Long Term FD',
        'investments': 'Index Funds & Real Estate Trusts',
        'loans': 'Home Mortgage'
    }
}

def get_recommendation(income: float, goal: str, risk: str):
    # Handle unseen labels gracefully
    try:
        g_encoded = goal_enc.transform([goal])[0]
    except ValueError:
        g_encoded = goal_enc.transform(['emergency_fund'])[0] 
        
    try:
        r_encoded = risk_enc.transform([risk])[0]
    except ValueError:
        r_encoded = risk_enc.transform(['medium'])[0]

    prediction = clf.predict([[income, g_encoded, r_encoded]])[0]
    
    return {
        "profile_type": prediction.replace('_', ' ').title(),
        "recommendations": PRODUCT_MAP.get(prediction, PRODUCT_MAP['conservative_saver'])
    }