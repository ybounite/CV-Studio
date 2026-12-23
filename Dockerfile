FROM ghcr.io/typst/typst:0.13.1

WORKDIR /workspace

ENTRYPOINT ["typst"]

CMD ["--version"]