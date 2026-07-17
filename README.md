# Delivery

A last-mile logistics demo application that connects dispatchers, couriers, and customers through real-time chat and voice/video calling, powered by [CometChat](https://www.cometchat.com/).

---

## Architecture

| Directory | Stack | Role |
|-----------|-------|------|
| `backend/` | Node.js + Express + SQLite | REST API — auth, parcels, users |
| `web/`     | Angular | Dispatcher/admin web UI |
| `android/` | Android Compose (UI Kit v6) | Courier/customer Android app |
| `ios/`     | Swift (CometChat iOS SDK) | Courier/customer iOS app |

All clients authenticate against the backend REST API, then use the CometChat SDK/UI Kit directly for messaging and calling.

---

## CometChat integration

The following features are integrated across web and mobile:

- **Conversations list** — all existing 1-to-1 conversations for the logged-in user
- **Message thread** — full chat view with send, receive, and media support
- **Users list / new chat** — browse users and start a conversation
- **Voice and video calls** — 1-to-1 calling from the conversation thread on all platforms

### Credentials

CometChat credentials are **never hardcoded**. They are injected via environment/config files:

| Component | Variable | Where |
|-----------|----------|-------|
| Backend | `COMETCHAT_APP_ID`, `COMETCHAT_REGION`, `COMETCHAT_REST_API_KEY` | `backend/.env` |
| iOS | `COMETCHAT_APP_ID`, `COMETCHAT_AUTH_KEY`, `COMETCHAT_REGION` | `ios/.env` (Xcode scheme env vars) |
| Android | `cometchat.appId`, `cometchat.region`, `cometchat.authKey` | `android/local.properties` |

The web client receives CometChat credentials from the backend at login time — no separate web env var is required.

---

## Getting started

### Prerequisites

- Node.js ≥ 18
- Docker + Docker Compose (for the containerised stack)
- Android Studio with an Android emulator or physical device (Android)
- Xcode 15+ and CocoaPods (iOS)
- A CometChat app — create one at [app.cometchat.com](https://app.cometchat.com)

### 1 — Configure the backend

```bash
cd backend
cp .env.example .env
# Fill in COMETCHAT_APP_ID, COMETCHAT_REGION, COMETCHAT_REST_API_KEY
# Set a strong JWT_SECRET
# Do NOT commit .env
```

### 2 — Start the backend and web (Docker)

```bash
# From the repo root — starts backend (port 8080) and web (port 3000)
docker compose up -d
```

Seed demo accounts on first run:

```bash
docker compose exec backend npm run seed
```

Or run the backend locally without Docker:

```bash
cd backend
npm install
npm run seed   # once — creates the SQLite database and demo accounts
npm run dev    # nodemon, restarts on change
```

### 3 — Web (local dev)

```bash
cd web
cp .env.example .env   # adjust API_URL if needed
npm install
npm start              # serves at http://localhost:4200
```

### 4 — Android

Add your CometChat keys and the backend URL to `android/local.properties` (create from the example):

```
# android/local.properties  — do NOT commit
cometchat.appId=<your-app-id>
cometchat.region=us
cometchat.authKey=<your-auth-key>
API_URL=http://10.0.2.2:8080
```

Then open the `android/` directory in Android Studio and run the app, or use the Gradle wrapper:

```bash
cd android
./gradlew assembleDebug
```

### 5 — iOS

```bash
cd ios
cp .env.example .env   # fill in COMETCHAT_APP_ID, COMETCHAT_AUTH_KEY, COMETCHAT_REGION and API_URL
pod install
open DeliveryApp.xcworkspace
# Build and run from Xcode
```

---

## Demo accounts

The seed script creates the following accounts. All share the same password (printed to the console by `npm run seed`, following the convention `<Slug>@seed2026!`).

| Role | Email |
|------|-------|
| Admin | `admin@del.io` |
| Dispatcher | `dispatch@del.io` |
| Courier | `courier@del.io` |
| Customer | `customer@del.io` |

The seed also creates several parcels and pre-existing conversations between these accounts so the chat UI is populated on first login.

> **Do not use these passwords or accounts in production.**

---

## Notes

- **Voice/video calls on emulators**: call signalling works on emulators, but audio/video capture requires a physical device for a fully connected call experience.
- **Android emulator host mapping**: the Android emulator reaches the macOS host at `10.0.2.2`. Set `API_URL=http://10.0.2.2:8080` in `local.properties` when running against a local backend.
- **iOS Simulator**: the simulator can reach the macOS host at `localhost`. Set `API_URL=http://localhost:8080` in `ios/.env`.
- **Cleartext traffic**: the Android manifest enables `usesCleartextTraffic` for local development HTTP. Disable it (or use HTTPS) before any production build.
- **Demo login buttons**: the `ENABLE_DEMO_LOGINS` flag in web and mobile env files shows quick-fill buttons on the login screen. Set to `false`/`0` in production.
