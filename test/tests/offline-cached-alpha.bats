#!/usr/bin/env bats

load shared-functions
load '../../node_modules/bats-support/load'
load '../../node_modules/bats-assert/load'

function setup() {
  unset_n_env
  setup_tmp_prefix
  mkdir -p "${N_PREFIX}/n/versions/node/27.0.0"
  mkdir -p "${N_PREFIX}/n/versions/node/27.0.0-alpha.0.1.1"
  mkdir -p "${N_PREFIX}/n/versions/node/27.0.0-alpha.0.11.0"
}

function teardown() {
  rm -rf "${TMP_PREFIX_DIR}"
}

@test "n --offline which resolves the newest cached alpha for a partial label" {
  run n --quiet --offline which 27.0.0-alpha
  assert_success
  assert_output "${N_PREFIX}/n/versions/node/27.0.0-alpha.0.11.0/bin/node"
}

@test "n --offline which matches complete components of a partial alpha label" {
  run n --quiet --offline which v27.0.0-alpha.0.1
  assert_success
  assert_output "${N_PREFIX}/n/versions/node/27.0.0-alpha.0.1.1/bin/node"
}
