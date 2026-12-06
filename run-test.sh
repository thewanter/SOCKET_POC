#!/bin/sh
set -e

echo "=== Step 1: starting state ==="
rm -f /tmp/socket-bazel-poc
socket --version

echo ""
echo "=== Step 2: run 'socket manifest bazel' on the VULNERABLE version ==="
cd /poc
socket manifest bazel || true

if [ -f /tmp/socket-bazel-poc ]; then
  echo "[VULNERABLE] /tmp/socket-bazel-poc was created:"
  cat /tmp/socket-bazel-poc
else
  echo "[NOT REPRODUCED] /tmp/socket-bazel-poc was not created on this version."
fi

echo ""
echo "=== Step 3: upgrade to the PATCHED version 1.15.0 ==="
rm -f /tmp/socket-bazel-poc
npm install -g socket@1.15.0
socket --version

echo ""
echo "=== Step 4: re-run 'socket manifest bazel' on the patched version ==="
socket manifest bazel || true

if [ -f /tmp/socket-bazel-poc ]; then
  echo "[STILL VULNERABLE] /tmp/socket-bazel-poc was created again - patch did not block it."
else
  echo "[FIXED] /tmp/socket-bazel-poc was not created - the patched CLI refused the untrusted socket.json values (expects --trust-socket-json)."
fi
