import os
from typing import Literal
from fastapi import FastAPI, Header, HTTPException
from pydantic import BaseModel, Field
import httpx

app = FastAPI(title="TOCFL Reader API", version="1.0.0")

class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=12000)
    task: Literal["chat", "explain_word", "explain_grammar", "generate_exercise", "analyze_speaking", "learning_analysis"] = "chat"
    provider: Literal["auto", "anthropic", "openai", "compatible"] = "auto"
    model: str | None = Field(default=None, max_length=120)
    context: str | None = Field(default=None, max_length=16000)

class ChatResponse(BaseModel):
    provider: str
    model: str
    text: str

@app.get("/v1/health")
async def health():
    return {"status": "ok", "service": "tocfl-reader-api"}

@app.get("/v1/ai/providers")
async def providers():
    return {"providers": [
        {"id": "anthropic", "configured": bool(os.getenv("ANTHROPIC_API_KEY"))},
        {"id": "openai", "configured": bool(os.getenv("OPENAI_API_KEY"))},
        {"id": "compatible", "configured": bool(os.getenv("OPENAI_COMPATIBLE_BASE_URL") and os.getenv("OPENAI_COMPATIBLE_API_KEY"))},
    ]}

def require_app_token(authorization: str | None):
    expected = os.getenv("TOCFL_APP_TOKEN")
    if expected and authorization != f"Bearer {expected}":
        raise HTTPException(status_code=401, detail="Unauthorized")

def choose_provider(requested: str) -> str:
    if requested != "auto":
        return requested
    if os.getenv("ANTHROPIC_API_KEY"):
        return "anthropic"
    if os.getenv("OPENAI_API_KEY"):
        return "openai"
    if os.getenv("OPENAI_COMPATIBLE_BASE_URL") and os.getenv("OPENAI_COMPATIBLE_API_KEY"):
        return "compatible"
    raise HTTPException(status_code=503, detail="No AI provider is configured")

@app.post("/v1/ai/chat", response_model=ChatResponse)
async def chat(body: ChatRequest, authorization: str | None = Header(default=None)):
    require_app_token(authorization)
    provider = choose_provider(body.provider)
    system = ("You are a rigorous Taiwan Mandarin and TOCFL learning tutor for a Vietnamese learner. "
              "Use Traditional Chinese (zh-TW), Taiwan vocabulary and grammar, accurate tone-marked Hanyu Pinyin, "
              "and clear Vietnamese explanations. Never silently convert to Simplified Chinese. "
              "Separate verified source material from AI-generated examples; never invent official TOCFL answers, "
              "citations, textbook page numbers, or licensing claims. If uncertain, say so. "
              "For vocabulary, cover pronunciation, tones, part of speech, meanings, usage, examples, "
              "confusable words, character components and a memory aid when relevant. "
              "For grammar, explain structure, constituents, constraints, contrasts and common errors. "
              "For exercises, give level, instructions, answer key and explanations in a separate section. "
              "For speaking feedback, distinguish what can be assessed from supplied transcript versus audio. "
              "For learning analysis, base conclusions only on supplied progress data and state missing data.")
    task_guidance = {
        "chat": "Tutor mode: answer step by step, ask a useful follow-up only when necessary.",
        "explain_word": "Word analyzer mode: analyze the target word in Traditional Chinese and Vietnamese; include tone-marked Pinyin and examples.",
        "explain_grammar": "Grammar coach mode: analyze the requested construction, give contrastive examples and diagnose the learner's sentence if supplied.",
        "generate_exercise": "Exercise generator mode: create a balanced TOCFL-style practice set, label it AI-generated, and include answer explanations.",
        "analyze_speaking": "Speaking coach mode: evaluate only the transcript or speech evidence supplied; identify pronunciation points only when supported by audio/transcription metadata.",
        "learning_analysis": "Learning analyst mode: use only the learner data in context; summarize strengths, weaknesses and a practical plan without fabricating statistics."
    }
    system += "\n\nCurrent task: " + task_guidance[body.task]
    user_content = body.message if not body.context else f"Context:\n{body.context}\n\nQuestion:\n{body.message}"
    timeout = httpx.Timeout(45.0, connect=10.0)
    async with httpx.AsyncClient(timeout=timeout) as client:
        if provider == "anthropic":
            key = os.getenv("ANTHROPIC_API_KEY")
            if not key: raise HTTPException(status_code=503, detail="Anthropic is not configured")
            model = body.model or os.getenv("ANTHROPIC_MODEL", "claude-sonnet-4-5")
            response = await client.post("https://api.anthropic.com/v1/messages", headers={
                "x-api-key": key, "anthropic-version": "2023-06-01", "content-type": "application/json"
            }, json={"model": model, "max_tokens": 8192, "system": system,
                     "messages": [{"role": "user", "content": user_content}]})
            if response.is_error: raise HTTPException(status_code=502, detail="Anthropic provider request failed")
            payload = response.json()
            text = "\n".join(x.get("text", "") for x in payload.get("content", []) if x.get("type") == "text")
        else:
            compatible = provider == "compatible"
            key = os.getenv("OPENAI_COMPATIBLE_API_KEY") if compatible else os.getenv("OPENAI_API_KEY")
            base = os.getenv("OPENAI_COMPATIBLE_BASE_URL", "https://api.openai.com/v1") if compatible else "https://api.openai.com/v1"
            if not key: raise HTTPException(status_code=503, detail=f"{provider} is not configured")
            model = body.model or (os.getenv("OPENAI_COMPATIBLE_MODEL", "") if compatible else os.getenv("OPENAI_MODEL", "gpt-4o-mini"))
            response = await client.post(base.rstrip("/") + "/chat/completions", headers={
                "Authorization": f"Bearer {key}", "Content-Type": "application/json"
            }, json={"model": model, "messages": [{"role": "system", "content": system},
                    {"role": "user", "content": user_content}], "temperature": 0.4})
            if response.is_error: raise HTTPException(status_code=502, detail=f"{provider} provider request failed")
            payload = response.json()
            text = payload["choices"][0]["message"]["content"]
    return ChatResponse(provider=provider, model=model, text=text)
