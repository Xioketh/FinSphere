from pydantic import BaseModel

class UserProfileRequest(BaseModel):
    income_lkr: float
    savings_goal: str
    risk_preference: str

class ChatRequest(BaseModel):
    message: str