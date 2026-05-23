# Use official Python runtime as a parent image
FROM python:3.10-slim

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Set work directory
WORKDIR /app

# Install system dependencies (needed for psycopg2)
RUN apt-get update && apt-get install -y \
    gcc \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Install dependencies
COPY requirements.txt .
# Switch to psycopg2-binary for easier docker usage if possible, but keeping original reqs compatibility
RUN pip install --no-cache-dir -r requirements.txt
RUN pip install psycopg2-binary fpdf

# Copy project
COPY . .

# Expose port
EXPOSE 8000

# Command to run (overridden by docker-compose usually, but good default)
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
