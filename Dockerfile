FROM python:3.12-slim

LABEL maintainer="dev@example.com"

WORKDIR /src

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

COPY ./requirements.txt /src/requirements.txt

RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential libpq-dev curl \
    && pip install --upgrade pip setuptools wheel \
    && pip install --no-cache-dir -r /src/requirements.txt \
    && rm -rf /var/lib/apt/lists/* /root/.cache/pip

COPY . /src/

RUN adduser --system --group appuser \
    && chown -R appuser:appuser /src

COPY --from=public.ecr.aws/awsguru/aws-lambda-adapter@sha256:17cfd08eff1dfea3f6a9a1e9c65fdac80aa4919b6085e746615530f43f57d2f1 /lambda-adapter /opt/extensions/lambda-adapter
ENV PORT=8000 AWS_LWA_PORT=8000 AWS_LWA_READINESS_CHECK_PATH=/health
USER appuser

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl --fail http://localhost:8000/ || exit 1

EXPOSE 8000

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]