# Changelog

- 2026-09-26 **1.0.2**
    - The image is published for amd64 and arm64 under one tag, built and published automatically on every change and every week
    - Documentation links the Ubuntu counterpart mwaeckerlin/ubuntu-very-base

- 2026-07-17 **1.0.1**
    - Documentation now states the image's role explicitly: build-only, never for production — the run time base for Node.JS applications is now correctly referenced (the previous text pointed to the build image instead)
    - The reason why the image stays root is documented: build stages must be able to install packages; production stages inherit the unprivileged user from the runtime base
    - Image build no longer emits warnings (modernized instruction format)
