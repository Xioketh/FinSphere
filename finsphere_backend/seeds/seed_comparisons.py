import firebase_admin
from firebase_admin import credentials
from firebase_admin import firestore

# 1. Initialize the Firebase Admin SDK using your service account key
cred = credentials.Certificate("serviceAccountKey.json")
firebase_admin.initialize_app(cred)

# 2. Get a reference to the Firestore client
db = firestore.client()

# 3. Define your sample dataset matching the exact structure required
dataset = [
    {
        "id": "fd_boc",
        "institution": "Bank of Ceylon",
        "category": "fixed_deposit",
        "product_name": "12-Month Super FD",
        "rate": 11.5,
        "min_amount": 100000,
        "tenure_months": 12
    },
    {
        "id": "sav_sampath",
        "institution": "Sampath Bank",
        "category": "savings",
        "product_name": "Sampath Hit Saver",
        "rate": 4.5,
        "min_amount": 1000,
        "tenure_months": 0
    },
    {
        "id": "loan_combank",
        "institution": "Commercial Bank",
        "category": "loan",
        "product_name": "Any Purpose Personal Loan",
        "rate": 15.0,
        "min_amount": 500000,
        "tenure_months": 60
    },
    {
        "id": "fd_nsb",
        "institution": "National Savings Bank",
        "category": "fixed_deposit",
        "product_name": "Senior Citizen Special FD",
        "rate": 15.0,
        "min_amount": 50000,
        "tenure_months": 12
    }
]

def seed_database():
    print("Starting Firestore database seeding...")
    collection_ref = db.collection("comparisons")
    
    # 4. Loop through the dataset and write documents with explicit IDs
    for doc_data in dataset:
        # Extract the 'id' to use as the Document ID, remove it from the body fields
        doc_id = doc_data.pop("id")
        
        # Set the data on the specific document ID
        collection_ref.document(doc_id).set(doc_data)
        print(f"Successfully added Document ID: {doc_id}")
        
    print("Database seeding complete!")

if __name__ == "__main__":
    try:
        seed_database()
    except Exception as e:
        print(f"An error occurred while seeding: {e}")