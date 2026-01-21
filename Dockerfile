# STAGE 1: Builder
FROM python:3.11-slim AS builder

WORKDIR /app

# Install build dependencies
COPY requirements.txt .
RUN pip install --user --no-cache-dir -r requirements.txt

# STAGE 2: Runner (The final image)
FROM python:3.11-slim-bookworm

WORKDIR /app

# Create a non-root user for GRC/Security compliance
RUN groupadd -r appuser && useradd -r -g appuser appuser

# Copy only the installed packages from the builder stage
COPY --from=builder /root/.local /home/appuser/.local
COPY app.py .

# Update PATH to include the local pip installs
ENV PATH=/home/appuser/.local/bin:$PATH

# Switch to non-root user
USER appuser

EXPOSE 5000
CMD ["python", "app.py"]
