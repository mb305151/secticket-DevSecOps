#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

source scripts/check-docker.sh
secticket_check_docker no

REPORT_DIR="$(mktemp -d "$HOME/secticket-security.XXXXXX")"

echo "[SecTicket] Raporty: $REPORT_DIR"

docker run --rm \
    --user "$(id -u):$(id -g)" \
    --cap-drop ALL \
    --security-opt no-new-privileges \
    -e HOME=/tmp \
    -v "$PWD/app:/scan/app:ro" \
    -v "$PWD/requirements.txt:/scan/requirements.txt:ro" \
    -v "$PWD/requirements-security.txt:/scan/requirements-security.txt:ro" \
    -v "$REPORT_DIR:/reports" \
    -w /scan \
    python:3.13-slim-trixie \
    sh -c '
        set -eu

        python -m venv /tmp/security-venv
        . /tmp/security-venv/bin/activate

        python -m pip install --quiet --no-cache-dir \
            -r requirements-security.txt

        BANDIT_RC=0
        AUDIT_RC=0

        echo "========== BANDIT =========="
        bandit -r app -f json \
            -o /reports/bandit.json || BANDIT_RC=$?

        echo "Bandit exit code: $BANDIT_RC"

        echo "========== PIP-AUDIT =========="
        python -m pip_audit \
            -r requirements.txt \
            --format json --desc on \
            -o /reports/pip-audit.json || AUDIT_RC=$?

        echo "pip-audit exit code: $AUDIT_RC"

        test "$BANDIT_RC" -eq 0
        test "$AUDIT_RC" -eq 0
    '

echo "[SecTicket] Kontrole bezpieczenstwa zaliczone!"
