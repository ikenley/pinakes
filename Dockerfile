FROM public.ecr.aws/lambda/python:3.14

# TODO convert to uv
# uv export --no-dev --no-emit-project --frozen -o requirements.txt
# uv pip install -r requirements.txt --target build/ \
#   --python-platform x86_64-manylinux2014 --python-version 3.13 \
#   --only-binary :all:
# cp -r src/my_service build/

COPY requirements.txt ${LAMBDA_TASK_ROOT}/
RUN pip install --no-cache-dir -r ${LAMBDA_TASK_ROOT}/requirements.txt

COPY *.py ${LAMBDA_TASK_ROOT}/

CMD ["handler.lambda_handler"]
