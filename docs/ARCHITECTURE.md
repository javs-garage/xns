# Architecture — XNS S3 Storage

## System Overview

```
┌─────────────────────────────────────────────────────────┐
│                   CLIENT APPLICATIONS                    │
│   (Veeam / Commvault / Rclone / AWS SDK / s3cmd / etc)  │
└────────────────────────┬────────────────────────────────┘
                         │ S3 Protocol (HTTPS)
                         ▼
┌─────────────────────────────────────────────────────────┐
│                    XNS RELAYER (On-Prem)                 │
│                                                          │
│  ┌──────────┐  ┌────────────┐  ┌─────────────────────┐  │
│  │ S3 API   │  │ Encryption │  │  Erasure Coding     │  │
│  │ Handler  │→ │ (E2E AES)  │→ │  (48/48 default)    │  │
│  └──────────┘  └────────────┘  └──────────┬──────────┘  │
│                                           │              │
│  ┌──────────────────┐  ┌──────────────────┤              │
│  │   PostgreSQL DB  │  │   NVMe Cache     │              │
│  │  - Shard maps    │  │  - Upload buffer │              │
│  │  - User metadata │  │  - Small file    │              │
│  │  - Bucket info   │  │    staging       │              │
│  │  - Credentials   │  └──────────────────┘              │
│  └──────────────────┘                    │              │
└──────────────────────────────────────────┼──────────────┘
                                           │ Shards
                                           ▼
┌─────────────────────────────────────────────────────────┐
│                  SCPRIME NETWORK                         │
│                                                          │
│  Provider A   Provider B   Provider C   Provider D  ... │
│  (Home/Biz)   (Home/Biz)   (Home/Biz)   (Home/Biz)     │
│                                                          │
│  ← Smart contracts on blockchain track all storage →     │
│  ← Active Repair auto-re-uploads at-risk shards →       │
└─────────────────────────────────────────────────────────┘
```

## Component Deep Dives

### Relayer

The heart of our instance. Responsibilities:
1. **S3 API** — accepts standard S3 calls (PutObject, GetObject, ListBuckets, etc.)
2. **Encryption** — client-side AES encryption before data leaves our network
3. **Erasure Coding** — splits 4MB sectors into data+parity shards using Reed-Solomon
4. **Upload Distribution** — distributes shards across Provider nodes (parallel workers)
5. **Metadata Management** — PostgreSQL stores shard locations, bucket configs, credentials
6. **Caching** — NVMe local cache allows fast client uploads; drains to network asynchronously

**Scaling knob: `UPLOAD_WORKERS`**
- Each worker = one erasure-coded row being uploaded simultaneously
- Scale to match CPU threads (don't exceed)
- 60 workers on 64-thread CPU: ~7 Gbit/s throughput

### Erasure Coding

```
Original file (120 MB, example)
     │
     ▼
[Row 1: 120 MB] → Split into 48 × 4MB data sectors
                → Encode 48 × 4MB parity sectors
                → 96 sectors distributed to 96 different Providers
     │
[Row 2: ...]   → Same process
     ...

Recovery: any 48 of 96 sectors sufficient to reconstruct the row
```

**Default (48/48):**
- 2x redundancy — 48 Providers can fail simultaneously
- Storage overhead: 2x

**Alternative (30/60):**
- 3x redundancy — 60 Providers can fail simultaneously
- Storage overhead: 3x
- Higher durability, more cost

### PostgreSQL Database

Stores:
- **Shard maps**: which shards → which Providers
- **User metadata**: per-user storage accounts
- **Bucket metadata**: bucket names, policies, ACLs
- **Credentials**: Endpoint Access/Secret keys (hashed)
- **Small files** (<256 bytes): stored directly in DB (too small to shard)

### Local Cache

- Upload staging area — clients upload at local network speed
- Erasure coding happens from cache before distribution to Providers
- Enables "upload now, drain overnight" workflows
- Future: hot-file caching for frequently accessed objects

### ScPrime Network + Conductor

- **Conductor**: XNS central coordinator — matches customers with Providers, creates contracts
- **Smart contracts**: blockchain-backed, audit trail of storage commitments
- **Storage proofs**: Providers must regularly prove they still hold data (Merkle proofs)
- **Active Repair**: when `life_expectancy` of a Provider drops below threshold, data is proactively migrated

### Durability: 11 Nines

XNS uses dynamic programming to calculate real-time durability:
1. Each Provider gets a `life_expectancy` value based on historical Merkle proof and renewal failures
2. Repairmonitor aggregates failure probabilities across all Providers holding our data
3. If aggregate probability of loss > (1 - 11 nines threshold), Active Repair kicks in
4. Data migrated from weak Providers to strong ones automatically

Unlike AWS's "availability zone" approach (3 datacenter copies), our durability is mathematically verifiable with zero replication.
