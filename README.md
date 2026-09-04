# Coople ("Meet First, Match Later")

**Coople** is a proximity-driven social & dating platform engineered around real-world encounters. Unlike traditional swipe-based dating apps, Coople unlocks digital interaction only after physical micro-proximity ($\le 3.0$ meters via BLE RSSI) at verified partner venues.

---

## 🏗️ Repository Architecture

```
Coople/
├── coople_mobile/       # Flutter cross-platform mobile app (iOS, Android, Web)
├── Coople Web/          # React + Vite admin portal & technical specifications hub
├── coople_backend/      # Node.js + Express REST API with persistent SQLite database
└── Branding/            # App icons, color palettes, and design assets
```

---

## ⚡ Core Features

- **Hybrid Macro/Micro Proximity**:
  - **Tier 1 (Macro Anchor)**: GPS Geofencing (120m–250m radius around partner venues).
  - **Tier 2 (Micro Intersect)**: Bluetooth Low Energy (BLE) sub-3m verification using log-distance RF path loss.
- **Physical Gathering Formats with Strict Gender Quotas**:
  - **1 on 1 Meet**: 1 Man + 1 Woman maximum.
  - **2M + 2F Quad**: Double-date format (2 Men + 2 Women).
  - **Equal M/F Group**: 50/50 proportioned group gatherings.
- **Complete Dating Profile Schema**:
  - Verification badges, multi-photo gallery, voice prompts, conversation prompts.
  - Lifestyle and personality attributes (Zodiac, height, drinking, smoking, workout, pets).
  - Privacy controls: Date of Birth is never exposed directly; age and Zodiac are dynamically computed.
- **Persistent Backend Engine**:
  - SQLite WAL-mode database with full relational schema and foreign-key constraints.
  - REST endpoints for venues, meets, users, and proximity handshakes.

---

## 🚀 Getting Started

### 1. Backend Engine
```bash
cd coople_backend
npm install
npm run seed     # Seeds partner venues, profiles, and initial meets
npm start        # Runs on http://localhost:5000
```

### 2. Web Portal
```bash
cd "Coople Web"
npm install
npm run dev      # Runs on http://localhost:5173
```

### 3. Mobile App
```bash
cd coople_mobile
flutter pub get
flutter run      # Or flutter run -d chrome --web-port 5174
```
