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
  ⚠️ skin-therm-adc = 100°C (HOT)
  ❌ camera-ftherm-adc = -40°C (FAULTY)
  ❌ conn-therm-adc = -40°C (FAULTY)

  Sensors: 58 OK, 1 hot, 2 faulty
  ❌ 2 sensor(s) faulty — service center

══════════════════════════════════════
  MEMORY
══════════════════════════════════════
  RAM: 7650MB total, 3389MB available ✅
  Swap: 2103MB / 4095MB (51%) ✅
  CMA: 39MB free / 224MB (82% used) ✅

══════════════════════════════════════
  STORAGE
══════════════════════════════════════
  /: 59G used / 110G (54%)
  /odm: 4.9G used / 5.4G (92%) ❌
  /system: 4.9G used / 5.4G (92%) ❌

══════════════════════════════════════
  BOOT ANALYSIS
══════════════════════════════════════
  Apps: 332 total (130 system + 58 privileged)
  ❌ 332 apps — slows boot
  Encryption: encrypted ⏱️

══════════════════════════════════════
  DEVICE HEALTH SCORE
══════════════════════════════════════
  Score: 70/100 — Good
```

### Score only
```
$ bash andro-diag.sh score

══════════════════════════════════════
  DEVICE HEALTH SCORE
══════════════════════════════════════
  Score: 70/100 — Good
```

### Thermal only
```
$ bash andro-diag.sh thermal

══════════════════════════════════════
  THERMAL SENSORS
══════════════════════════════════════
  ❌ camera-ftherm-adc = -40°C (FAULTY)
  ❌ conn-therm-adc = -40°C (FAULTY)

  Sensors: 60 OK, 0 hot, 2 faulty
  ❌ 2 sensor(s) faulty — service center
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

Start at **100**, then:

| Penalty | Reason |
|---|---|
| -5 per faulty sensor | Dead temperature sensor |
| -10 | CMA < 30MB free (camera may fail) |
| -10 | Available RAM < 1GB |
| -5 | > 300 apps installed |
| -10 | > 350 apps installed |
| -10 | Security patch older than 2024 |

**Ranges**: 70+ Good | 40-69 Fair | <40 Poor

---

## 📂 Projects using andro-diag

- [Adhi-hub07/andro-diag](https://github.com/Adhi-hub07/andro-diag) — Original

---

**Made by [Adhi-hub07](https://github.com/Adhi-hub07)**
