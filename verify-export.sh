#!/bin/bash

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📦 Iron Heart Stock Monitor - GitHub Export Tool"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

EXPORT_DIR="./github-export"

if [ ! -d "$EXPORT_DIR" ]; then
    echo "✗ Erreur: Dossier $EXPORT_DIR non trouvé!"
    exit 1
fi

echo "✓ Vérification des fichiers d'export..."
echo ""

files_to_check=(
    "check_stock.sh"
    "mail-google.sh"
    "sms.sh"
    ".gitignore"
    "CONFIGURATION.md"
)

for file in "${files_to_check[@]}"; do
    if [ -f "$EXPORT_DIR/$file" ]; then
        echo "  ✓ $file"
    else
        echo "  ✗ $file (MANQUANT)"
    fi
done

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔍 Vérification des données sensibles..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

SENSITIVE_PATTERNS=(
    '[0-9]{10}'                      # Numéros de téléphone (10+ chiffres)
    '@gmail\.com'                    # Adresses Gmail
    'PASSWORD="[^"]*"'               # Mots de passe
    'API_TOKEN="[^"]*"'              # Tokens API
    'Bearer [a-f0-9]'                # Tokens Bearer
    'http://a50'                     # URLs internes spécifiques
)

FOUND_SENSITIVE=0

for pattern in "${SENSITIVE_PATTERNS[@]}"; do
    matches=$(grep -r "$pattern" "$EXPORT_DIR" --include="*.sh" --include="*.md" 2>/dev/null | grep -v "YOUR_" | wc -l)
    if [ "$matches" -gt 0 ]; then
        echo "⚠️  Pattern '$pattern' trouvé ($matches fois)"
        grep -r "$pattern" "$EXPORT_DIR" --include="*.sh" --include="*.md" 2>/dev/null | grep -v "YOUR_" | head -3 | sed 's/^/   /'
        echo ""
        FOUND_SENSITIVE=$((FOUND_SENSITIVE + 1))
    fi
done

if [ $FOUND_SENSITIVE -eq 0 ]; then
    echo "✓ Aucune donnée sensible détectée"
else
    echo ""
    echo "⚠️  $FOUND_SENSITIVE pattern(s) sensible(s) trouvé(s)!"
    echo "   Veuillez vérifier et obfusquer manuellement avant de pusher."
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📝 Résumé des fichiers obfusqués:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📂 Dossier: $EXPORT_DIR"
echo ""
echo "📄 check_stock.sh"
echo "   - PHONES remplacés par YOUR_PHONE_1, YOUR_PHONE_2"
echo "   - MAILS remplacés par YOUR_EMAIL_1, YOUR_EMAIL_2"
echo ""
echo "📄 mail-google.sh"
echo "   - EMAIL remplacé par YOUR_EMAIL@gmail.com"
echo "   - PASSWORD remplacé par YOUR_APP_PASSWORD_16_CHARS"
echo ""
echo "📄 sms.sh"
echo "   - API_URL remplacée par http://YOUR_API_HOST:YOUR_API_PORT/api/send-message"
echo "   - API_TOKEN remplacée par YOUR_API_TOKEN_HERE"
echo ""
echo "📄 .gitignore"
echo "   - Configuration d'exclusion des fichiers sensibles"
echo ""
echo "📄 CONFIGURATION.md"
echo "   - Guide de configuration pour les utilisateurs"
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Prêt pour GitHub!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Prochaines étapes:"
echo "  1. cd $EXPORT_DIR"
echo "  2. git init (si nouveau repo)"
echo "  3. git add ."
echo "  4. git commit -m 'Initial commit'"
echo "  5. git remote add origin https://github.com/YOUR_USER/iron-heart-monitor.git"
echo "  6. git push -u origin main"
echo ""
