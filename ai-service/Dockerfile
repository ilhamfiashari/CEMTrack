FROM python:3.12-slim
ENV OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 PYTHONUNBUFFERED=1
# Naikkan zlib1g ke versi perbaikan (CVE-2026-76844/85091); base image belum memuatnya.
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends --only-upgrade zlib1g \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /srv/ai-service
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app ./app
COPY models ./models
RUN useradd -r -u 10001 aiuser
USER aiuser
EXPOSE 8100
# Bind 0.0.0.0 hanya di dalam jaringan Docker internal; port TIDAK dipublikasikan ke host.
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8100", "--workers", "1"]
