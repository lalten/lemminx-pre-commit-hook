# lemminx-pre-commit-hook

A [pre-commit](https://pre-commit.com) hook that uses [pylspclient](https://github.com/yeger00/pylspclient) to ask the [LemMinX](https://github.com/eclipse-lemminx/lemminx) XML language server to format your files. This is the same formatter that is used in the [Red Hat XML extension for VS Code](https://github.com/redhat-developer/vscode-xml).

It runs the native LemMinX binaries that Red Hat builds for that extension, so it needs neither Java nor Docker. They exist for Linux (x86_64 and aarch64, glibc 2.34 or newer: Debian 12, Ubuntu 22.04, RHEL 9 and later, not Alpine), macOS (Intel and Apple silicon) and Windows (x64, and Arm through emulation).

## Usage

```yaml
  - repo: https://github.com/lalten/lemminx-pre-commit-hook
    rev: v0.40.1
    hooks:
      - id: lemminx-format
```

## Advanced Configuration

The default formatting options are documented in https://github.com/eclipse-lemminx/lemminx/blob/main/docs/Configuration.md#formatting

You can pass `args: [--settings, "settings.json"]` to the hook to tune this.

## Automatic updates

Release tags follow the LemMinX version: `rev: vX.Y.Z` runs LemMinX X.Y.Z, so `pre-commit autoupdate` also updates the formatter. Later releases with the same LemMinX version are tagged `vX.Y.Z.1`, `vX.Y.Z.2`, and so on.

[`build.yaml`](.github/workflows/build.yaml) tests the hook on every platform above with [`test/test.sh`](test/test.sh) and [`test/e2e.sh`](test/e2e.sh) on pull requests and daily. Dependabot pull requests (Python dependencies, actions) merge themselves once that passes. On `main`, daily and right after each Dependabot merge, it also pins the binaries of the latest vscode-xml release (URLs and SHA-256s in [`setup.cfg`](setup.cfg), written by [`pin-lemminx.py`](.github/pin-lemminx.py)). If the hook changed since the last release, it commits, tags and publishes a release.

To test locally, `pip install . pre-commit` into a virtualenv, then run `test/test.sh lemminx-format` and `test/e2e.sh`.
