# Use official Python 3.12 slim base image
FROM python:3.12-slim

# Install system dependencies needed for Tesseract OCR and PDF processing
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        tesseract-ocr \
        libtesseract-dev \
        libleptonica-dev \
        libgl1-mesa-glx && \
    rm -rf /var/lib/apt/lists/*

# Set working directory inside the container
WORKDIR /app

# Copy requirements and install dependencies
# Use correct PyPI names: PyMuPDF, Pillow
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy rest of the application files
COPY . .

# Expose the port your app will run on (Render uses 10000)
EXPOSE 10000

# Environment variables for Flask
ENV FLASK_APP=app.py \
    FLASK_RUN_HOST=0.0.0.0 \
    FLASK_RUN_PORT=10000

# Start the Flask application
CMD ["python", "app.py"]
