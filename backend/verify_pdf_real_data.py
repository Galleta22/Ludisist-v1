from app.database.session import SessionLocal
from app.models import AuditLog
from datetime import datetime, timedelta
from sqlalchemy import desc
from fpdf import FPDF
import sys
import os

# Mock the PDF class locally to test logic
class PDF(FPDF):
    def header(self):
        self.set_font('Arial', 'B', 15)
        self.cell(0, 10, 'Reporte de Auditoria - Ludisist', 0, 1, 'C')
        self.set_font('Arial', '', 10)
        self.cell(0, 10, f'Generado el: {datetime.now().strftime("%d/%m/%Y %H:%M")}', 0, 1, 'C')
        self.ln(10)

    def footer(self):
        self.set_y(-15)
        self.set_font('Arial', 'I', 8)
        self.cell(0, 10, f'Pagina {self.page_no()}', 0, 0, 'C')

def clean_text(text):
    if not text: return ""
    return str(text).encode('latin-1', 'ignore').decode('latin-1')

def test_generate_pdf():
    db = SessionLocal()
    days = 30
    start_date = datetime.now() - timedelta(days=days)
    
    print("Fetching logs...")
    logs = db.query(AuditLog).filter(
        AuditLog.timestamp >= start_date
    ).order_by(desc(AuditLog.timestamp)).all()
    print(f"Found {len(logs)} logs.")
    
    print("Generating PDF...")
    try:
        pdf = PDF()
        pdf.add_page()
        pdf.set_font("Arial", size=12)
        
        pdf.set_font("Arial", "B", 14)
        pdf.cell(0, 10, f"Resumen de Actividad", 0, 1)
        pdf.cell(0, 10, clean_text("Prueba con acentos: áéíóú ñ"), 0, 1)
        
        # Detailed Logs Section
        pdf.ln(10)
        pdf.set_font("Arial", "B", 14)
        pdf.cell(0, 10, clean_text("Detalle de Registros"), 0, 1)
        pdf.ln(5)

        # Table Rows
        pdf.set_font("Arial", "", 9)
        for log in logs:
            date_str = log.timestamp.strftime("%d/%m %H:%M")
            # Mimic the loop in audit.py
            pdf.cell(40, 8, clean_text(date_str), 1)
            pdf.cell(30, 8, clean_text(str(log.username)[:15]), 1)
            pdf.cell(30, 8, clean_text(log.action), 1)
            pdf.cell(30, 8, clean_text(log.entity_type), 1)
            pdf.cell(60, 8, clean_text((log.entity_name or "")[:25]), 1, 1)
            pdf.ln()

        output = pdf.output(dest='S').encode('latin-1', 'replace')
        print(f"SUCCESS: PDF generated in memory, size {len(output)} bytes")
        
    except Exception as e:
        print(f"FAILED: {e}")
        import traceback
        traceback.print_exc()
    finally:
        db.close()

if __name__ == "__main__":
    test_generate_pdf()
