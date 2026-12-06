# GHSA-5w49-9fpp-c6m2 repro harness (isolated)

Reproduces, in a disposable container only, the `socket manifest bazel`
arbitrary-code-execution issue from GHSA-5w49-9fpp-c6m2 (untrusted `socket.json`
settings), then confirms the 1.15.0 patch blocks it.

## Affected and patched versions

- Affected: `@socketsecurity/cli`, `@socketsecurity/cli-with-sentry`, and `socket`
  (npm), versions `>= 1.1.97` and `<= 1.14.1`.
- Patched: `1.15.0`.
- Not affected: 2.0.0 to 2.1.0, which do not include `socket manifest bazel`.

The advisory identifier was supplied with the advisory text. Confirm the advisory
page on GitHub before citing it publicly.

## Why this is safe

- Runs entirely inside a throwaway Docker container (`--rm`), not on your
  host or any client machine.
- No volumes are mounted, and no secrets or tokens are passed in.
- The `docker build` step downloads packages from the internet (apt and npm).
  The `docker run` step needs no network access to internal or client systems.
- The "exploit" payload (`poc/bazel-wrapper.sh`) only writes one line to
  `/tmp/socket-bazel-poc` inside the container. It is not destructive and does
  not exfiltrate data.
- The container and its filesystem are deleted the moment the run ends.

**Do not replace `poc/bazel-wrapper.sh` with any other payload.** `run-test.sh`
checks for `/tmp/socket-bazel-poc`, so a different payload gives misleading results.

## Layout

```
.
├── Dockerfile
├── README.md
├── run-test.sh
└── poc/
    ├── bazel-wrapper.sh
    ├── MODULE.bazel
    └── socket.json
```

The Dockerfile copies `poc/` into `/poc` in the image, so the files must be inside `poc/`.

## Run it

```sh
docker build -t socket-bazel-poc-test .
docker run --rm socket-bazel-poc-test
```

The image installs Java (required by Bazel) and `socket@1.14.1`. `run-test.sh` then:

1. Runs `socket manifest bazel` on 1.14.1. Expect `[VULNERABLE]` and the marker file contents.
2. Upgrades to `socket@1.15.0` and runs the same command again. Expect `[FIXED]`.

## Cleanup

```sh
docker rmi socket-bazel-poc-test
```

No host files, volumes, or credentials are touched at any point, so there's
nothing else to clean up.

## References

- [SocketDev/socket-cli PR #1683](https://github.com/SocketDev/socket-cli/pull/1683): the fix cited by the advisory.
- See `LAB_GUIDE.md` for the full write-up, definitions, and remediation checklist.
