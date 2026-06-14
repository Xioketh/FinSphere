import json
import os
import random
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

# Load intents into memory
with open(os.path.join(BASE_DIR, 'intents.json'), 'r') as f:
    intents_data = json.load(f)

# Flatten patterns for the vectorizer
patterns = []
tags = []
for intent in intents_data['intents']:
    for pattern in intent['patterns']:
        patterns.append(pattern)
        tags.append(intent['tag'])

vectorizer = TfidfVectorizer(stop_words='english')
X = vectorizer.fit_transform(patterns)

def get_chat_response(user_message: str) -> str:
    # Vectorize user message
    user_vec = vectorizer.transform([user_message])
    
    # Calculate similarity against all predefined patterns
    similarities = cosine_similarity(user_vec, X)
    best_match_idx = similarities.argmax()
    best_score = similarities[0][best_match_idx]
    
    # If confidence is too low, return a default response
    if best_score < 0.2:
        return "I'm sorry, I don't quite understand that. Try asking me about Fixed Deposits or Budgeting."
        
    matched_tag = tags[best_match_idx]
    
    # Fetch the response array for the matched tag
    for intent in intents_data['intents']:
        if intent['tag'] == matched_tag:
            return random.choice(intent['responses'])