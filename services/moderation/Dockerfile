# HOPE AI Moderation — Dockerfile
# Multi-stage build for production
# LOLY Mandate: All content moderation prioritizes human well-being

FROM python:3.11-slim as base

LABEL maintainer="Thimothy Abraham (T-DRIVEN)"
LABEL doctrine="Thimothism Human-AI Doctrine"
LABEL mandate="Love Others Like You (LOLY)"
LABEL platform="HOPE AI Hosting"

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Python dependencies first (for better caching)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY moderation.py .

# Expose port
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=10s --retries=3 \
    CMD curl -f http://localhost:80/health || exit 1

# Run with uvicorn
CMD ["uvicorn", "moderation:app", "--host", "0.0.0.0", "--port", "80", "--workers", "2"]
