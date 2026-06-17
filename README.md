# 📱 andro-diag

> **One-command Android diagnostics — thermal, memory, storage, boot, camera, security.**

```bash
curl -sL https://raw.githubusercontent.com/Adhi-hub07/andro-diag/main/andro-diag.sh | bash
```

---

## 🚀 Quick Usage

```bash
# Full device scan
bash andro-diag.sh all

# Check specific subsystem
bash andro-diag.sh thermal    # Temperature sensors
bash andro-diag.sh memory     # RAM + Swap + CMA
bash andro-diag.sh storage    # Partition usage
bash andro-diag.sh boot       # Boot time + dex2oat
bash andro-diag.sh apps       # Installed app list
bash andro-diag.sh network    # Network interfaces
bash andro-diag.sh camera     # Camera sensor health
bash andro-diag.sh security   # Root + encryption + patch
bash andro-diag.sh cleanup    # Find junk to remove

# Device health score
bash andro-diag.sh score
```

## 📋 What It Detects

| Category | Checks |
|---|---|
| 🔥 **Thermal** | Faulty sensors, overheating, dead temp zones |
| 🧠 **Memory** | RAM pressure, swap usage, CMA exhaustion |
| 💾 **Storage** | Full partitions (ODM/system), OTA risk |
| ⏱️ **Boot** | Dex verification, app count, encryption delay |
| 📷 **Camera** | CMA allocator, sensor temps |
| 🔒 **Security** | Patch age, root type, bootloader state |

## 🏥 Health Score

```
$ bash andro-diag.sh score
──────────────────────────────
  DEVICE HEALTH SCORE
──────────────────────────────
  Score: 75/100 — Fair
──────────────────────────────
```

## 🔧 Install

```bash
# One-liner
curl -sL https://raw.githubusercontent.com/Adhi-hub07/andro-diag/main/andro-diag.sh -o andro-diag.sh && chmod +x andro-diag.sh

# Or clone
git clone https://github.com/Adhi-hub07/andro-diag.git
cd andro-diag
bash andro-diag.sh all
```

## 🧪 Requirements

- Android device with Termux (or any Linux shell)
- Root access for full sensor/storage data (optional — most checks work without it)

---

**Made by [Adhi-hub07](https://github.com/Adhi-hub07)**
