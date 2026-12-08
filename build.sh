#!/bin/sh
# Builds X2's modified SFTPGo v2.7.6. SFTPGo is AGPL-3.0: this file and the two patches are the source of the
# modification, offered to users at the address in SFTP_SOURCE_URL. Used by the Dockerfile and by the tests.
#
#   pipeat-release-consumed.patch  stock SFTPGo keeps a local copy of the whole file while it uploads to S3; this
#                                  frees what has already gone to S3
#   sftpgo-x2.patch                upload slots per server and per organization, one quota across an account's
#                                  parallel uploads, the source offer in the login banner, 30 s to sign in
#
#   sh build.sh <empty work dir> <output binary>
set -eu
here=$(cd "$(dirname "$0")" && pwd)
work=$1
out=$2
commit=62ae9ba3957e9ed52b44a4f885e805e2d7b35972

git clone -q --depth 1 -b v2.7.6 https://github.com/drakkan/sftpgo.git "$work/sftpgo"
cd "$work/sftpgo"
test "$(git rev-parse HEAD)" = "$commit" || { echo "unexpected SFTPGo commit" >&2; exit 1; }
git apply "$here/sftpgo-x2.patch"
mod=$(GOFLAGS=-mod=readonly go mod download -json github.com/eikenb/pipeat | sed -n 's/.*"Dir": "\(.*\)",/\1/p')
cp -r "$mod" "$work/pipeat"
chmod -R u+w "$work/pipeat"
patch -d "$work/pipeat" -p1 < "$here/pipeat-release-consumed.patch"
go mod edit -replace "github.com/eikenb/pipeat=$work/pipeat"
v=github.com/drakkan/sftpgo/v2/internal/version
CGO_ENABLED=1 go build -trimpath -tags nogcs,noazblob,nomysql,nopgsql,nobolt,disable_swagger \
  -ldflags "-s -w -X $v.commit=62ae9ba-x2-modified -X $v.date=2026-12-08" -o "$out" .
