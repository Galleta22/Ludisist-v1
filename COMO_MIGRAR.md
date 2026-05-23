# Guia de Migración con Docker (Ludisist)

Mover el sistema usando Docker es **mucho más fácil** porque no necesitas instalar Python, Node.js ni PostgreSQL manualmente en la nueva computadora. Solo necesitas Docker Desktop.

## 1. Preparación en la Computadora Actual

### A. Respaldar la Base de Datos (MÉTODO AUTOMÁTICO RECOMENDADO)

En la carpeta `backend`, he creado un script automático.
1. Abre la terminal en `ludisist/backend`.
2. Ejecuta:
   ```bash
   python backup_db.py
   ```
3. Esto creará el archivo **`ludisist_backup_full.sql`**.

*(Si prefieres el método manual, revisa versiones anteriores de esta guía, pero el script es más seguro).*

### B. Copiar Archivos
Copia la carpeta `ludisist` a tu nueva computadora.
**IMPORTANTE:** Asegúrate de llevarte el archivo **`ludisist_backup_full.sql`** que acabas de crear.

---

## 2. En la Nueva Computadora

### A. Instalar Docker
Descarga e instala **Docker Desktop** desde [docker.com](https://www.docker.com/products/docker-desktop/).

### B. Iniciar el Sistema
1. Abre una terminal en la carpeta `ludisist`.
2. Ejecuta el siguiente comando:
   ```bash
   docker-compose up --build
   ```
   *Esto descargará, configurará y encenderá todo automáticamente.*

### C. Importar tus Datos
1. Copia el archivo de respaldo al contenedor:
   ```bash
   docker cp ludisist_backup_full.sql ludisist_db:/ludisist_backup_full.sql
   ```
2. Ejecuta la restauración:
   ```bash
   docker exec -i ludisist_db psql -U ludisist_user -d ludisist -f /ludisist_backup_full.sql
   ```

## ¡Listo!
- Frontend: [http://localhost:3000](http://localhost:3000)
- Backend API: [http://localhost:8000](http://localhost:8000)
- Base de Datos: Puerto `5432` (Usuario: `ludisist_user`, Pass: `dev123`)

Si necesitas detener todo, presiona `Ctrl + C` o usa `docker-compose down`.
