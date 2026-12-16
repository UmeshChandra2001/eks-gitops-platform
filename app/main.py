import math
import time
from fastapi import FastAPI, Response
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST

app = FastAPI(title="EKS GitOps Microservice", version="1.0.0")

REQUEST_COUNT = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status"],
)
REQUEST_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency in seconds",
    ["endpoint"],
)


@app.get("/")
def root():
    start = time.time()
    REQUEST_COUNT.labels(method="GET", endpoint="/", status="200").inc()
    REQUEST_LATENCY.labels(endpoint="/").observe(time.time() - start)
    return {"service": "eks-microservice", "status": "running"}


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/api/compute")
def compute(iterations: int = 250000):
    start = time.time()
    result = sum(math.sqrt(i) for i in range(1, iterations))
    elapsed = round(time.time() - start, 4)
    REQUEST_COUNT.labels(method="GET", endpoint="/api/compute", status="200").inc()
    REQUEST_LATENCY.labels(endpoint="/api/compute").observe(elapsed)
    return {"iterations": iterations, "elapsed_seconds": elapsed, "checksum": round(result, 2)}


@app.get("/metrics")
def metrics():
    return Response(content=generate_latest(), media_type=CONTENT_TYPE_LATEST)
