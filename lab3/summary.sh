#!/usr/bin/env bash
set -euo pipefail
jq -er 'if (.Results | length) == 0 then error("Missing scan results") else
  [.Results[] | .Vulnerabilities[]?] |
  "HIGH=\(map(select(.Severity=="HIGH"))|length) CRITICAL=\(map(select(.Severity=="CRITICAL"))|length)" end' "$1"
jq -e 'all(.Results[] | .Vulnerabilities[]?; .Severity != "CRITICAL")' "$1" >/dev/null
