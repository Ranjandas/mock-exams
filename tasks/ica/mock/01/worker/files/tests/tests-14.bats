#!/usr/bin/env bats
# ICA Mock Exam - Task 26: mTLS with workload selector
# Validates PeerAuthentication with workload selector

NAMESPACE="crimson"


@test "14.1 PeerAuthentication exists in crimson namespace" {
  echo '0.5' >> ./tests/result/all
  kubectl get peerauthentication -n $NAMESPACE -o name | grep -q "peerauthentication"
  result=$?
  if [[ "$result" == "0" ]]; then
    echo '0.5' >> ./tests/result/ok
  fi
  [ "$result" == "0" ]
}

@test "14.2 PeerAuthentication has workload selector for app=space" {
  echo '1' >> ./tests/result/all
  # Check if selector has app=space label
  pa_selector=$(kubectl get peerauthentication -n $NAMESPACE -o jsonpath='{.items[*].spec.selector.matchLabels.app}')
  result=1
  if [[ "$pa_selector" == "space" ]]; then
    echo '1' >> ./tests/result/ok
    result=0
  fi
  [ "$result" == "0" ]
}

@test "14.3 mTLS mode is STRICT" {
  echo '1' >> ./tests/result/all
  pa_mode=$(kubectl get peerauthentication -n $NAMESPACE -o jsonpath='{.items[*].spec.mtls.mode}')
  result=1
  if [[ "$pa_mode" == "STRICT" ]]; then
    echo '1' >> ./tests/result/ok
    result=0
  fi
  [ "$result" == "0" ]
}

