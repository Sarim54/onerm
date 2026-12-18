# Stage 1: compile onerm.c in an image that has a C compiler
FROM gcc:14 AS build
WORKDIR /app
COPY onerm.c .
# static puts everything into one file
RUN gcc -static -o onerm onerm.c

# Stage 2: a tiny final image with only the compiled program
FROM scratch
ARG VERSION=1.0
LABEL version="${VERSION}"
COPY --from=build /app/onerm /onerm

USER 65534:65534

ENTRYPOINT ["/onerm"]