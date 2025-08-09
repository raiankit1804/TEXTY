# Use official Python image
FROM python:3.12-slim

# Install system dependencies (Tesseract OCR + fonts + PDF libs)
RUN apt-get update && \
    apt-get install -y tesseract-ocr libtesseract-dev libleptonica-dev libgl1-mesa-glx && \
    rm -rf /var/lib/apt/lists/*

# Create app directory
WORKDIR /app

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY . .

# Expose Render's default port variable
EXPOSE 10000

# Set env variables for Flask
ENV FLASK_APP=app.py
ENV FLASK_RUN_HOST=0.0.0.0
ENV FLASK_RUN_PORT=10000

# Command to run your app
CMD ["python", "app.py"]
