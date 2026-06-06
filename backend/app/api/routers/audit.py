from typing import List, Optional
from datetime import datetime, timedelta
from fastapi import APIRouter, Depends, HTTPException, Query
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session
from sqlalchemy import desc, func
from app.api import deps
from app.models import AuditLog, User
from fpdf import FPDF
import io
import traceback
import sys

router = APIRouter()


def log_action(
    db: Session,
    user: Optional[User],
    action: str,
    entity_type: str,
    entity_id: str = None,
    entity_name: str = None,
    details: dict = None,
    ip_address: str = None
):
    """
    Helper function to create an audit log entry.
    Call this after any CREATE, UPDATE, DELETE, or important action.
    """
    log_entry = AuditLog(
        user_id=user.id if user else None,
        username=user.username if user else "Sistema",
        action=action,
        entity_type=entity_type,
        entity_id=str(entity_id) if entity_id else None,
        entity_name=entity_name,
        details=details or {},
        ip_address=ip_address
    )
    db.add(log_entry)
    db.commit()
    return log_entry


@router.get("/", response_model=List[dict])
def list_audit_logs(
    db: Session = Depends(deps.get_db),
    user: User = Depends(deps.require_role("admin")),
    entity_type: Optional[str] = Query(None, description="Filter by entity type (Game, Rule, User, Session)"),
    action: Optional[str] = Query(None, description="Filter by action (CREATE, UPDATE, DELETE)"),
    user_id: Optional[str] = Query(None, description="Filter by user ID"),
    days: int = Query(7, description="Number of days to look back"),
    limit: int = Query(100, description="Maximum number of records to return")
):
    """
    Get audit logs with optional filters.
    Only accessible by admin users.
    """
    query = db.query(AuditLog)
    
    # Apply filters
    if entity_type:
        query = query.filter(AuditLog.entity_type == entity_type)
    if action:
        query = query.filter(AuditLog.action == action)
    if user_id:
        query = query.filter(AuditLog.user_id == user_id)
    
    # Date filter
    start_date = datetime.now() - timedelta(days=days)
    query = query.filter(AuditLog.timestamp >= start_date)
    
    # Order and limit
    logs = query.order_by(desc(AuditLog.timestamp)).limit(limit).all()
    
    return [
        {
            "id": str(log.id),
            "timestamp": log.timestamp.isoformat(),
            "username": log.username,
            "action": log.action,
            "entity_type": log.entity_type,
            "entity_id": log.entity_id,
            "entity_name": log.entity_name,
            "details": log.details,
            "ip_address": log.ip_address
        }
        for log in logs
    ]


@router.get("/summary", response_model=dict)
def get_audit_summary(
    db: Session = Depends(deps.get_db),
    user: User = Depends(deps.require_role("admin")),
    days: int = Query(1, description="Number of days for summary")
):
    """
    Get a summary of actions for reporting.
    Returns counts of actions by type and entity.
    """
    from sqlalchemy import func
    
    start_date = datetime.now() - timedelta(days=days)
    
    # Count by action type
    action_counts = db.query(
        AuditLog.action,
        func.count(AuditLog.id).label("count")
    ).filter(
        AuditLog.timestamp >= start_date
    ).group_by(AuditLog.action).all()
    
    # Count by entity type
    entity_counts = db.query(
        AuditLog.entity_type,
        func.count(AuditLog.id).label("count")
    ).filter(
        AuditLog.timestamp >= start_date
    ).group_by(AuditLog.entity_type).all()
    
    # Recent activity by user
    user_activity = db.query(
        AuditLog.username,
        func.count(AuditLog.id).label("count")
    ).filter(
        AuditLog.timestamp >= start_date
    ).group_by(AuditLog.username).order_by(desc("count")).limit(10).all()
    
    return {
        "period_days": days,
        "start_date": start_date.isoformat(),
        "actions": {action: count for action, count in action_counts},
        "entities": {entity: count for entity, count in entity_counts},
        "top_users": [{"username": u, "count": c} for u, c in user_activity]
    }


@router.get("/export")
def export_audit_logs(
    db: Session = Depends(deps.get_db),
    user: User = Depends(deps.require_role("admin")),
    entity_type: Optional[str] = Query(None),
    action: Optional[str] = Query(None),
    user_id: Optional[str] = Query(None),
    days: int = Query(30)
):
    """
    Export audit logs to CSV format.
    """
    from fastapi.responses import StreamingResponse
    import csv
    import io
    
    # Filter logic (duplicated from list endpoint, could be refactored)
    query = db.query(AuditLog)
    
    if entity_type:
        query = query.filter(AuditLog.entity_type == entity_type)
    if action:
        query = query.filter(AuditLog.action == action)
    if user_id:
        query = query.filter(AuditLog.user_id == user_id)
    
    start_date = datetime.now() - timedelta(days=days)
    query = query.filter(AuditLog.timestamp >= start_date)
    
    # Get all logs for export (no limit)
    logs = query.order_by(desc(AuditLog.timestamp)).all()
    
    # Create CSV stream
    stream = io.StringIO()
    writer = csv.writer(stream)
    
    # Header
    writer.writerow(["Fecha", "Usuario", "Accion", "Entidad", "ID Entidad", "Nombre Entidad", "Detalles"])
    
    def iter_csv():
        yield stream.getvalue()
        stream.seek(0)
        stream.truncate(0)
        
        for log in logs:
            writer.writerow([
                log.timestamp.isoformat(),
                log.username,
                log.action,
                log.entity_type,
                log.entity_id or "",
                log.entity_name or "",
                str(log.details)
            ])
            yield stream.getvalue()
            stream.seek(0)
            stream.truncate(0)
            
    response = StreamingResponse(iter_csv(), media_type="text/csv")
    response.headers["Content-Disposition"] = f"attachment; filename=audit_logs_{datetime.now().strftime('%Y%m%d')}.csv"
    return response


