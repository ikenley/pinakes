# Build from the repository root: docker build --platform linux/amd64 .

FROM ghcr.io/astral-sh/uv:0.13.12 AS uv

# Keep the Python version in sync with .python-version and pyproject.toml
FROM public.ecr.aws/lambda/python:3.15 AS builder

COPY --from=uv /uv /bin/uv

# Use the base image's Python; fail rather than download a different one
ENV UV_PYTHON_DOWNLOADS=never

WORKDIR /build

# Install locked production dependencies. The source is copied later, so this
# layer is only rebuilt when the dependencies change.
COPY pyproject.toml uv.lock ./
RUN uv export --frozen --no-dev --no-emit-project -o requirements.txt && \
    uv pip install --no-cache --compile-bytecode --target /build/deps -r requirements.txt

FROM public.ecr.aws/lambda/python:3.15

COPY --from=builder /build/deps ${LAMBDA_TASK_ROOT}/
COPY src/pinakes ${LAMBDA_TASK_ROOT}/pinakes

CMD ["pinakes.handler.handler"]
