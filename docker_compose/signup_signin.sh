#!/usr/bin/env bash
# Usage:  source scripts/hashicups-token.sh
# Creates the HashiCups user (or signs in if it already exists)
# and exports HASHICUPS_TOKEN into your current shell.

HASHICUPS_URL="${HASHICUPS_URL:-http://localhost:19090}"
HASHICUPS_USERNAME="${HASHICUPS_USERNAME:-education}"
HASHICUPS_PASSWORD="${HASHICUPS_PASSWORD:-test123}"

_body="{\"username\":\"${HASHICUPS_USERNAME}\",\"password\":\"${HASHICUPS_PASSWORD}\"}"

# Pull the token out of the JSON response (uses jq if installed, sed otherwise)
_extract_token() {
    if command -v jq >/dev/null 2>&1; then
        jq -r '.token // empty' 2>/dev/null
    else
        sed -n 's/.*"token":"\([^"]*\)".*/\1/p'
    fi
}

# 1. Try to sign up
_token=$(curl -s -X POST "${HASHICUPS_URL}/signup" -d "${_body}" | _extract_token)

# 2. If the user already exists, sign in instead
if [ -z "${_token}" ]; then
    _token=$(curl -s -X POST "${HASHICUPS_URL}/signin" -d "${_body}" | _extract_token)
fi

if [ -z "${_token}" ]; then
    echo "Could not get a token. Is HashiCups running on ${HASHICUPS_URL}? (docker compose ps)" >&2
    unset _body _token
    return 1 2>/dev/null || exit 1
fi

export HASHICUPS_TOKEN="${_token}"
echo "HASHICUPS_TOKEN set for user '${HASHICUPS_USERNAME}' (${HASHICUPS_TOKEN:0:20}...)"
unset _body _token