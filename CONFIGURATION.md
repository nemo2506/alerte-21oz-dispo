# CONFIGURATION GUIDE - GitHub Export

## ⚠️ Données à configurer avant utilisation

Ce dossier contient les versions publiques des scripts. Les données sensibles ont été remplacées par des placeholders.

### 1. check_stock.sh - Configuration

Éditer les lignes 1-5:

```bash
PHONES=("YOUR_PHONE_1" "YOUR_PHONE_2")
MAILS=("YOUR_EMAIL_1" "YOUR_EMAIL_2")
SUJET="21oz disponible"
```

**Exemple:**
```bash
PHONES=("+33612345678" "+33687654321")
MAILS=("user@example.com" "another@example.com")
SUJET="Iron Heart 21oz en stock!"
```

### 2. mail-google.sh - Configuration Gmail

Éditer les lignes 3-4:

```bash
EMAIL="YOUR_EMAIL@gmail.com"
PASSWORD="YOUR_APP_PASSWORD_16_CHARS"
```

**Générer une App Password:**

1. Accéder à: https://myaccount.google.com/apppasswords
2. S'assurer que l'authentification 2FA est activée
3. Sélectionner "Mail" et "Linux"
4. Google génère un mot de passe 16 caractères
5. Le copier dans le script (sans espaces)

**Exemple:**
```bash
EMAIL="user@example.com"
PASSWORD="abcdefghijklmnop"
```

### 3. sms.sh - Configuration API SMS

Éditer les lignes 3-4:

```bash
API_URL="http://YOUR_API_HOST:YOUR_API_PORT/api/send-message"
API_TOKEN="YOUR_API_TOKEN_HERE"
```

Cette configuration dépend de votre fournisseur SMS:

**Pour OVH SMS:**
```bash
API_URL="http://YOUR_SMS_HOST:YOUR_SMS_PORT/api/send-message"
API_TOKEN="<votre_token_api>"
```

**Pour d'autres fournisseurs:**
- Remplacer `API_URL` par le endpoint API de votre fournisseur
- Remplacer `API_TOKEN` par votre clé API

### 4. Installation système

```bash
# Copier les scripts
sudo cp check_stock.sh /home/user/projects/
sudo cp mail-google.sh /usr/bin/mail-google
sudo cp sms.sh /usr/bin/sms

# Permissions
chmod +x /home/user/projects/check_stock.sh
sudo chmod +x /usr/bin/mail-google
sudo chmod +x /usr/bin/sms
```

### 5. Test d'envoi SMS

```bash
# Après avoir configuré sms.sh
/usr/bin/sms "+33634058195" "Test message" "StockAlert"
```

### 6. Test d'envoi Email

```bash
# Après avoir configuré mail-google.sh
/usr/bin/mail-google "Test Subject" "Test body" "your@email.com"
```

### 7. Test du monitoring

```bash
# Configuration test avec l'appli
./check_stock.sh 38

# Avec SMS
./check_stock.sh 38 -sms

# Avec Email
./check_stock.sh 38 -mail

# Avec SMS + Email
./check_stock.sh 38 -all
```

## Documentation complète

Consulter [README.md](../README.md) pour:
- Architecture détaillée (diagramme Mermaid)
- Guide d'utilisation complet
- Configuration Crontab
- Mode continu vs mode ponctuel
- Troubleshooting
- Logs et debugging

## ⚠️ SÉCURITÉ

**Ne JAMAIS committer:**
- Numéros de téléphone réels
- Adresses email réelles
- Mots de passe ou tokens API
- Clés Gmail App Password

Ces données restent dans les fichiers locaux `.gitignore`.

Vérifier avant de pusher:
```bash
git diff HEAD -- check_stock.sh mail-google.sh sms.sh | grep -E '[0-9]{10}|@gmail|password'
```
