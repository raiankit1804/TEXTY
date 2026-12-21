# TEXTY

A small Flask web app that pulls everything out of a PDF: the text, the tables and the images, page by page.

I built it because copying content out of PDFs is painful, especially scanned ones where you can't even select the text.

## What it does

- Upload a PDF and get back the content of every page
- Reads normal text with **pdfplumber**
- Detects tables and turns them into clean HTML tables
- Pulls out embedded images with **PyMuPDF**
- If a page is scanned (no text layer), it falls back to **OCR with Tesseract**

## Tech

Python, Flask, pdfplumber, PyMuPDF, pytesseract, Pillow, Docker

## Run it locally

```bash
pip install -r requirements.txt
python app.py
```

Then open http://localhost:8000.

You'll need Tesseract installed for the OCR part (`sudo apt install tesseract-ocr` on Linux, or `brew install tesseract` on Mac).

Or with Docker:

```bash
docker build -t texty .
docker run -p 8000:8000 texty
```

## API

`POST /extract` with a PDF in the `file` field. It returns JSON with one object per page: `page_num`, `text`, `tables` (HTML) and `images` (base64).

---
Made by [Ankit Rai](https://github.com/raiankit1804) · [raiankit9621@gmail.com](mailto:raiankit9621@gmail.com)
