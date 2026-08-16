#!/usr/bin/env bash
# Optional fallback if you use `aws login` instead of access keys on default.
# Usage: ./run.sh plan | apply | destroy | output ...
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE="${AWS_PROFILE:-default}"

if ! aws sts get-caller-identity --profile "$PROFILE" &>/dev/null; then
  echo "AWS credentials expired or missing. Run:" >&2
  echo "  aws login --profile $PROFILE" >&2
  exit 1
fi

eval "$(aws configure export-credentials --profile "$PROFILE" --format env)"
unset AWS_PROFILE

cd "$SCRIPT_DIR"
exec terraform "$@"
