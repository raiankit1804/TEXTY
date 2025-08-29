# Use official Python 3.12 slim base image
FROM python:3.12-slim

# Install system dependencies needed for Tesseract OCR and PDF processing
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        tesseract-ocr \
        libtesseract-dev \
        libleptonica-dev \
        libgl1 \
        pkg-config \
        build-essential && \
    rm -rf /var/lib/apt/lists/*

# Set working directory inside the container
WORKDIR /app

# Copy requirements and install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the application files
COPY . .

# Expose the port Railway will map automatically
EXPOSE 8080

# Railway provides PORT env var, so we map Flask to it
ENV FLASK_APP=app.py \
    FLASK_RUN_HOST=0.0.0.0

CMD ["sh", "-c", "python app.py --port=${PORT:-8080}"]
