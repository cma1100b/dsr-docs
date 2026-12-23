FROM texlive/texlive:latest

RUN apt-get update \
 && apt-get install -y --no-install-recommends make plantuml graphviz \
 && rm -rf /var/lib/apt/lists/*

ENV DOCKER=0

WORKDIR /work
