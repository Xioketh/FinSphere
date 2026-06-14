import pandas as pd
import random
import os

def generate_synthetic_data(num_records=1000):
    goals = ['emergency_fund', 'buy_a_car', 'education', 'wealth_building', 'retirement']
    risks = ['low', 'medium', 'high']
    
    data = []
    for _ in range(num_records):
        income = random.randint(20000, 500000)
        goal = random.choice(goals)
        risk = random.choice(risks)
        
        # Simple heuristic to determine target profile classes
        if risk == 'low' or income < 50000:
            target = 'conservative_saver'
        elif risk == 'high' and income > 150000:
            target = 'aggressive_investor'
        elif goal in ['wealth_building', 'retirement'] and risk != 'low':
            target = 'long_term_growth'
        else:
            target = 'balanced_growth'
            
        data.append({
            'income_lkr': income,
            'savings_goal': goal,
            'risk_preference': risk,
            'target_profile': target
        })
        
    df = pd.DataFrame(data)
    
    # Ensure the data directory exists
    os.makedirs('ml_pipeline/data', exist_ok=True)
    df.to_csv('ml_pipeline/data/synthetic_profiles.csv', index=False)
    print(f"Successfully generated {num_records} records.")

if __name__ == "__main__":
    generate_synthetic_data()