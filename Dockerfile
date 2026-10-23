FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY recursos/notas/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY recursos/notas/app.py .
COPY recursos/notas/templates/ templates/

RUN useradd --create-home --uid 10001 --shell /usr/sbin/nologin notas
USER notas

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request, sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/salud', timeout=4).status == 200 else 1)"

CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "app:app"]
