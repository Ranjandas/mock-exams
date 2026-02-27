#!/usr/bin/env bats
# ICA Mock Exam - Task 22: Istio Canary Upgrade
# Validates canary upgrade with revision and tag

NAMESPACE="amber"


@test "12.1 New control plane with revision 1-26-3 exists" {
  echo '1' >> ./tests/result/all
  kubectl get deployment istiod-1-26-3 -n istio-system > /dev/null 2>&1
  result=$?
  if [[ "$result" == "0" ]]; then
    echo '1' >> ./tests/result/ok
  fi
  [ "$result" == "0" ]
}

@test "12.2 Revision 1-26-3 is tagged as latest" {
  echo '1' >> ./tests/result/all
  # Check if latest tag webhook exists
  webhook_exists=$(kubectl get mutatingwebhookconfigurations 2>/dev/null | grep -c "istio-revision-tag-latest")
  result=1
  if [[ "$webhook_exists" -ge "1" ]]; then
    echo '1' >> ./tests/result/ok
    result=0
  fi
  [ "$result" == "0" ]
}

@test "12.3 Namespace amber uses revision label" {
  echo '1' >> ./tests/result/all
  # Check namespace has istio.io/rev label
  rev_label=$(kubectl get namespace $NAMESPACE -o jsonpath='{.metadata.labels.istio\.io/rev}' 2>/dev/null)
  result=1
  if [[ "$rev_label" == "latest" ]] || [[ "$rev_label" == "1-26-3" ]]; then
    echo '1' >> ./tests/result/ok
    result=0
  fi
  [ "$result" == "0" ]
}

@test "12.4 Deployment sleep-amber exists in amber namespace" {
  echo '0.5' >> ./tests/result/all
  kubectl get deployment sleep-amber -n $NAMESPACE > /dev/null 2>&1
  result=$?
  if [[ "$result" == "0" ]]; then
    echo '0.5' >> ./tests/result/ok
  fi
  [ "$result" == "0" ]
}

@test "12.5 Pods in sleep-amber have revision annotation" {
  echo '1' >> ./tests/result/all
  # Check if sleep-amber pods have istio.io/rev annotation
  pod_count=$(kubectl get pods -n $NAMESPACE -l app=sleep-amber --no-headers 2>/dev/null | wc -l)
  if [[ "$pod_count" -gt "0" ]]; then
    rev_annotation=$(kubectl get pods -n $NAMESPACE -l app=sleep-amber -o jsonpath='{.items[0].metadata.annotations.istio\.io/rev}' 2>/dev/null)
    result=1
    if [[ "$rev_annotation" == "1-26-3" ]]; then
      echo '1' >> ./tests/result/ok
      result=0
    fi
    [ "$result" == "0" ]
  else
    [ "1" == "0" ]
  fi
}

