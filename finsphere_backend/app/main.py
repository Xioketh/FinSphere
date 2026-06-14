from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.models.schemas import UserProfileRequest, ChatRequest
from app.services.ml_service import get_recommendation
from app.services.nlp_service import get_chat_response

app = FastAPI(title="FinSphere AI API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/api/v1/recommend")
async def recommend_products(request: UserProfileRequest):
    result = get_recommendation(
        request.income_lkr, 
        request.savings_goal, 
        request.risk_preference
    )
    return result

@app.post("/api/v1/chat")
async def chat_assistant(request: ChatRequest):
    response_text = get_chat_response(request.message)
    return {"response": response_text}