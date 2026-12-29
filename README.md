# 🕵️ Iron Heart Stock Monitor

Multi-channel stock monitoring system for Iron Heart 21oz denim with real-time SMS and email alerts.

**Languages:** Bash | **Status:** Production-ready | **License:** Private

## Features

- 🌐 **Dual-site monitoring**: Germany & UK Iron Heart stores
- 📱 **Multi-channel alerts**: SMS + Email simultaneously
- ⏰ **Continuous monitoring**: Watch for stock changes
- 🔔 **Real-time notifications**: Desktop alerts + sounds
- 🚀 **CLI-based**: Simple bash scripts
- 📊 **State tracking**: No duplicate alerts
- 🔧 **Customizable**: Configure sizes, channels, intervals

## Quick Start

### 1. Prerequisites
```bash
sudo apt-get install curl jq msmtp msmtp-mta mailutils
```

### 2. Configuration
See [CONFIGURATION.md](./CONFIGURATION.md) for:
- Setting up phone numbers for SMS
- Configuring Gmail App Password
- Setting up API credentials

### 3. Usage
```bash
# Single check
./check_stock.sh 38

# With alerts
./check_stock.sh 38 -sms -mail

# Continuous monitoring (5 min intervals)
./check_stock.sh 38 -c 300 -all

# Help
./check_stock.sh -h
```

## Architecture

```
check_stock.sh
├── Germany API (ironheartgermany.com)
├── UK API (ironheart.co.uk)
├── State tracking (/tmp)
└── Alert channels:
    ├── Desktop notifications
    ├── SMS (via mail-google)
    └── Email (via /usr/bin/mail-google)
```

## Files

| File | Purpose |
|------|---------|
| `check_stock.sh` | Main monitoring script |
| `mail-google.sh` | Gmail email sender |
| `sms.sh` | SMS API wrapper |
| `.gitignore` | Git exclusions |
| `CONFIGURATION.md` | Setup guide |

## Options

```
-c SECONDS      Continuous mode (e.g., -c 300 for 5 minutes)
-g              Germany only
-u              UK only
-sms            Enable SMS alerts
-mail           Enable email alerts
-all            SMS + email
-nd             Disable desktop notifications
-ns             Disable sound alerts
```

## Examples

```bash
# Monitor size 38 every 5 minutes with all alerts
./check_stock.sh 38 -c 300 -all

# Monitor Germany only, no sound
./check_stock.sh 38 -g -ns

# Single check with SMS
./check_stock.sh 38 -sms

# Continuous on both sites, desktop + sound only
./check_stock.sh 38 -c 600
```

## Automation

### Crontab (every 5 minutes)
```bash
*/5 * * * * /path/to/check_stock.sh 38 -all
```

### Systemd timer
See README.md for complete systemd configuration

### Screen session
```bash
screen -S stock-monitor -d -m check_stock.sh 38 -c 300 -all
```

## Logs

Default: `check_stock.log` in script directory

```bash
# View all events
tail -f check_stock.log

# View alerts only
grep "ALERTE" check_stock.log

# View errors
grep "✗" check_stock.log
```

## Security

⚠️ **Never commit:**
- Real phone numbers
- Real email addresses
- Passwords or API tokens
- Gmail App Passwords

Use `.gitignore` and configure scripts with your credentials locally only.

## Documentation

Complete documentation: [README.md](../README.md)

Includes:
- Architecture diagram (Mermaid)
- Detailed CLI usage
- Crontab configuration
- Troubleshooting
- Performance metrics

## Support

**Configuration Help:** See [CONFIGURATION.md](./CONFIGURATION.md)

**Usage Help:** 
```bash
./check_stock.sh -h
```

**Logs:** `check_stock.log` or `/var/log/stock_monitor.log`

## Tested On

- Linux (Debian/Ubuntu)
- Bash 4.4+
- curl 7.68+
- jq 1.6+

---

**Note:** This is a personal project for monitoring Iron Heart product availability. Product pages and APIs subject to change.
