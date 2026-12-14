FROM python:3.12-slim

# fontconfig: fc-list/fc-scan for font discovery
# poppler-utils: PDF rendering for pdf2image
# fonts-dejavu-core: the default label font (DejaVu Serif)
RUN apt-get update \
    && apt-get install -y --no-install-recommends fontconfig fonts-dejavu-core poppler-utils \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt gunicorn

COPY . .

# Optional config: mount a file at /app/instance/application.py
# or use BROTHER_QL_WEB_* environment variables.
RUN mkdir -p /app/instance

EXPOSE 8013

CMD ["gunicorn", "--bind", "0.0.0.0:8013", "--workers", "2", "--access-logfile", "-", "wsgi:app"]
