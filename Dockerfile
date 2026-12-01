# Production-ready Dockerfile for CoreRetail POS
FROM python:3.12-slim-bookworm

# Prevent Python from writing bytecode and enable unbuffered output
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Upgrade pip and install dependencies
COPY requirements.txt /app/
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy application source code
COPY . /app/

# Ensure necessary runtime directories exist and entrypoint is executable
RUN chmod +x /app/entrypoint.sh && \
    mkdir -p /app/staticfiles /app/media /app/data

# Expose HTTP port
EXPOSE 8000

# Set entrypoint script
ENTRYPOINT ["/app/entrypoint.sh"]

# Default command: Gunicorn WSGI server with 3 worker processes
CMD ["gunicorn", "inti_project.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3", "--timeout", "120", "--access-logfile", "-", "--error-logfile", "-"]
