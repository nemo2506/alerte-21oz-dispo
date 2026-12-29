#!/bin/bash

CONFIG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CONFIG_DIR/config.sh"

check_germany() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Vérification Iron Heart Germany (taille $TAILLE)..."
    
    local response=$(curl -s -L "$API_GERMANY")
    
    if [ -z "$response" ]; then
        echo "✗ Erreur: impossible de récupérer les données"
        return 1
    fi
    
    local available=$(echo "$response" | jq -r ".variants[] | select(.title == \"$TAILLE\") | .available" 2>/dev/null)
    
    if [ -z "$available" ]; then
        echo "⚠ La size $TAILLE introuvable"
        echo -n "not-found" > "$GERMANY_STATE_FILE"
        return 1
    fi
    
    local url="https://ironheartgermany.com/products/iron-heart-ih-888s-21od-21oz-selvedge-denim-tapered-jeans-black-overdyed"
    
    if [ "$available" = "true" ]; then
        echo "✓ La size $TAILLE est DISPONIBLE"
        
        local should_alert=false
        if [ ! -f "$GERMANY_STATE_FILE" ]; then
            should_alert=true
        else
            local prev_state=$(cat "$GERMANY_STATE_FILE")
            if [ "$prev_state" != "true" ]; then
                should_alert=true
            fi
        fi
        
        if [ "$should_alert" = true ]; then
            trigger_alert "Iron Heart Germany" "La size $TAILLE est maintenant EN STOCK !" "$URL_GERMANY"
        fi
        
        echo -n "true" > "$GERMANY_STATE_FILE"
    else
        echo "✗ La size $TAILLE est indisponible"
        echo -n "false" > "$GERMANY_STATE_FILE"
    fi
}

check_uk() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Vérification Iron Heart UK (taille $TAILLE)..."
    
    local response=$(curl -s -L "$API_UK")
    
    if [ -z "$response" ]; then
        echo "✗ Erreur: impossible de récupérer les données"
        return 1
    fi
    
    local available=$(echo "$response" | jq -r ".variants[] | select(.title == \"Black / $TAILLE\") | .available" 2>/dev/null)
    
    if [ -z "$available" ]; then
        echo "⚠ La size $TAILLE introuvable"
        echo -n "not-found" > "$UK_STATE_FILE"
        return 1
    fi
    
    local url="https://ironheart.co.uk/products/ih-888s-21od"
    
    if [ "$available" = "true" ]; then
        echo "✓ La size $TAILLE est DISPONIBLE"
        
        local should_alert=false
        if [ ! -f "$UK_STATE_FILE" ]; then
            should_alert=true
        else
            local prev_state=$(cat "$UK_STATE_FILE")
            if [ "$prev_state" != "true" ]; then
                should_alert=true
            fi
        fi
        
        if [ "$should_alert" = true ]; then
            trigger_alert "Iron Heart UK" "La size $TAILLE est maintenant EN STOCK !" "$URL_UK"
        fi
        
        echo -n "true" > "$UK_STATE_FILE"
    else
        echo "✗ La size $TAILLE est indisponible"
        echo -n "false" > "$UK_STATE_FILE"
    fi
}

trigger_alert() {
    local site="$1"
    local message="$2"
    local url="$3"
    
    echo ""
    echo "╔════════════════════════════════════════╗"
    echo "║          🎉 ALERTE STOCK 🎉            ║"
    echo "╠════════════════════════════════════════╣"
    echo "║ $site"
    echo "║ $message"
    echo "║ $url"
    echo "║ $(date '+%Y-%m-%d %H:%M:%S')"
    echo "╚════════════════════════════════════════╝"
    echo ""
    
    if $ALERT_DESKTOP_ON; then
        if command -v notify-send &> /dev/null; then
            notify-send "Stock Alert" "$site: $message\n$url"
        elif command -v osascript &> /dev/null; then
            osascript -e "display notification \"$message\n$url\" with title \"$site\""
        fi
    fi
    
    if $ALERT_SOUND_ON; then
        if command -v paplay &> /dev/null; then
            paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null &
        elif command -v afplay &> /dev/null; then
            afplay /System/Library/Sounds/Glass.aiff 2>/dev/null &
        fi
    fi
    
    if $ALERT_SMS_ON; then
        local sms_msg="Taille $TAILLE en stock! $url"
        send_sms "$sms_msg"
    fi
    
    if $ALERT_MAIL_ON; then
        local mail_body="$site: $message\n\n$url\n\nDate: $(date '+%Y-%m-%d %H:%M:%S')"
        send_mail "$mail_body"
    fi
}

