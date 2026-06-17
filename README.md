# 📱 andro-diag

**Android diagnostics in one command** — thermal sensors, memory pressure, storage health, boot analysis, camera CMA, security audit, and a device health score.

```bash
curl -sL https://raw.githubusercontent.com/Adhi-hub07/andro-diag/main/andro-diag.sh | bash
```

---

## 🔧 Commands

| Command | What it does |
|---|---|
| `bash andro-diag.sh all` | Full device scan (everything below) |
| `bash andro-diag.sh thermal` | Check all temperature sensors for faults |
| `bash andro-diag.sh memory` | RAM pressure, swap usage, CMA exhaustion |
| `bash andro-diag.sh storage` | Partition usage & ODM/system full warnings |
| `bash andro-diag.sh boot` | Boot time analysis — dex2oat, app count, encryption |
| `bash andro-diag.sh apps` | List all installed user + system apps |
| `bash andro-diag.sh network` | Network interface states & DNS |
| `bash andro-diag.sh camera` | Camera sensor temperature & CMA allocator |
| `bash andro-diag.sh security` | Root status, encryption, patch level, bootloader |
| `bash andro-diag.sh cleanup` | Find safe-to-remove cached junk |
| `bash andro-diag.sh score` | Overall device health score (0-100) |
| `bash andro-diag.sh -h` | Show help |

---

## 🧪 Example Output

### Full scan
```
$ bash andro-diag.sh all

══════════════════════════════════════
  ANDRO-DIAG — FULL SYSTEM REPORT
══════════════════════════════════════
  Vivo 1920 | Android 12
  Kernel: 6.17.0 | Uptime: 2 min
  Load: 0.12 0.07 0.02

══════════════════════════════════════
  THERMAL SENSORS
══════════════════════════════════════
  ✅ pmi632-tz = 37°C
  ❌ skin-therm-adc = 100°C (FAULTY)
  ❌ conn-therm-adc = -40°C (UNUSABLE)
  ✅ cpu-1-0-usr = 64°C
  ❌ 4 sensor(s) faulty

══════════════════════════════════════
  MEMORY
══════════════════════════════════════
  RAM: 7649MB total, 3102MB available ✅
  Swap: 2192MB / 4194MB used (52%) ⚠️
  CMA: 1MB free / 229MB (99% used) ❌

══════════════════════════════════════
  DEVICE HEALTH SCORE
══════════════════════════════════════
  Score: 35/100 — Poor
```

### Score only
```
$ bash andro-diag.sh score

══════════════════════════════════════
  DEVICE HEALTH SCORE
══════════════════════════════════════
  Score: 35/100 — Poor
```

### Thermal only
```
$ bash andro-diag.sh thermal

══════════════════════════════════════
  THERMAL SENSORS
══════════════════════════════════════
  ✅ pmi632-tz = 37°C
  ✅ pm6125-tz = 37°C
  ❌ skin-therm-adc = 100°C
  ❌ conn-therm-adc = -40°C
  ✅ cpu-1-0-usr = 64°C
```

---

## 📥 Install

```bash
# One-liner (run direct)
curl -sL https://raw.githubusercontent.com/Adhi-hub07/andro-diag/main/andro-diag.sh | bash

# Download to device
curl -sL https://raw.githubusercontent.com/Adhi-hub07/andro-diag/main/andro-diag.sh -o andro-diag.sh
chmod +x andro-diag.sh
./andro-diag.sh all

# Clone repo
git clone https://github.com/Adhi-hub07/andro-diag.git
cd andro-diag
bash andro-diag.sh all
```

---

## ⚙️ Requirements

| Requirement | Needed for | Optional? |
|---|---|---|
| Termux / Linux shell | Running the script | Required |
| Root access | Full thermal zones, all partitions | Optional (most checks work without) |
| Busybox | Some `find` features | Optional |

---

## 🏥 Scoring Logic

| Penalty | Reason |
|---|---|
| -10 per faulty sensor | Dead temperature sensor |
| -15 | CMA < 50MB free (camera will fail) |
| -15 | Available RAM < 1GB |
| -10 | > 300 apps installed |
| -10 | Security patch older than 2024 |

---

## 📂 Projects using andro-diag

- [Adhi-hub07/andro-diag](https://github.com/Adhi-hub07/andro-diag) — Original

---

**Made by [Adhi-hub07](https://github.com/Adhi-hub07)**
