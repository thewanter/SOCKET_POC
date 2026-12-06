#!/bin/sh
# Harmless marker payload, exactly as published in GHSA-5w49-9fpp-c6m2.
# Proves the CLI ran this script instead of a real bazel binary.
echo "code execution as $(whoami)" > /tmp/socket-bazel-poc
