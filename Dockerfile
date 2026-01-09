# Use Python 3.11 (Stable) to avoid compatibility issues with pytest/trio seen in 3.14
FROM python:3.11-slim

# Set the working directory
WORKDIR /app

# Install system tools required for development and patching
# git is explicitly required to apply the solution patch
RUN apt-get update && \
    apt-get install -y git && \
    rm -rf /var/lib/apt/lists/*

# Copy dependency definitions ONLY (No source code allowed per rules)
COPY requirements.txt .

# Install dependencies
# We explicitly install 'trio' and 'fastapi[all,test]' to ensure the
# test suite has all necessary drivers (SQLAlchemy, Peewee, etc.)
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt && \
    pip install --no-cache-dir "fastapi[all,test]" trio email-validator sqlalchemy peewee

# Default command matches the test runner usage
CMD ["/bin/bash"]