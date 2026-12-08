# SFTPGo for the SFTP upload drop: the official image with the binary rebuilt by build.sh (see there for why).
# Build in this folder: docker build --platform linux/amd64 -t x2-sftpgo:2.7.6-x2.2 .
FROM golang:1.26-alpine3.22 AS build
RUN apk add --no-cache git patch build-base
COPY build.sh pipeat-release-consumed.patch sftpgo-x2.patch /patch/
RUN mkdir /work && sh /patch/build.sh /work /sftpgo

FROM drakkan/sftpgo:v2.7.6-alpine@sha256:484f430b2115ec8e015644b1a5e54a5f5b8568f883cb5146e9043885f691d8f7
COPY --from=build /sftpgo /usr/local/bin/sftpgo
COPY --from=build /patch /usr/share/x2-sftpgo-source
