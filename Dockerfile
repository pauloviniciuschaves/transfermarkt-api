# syntax=docker/dockerfile:1
FROM python:3.12.15-slim-trixie AS base

ENV PYTHONUNBUFFERED=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=0 \
    PATH="/app/.venv/bin:$PATH"

WORKDIR /app

# uv is used only in this stage, so it is not part of the final image
FROM base AS builder
COPY --from=ghcr.io/astral-sh/uv:0.12.23 /uv /bin/uv
COPY pyproject.toml uv.lock README.md LICENSE ./
COPY transfermarkt_api ./transfermarkt_api
RUN uv sync --frozen --no-dev --extra server --no-editable --no-cache

FROM base
COPY --from=builder /app/.venv ./.venv
COPY app ./app
COPY transfermarkt_api ./transfermarkt_api
COPY README.md LICENSE ./

RUN useradd --create-home appuser
USER appuser

EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--no-access-log"]
