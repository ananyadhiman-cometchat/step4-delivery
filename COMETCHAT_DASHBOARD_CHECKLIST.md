# CometChat Dashboard Checklist — `del` (Delivery) use case

App: **step4-del** · APP_ID `168092550e16310fb` · region `us`
Provisioned via Management API (`https://apimgmt.cometchat.io`) using account automation key/secret.

The items below could **not** be completed with the available automation credentials /
environment values and require manual action in the dashboard (or a later pipeline step that
supplies the missing values). Each is a finding.

## 1. Voice & Video Calling (from safe union: "Calls")
- **Status:** NOT enabled via API.
- **Why:** There is no `calling`/`calls` extension (`POST /apps/{id}/extensions` returns
  *"extension … does not exist"*), and the Management **Settings** API exposes no calling
  on/off toggle among the app's 28 settings keys. Voice & Video Calling is a core plan
  feature (the Calls SDK works without an extension toggle).
- **Action:** In the dashboard, open **step4-del → Extensions / Calls** and confirm Voice &
  Video Calling is enabled for this app (enable if the plan requires an explicit opt-in).

## 2. Webhook URL + auth secret
- **Status:** NOT configured.
- **Why:** `COMETCHAT_WEBHOOK_URL` and `COMETCHAT_WEBHOOK_SECRET` are empty in the pipeline
  env (`.env.pipeline`). The create-webhook API requires a non-empty `webhookURL`.
- **Action:** Once a public HTTPS webhook endpoint + basic-auth secret exist, create the
  webhook: `POST https://apimgmt.cometchat.io/apps/168092550e16310fb/webhooks`
  with `{id, name, webhookURL, useBasicAuth:true, username, password, enabled:true}`
  (header `X-Webhook-Version: 2`). Or add it under **Dashboard → Webhooks**.

## 3. Push notification keys (FCM / APNs)
- **Status:** NOT registered.
- **Why:** `COMETCHAT_FCM_SERVER_KEY`, `COMETCHAT_APNS_KEY_ID`, `COMETCHAT_APNS_TEAM_ID`
  are all empty in env, and no `.p8`/`.p12` certificate was provided/reachable.
- **Action:** Add credentials under **Dashboard → Notifications → Push**, or via the
  Management push-notification extension endpoints
  (`.../extensions/push-notification/*`, incl. p8/p12 certificate upload) once keys exist.

---
### Completed by automation (for reference)
- App `step4-del` created (dedicated to `del`; not shared).
- Extensions enabled: `document`, `whiteboard` (Collaborative), `reactions` (Reactions),
  `image-moderation` (AI Moderation).
- Credentials written to git-ignored `.env.cometchat` + `cometchat-app-config.json`.
