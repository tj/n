#!/usr/bin/env bats

load shared-functions
load '../../node_modules/bats-support/load'
load '../../node_modules/bats-assert/load'

function setup() {
  unset_n_env
  setup_tmp_prefix
}

function teardown() {
  rm -rf "${TMP_PREFIX_DIR}"
}

@test "n prune preserves the cache after a failed version probe" {
  local cached="${N_PREFIX}/n/versions/node/20.1.0/bin"
  mkdir -p "$cached" "${N_PREFIX}/bin" "${N_PREFIX}/n/versions/node/18.1.0"
  cat > "${N_PREFIX}/bin/node" <<'SH'
#!/usr/bin/env bash
echo v20.1.0
exit "$NODE_PROBE_STATUS"
SH
  chmod +x "${N_PREFIX}/bin/node"
  cp "${N_PREFIX}/bin/node" "$cached/node"

  export PATH="${N_PREFIX}/bin:$PATH"
  export NODE_PROBE_STATUS=27
  run n prune
  assert_equal "$status" 27
  [ -d "$cached" ]
  [ -d "${N_PREFIX}/n/versions/node/18.1.0" ]

  export NODE_PROBE_STATUS=0
  run n prune
  assert_success
  assert_output "node/18.1.0"
  [ -d "$cached" ]
  [ ! -d "${N_PREFIX}/n/versions/node/18.1.0" ]
}
