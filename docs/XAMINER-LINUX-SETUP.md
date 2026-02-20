# Xa-Miner Linux Full License — Fresh Installation Guide

> Source: https://xaminer.net/docs/linux-full-license-software-fresh-installation-guide/

## Prerequisites

1. **Full License** purchased from [Xa-Miner Store](https://xaminer.net/shop/)
2. **Supported Linux distro** (Ubuntu 22.04 LTS recommended — Ubuntu 21 is EOL/unsupported)
3. **SSH access** — install if needed:
   ```bash
   sudo apt install openssh-server
   ```
4. **Curl** — install if needed:
   ```bash
   sudo apt install curl
   ```
5. **Storage drives physically installed, partitioned, formatted and mounted** — must auto-mount on boot

> ⚠️ Do NOT create multiple storage folders on the same drive — causes flagging issues and data loss.

---

## Step 1: Run the Installer

**As regular user (recommended):**
```bash
curl -fsSL https://releases.scpri.me/storage_appliance/diy/xm-installer.sh | sudo bash
```

**As root:**
```bash
curl -fsSL https://releases.scpri.me/storage_appliance/diy/xm-installer.sh | bash
```

The installer will output a local URL like `http://192.168.x.x:8135` — open this in a browser to continue.

> ⚠️ Do NOT use Ctrl-C to copy the URL — that kills the installer. Highlight to copy instead.
> Keep the terminal window open until it shows **"Installer Finished"**.

**If the UI page fails to load:** Check local firewall — TCP port **8135** must be open.

---

## Step 2: Browser UI Installation

1. Click **Next** on the welcome screen
2. Click **Fresh Installation**
3. Accept default Application Config Folder (or customize) → **Next**
4. Add Storage Folders:
   - Click **Add Storage Folder**
   - Click **Go to Home Folder** → **Up arrow** until you reach `/`
   - Navigate to your mounted drives (e.g. `/media/scprime`)
   - Click **Add Folder**, name it `data`, click **Create**
   - Repeat for additional drives (one folder per drive max!)
5. Click **Next** → verify paths → **Finish**

The installer downloads and creates the Docker container (spd + supervisor). Takes ~1-2 minutes.

---

## Step 3: Xa-Miner UI Setup

After installation, open the Xa-Miner UI link provided:

1. **Wait for blockchain sync** — downloads and extracts, a few minutes depending on connection
2. **Save your wallet seed phrase** — download as PDF, store securely. You need this to move SCP coins.
3. **Register** — enter the email address used to purchase your Full License → **Register**
4. **Configure Ports** (if multiple providers on same network):
   - Default: `4282` (Hosting) and `4283` (Relayer)
   - If other providers exist: use ports at least 10 apart (e.g. `4292/4293` or `4252/4253`)
5. Click **Goto Dashboard**

---

## Step 4: Register License in XNS Console

1. Copy your **Provider ID** from the top of the Xa-Miner Dashboard
2. Go to [console.xns.tech](https://console.xns.tech/dashboard)
3. Select **Licenses** from left menu
4. Paste Provider ID against your license key

Done — your Xa-Miner provider is live on the ScPrime network.

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Installer UI not loading | Check firewall — open TCP port 8135 |
| Browser security warning | Click Advanced → Proceed (self-signed cert is expected) |
| Installer GUI not loading fully | Change browser language settings to English |
| Ubuntu 21 not working | Upgrade to Ubuntu 22.04 LTS — 21 is unsupported |

---

## Further Reading

- [Xa-Miner UI Walkthrough](https://xaminer.net/docs/ui-walkthru/)
- [Xa-Miner Store (licenses)](https://xaminer.net/shop/)
- [XNS Console](https://console.xns.tech/dashboard)
- [XNS Resources](https://xns.tech/resources/)
