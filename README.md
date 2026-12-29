# 🕵️ Iron Heart Stock Monitor

Multi-channel stock monitoring system for Iron Heart 21oz denim with real-time SMS and email alerts.

**Languages:** Bash | **Status:** Production-ready | **License:** Private

## Features

- 🌐 **Dual-site monitoring**: Germany & UK Iron Heart stores
- 📱 **Multi-channel alerts**: SMS + Email simultaneously
- ⏰ **Scheduled checks**: Via crontab or systemd
- 🔔 **Real-time notifications**: Desktop alerts + sounds
- 🚀 **CLI-based**: Simple bash scripts
- 🔧 **Customizable**: Configure sizes, channels, frequencies
- 🎯 **Stateless**: No state file side effects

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
# Single check - Germany & UK
./check_stock.sh 38

# With SMS alerts
./check_stock.sh 38 -sms

# With email alerts
./check_stock.sh 38 -mail

# With all alerts (SMS + Email)
./check_stock.sh 38 -all

# Help
./check_stock.sh -h
```

## Architecture

```
check_stock.sh
├── Germany API (ironheartgermany.com)
├── UK API (ironheart.co.uk)
└── Alert channels:
    ├── Desktop notifications
    ├── SMS (via /usr/bin/sms → Android SMS/MMS Server)
    └── Email (via /usr/bin/mail-google → Gmail)

/usr/bin/sms
└── MS-MMS-RESTFULL API
    └── Android SMS/MMS Gateway
        ├── 📱 SMS delivery
        └── 📱 MMS delivery
```

## SMS Gateway - Android MS-MMS-RESTFULL

The SMS alerts use a **custom Android SMS/MMS REST API server**:

- **Repository:** [nemo2506/MS-MMS-RESTFULL](https://github.com/nemo2506/MS-MMS-RESTFULL)
- **Platform:** Android REST API
- **Purpose:** Sends SMS/MMS via Android device on local network
- **API:** HTTP REST with Bearer Token authentication

### How it works:

1. `check_stock.sh` detects available stock
2. Calls `/usr/bin/sms` with recipient & message
3. `sms.sh` sends HTTP request to Android server
4. Android app delivers SMS via device's modem/network

### Network Setup:

```
[Linux Machine]  -->  [Android Device/Server]  -->  [Phone Network]
  check_stock.sh        MS-MMS-RESTFULL            SMS Gateway
  (api call)           (REST API endpoint)
```

### Configuration:

See [CONFIGURATION.md](./CONFIGURATION.md) for setup details:
- API endpoint URL (Android server address)
- API token authentication
- Recipient format (+33612345678)
- Message content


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
-g              Germany only
-u              UK only
-sms            Enable SMS alerts
-mail           Enable email alerts
-all            SMS + email
-h, --help      Show help
```

## Examples

```bash
# Monitor size 38 on both sites with all alerts
./check_stock.sh 38 -all

# Monitor Germany only with SMS
./check_stock.sh 38 -g -sms

# Monitor UK only with email
./check_stock.sh 38 -u -mail

# Single check without alerts
./check_stock.sh 38
```

## Automation

### Crontab (every hour)
```bash
0 * * * * /path/to/check_stock.sh 38 -all
```

### Every 30 minutes
```bash
*/30 * * * * /path/to/check_stock.sh 38 -all
```

### Specific hours (8am-10pm)
```bash
0 8-22 * * * /path/to/check_stock.sh 38 -all
```

See [CONFIGURATION.md](./CONFIGURATION.md) for complete crontab setup.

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
