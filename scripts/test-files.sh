#!/usr/bin/env bash
set -euo pipefail

if (($# == 0)); then
  mapfile -d '' -t files < <(git diff --name-only -z --diff-filter=ACMR HEAD -- '*_tests.blood'
    git ls-files -z --others --exclude-standard -- '*_tests.blood')
  set -- "${files[@]}"
fi
if (($# == 0)); then
  echo 'No edited tests. Name a test file, e.g. mise run test:files app/native/keys_tests.blood' >&2
  exit 1
fi
for file; do
  if [[ ! -f $file || $file != *_tests.blood ]]; then
    echo "Expected a test file, got $file" >&2
    exit 1
  fi
done
exec env -u DISPLAY -u WAYLAND_DISPLAY LIBRARY_PATH="$PWD/app/vendor/lib" blood test "$@"
