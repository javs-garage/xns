# XNS S3 Storage — BuildStella Instance

> Decentralized S3-compatible cloud storage powered by [Xa Net Services](https://xns.tech) on the ScPrime Distributed Datacenter.

## 🏗️ What Is This?

This repo manages our XNS Relayer instance — our on-premise S3-compatible gateway to the ScPrime distributed storage network. We own 5% of XNS.

### How It Works

```
Your Apps / Tools (S3 SDK, Veeam, Rclone, etc.)
        │
        ▼
  ┌─────────────┐
  │  XNS Relayer│  ← Our on-prem instance (this repo)
  │  (S3 API)   │  - Encrypts data client-side
  └─────────────┘  - Erasure codes into shards
        │          - PostgreSQL metadata DB
        ▼          - Local NVMe cache
  ScPrime Network  ← Distributed Provider nodes globally
  (Blockchain-backed smart contracts)
```

**Key facts:**
- S3-compatible: works with thousands of existing tools out of the box
- End-to-end encryption — XNS never sees your data
- 11 nines durability via erasure coding (48/48 default config)
- Active Repair automatically re-uploads at-risk shards
- Beats AWS S3 on throughput: 7+ Gbit/s vs AWS ~4 Gbit/s

---

## 📋 Architecture

| Component | Description |
|-----------|-------------|
| **Relayer** | Our S3 access server — receives uploads, erasure codes, distributes to Providers |
| **PostgreSQL** | Stores shard maps, user metadata, bucket info, credentials |
| **NVMe Cache** | Local staging for uploads (can drain overnight) |
| **Conductor** | XNS central smart contractor — manages storage contracts |
| **Providers** | Decentralized storage nodes — globally distributed homes/offices |
| **ScPrime Blockchain** | Auditable contract ledger — storage proofs guarantee data existence |

### Erasure Coding (48/48 default)
- 48 data shards + 48 parity shards = **2x redundancy**
- Any 48 of 96 shards can recover full data
- Data is encrypted *before* sharding — Providers see nothing
- Rows are 4MB sectors; files <4MB are packed together

---

## 🖥️ Hardware Requirements

### Home/Small Office (up to 500 Mbit upload)
- 4-8 core CPU
- 8-16 GB RAM
- SSD (NVMe recommended)
- Asymmetric internet: 30-50 Mbit/s upload works

### SME / Enterprise (1-10 Gbit)
| Spec | 1 Gbit | 2.4 Gbit |
|------|--------|----------|
| CPU | 8-12 core | 32 core |
| RAM | 16 GB | 64 GB |
| Network | Fiber 1 Gbit | Fiber 2.5 Gbit |
| Disk | NVMe SSD | NVMe RAID |

> **NVMe is non-negotiable above 5 Gbit** — disk IOps spikes to 4500+ during heavy uploads.

---

## 🚀 Setup

### Prerequisites
1. Hardware meeting above requirements
2. PostgreSQL installed and running
3. XNS account + Relayer license
4. Endpoint Access Key + Endpoint Secret Key from XNS portal

### Quick Start
```bash
# Clone this repo
git clone https://github.com/jacob-garage/xns-s3-storage.git
cd xns-s3-storage

# Copy and configure environment
cp .env.example .env
# Edit .env with your XNS credentials and DB settings

# Start the Relayer
docker-compose up -d
```

### Configuration
```bash
# Key settings in .env:
XNS_ENDPOINT_URL=       # Your Relayer endpoint
XNS_ACCESS_KEY=         # From XNS portal (NEVER commit this)
XNS_SECRET_KEY=         # From XNS portal (NEVER commit this)
POSTGRES_URL=           # PostgreSQL connection string
CACHE_PATH=/mnt/nvme/cache  # Local NVMe cache directory
UPLOAD_WORKERS=60       # Match to CPU thread count (don't exceed)
ERASURE_DATA=48         # Data shards
ERASURE_PARITY=48       # Parity shards (48/48 = 2x redundancy)
```

### Performance Tuning
- `UPLOAD_WORKERS`: Set close to but not above CPU thread count
- `ERASURE_DATA:ERASURE_PARITY`: 30:60 = 3x redundancy (higher durability, more cost)
- Cache size: Set to expected peak upload volume (allows overnight drain)
- Regional provider selection reduces latency

---

## 🔌 S3 App Integrations

The Relayer is S3-compatible. Use these settings in any S3 application:

```
Endpoint:    https://<your-relayer-url>
Access Key:  <XNS_ACCESS_KEY>
Secret Key:  <XNS_SECRET_KEY>
Region:      us-east-1  (or any valid S3 region string)
```

### Compatible Apps (tested by XNS)
- **Backup**: Veeam, Commvault, Duplicati, Restic
- **File sync**: Rclone, CyberDuck, FileZilla Pro
- **Dev**: AWS SDK (any language), s3cmd, MinIO client
- **Media**: Jellyfin, Plex (media libraries)
- See [S3 App Setups](https://xns.tech/docs/index-s3/) for specific configs

---

## 📊 Cost & Revenue

As 5% owners of XNS, we have strategic interest in growing the network.

| Metric | Our Instance | AWS S3 |
|--------|-------------|--------|
| Throughput | 7+ Gbit/s | ~4 Gbit/s |
| Durability | 11 nines (verified math) | 11 nines (claimed) |
| Encryption | Client-side E2E | Server-side |
| Data sovereignty | Full | None |
| Provider lock-in | None | Full |

---

## 🔐 Security

- **Never commit credentials** — all keys in `.env` (gitignored)
- Client-side encryption: data is encrypted before leaving your network
- Smart contracts are public ledger — verifiable but data-blind
- Provider nodes cannot read your data (they only have encrypted shards)

---

## 📁 Repo Structure

```
xns-s3-storage/
├── README.md               # This file
├── .env.example            # Config template (no real values)
├── .gitignore              # Keeps secrets safe
├── docker-compose.yml      # Relayer stack
├── docs/
│   ├── ARCHITECTURE.md     # Deep dive into Relayer architecture
│   ├── HARDWARE.md         # Hardware sizing guide
│   ├── PERFORMANCE.md      # Tuning and benchmarks
│   └── INTEGRATIONS.md     # S3 app setup guides
├── scripts/
│   ├── setup.sh            # Initial setup script
│   ├── backup-meta.sh      # PostgreSQL metadata backup
│   └── health-check.sh     # Relayer health monitoring
├── monitoring/
│   └── prometheus/         # Metrics config
└── config/
    └── relayer.example.yml # Relayer config template
```

---

## 🔗 Resources

| Resource | URL |
|----------|-----|
| XNS Website | https://xns.tech |
| Documentation | https://xns.tech/docs/index-documents/ |
| S3 App Setups | https://xns.tech/docs/index-s3/ |
| Relayer Overview | https://xns.tech/relayer-overview/ |
| Durability Deep Dive | https://xns.tech/durability/ |
| Erasure Code Explainer | https://xns.tech/erasure-code-overview/ |
| Performance Benchmarks | https://xns.tech/upload-throughput-evaluation/ |
| ScPrime Network | https://scpri.me |

---

## 👥 Team

- **Project Lead**: Jacob V. Schmidt (CEO)
- **Infrastructure**: Freja (Chief Backend Hardcore Operations)
- **GitHub/Integrations**: Friday (SVP)

---

*BuildStella — 5% stakeholder in Xa Net Services*
