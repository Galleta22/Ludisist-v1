from app.database.session import SessionLocal
from app.models import AuditLog
from datetime import datetime, timedelta
from sqlalchemy import desc
from fpdf import FPDF
import sys
import os

def test_full_export_logic():
    print("Starting full logic test...")
    db = SessionLocal()
    days = 30
    
    try:
        # --- 1. Fetch Data (Replicating audit.py EXACTLY) ---
        print("1. Fetching Data...")
        start_date = datetime.now() - timedelta(days=days)
        
        # Logs
        logs = db.query(AuditLog).filter(
            AuditLog.timestamp >= start_date
        ).order_by(desc(AuditLog.timestamp)).all()
        print(f"   -> Found {len(logs)} logs.")

        # Stats
        print("2. Calculating Stats...")
        def get_count(entity, action):
            return db.query(AuditLog).filter(
                AuditLog.timestamp >= start_date,
                AuditLog.entity_type == entity,
                AuditLog.action == action
            ).count()

        stats = {
            "games": {
                "created": get_count("Game", "CREATE"),
                "updated": get_count("Game", "UPDATE"),
                "deleted": get_count("Game", "DELETE")
            },
            "rules": {
                "created": get_count("Rule", "CREATE"),
                "updated": get_count("Rule", "UPDATE"),
                "deleted": get_count("Rule", "DELETE")
            },
            "users": {
                "login": get_count("User", "LOGIN"),
                "failed": get_count("User", "LOGIN_FAILED")
            }
        }
        print(f"   -> Stats calculated: {stats}")

        # --- 2. Generate PDF ---
        print("3. Generating PDF...")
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

        pdf = PDF()
        pdf.add_page()
        pdf.set_font("Arial", size=12)

        # Helper to clean text for Latin-1
        def clean_text(text):
            if not text: return ""
            # Replace common issues or strip
            return str(text).encode('latin-1', 'ignore').decode('latin-1')

        # Summary Section
        pdf.set_font("Arial", "B", 14)
        pdf.cell(0, 10, f"Resumen de Actividad (Ultimos {days} dias)", 0, 1)
        pdf.ln(5)

        # Helper for stats rows
        pdf.set_font("Arial", size=11)
        
        def print_stat_row(label, val1, label2, val2, label3=None, val3=None):
            text = f"  - {label}: {val1}   |   {label2}: {val2}"
            if label3:
                text += f"   |   {label3}: {val3}"
            pdf.cell(0, 7, clean_text(text), 0, 1)

        pdf.set_font("Arial", "B", 11)
        pdf.cell(0, 8, clean_text("Juegos:"), 0, 1)
        pdf.set_font("Arial", "", 11)
        print_stat_row("Creados", stats["games"]["created"], 
                       "Modificados", stats["games"]["updated"], 
                       "Eliminados", stats["games"]["deleted"])

        pdf.ln(3)
        pdf.set_font("Arial", "B", 11)
        pdf.cell(0, 8, clean_text("Reglas:"), 0, 1)
        pdf.set_font("Arial", "", 11)
        print_stat_row("Creadas", stats["rules"]["created"], 
                       "Modificadas", stats["rules"]["updated"], 
                       "Eliminadas", stats["rules"]["deleted"])
        
        pdf.ln(3)
        pdf.set_font("Arial", "B", 11)
        pdf.cell(0, 8, clean_text("Usuarios (Accesos):"), 0, 1)
        pdf.set_font("Arial", "", 11)
        print_stat_row("Logins Exitosos", stats["users"]["login"], 
                       "Logins Fallidos", stats["users"]["failed"])

        # Detailed Logs Section
        pdf.ln(10)
        pdf.set_font("Arial", "B", 14)
        pdf.cell(0, 10, clean_text("Detalle de Registros"), 0, 1)
        pdf.ln(5)

        # Table Header
        pdf.set_fill_color(200, 220, 255)
        pdf.set_font("Arial", "B", 10)
        pdf.cell(40, 10, "Fecha", 1, 0, 'C', 1)
        pdf.cell(30, 10, "Usuario", 1, 0, 'C', 1)
        pdf.cell(30, 10, "Accion", 1, 0, 'C', 1)
        pdf.cell(30, 10, "Entidad", 1, 0, 'C', 1)
        pdf.cell(60, 10, "Nombre", 1, 1, 'C', 1)

        # Table Rows
        pdf.set_font("Arial", "", 9)
        for log in logs:
            if pdf.get_y() > 270:
                pdf.add_page()
                pdf.set_fill_color(200, 220, 255)
                pdf.set_font("Arial", "B", 10)
                pdf.cell(40, 10, "Fecha", 1, 0, 'C', 1)
                pdf.cell(30, 10, "Usuario", 1, 0, 'C', 1)
                pdf.cell(30, 10, "Accion", 1, 0, 'C', 1)
                pdf.cell(30, 10, "Entidad", 1, 0, 'C', 1)
                pdf.cell(60, 10, "Nombre", 1, 1, 'C', 1)
                pdf.set_font("Arial", "", 9)

            date_str = log.timestamp.strftime("%d/%m %H:%M")
            pdf.cell(40, 8, clean_text(date_str), 1)
            pdf.cell(30, 8, clean_text(str(log.username)[:15]), 1)
            pdf.cell(30, 8, clean_text(log.action), 1)
            pdf.cell(30, 8, clean_text(log.entity_type), 1)
            pdf.cell(60, 8, clean_text((log.entity_name or "")[:25]), 1, 1)

        # Output to stream
        print("4. Outputting PDF...")
        pdf_content = pdf.output(dest='S').encode('latin-1', 'replace')
        print(f"SUCCESS: PDF Generated. Size: {len(pdf_content)}")

    except Exception as e:
        print(f"FAILED: {e}")
        import traceback
        traceback.print_exc()
    finally:
        db.close()

if __name__ == "__main__":
    test_full_export_logic()
