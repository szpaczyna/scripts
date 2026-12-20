#!/usr/bin/env bash
# Link bootstrap-repo into a directory on PATH (default: ~/bin).
set -euo pipefail

src="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)/bootstrap-repo"
bin_dir="${1:-$HOME/bin}"

mkdir -p "$bin_dir"
ln -sfn "$src" "$bin_dir/bootstrap-repo"
echo "Linked $bin_dir/bootstrap-repo -> $src"
case ":$PATH:" in
  *":$bin_dir:"*) ;;
  *) echo "Add $bin_dir to PATH to run bootstrap-repo by name." ;;
esac
