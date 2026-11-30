# Build context is the repository root:  docker compose build
FROM python:3.11-slim

# libgomp1: OpenMP runtime needed by LightGBM and XGBoost
RUN apt-get update && apt-get install -y --no-install-recommends libgomp1 && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 AGRIOPTIMA_ROOT=/app MPLBACKEND=Agg
WORKDIR /app

COPY ml/requirements.txt ml/constraints.txt ./ml/
COPY backend/requirements.txt ./backend/
# The cache mount keeps downloaded wheels between builds, so a dropped connection does not start over.
RUN --mount=type=cache,target=/root/.cache/pip \
  pip install --timeout 120 --retries 10 -c ml/constraints.txt -r ml/requirements.txt -r backend/requirements.txt

COPY ml/pyproject.toml ./ml/
COPY ml/agrioptima_ml ./ml/agrioptima_ml
RUN pip install --no-cache-dir --no-deps -e ./ml

COPY backend ./backend
# data/ and ml/artifacts/ are mounted by docker-compose

RUN useradd --create-home --uid 1000 agri && mkdir -p /app/data /app/ml/artifacts && chown -R agri /app
USER agri

WORKDIR /app/backend
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --start-period=40s \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/api/v1/health')"
CMD ["sh", "-c", "alembic upgrade head && python -m app.db.seed && uvicorn app.main:app --host 0.0.0.0 --port 8000"]
