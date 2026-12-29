#!/usr/bin/env bash

CONFIG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CONFIG_DIR/config.sh"

usage() {
    echo "Usage: $0 <destinataire> <message> [senderId]"
    echo "Exemple: $0 +33612345678 \"Bonjour !\" MonService"
    exit 1
}

[ $# -lt 2 ] && usage

DESTINATAIRE="$1"
TEXT="$2"
SENDER="${3:-$SMS_SENDER_ID}"

escape_json() {
    printf '%s' "$1" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))'
}

DEST_JSON=$(escape_json "$DESTINATAIRE")
TEXT_JSON=$(escape_json "$TEXT")
SENDER_JSON=$(escape_json "$SENDER")

PAYLOAD=$(cat <<EOF
{
  "senderId":     $SENDER_JSON,
  "recipient": $DEST_JSON,
  "text":         $TEXT_JSON,
  "base64Jpeg":   ""
}
EOF
)

RESPONSE=$(curl -s -w "\nHTTP_STATUS:%{http_code}" \
    -X POST "$SMS_API_URL" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $SMS_API_TOKEN" \
    -d "$PAYLOAD")

HTTP_STATUS=$(echo "$RESPONSE" | grep -o "HTTP_STATUS:[0-9]*" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | sed '/HTTP_STATUS:/d')

echo "$BODY" | jq
exit $([ "$HTTP_STATUS" -ge 200 ] && [ "$HTTP_STATUS" -lt 300 ] && echo 0 || echo 1)
