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

Release tags follow the LemMinX version: `rev: vX.Y.Z` runs LemMinX X.Y.Z from the image `ghcr.io/lalten/lemminx-pre-commit-hook:X.Y.Z`, so `pre-commit autoupdate` also updates the formatter. Later releases with the same LemMinX version are tagged `vX.Y.Z.1`, `vX.Y.Z.2`, and so on.

[`build.yaml`](.github/workflows/build.yaml) builds the image for amd64 and arm64 and tests it with [`test/test.sh`](test/test.sh) on pull requests and daily. Dependabot pull requests (base images, Python dependencies, actions) merge themselves once that passes. On `main`, daily and right after each Dependabot merge, it also pins the latest LemMinX release (version and jar SHA-256 in the [`Dockerfile`](Dockerfile)). If the image changed since the last release, it pushes the image and commits and tags the release.

To build and test locally, run [`make.sh`](make.sh).

### One-time setup

The `main` ruleset requires pull requests, and `GITHUB_TOKEN` can't bypass it, so the release job commits and tags as a GitHub App:

1. Create a GitHub App with *Contents* read & write permission and install it on this repository.
2. Add its client ID and a private key as the Actions secrets `APP_CLIENT_ID` and `APP_PRIVATE_KEY`.
3. Add the App to the bypass list of the `main` ruleset.
