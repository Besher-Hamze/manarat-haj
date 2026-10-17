"""Generate an official Arabic PDF for the RAG knowledge base."""
from pathlib import Path

ROOT = Path(__file__).parent / "knowledge"
text = (ROOT / "hajj-umrah-guide.md").read_text(encoding="utf-8")
text += "\n\n" + (ROOT / "umrah-steps.md").read_text(encoding="utf-8")
out = ROOT / "manarat-official-guide.pdf"

try:
    import fitz  # PyMuPDF
except ImportError:
    import subprocess, sys
    subprocess.check_call([sys.executable, "-m", "pip", "install", "pymupdf"])
    import fitz

font = Path(r"C:\Windows\Fonts\tahoma.ttf")
if not font.exists():
    font = Path("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf")

doc = fitz.open()
page = doc.new_page()
fontname = "GuideFont"
if font.exists():
    page.insert_font(fontname=fontname, fontfile=str(font))
else:
    fontname = "helv"

y = 50
for line in text.splitlines():
    if y > 800:
        page = doc.new_page()
        if font.exists():
            page.insert_font(fontname=fontname, fontfile=str(font))
        y = 50
    page.insert_text((50, y), line, fontname=fontname, fontsize=12)
    y += 16

doc.save(str(out))
doc.close()
print("wrote", out)
