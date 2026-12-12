# TOCFL Reader API Gateway

FastAPI gateway for provider-independent AI calls. GitHub Actions builds the iOS IPA; this backend must be deployed to an always-on HTTPS host separately.

## Local run

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Health check: `GET /v1/health`. Interactive API docs: `/docs`.

## Secrets

Configure `TOCFL_APP_TOKEN` and provider keys as hosting-environment secrets. Do not commit `.env`, API keys, or the app token. For production, enable HTTPS, request rate limits, usage budgets, and structured redacted logs at the hosting layer.

## Provider selection

`POST /v1/ai/chat` accepts `provider=auto|anthropic|openai|compatible`. `auto` selects the first configured provider. Provider credentials stay server-side. Requests require `Authorization: Bearer <TOCFL_APP_TOKEN>` when `TOCFL_APP_TOKEN` is configured.

The iOS Build 14 client currently implements health-check and settings only; AI chat UI and authenticated token provisioning are planned for the next feature build. Do not enable production chat until the app's secure authentication flow is implemented.