@router.get("/export-pdf")
def export_audit_logs_pdf(
    db: Session = Depends(deps.get_db),
    user: User = Depends(deps.require_role("admin")),
    days: int = Query(30)
):
    """
    Export audit logs to PDF format with summary statistics.
    """
    try:
        from fpdf import FPDF
        import io
        from fastapi.responses import StreamingResponse
        from sqlalchemy import func

        # --- 1. Fetch Data ---
        start_date = datetime.now() - timedelta(days=days)
        
        # Logs for detailed view
        logs = db.query(AuditLog).filter(
            AuditLog.timestamp >= start_date
        ).order_by(desc(AuditLog.timestamp)).all()

        # Statistics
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

        # --- 2. Generate PDF ---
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
        pdf.cell(35, 10, "Fecha", 1, 0, 'C', 1)
        pdf.cell(30, 10, "Usuario", 1, 0, 'C', 1)
        pdf.cell(25, 10, "Accion", 1, 0, 'C', 1)
        pdf.cell(25, 10, "Entidad", 1, 0, 'C', 1)
        pdf.cell(75, 10, "Nombre", 1, 1, 'C', 1)

        # Table Rows
        pdf.set_font("Arial", "", 9)
        for log in logs:
            # Check page break
            if pdf.get_y() > 270:
                pdf.add_page()
                # Reprint header
                pdf.set_fill_color(200, 220, 255)
                pdf.set_font("Arial", "B", 10)
                pdf.cell(35, 10, "Fecha", 1, 0, 'C', 1)
                pdf.cell(30, 10, "Usuario", 1, 0, 'C', 1)
                pdf.cell(25, 10, "Accion", 1, 0, 'C', 1)
                pdf.cell(25, 10, "Entidad", 1, 0, 'C', 1)
                pdf.cell(75, 10, "Nombre", 1, 1, 'C', 1)
                pdf.set_font("Arial", "", 9)

            # Format details
            details_str = ""
            if log.details:
                try:
                    # Generic parsing of simple dict
                    parts = []
                    for k, v in log.details.items():
                        parts.append(f"{k}: {v}")
                    details_str = " | ".join(parts)
                except:
                    details_str = str(log.details)
            
            clean_details = clean_text(details_str)
            
            # Calculate height needed
            # Basic row is 8, plus extra if details exist
            # Using MultiCell for the whole row or just details? 
            # Easiest is: Main Row (8) + MultiCell Details (variable)
            
            date_str = log.timestamp.strftime("%d/%m %H:%M")
            pdf.cell(35, 8, clean_text(date_str), 1)
            pdf.cell(30, 8, clean_text(str(log.username)[:15]), 1)
            pdf.cell(25, 8, clean_text(log.action), 1)
            pdf.cell(25, 8, clean_text(log.entity_type), 1)
            pdf.cell(75, 8, clean_text((log.entity_name or "")[:35]), 1, 1)
            
            if clean_details:
                pdf.set_font("Arial", "I", 8)
                pdf.set_text_color(100, 100, 100)
                # Indent slightly or use full width
                pdf.multi_cell(190, 5, f"   Detalles: {clean_details}", 1, 'L')
                pdf.set_text_color(0, 0, 0)
                pdf.set_font("Arial", "", 9)

        # Output to stream
        pdf_bytes = pdf.output(dest='S')
        if isinstance(pdf_bytes, bytearray):
            pdf_bytes = bytes(pdf_bytes)
        
        return StreamingResponse(
            io.BytesIO(pdf_bytes),
            media_type="application/pdf",
            headers={"Content-Disposition": f"attachment; filename=reporte_ludisist_{datetime.now().strftime('%Y%m%d')}.pdf"}
        )
    except Exception as e:
        import traceback
        error_msg = traceback.format_exc()
        try:
            with open("pdf_error.log", "w") as f:
                f.write(f"Timestamp: {datetime.now()}\n")
                f.write(f"Error: {str(e)}\n")
                f.write(error_msg)
        except:
            pass
            
        print(f"PDF GENERATION ERROR: {e}")
        # Return plain text error for better visibility in browser if possible, or 500
        raise HTTPException(status_code=500, detail=f"Error generando PDF: {str(e)}")
