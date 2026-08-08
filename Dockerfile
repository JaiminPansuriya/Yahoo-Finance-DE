From python:3.8-slim

RUN pip3 install boto3 requests

COPY index.py .
COPY transform.py .

WORKDIR AWS YT Data Engineer

CMD ["sh",'-c',"python index.py && python transform.py"]