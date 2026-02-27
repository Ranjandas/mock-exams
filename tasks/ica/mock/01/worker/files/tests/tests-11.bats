#!/usr/bin/env bats
# ICA Mock Exam - Task 19: Manual Sidecar Injection
# Validates manual sidecar injection using istioctl kube-inject

NAMESPACE="indigo"



@test "11.1 Pod sleep-indigo exists in indigo namespace" {
  echo '0.5' >> ./tests/result/all
  kubectl get pod sleep-indigo -n $NAMESPACE > /dev/null 2>&1
  result=$?
  if [[ "$result" == "0" ]]; then
    echo '0.5' >> ./tests/result/ok
  fi
  [ "$result" == "0" ]
}

@test "11.2 Pod has 2 containers (app + istio-proxy)" {
  echo '1' >> ./tests/result/all
  container_count=$(kubectl get pod sleep-indigo -n $NAMESPACE -o jsonpath='{.spec.containers[*].name}' | wc -w | tr -d ' ')
  if [[ "$container_count" == "2" ]]; then
    echo '1' >> ./tests/result/ok
  fi
  [ "$container_count" == "2" ]
}

@test "11.3 istio-proxy container exists" {
  echo '1' >> ./tests/result/all
  proxy_exists=$(kubectl get pod sleep-indigo -n $NAMESPACE -o jsonpath='{.spec.containers[*].name}' | grep -c "istio-proxy")
  if [[ "$proxy_exists" -ge "1" ]]; then
    echo '1' >> ./tests/result/ok
  fi
  [ "$proxy_exists" -ge "1" ]
}

@test "11.4 Namespace does NOT have auto-injection label" {
  echo '0.5' >> ./tests/result/all
  # Check that namespace does NOT have istio-injection=enabled label
  injection_label=$(kubectl get namespace $NAMESPACE -o jsonpath='{.metadata.labels.istio-injection}')

  # Test passes if label is empty or not "enabled"
  if [[ -z "$injection_label" ]] || [[ "$injection_label" != "enabled" ]]; then
    echo '0.5' >> ./tests/result/ok
  fi

  [[ -z "$injection_label" ]] || [[ "$injection_label" != "enabled" ]]
}


