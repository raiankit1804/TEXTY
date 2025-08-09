# Use official Python 3 base image
FROM python:3.12-slim

# Install system dependencies: Tesseract OCR and needed libs
RUN apt-get update && \
    apt-get install -y tesseract-ocr libtesseract-dev libleptonica-dev libgl1-mesa-glx && \
    rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy requirements.txt into container and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of the code into container
COPY . .

# Expose the app port
EXPOSE 10000

# Set Flask environment variables
ENV FLASK_APP=app.py
ENV FLASK_RUN_HOST=0.0.0.0
ENV FLASK_RUN_PORT=10000

# Run the Flask app
CMD ["python", "app.py"]
