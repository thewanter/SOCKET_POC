FROM node:20-bookworm

# The advisory's PoC notes this requires Java on PATH (bazel normally needs it).
RUN apt-get update && apt-get install -y --no-install-recommends \
    default-jre-headless \
    && rm -rf /var/lib/apt/lists/*

# Start on the last vulnerable release (range was >= 1.1.97, <= 1.14.1).
# run-test.sh upgrades to the patched 1.15.0 later in the same run.
RUN npm install -g socket@1.14.1

WORKDIR /poc
COPY poc/ /poc/
RUN chmod +x /poc/bazel-wrapper.sh

COPY run-test.sh /run-test.sh
RUN chmod +x /run-test.sh

ENTRYPOINT ["/run-test.sh"]
