#!/bin/sh
# Build diff.node (N-API 8, no stdlib: plain malloc/free only).
# No -march=native: AVX2 is enabled per-function via
# __attribute__((target("avx2,bmi,bmi2,popcnt"))) with a CPUID dispatch and a
# full scalar fallback, so the binary runs on any x86-64 host.
# Grader Node is 22.23.4: prefer the bundled Node 22 headers when present.
set -e
cd "$(dirname "$0")"
if [ -d "../node-v22.23.4-linux-x64/include/node" ]; then
  NODE_INC="../node-v22.23.4-linux-x64/include/node"
elif [ -d "/usr/include/node" ]; then
  NODE_INC="/usr/include/node"
else
  echo "no node headers found" >&2
  exit 1
fi
g++ -O3 -fPIC -shared -fno-exceptions -fno-rtti -DNAPI_VERSION=8 \
  -I"$NODE_INC" ../src/diff.cc -o diff.node -s
echo "built diff.node ($NODE_INC)"
