FROM python:3.12-slim

WORKDIR /app
ENV PYTHONUNBUFFERED=1

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY run.py .
COPY download_stockfish.py .
COPY server/ server/
COPY web/ web/
COPY samples/ samples/

# engines/: fetch Stockfish 19 at build time (builds have internet).
# Falls back to Debian's stockfish (17.1) if the download fails.
RUN mkdir -p engines data \
 && ( python download_stockfish.py && rm -f download_stockfish.py ) \
 || ( echo "SF19 download failed - using Debian stockfish (17.1)" \
      && rm -f download_stockfish.py \
      && apt-get update -qq \
      && apt-get install -y --no-install-recommends stockfish \
      && cp "$(find /usr -name stockfish -type f | head -n 1)" engines/stockfish \
      && chmod +x engines/stockfish ) \
 && ls -la engines/ \
 && engines/stockfish uci | head -n 2

ENV HOST=0.0.0.0
EXPOSE 10000
CMD ["python", "run.py"]