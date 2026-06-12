from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(
    title="FinSphere AI API",
    description="Backend microservice for FinSphere ML and NLP operations",
    version="1.0.0"
)

# Configure CORS for local development (Phone to PC connection)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # In production, restrict this to specific domains/IPs
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"status": "online", "message": "FinSphere AI Engine is running"}

# Future route inclusions will go here:
# app.include_router(recommendations.router, prefix="/api/v1/recommend")
# app.include_router(chatbot.router, prefix="/api/v1/chat")