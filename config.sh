#!/bin/bash

# ═══════════════════════════════════════════════════════════════════
# CONFIGURATION CENTRALISÉE - Iron Heart Stock Monitor
# ═══════════════════════════════════════════════════════════════════
# Ce fichier contient toutes les variables de configuration utilisées par:
# - check_stock.sh (monitoring principal)
# - mail-google.sh (envoi email)
# - sms.sh (envoi SMS)
# ═══════════════════════════════════════════════════════════════════

# ─────────────────────────────────────────────────────────────────
# SMS CONFIGURATION
# ─────────────────────────────────────────────────────────────────

# API SMS endpoint
SMS_API_URL="http://YOUR_API_HOST:YOUR_API_PORT/api/send-message"

# API SMS token
SMS_API_TOKEN="YOUR_API_TOKEN_HERE"

# SMS sender ID (optionnel)
SMS_SENDER_ID="StockAlert"

# Numéros de téléphone pour alertes SMS
SMS_PHONES=("YOUR_PHONE_1" "YOUR_PHONE_2")

# ─────────────────────────────────────────────────────────────────
# EMAIL CONFIGURATION
# ─────────────────────────────────────────────────────────────────

# Gmail address
MAIL_EMAIL="YOUR_EMAIL@gmail.com"

# Gmail App Password (générer via https://myaccount.google.com/apppasswords)
MAIL_PASSWORD="YOUR_APP_PASSWORD_16_CHARS"

# SMTP server (Gmail)
MAIL_SMTP_SERVER="smtp.gmail.com"

# SMTP port (TLS)
MAIL_SMTP_PORT="587"

# Adresses email pour alertes
MAIL_RECIPIENTS=("YOUR_EMAIL_1" "YOUR_EMAIL_2")

# Sujet par défaut des emails
MAIL_SUBJECT="21oz disponible"

# ─────────────────────────────────────────────────────────────────
# MONITORING CONFIGURATION
# ─────────────────────────────────────────────────────────────────

# Taille par défaut à monitorer
DEFAULT_SIZE="38"

# API endpoint - Germany
API_GERMANY="https://ironheartgermany.com/products/iron-heart-ih-888s-21od-21oz-selvedge-denim-tapered-jeans-black-overdyed.js"

# API endpoint - UK
API_UK="https://ironheart.co.uk/products/ih-888s-21od.js"

# URLs produit pour alertes
URL_GERMANY="https://ironheartgermany.com/products/iron-heart-ih-888s-21od-21oz-selvedge-denim-tapered-jeans-black-overdyed"
URL_UK="https://ironheart.co.uk/products/ih-888s-21od"

# ─────────────────────────────────────────────────────────────────
# ALERT FLAGS
# ─────────────────────────────────────────────────────────────────

# Enable/disable sound alerts
ALERT_SOUND_ON=true

# Enable/disable desktop notifications
ALERT_DESKTOP_ON=true

# ─────────────────────────────════════════════════════════════════
# LOGGING
# ─────────────────────────────────────────────────────────────────

# Log file location (relative to execution directory)
LOG_FILE="check_stock.log"

# ═══════════════════════════════════════════════════════════════════
