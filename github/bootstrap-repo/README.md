# bootstrap-repo

Applies the standard setup of the `szpaczyna` repositories to a GitHub repository: settings, security features, labels, CodeQL, the `protect-main` ruleset, and the Continuous Integration, Release Please and Renovate files.

## Install

```sh
./install.sh            # links ~/bin/bootstrap-repo to this checkout
./install.sh /usr/local/bin
```

The link points to this directory, so `git pull` updates the installed command. Requires `gh` (authenticated), `jq`, `git` with SSH access to GitHub, and bash 4 or newer.

## Usage

```sh
bootstrap-repo szpaczyna/new-exporter --lang go --docker            # dry run
bootstrap-repo szpaczyna/new-exporter --lang go --docker --apply
bootstrap-repo szpaczyna/new-app --lang python --python-version 3.15 --apply
bootstrap-repo szpaczyna/empty-repo --lang none --allow-initial-commit --apply
```

Without `--apply` the script reads the repository, renders the files, and prints every change it would make. Run `bootstrap-repo --help` for all options.

## What it changes

| Area | Result |
| --- | --- |
| Settings | Issues on, squash and rebase merge only, squash title from the PR title, branch deletion after merge, update-branch button, sign-off for web commits, read-only `GITHUB_TOKEN` that may open PRs (Release Please needs it) |
| Security | Secret scanning with push protection, Dependabot alerts and security updates, private vulnerability reporting |
| Labels | `major`, `minor`, `patch`, `dependencies` (override colors with `--label-color patch=5fd089`) |
| Funding | `.github/FUNDING.yml` with `buy_me_a_coffee: shpaq`, the Sponsor button, and a Buy Me a Coffee badge under the first `#` heading of `README.md` (`--buy-me-a-coffee USER` or `--no-funding`) |
| CodeQL | Default setup with the detected languages and the default query suite |
| Ruleset `protect-main` | No deletion, no force push, signed commits, PRs merged by squash or rebase, admin bypass; CodeQL and code quality gates when the first CodeQL run succeeds |
| Files | `.github/workflows/continuous-integration.yml`, `.github/workflows/release.yml`, `release-please-config.json`, `.release-please-manifest.json`, `renovate.json`, `.gitignore`, `.github/FUNDING.yml`; with `--docker` also `.github/workflows/docker-build.yml` |

Order matters. The script enables CodeQL and waits for its first run before it opens the bootstrap PR, so the PR gets a CodeQL analysis. The ruleset comes last, so an initial commit on an empty repository is not blocked.

Existing files are kept, and the summary lists them. The badge goes into an existing `README.md` that has no `buymeacoffee.com` link yet, with its line endings kept; a repository without a README gets one with a title and the badge. An existing `protect-main` ruleset keeps the rules this script does not manage. A rerun is safe.

Private repositories on the GitHub Free plan have no secret scanning, private vulnerability reporting, CodeQL, or rulesets. The script reports these as warnings and applies the rest.

An empty repository needs `--allow-initial-commit`: the files then go straight to the default branch, because a PR needs a base commit.

## Templates

| `--lang` | Test job | `.gitignore` |
| --- | --- | --- |
| `go` | `go mod tidy` drift check, `gofmt`, `go vet`, `go test -race`, `go build` | GitHub Go template and `.DS_Store` |
| `python` | installs `requirements.txt`, `requirements-dev.txt` or `pyproject.toml`, then `pytest` | caches, `.venv/`, build output, `.env`, `.DS_Store` |
| `none` | no test job | `.DS_Store` |

Every template has a lint job with yamllint for every YAML file in the repository except `vendor/`, plus hadolint with `--docker`. Release Please starts at `--initial-version` (default `0.1.0`). The release workflow runs Release Please on push to `main`, then calls the CI workflow when a release is created. With `--docker` it then pushes `IMAGE:vX.Y.Z` (the release tag) and `IMAGE:latest` to Docker Hub and GHCR and sets the `build-by`, `org.opencontainers.image.version` and `org.opencontainers.image.source` labels.

## Not covered

- The Mend Renovate app has no API for adding a repository. The summary links to the installation page.
- `AGENTS.md` needs content specific to the repository. The summary reminds you to write one.
- With `--docker`, the `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` secrets. The summary prints the `gh secret set` commands.
