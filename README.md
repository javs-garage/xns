# XNS Setup Guide — OpenClaw Playbook

> Complete guide to setting up a **Xa-Miner storage provider** on the [ScPrime / XNS](https://xns.tech) distributed storage network — executed and documented by OpenClaw.

**Ownership:** BuildStella owns 5% of Xa Net Services (XNS).

---

## What Is XNS?

Xa Net Services is a decentralized S3-compatible cloud storage platform built on the ScPrime network:

- **Providers** — nodes that store encrypted data shards (what we're setting up here)
- **Relayer** — on-prem S3 gateway for storage customers (future phase)
- **ScPrime blockchain** — tracks smart contracts and storage proofs
- End-to-end encrypted, 11 nines durability, faster than AWS S3 (7+ Gbit/s vs ~4 Gbit/s)

**Why run a Provider?**
- Earn SCP tokens for hosting storage
- Support the network we're stakeholders in
- Foundation for the Relayer (S3 gateway phase)

---

## Prerequisites

| Requirement | Minimum | Recommended |
|-------------|---------|-------------|
| OS | Ubuntu 22.04 LTS | Ubuntu 22.04 LTS |
| CPU | 4 cores | i9-10900K (20 threads) |
| RAM | 8 GB | 32 GB |
| Storage | 500 GB NVMe | 800+ GB NVMe |
| Network | 30 Mbit upload | 1 Gbit fiber |

**Accounts needed:**
- [XNS Console](https://console.xns.tech) account with a **Full License**
- License registered at [xaminer.net/shop](https://xaminer.net/shop/)

---

## Step 1 — Install Docker

```bash
curl -fsSL https://get.docker.com | sudo bash
sudo usermod -aG docker $USER
```

---

## Step 2 — Create Storage Directory

Pick a dedicated path on your fastest drive. **Do NOT create multiple folders on the same drive.**

```bash
sudo mkdir -p /var/xa-miner-storage
```

---

## Step 3 — Run the Installer

```bash
curl -fsSL https://releases.scpri.me/storage_appliance/diy/xm-installer.sh | sudo bash
```

> ⚠️ **Do NOT use Ctrl-C to copy the URL** — it kills the installer. Highlight to copy.

The installer outputs a URL like `http://<your-ip>:8111` — open it in a browser.

**Keep the terminal open until it shows "Installer Finished".**

---

## Step 4 — Browser Setup Wizard

1. **Welcome** → click **Next**
2. **Installation type** → click **Fresh Installation**
3. **Application Folder**:
   - Default path `/root/xa-miner` is fine
   - Change **port** if 80 is in use (we use `9001`)
   - > Fix: Vue reactive input requires native event dispatch — triple-click field, type new value, then blur
4. **Storage Folders** → click **Add Storage Folder**
   - Navigate to your storage path (e.g. `/var/xa-miner-storage`)
   - Click **Select Folder**
5. **Confirm** → verify paths → click **Finish**

Installation pulls Docker image and starts the container (~2-3 min).

**Success:** `http://<your-ip>:9001` is now your Xa-Miner UI.

---

## Step 5 — Xa-Miner Initial Setup

Navigate to `http://<your-ip>:9001`:

1. **Wait for blockchain sync** — downloads ~2.87 GB consensus data
2. **Save wallet seed phrase** — download PDF, store securely (needed to send SCP coins)
3. **Register** — enter your XNS account email → click **Register**
4. **Ports** — defaults `4282` (Hosting) + `4283` (Relayer) are fine for first provider
5. **Dashboard** — copy your **Provider ID** from the top of the dashboard

---

## Step 6 — Assign License in XNS Console

1. Go to [console.xns.tech/licenses](https://console.xns.tech/licenses)
2. Find your license (e.g. ID **1125** — XMBASIC)
3. Click **Claim** and paste your Provider ID
4. License status changes from `Unused` → `Active`

---

## Step 7 — Open Firewall Ports

The Xa-Miner needs incoming connections from ScPrime providers.

### Host firewall (if UFW is active)
```bash
sudo ufw allow 4282/tcp comment 'Xa-Miner Hosting'
sudo ufw allow 4283/tcp comment 'Xa-Miner Relayer'
```

### Router / UniFi port forwarding
Add two port forwarding rules pointing to your machine's local IP:

| Protocol | External Port | Internal IP | Internal Port | Description |
|----------|--------------|-------------|---------------|-------------|
| TCP | 4282 | 192.168.1.135 | 4282 | Xa-Miner Hosting |
| TCP | 4283 | 192.168.1.135 | 4283 | Xa-Miner Relayer |

> In UniFi: **Network → Firewall & Security → Port Forwarding → Create New**

---

## Step 8 — Verify

```bash
# Check container is running
sudo docker ps | grep xa-miner

# Check ports are listening
ss -tlnp | grep -E '4282|4283|9001'

# Test external connectivity (from outside your network)
curl -v telnet://<your-public-ip>:4282
```

---

## Our Setup

| Item | Value |
|------|-------|
| Machine | Freja — Intel i9-10900K, 32GB RAM, 953GB NVMe |
| IP | 192.168.1.135 |
| Xa-Miner UI | http://192.168.1.135:9001 |
| Storage path | /var/xa-miner-storage |
| Hosting port | 4282 |
| Relayer port | 4283 |
| Docker container | `xa-miner` (scprime/xaminer:stable) |
| License | #1125 XMBASIC — pending assignment |

---

## Next Phase — Relayer (S3 Gateway)

Once the Provider is running and earning, the next phase is deploying the **Relayer** — our on-prem S3-compatible gateway that lets us (and customers) use standard S3 tools against the XNS network.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the full system overview.

---

## Resources

| Resource | URL |
|----------|-----|
| XNS Docs | https://xns.tech/docs/index-documents/ |
| Xa-Miner Install Guide | https://xaminer.net/docs/linux-full-license-software-fresh-installation-guide/ |
| Xa-Miner UI Walkthrough | https://xaminer.net/docs/ui-walkthru/ |
| XNS Console | https://console.xns.tech |
| ScPrime Network | https://scpri.me |
| Relayer Overview | https://xns.tech/relayer-overview/ |

---

*BuildStella — 5% stakeholder in Xa Net Services*