send_sms() {
    local message="$1"
    
    if ! command -v sms &> /dev/null; then
        echo "⚠ Commande 'sms' non disponible"
        return 1
    fi
    
    for phone in "${SMS_PHONES[@]}"; do
        echo "[SMS] Envoi du message à $phone..."
        sms "$phone" "$message" "$SMS_SENDER_ID" && echo "✓ SMS envoyé avec succès à $phone" || echo "✗ Erreur lors de l'envoi du SMS à $phone"
    done
}

send_mail() {
    local body="$1"
    
    if ! command -v mail-google &> /dev/null; then
        echo "⚠ Commande 'mail-google' non disponible"
        return 1
    fi
    
    for mail in "${MAIL_RECIPIENTS[@]}"; do
        echo "[MAIL] Envoi du message à $mail..."
        mail-google "$MAIL_SUBJECT" "$body" "$mail" && echo "✓ Email envoyé avec succès à $mail" || echo "✗ Erreur lors de l'envoi de l'email à $mail"
    done
}

show_help() {
    cat << EOF
Usage: $0 <TAILLE> [OPTIONS]

Configuration:
    SMS_PHONES=(${SMS_PHONES[@]})           Modifier config.sh pour changer les numéros
    MAIL_RECIPIENTS=(${MAIL_RECIPIENTS[@]})    Modifier config.sh pour changer les adresses
    MAIL_SUBJECT="$MAIL_SUBJECT"              Modifier config.sh pour changer le sujet

Paramètre:
    TAILLE              Taille à monitorer (ex: 38, 36, 33, etc.)

Options:
    -c, --continuous INTERVAL    Mode continu avec intervalle en secondes (ex: 300 pour 5 min)
    -g, --germany               Vérifier uniquement Iron Heart Germany
    -u, --uk                    Vérifier uniquement Iron Heart UK
    -ns, --no-sound             Désactiver les sons d'alerte
    -nd, --no-desktop           Désactiver les notifications desktop
    -sms                        Activer les alertes SMS
    -mail                       Activer les alertes Email
    -all                        Activer SMS + Email
    -h, --help                  Afficher cette aide

Examples:
    $0 38                        # Vérification unique taille 38
    $0 38 -c 300                 # Vérifier taille 38 toutes les 5 minutes
    $0 38 -sms                   # Avec alertes SMS
    $0 38 -mail                  # Avec alertes Email
    $0 38 -c 300 -all            # Surveiller continu avec SMS + Email
    $0 38 -g -c 60 -all          # Germany uniquement avec tous les alertes

Tailles disponibles:
    Germany: 30, 31, 32, 33, 34, 35, 36, 38, 40, 42
    UK: 28, 29, 30, 31, 32, 33, 34, 35, 36, 38, 40, 42, 44

Numéros SMS configurés:
    $(printf '%s\n' "${SMS_PHONES[@]}" | sed 's/^/    - /')

Adresses Email configurées:
    $(printf '%s\n' "${MAIL_RECIPIENTS[@]}" | sed 's/^/    - /')
EOF
}

CONTINUOUS=0
CHECK_GERMANY=true
CHECK_UK=true

if [ $# -eq 0 ]; then
    echo "⚠ Taille requise!"
    show_help
    exit 1
fi

if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    show_help
    exit 0
fi

TAILLE="$1"
GERMANY_STATE_FILE="/tmp/germany_stock_state_$TAILLE"
UK_STATE_FILE="/tmp/uk_stock_state_$TAILLE"

shift

while [[ $# -gt 0 ]]; do
    case $1 in
        -c|--continuous)
            CONTINUOUS="$2"
            shift 2
            ;;
        -g|--germany)
            CHECK_UK=false
            shift
            ;;
        -u|--uk)
            CHECK_GERMANY=false
            shift
            ;;
        -ns|--no-sound)
            ALERT_SOUND_ON=false
            shift
            ;;
        -nd|--no-desktop)
            ALERT_DESKTOP_ON=false
            shift
            ;;
        -sms)
            ALERT_SMS_ON=true
            shift
            ;;
        -mail)
            ALERT_MAIL_ON=true
            shift
            ;;
        -all)
            ALERT_SMS_ON=true
            ALERT_MAIL_ON=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo "Option inconnue: $1"
            show_help
            exit 1
            ;;
    esac
done

if [ $CONTINUOUS -gt 0 ]; then
    echo "Mode continu activé - Intervalle: ${CONTINUOUS}s"
    echo "Appuyez sur Ctrl+C pour arrêter"
    while true; do
        $CHECK_GERMANY && check_germany
        echo ""
        $CHECK_UK && check_uk
        echo ""
        echo "Prochaine vérification dans ${CONTINUOUS}s..."
        sleep "$CONTINUOUS"
        echo ""
    done
else
    $CHECK_GERMANY && check_germany
    echo ""
    $CHECK_UK && check_uk
fi
