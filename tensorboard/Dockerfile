FROM python:3.12-slim

ARG TENSORBOARD_VERSION=
RUN pip install --no-cache-dir "setuptools<80" && \
    pip install --no-cache-dir ${TENSORBOARD_VERSION:+tensorboard==$TENSORBOARD_VERSION}${TENSORBOARD_VERSION:-tensorboard}

EXPOSE 6006

ENTRYPOINT ["tensorboard"]
CMD ["--logdir=/logs", "--host=0.0.0.0", "--port=6006"]
