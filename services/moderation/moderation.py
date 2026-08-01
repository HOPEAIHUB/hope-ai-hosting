"""
HOPE AI Moderation Service
==========================
AI-Powered Content-Moderation Middleware for the HOPE AI Hosting platform.

Thimothism Human-AI Doctrine — LOLY Mandate: Love Others Like You
All moderation decisions prioritize human well-being over capital accumulation.
The LOLY mandate is the primary code-gate for all algorithmic decisions.

Author: Thimothy Abraham (T-DRIVEN)
Clean Genuine Technologies (CGT)
"""

import os
import re
import logging
from datetime import datetime
from typing import Optional

from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel

# ============================================================
# Configuration
# ============================================================
MODEL_NAME = os.getenv(
    "MODEL_NAME",
    "cardiffnlp/twitter-roberta-base-sentiment"
)
LOG_LEVEL = os.getenv("LOG_LEVEL", "info")
GPU_DEVICE = int(os.getenv("GPU_DEVICE", "0"))
LOLY_MANDATE = os.getenv("LOLY_MANDATE", "true").lower() == "true"

# Prohibited content categories under LOLY mandate
PROHIBITED_KEYWORDS = {
    "hate": ["hate", "kill", "murder", "violence", "attack"],
    "self_harm": ["suicide", "self-harm", "self harm", "hurt myself"],
    "harassment": ["threat", "stalk", "abuse", "intimidate"],
    "exploitation": ["exploit", "traffick", "coerce"]
}

# Negative sentiment threshold for blocking
NEGATIVE_SENTIMENT_THRESHOLD = 0.85

# ============================================================
# Logging Setup
# ============================================================
logging.basicConfig(
    level=getattr(logging, LOG_LEVEL.upper()),
    format="%(asctime)s [HOPE-AI] %(levelname)s: %(message)s"
)
logger = logging.getLogger("hope-ai-moderation")

# ============================================================
# FastAPI Application
# ============================================================
app = FastAPI(
    title="HOPE AI Moderation",
    description="AI-Powered Content Moderation — Thimothism Human-AI Doctrine",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type", "X-HOPE-Domain"],
)

# ============================================================
# Model Loading (lazy — loaded on first request)
# ============================================================
moderator = None

def get_moderator():
    """Lazy-load the sentiment model to avoid startup crashes."""
    global moderator
    if moderator is None:
        logger.info(f"Loading model: {MODEL_NAME} on GPU:{GPU_DEVICE}")
        try:
            from transformers import pipeline
            moderator = pipeline(
                "text-classification",
                model=MODEL_NAME,
                device=GPU_DEVICE if GPU_DEVICE >= 0 else -1
            )
            logger.info("Model loaded successfully")
        except ImportError:
            logger.warning("Transformers not installed — running in rule-based mode")
            moderator = False
        except Exception as e:
            logger.error(f"Failed to load model: {e} — falling back to rule-based mode")
            moderator = False
    return moderator


# ============================================================
# LOLY Mandate Enforcement
# ============================================================
def enforce_loly(text: str, sentiment_result: Optional[dict] = None) -> dict:
    """
    The LOLY (Love Others Like You) mandate is the primary code-gate.
    All content must pass this check before being allowed.

    Returns: {allowed: bool, reason: str, loly_compliant: bool}
    """
    text_lower = text.lower()

    # Check prohibited keywords
    for category, keywords in PROHIBITED_KEYWORDS.items():
        for kw in keywords:
            if kw in text_lower:
                return {
                    "allowed": False,
                    "reason": f"prohibited: {category}",
                    "category": category,
                    "loly_compliant": False,
                    "matched_keyword": kw
                }

    # Check sentiment if model is available
    if sentiment_result:
        label = sentiment_result.get("label", "").upper()
        score = sentiment_result.get("score", 0)
        if label == "NEGATIVE" and score > NEGATIVE_SENTIMENT_THRESHOLD:
            return {
                "allowed": False,
                "reason": f"negative sentiment (score: {score:.2f})",
                "category": "sentiment",
                "loly_compliant": False,
                "confidence": score
            }

    # Content passes LOLY mandate
    return {
        "allowed": True,
        "reason": "loly_compliant",
        "loly_compliant": True
    }


# ============================================================
# API Endpoints
# ============================================================
class ModerationRequest(BaseModel):
    text: str
    domain: Optional[str] = "gag"
    user_id: Optional[str] = None


class ModerationResponse(BaseModel):
    allowed: bool
    reason: str
    loly_compliant: bool
    confidence: Optional[float] = None
    timestamp: str
    model: str


@app.get("/health")
async def health():
    """Health check endpoint."""
    return {
        "status": "healthy",
        "model": MODEL_NAME,
        "loly_mandate": LOLY_MANDATE,
        "gpu": GPU_DEVICE >= 0,
        "timestamp": datetime.utcnow().isoformat()
    }


@app.post("/moderate", response_model=ModerationResponse)
async def moderate(req: ModerationRequest):
    """
    Moderate content using AI sentiment analysis + LOLY mandate rules.
    All decisions are auditable under the Thimothism Doctrine.
    """
    if not req.text or not req.text.strip():
        raise HTTPException(status_code=400, detail="Empty payload")

    text = req.text.strip()

    # Run model inference
    model = get_moderator()
    sentiment_result = None
    confidence = None

    if model:
        try:
            result = model(text)[0]
            sentiment_result = result
            confidence = result.get("score", 0)
            logger.info(f"Sentiment: {result['label']} ({result['score']:.3f}) — domain={req.domain}")
        except Exception as e:
            logger.error(f"Model inference failed: {e}")
            sentiment_result = None

    # Enforce LOLY mandate
    decision = enforce_loly(text, sentiment_result)
    decision["timestamp"] = datetime.utcnow().isoformat()
    decision["model"] = MODEL_NAME
    if confidence is not None:
        decision["confidence"] = confidence

    logger.info(
        f"Moderation: {'BLOCKED' if not decision['allowed'] else 'ALLOWED'} "
        f"— reason={decision['reason']} — domain={req.domain}"
    )

    return ModerationResponse(**decision)


@app.get("/")
async def root():
    """Root endpoint with platform info."""
    return {
        "service": "HOPE AI Moderation",
        "doctrine": "Thimothism Human-AI Doctrine",
        "mandate": "Love Others Like You (LOLY)",
        "author": "Thimothy Abraham (T-DRIVEN)",
        "version": "1.0.0",
        "endpoints": ["/moderate", "/health", "/docs"],
        "loly_active": LOLY_MANDATE
    }


@app.middleware("http")
async def add_hope_headers(request: Request, call_next):
    """Add HOPE AI headers to all responses."""
    response = await call_next(request)
    response.headers["X-HOPE-AI"] = "active"
    response.headers["X-LOLY-Mandate"] = "enforced"
    response.headers["X-CGT"] = "Clean Genuine Technologies"
    response.headers["X-Platform"] = "Thimothism Universal Kingdom"
    return response
