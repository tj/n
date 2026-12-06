#!/usr/bin/env bats

load shared-functions
load '../../node_modules/bats-support/load'
load '../../node_modules/bats-assert/load'


function setup() {
  unset_n_env
}


# Test that files get installed to expected locations
# https://github.com/tj/n/issues/246

@test "install: contents" {
  readonly TARGET_VERSION="18.16.1"
  setup_tmp_prefix

  [ ! -d "${N_PREFIX}/n/versions" ]
  [ ! -d "${N_PREFIX}/bin" ]
  [ ! -d "${N_PREFIX}/include" ]
  [ ! -d "${N_PREFIX}/lib" ]
  [ ! -d "${N_PREFIX}/shared" ]

  n ${TARGET_VERSION}

  # Cached version
  [ -d "${N_PREFIX}/n/versions/node/${TARGET_VERSION}" ]
  # node and npm
  [ -f "${N_PREFIX}/bin/node" ]
  [ -f "${N_PREFIX}/bin/npm" ]
  # Installed something into each of other key folders
  [ -d "${N_PREFIX}/include/node" ]
  [ -d "${N_PREFIX}/lib/node_modules" ]
  [ -d "${N_PREFIX}/share/doc/node" ]
  # Did not install files from top level of tarball
  [ ! -f "${N_PREFIX}/README.md" ]

  output="$(node --version)"
  assert_equal "${output}" "v${TARGET_VERSION}"

  rm -rf "${TMP_PREFIX_DIR}"
}

@test "install: a failed node copy preserves the installed executable" {
  local target_version="20.1.0"
  export N_PREFIX="$BATS_TEST_TMPDIR/prefix"
  local cached_dir="$N_PREFIX/n/versions/node/$target_version"
  export N_TEST_CACHED_NODE="$cached_dir/bin/node"
  export N_TEST_REAL_CP="$(command -v cp)"
  mkdir -p "$N_PREFIX/bin" "$BATS_TEST_TMPDIR/stand-ins"
  mkdir -p "$cached_dir"/{bin,lib,include,share/man}
  printf '#!/bin/sh\necho previous-node\n' > "$N_PREFIX/bin/node"
  printf '#!/bin/sh\necho cached-node\n' > "$N_TEST_CACHED_NODE"
  chmod +x "$N_PREFIX/bin/node" "$N_TEST_CACHED_NODE"
  cat > "$BATS_TEST_TMPDIR/stand-ins/cp" <<'EOF'
#!/bin/sh
if [ "$1" = "-f" ] && [ "$2" = "$N_TEST_CACHED_NODE" ]; then
  exit 43
fi
exec "$N_TEST_REAL_CP" "$@"
EOF
  chmod +x "$BATS_TEST_TMPDIR/stand-ins/cp"
  export PATH="$BATS_TEST_TMPDIR/stand-ins:$N_PREFIX/bin:$PATH"

  run n --offline "$target_version"
  assert_failure
  assert_output --partial "failed to install node"
  assert_equal "$("$N_PREFIX/bin/node" --version)" "previous-node"
}

@test "install: cache prefix" {
  readonly N_CACHE_PREFIX="$(mktemp -d)"
  readonly TARGET_VERSION="18.16.1"
  setup_tmp_prefix
  export N_CACHE_PREFIX

  [ ! -d "${N_CACHE_PREFIX}/n/versions/node/${TARGET_VERSION}" ]
  [ ! -d "${N_PREFIX}/n/versions/node/${TARGET_VERSION}" ]

  n ${TARGET_VERSION}

  # Cached version
  [ -d "${N_CACHE_PREFIX}/n/versions/node/${TARGET_VERSION}" ]
  [ ! -d "${N_PREFIX}/n/versions/node/${TARGET_VERSION}" ]

  rm -rf "${TMP_PREFIX_DIR}" "${N_CACHE_PREFIX}"
}
