FROM python:3.10-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY import_data.py .
COPY input ./input

CMD ["python", "import_data.py"]
