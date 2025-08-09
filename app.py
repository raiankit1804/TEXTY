import tempfile
from flask import Flask, request, jsonify, render_template
import pdfplumber
import fitz  # PyMuPDF
import base64
import pytesseract
from PIL import Image

app = Flask(__name__)

def ocr_page_image(page):
    """Perform OCR on a pdfplumber page image to extract text for scanned/image PDFs."""
    pil_image = page.to_image(resolution=300).original
    text = pytesseract.image_to_string(pil_image)
    return text.strip()

def extract_page_tables(page):
    """Extract tables on a page and convert them to simple HTML tables."""
    tables_html = []
    tables = page.extract_tables()
    for tbl in tables:
        # Build HTML table
        html = '<table border="1" cellspacing="0" cellpadding="5" style="border-collapse: collapse; margin-bottom: 1em; width: 100%;">'
        for row in tbl:
            html += '<tr>'
            for cell in row:
                # Use <th> for header row, else <td>
                tag = 'th' if tbl.index(row) == 0 else 'td'
                html += f'<{tag} style="border: 1px solid #ddd; text-align: left;">{cell if cell else ""}</{tag}>'
            html += '</tr>'
        html += '</table>'
        tables_html.append(html)
    return tables_html

def extract_full_page_content(pdf_path):
    """
    Extract text lines, tables as HTML, and images (base64) for each PDF page.
    Uses OCR fallback if text extraction yields insufficient text.
    """
    output = []
    with pdfplumber.open(pdf_path) as pdf:
        doc = fitz.open(pdf_path)

        for page_index, page in enumerate(pdf.pages):
            lines = page.extract_text_lines()
            # Extract raw lines combined with line breaks
            lines_text = "\n".join(line["text"] for line in lines) if lines else ""

            # Try tables extraction as HTML
            tables_html = extract_page_tables(page)

            # Decide if OCR is needed (if low text)
            if not lines_text.strip() and not tables_html:
                # Fallback OCR extraction
                lines_text = ocr_page_image(page)

            images_info = []
            fitz_page = doc.load_page(page_index)
            for img in fitz_page.get_images(full=True):
                xref = img[0]
                base_image = doc.extract_image(xref)
                image_bytes = base_image["image"]
                img_ext = base_image["ext"]
                img_b64 = base64.b64encode(image_bytes).decode("utf-8")
                images_info.append({
                    "image_ext": img_ext,
                    "image_b64": img_b64
                })
            output.append({
                "page_num": page_index + 1,
                "text": lines_text,
                "tables": tables_html,
                "images": images_info
            })
    return output

@app.route("/")
def home():
    return render_template("index.html")

@app.route("/extract", methods=["POST"])
def extract():
    try:
        if "file" not in request.files:
            return jsonify({"error": "No file uploaded"}), 400
        file = request.files["file"]
        if not file.filename.lower().endswith(".pdf"):
            return jsonify({"error": "Invalid file type. Please upload a PDF."}), 400
        with tempfile.NamedTemporaryFile(delete=True) as tmp:
            file.save(tmp.name)
            data = extract_full_page_content(tmp.name)
        return jsonify(data)
    except Exception as e:
        import traceback
        return jsonify({"error": str(e), "trace": traceback.format_exc()}), 500

if __name__ == "__main__":
    app.run(debug=True)
