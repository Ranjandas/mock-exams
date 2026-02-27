#!/usr/bin/env bats

@test "0 Init" {
  echo ''>./tests/result/all
  echo ''>./tests/result/ok
  [ "$?" -eq 0 ]
}
