#!/bin/bash

CONFIG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CONFIG_DIR/config.sh"

usage() {
    echo "Usage: $0 <SUJET> <BODY> <ADRESSE>"
    echo "Exemple: $0 \"Stock disponible\" \"Taille 38 en stock!\" \"user@example.com\""
    exit 1
}

[ $# -lt 3 ] && usage

SUJET="$1"
BODY="$2"
ADRESSE="$3"

if [ -z "$MAIL_EMAIL" ] || [ "$MAIL_EMAIL" = "YOUR_EMAIL@gmail.com" ]; then
    echo "✗ EMAIL non configuré. Modifiez config.sh pour ajouter votre adresse Gmail."
    exit 1
fi

if [ "$MAIL_PASSWORD" = "YOUR_APP_PASSWORD_16_CHARS" ] || [ -z "$MAIL_PASSWORD" ]; then
    echo "⚠ Mot de passe non configuré. Utilisez un 'App Password' Google:"
    echo "  https://myaccount.google.com/apppasswords"
    echo ""
    echo "  1. Accédez à https://myaccount.google.com/apppasswords"
    echo "  2. Sélectionnez 'Mail' et 'Linux'"
    echo "  3. Copiez le mot de passe généré"
    echo "  4. Modifiez config.sh: MAIL_PASSWORD=\"votre_app_password\""
    exit 1
fi

if ! command -v msmtp &> /dev/null; then
    echo "✗ msmtp non trouvé. Installez avec: sudo apt-get install msmtp"
    exit 1
fi

CONFIG_FILE="/tmp/msmtp_config_$$"

cat > "$CONFIG_FILE" << 'MSMTP_CONFIG'
defaults
auth on
tls on
tls_trust_file /etc/ssl/certs/ca-certificates.crt
logfile ~/.msmtp/msmtp.log

account gmail
host smtp.gmail.com
port 587
from YOUR_EMAIL@gmail.com
user YOUR_EMAIL@gmail.com
password YOUR_APP_PASSWORD_16_CHARS

account default : gmail
MSMTP_CONFIG

sed -i "s|from YOUR_EMAIL@gmail.com|from $EMAIL|" "$CONFIG_FILE"
sed -i "s|user YOUR_EMAIL@gmail.com|user $EMAIL|" "$CONFIG_FILE"
sed -i "s|password YOUR_APP_PASSWORD_16_CHARS|password $PASSWORD|" "$CONFIG_FILE"

chmod 600 "$CONFIG_FILE"

{
    echo "From: $MAIL_EMAIL"
    echo "To: $ADRESSE"
    echo "Subject: $SUJET"
    echo "Date: $(date -R)"
    echo "Content-Type: text/plain; charset=UTF-8"
    echo ""
    echo -e "$BODY"
} | msmtp -C "$CONFIG_FILE" -t "$ADRESSE" 2>&1

RESULT=$?

rm -f "$CONFIG_FILE"

if [ $RESULT -eq 0 ]; then
    echo "✓ Email envoyé avec succès à $ADRESSE"
    exit 0
else
    echo "✗ Erreur lors de l'envoi de l'email à $ADRESSE (Code: $RESULT)"
    exit 1
fi
