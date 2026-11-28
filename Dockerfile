FROM python:3.12-slim

WORKDIR /app
ENV PYTHONUNBUFFERED=1

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY run.py .
COPY server/ server/
COPY web/ web/
COPY samples/ samples/

# Install Stockfish from Debian (reliable, ~17.1). For Stockfish 19, configure
# Render to use a Docker build with the download_stockfish.py approach.
RUN apt-get update -qq \
 && apt-get install -y --no-install-recommends stockfish \
 && mkdir -p engines \
 && cp "$(find /usr -name stockfish -type f | head -n 1)" engines/stockfish \
 && chmod +x engines/stockfish \
 && ls -la engines/ \
 && engines/stockfish uci | head -n 2

# HOST/PORT are consumed by run.py
ENV HOST=0.0.0.0
EXPOSE 10000
CMD ["python", "run.py"]