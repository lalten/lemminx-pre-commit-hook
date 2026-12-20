# lemminx-pre-commit-hook

A [pre-commit](https://pre-commit.com) hook that uses [pylspclient](https://github.com/yeger00/pylspclient) to ask the [LemMinX][[lemminx](https://github.com/eclipse/lemminx)] XML language server to format your files. This is the same formatter that is used in the [RedHat XML extension for VS Code](https://github.com/redhat-developer/vscode-xml).

## Usage

```yaml
  - repo: https://github.com/lalten/lemminx-pre-commit-hook
    rev: v1.0.0
    hooks:
      - id: lemminx-format
```

## Advanced Configuration

The default formatting options are documented in https://github.com/eclipse/lemminx/blob/main/docs/Configuration.md#formatting

You can pass `args: [--settings, "settings.json"]` to the hook to tune this.

## Automatic updates

Release tags follow the LemMinX version: `rev: vX.Y.Z` runs LemMinX X.Y.Z from the image `ghcr.io/lalten/lemminx-pre-commit-hook:X.Y.Z`, so `pre-commit autoupdate` also updates the formatter.

New LemMinX releases are picked up automatically:

1. [`auto-update.yaml`](.github/workflows/auto-update.yaml) checks daily for a new LemMinX release and opens a pull request that pins its version and jar SHA-256 in the [`Dockerfile`](Dockerfile) and the image tag in [`.pre-commit-hooks.yaml`](.pre-commit-hooks.yaml).
2. [`build.yaml`](.github/workflows/build.yaml) builds the image and tests it ([`test/test.sh`](test/test.sh) runs the image directly, [`test/e2e.sh`](test/e2e.sh) runs the hook through `pre-commit try-repo`). The pull request merges itself when the build passes.
3. [`auto-release.yaml`](.github/workflows/auto-release.yaml) creates release `v<version>`, and `build.yaml` pushes the image for it.

Dependabot keeps the base images, Python dependencies and actions up to date. Its pull requests merge themselves too and ship with the next release.

To build and test locally, run [`make.sh`](make.sh).

### One-time repository setup

- Create a GitHub App with *Contents* and *Pull requests* read & write permissions, install it on this repository, and add its client ID and a private key as the Actions secrets `APP_CLIENT_ID` and `APP_PRIVATE_KEY`. Pull requests and releases created with the default `GITHUB_TOKEN` would not start the build.
- Under *Settings → General*, enable *Allow auto-merge*.
- Protect `main` with a rule that requires the `build` status check. Otherwise auto-merge merges pull requests before they are tested.
