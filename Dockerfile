FROM ghcr.io/typst/typst:v0.13.1
##typst:0.15.1 latest version


WORKDIR /workspace

ENTRYPOINT ["typst"]

CMD ["--version"]