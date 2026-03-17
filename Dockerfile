# Python 3.7 slim — bullseye has active repos (buster is EOL)
FROM python:3.7-slim-bullseye

# System dependencies needed by torch, Pillow, scipy, sklearn
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    libgl1-mesa-glx \
    wget \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy the cleaned requirements (no torch, no dataclasses)
COPY requirements.txt .

RUN pip install --upgrade "pip==21.3.1"

# Install torch & torchvision first — large wheels, need high timeout
RUN pip install --no-cache-dir --timeout=300 \
    "torch @ https://download.pytorch.org/whl/cpu/torch-1.7.0%2Bcpu-cp37-cp37m-linux_x86_64.whl" \
    "torchvision @ https://download.pytorch.org/whl/cpu/torchvision-0.8.1%2Bcpu-cp37-cp37m-linux_x86_64.whl"

# Install remaining dependencies
RUN pip install --no-cache-dir --timeout=120 -r requirements.txt

# Copy entire repo — config.py with API key is included here
COPY . .

EXPOSE 5000

# Set working directory to where app.py lives
WORKDIR /app/app

# JSON array format required — avoids shell parsing issues
CMD ["/usr/local/bin/gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "--timeout", "120", "app:app"]