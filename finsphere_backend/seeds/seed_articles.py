import os
import firebase_admin
from firebase_admin import credentials
from firebase_admin import firestore

# 1. Get the absolute path to the service account key in the same folder
cred = credentials.Certificate("serviceAccountKey.json")
firebase_admin.initialize_app(cred)


db = firestore.client()

# 3. Your sample dataset of financial articles
dataset = [
    {
        "title": "The 50/30/20 Budgeting Rule",
        "category": "Budgeting",
        "read_time": 3,
        "content": "The 50/30/20 rule is a straightforward way to manage your money. You allocate 50% of your after-tax income to needs (rent, groceries, utilities), 30% to wants (hobbies, dining out), and 20% to savings or paying off debt. This structure ensures you cover essentials while still enjoying life and building a financial cushion."
    },
    {
        "title": "Understanding Compound Interest",
        "category": "Investing",
        "read_time": 4,
        "content": "Compound interest is the interest on savings calculated on both the initial principal and the accumulated interest from previous periods. Think of it as 'interest on interest.' It is the reason why starting to save or invest early in life makes a massive difference over time, as your money begins to work for you."
    },
    {
        "title": "Emergency Funds: Why You Need One",
        "category": "Savings",
        "read_time": 2,
        "content": "An emergency fund is a bank account with money set aside to pay for large, unexpected expenses, such as an unforeseen medical bill, home repair, or sudden job loss. Financial experts generally recommend keeping three to six months' worth of living expenses in a highly liquid account, like a high-yield savings account."
    }
]

def seed_articles():
    print("Starting Firestore database seeding for Education Articles...")
    collection_ref = db.collection("education_articles")
    
    # 4. Loop through the dataset and write documents with AUTO-GENERATED IDs
    for doc_data in dataset:
        # The .add() method automatically generates a unique Firestore Document ID
        update_time, doc_ref = collection_ref.add(doc_data)
        print(f"Successfully added: '{doc_data['title']}' (Auto-ID: {doc_ref.id})")
        
    print("Article seeding complete!")

if __name__ == "__main__":
    try:
        seed_articles()
    except Exception as e:
        print(f"An error occurred while seeding: {e}")