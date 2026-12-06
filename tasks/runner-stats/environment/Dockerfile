FROM python:3.12-slim
LABEL task="traces-runner-stats"
RUN pip install --no-cache-dir pytest==8.3.3
WORKDIR /app
COPY app/ /app/
CMD ["/bin/bash"]
