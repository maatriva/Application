# Maatriva Security Architecture & Policy

## 1. Overview & Threat Model
Maatriva is an IoT-enabled smart nursery platform providing continuous vital sign monitoring, automated smart cradle control, real-time WebRTC audio/video feeds, and AI-driven pediatric health insights. 

Due to the sensitivity of infant biometric data, audio/video streams, and physical actuation of cradle hardware, Maatriva employs a zero-trust, defense-in-depth security model across the backend services, MQTT message broker, WebSocket communication channels, and mobile client applications.

---

## 2. Authentication Architecture

### 2.1 Password Hashing & Key Derivation
- Passwords are encrypted using **Argon2id** (or industry-standard multi-round bcrypt with minimum cost factor 12).
- Plaintext passwords are never logged, persisted in cache, or returned in any API response.
- Password minimum complexity requires at least 8 characters including uppercase, lowercase, numbers, and symbols.

### 2.2 Registration Privilege Escalation Prevention (A1)
- The public registration endpoint (`POST /auth/register`) strictly accepts only `PARENT` and `CAREGIVER` roles.
- `RegisterSchema` validation strips or rejects attempts to specify `ADMIN` or `DOCTOR` roles, throwing HTTP 400 Bad Request.
- If the role parameter is omitted, it defaults securely to `PARENT`.
- Defense-in-depth validation inside `auth.service.ts` explicitly asserts that privileged roles (`ADMIN`, `DOCTOR`) cannot be provisioned via public registration.
- `ADMIN` accounts can only be provisioned via command-line database seeds (`npm run seed:admin`) with strict credentials.
- `DOCTOR` accounts can only be provisioned by authenticated administrators.

### 2.3 Brute Force & Rate Limiting
- Public authentication endpoints (`/auth/login`, `/auth/register`, `/auth/forgot-password`) enforce strict IP-based rate limiting via Express rate limiters.
- Repeated authentication failures trigger exponential backoff and temporary IP bans.

---

## 3. Authorization & Access Control

### 3.1 Centralized Baby Access Resolution (`resolveBabyAccess`)
All baby-specific resources, telemetry, controls, and streaming channels enforce access control via `resolveBabyAccess(userId, babyId)` in `backend/src/services/accessControl.ts`:
1. **Parent Ownership**: If the requesting user is the registered parent of the baby (`baby.parentId === userId`), full access is granted with all permissions (`canViewVitals: true`, `canViewCamera: true`, `canControlCradle: true`, `canManageCaregivers: true`).
2. **Caregiver Delegated Access**: If the user is a caregiver, access is validated against active, non-expired `CaregiverAccess` records. Permissions are granularly checked per action:
   - `canViewVitals`: Required to access biometric feeds, history, and status.
   - `canViewCamera`: Required to subscribe to WebRTC video/audio feeds.
   - `canControlCradle`: Required to send cradle rocking, lullaby, or soothing commands.
   - `canManageCaregivers`: Restricted exclusively to primary parents.
3. **Cross-Tenant Isolation**: Any attempt by a user to access a baby without explicit parent ownership or an active caregiver grant is rejected immediately with HTTP 403 Forbidden.

---

## 4. WebSocket & Real-Time Communication Security

### 4.1 Connection & Handshake Authentication (A2)
- WebSockets require authentication at connection time using JWT bearer tokens passed via headers or auth query parameters.
- Unauthenticated WebSocket connection attempts are terminated before socket creation.

### 4.2 Room Join & Event Authorization
- Clients cannot arbitrarily subscribe to rooms. When a socket emits `join:baby` or `join-room` with a `babyId`, `resolveBabyAccess` executes before socket room assignment.
- Unauthorized join requests emit an `error` event and drop the socket from the room.
- WebRTC signaling events (`webrtc:offer`, `webrtc:answer`, `webrtc:ice-candidate`) enforce `canViewCamera` permission check. Offers from users lacking camera permissions are dropped with security audit logging.
- Telemetry ingestion from devices requires device-level authentication; unauthenticated telemetry ingestion is rejected unless `env.isDebugEnabled === true` (which is strictly forbidden in production).

---

## 5. Token Lifecycle & Query Parameter Restrictions

### 5.1 Access & Refresh Tokens
- **Access Tokens**: Short-lived (15 minutes), signed with `JWT_SECRET` (minimum 32-byte high-entropy key).
- **Refresh Tokens**: Stored in HTTP-only, Secure, SameSite cookies or secure storage with 7-day expiration and automatic rotation.
- **Revocation**: Logging out invalidates the refresh token family.

### 5.2 Query String Token Restrictions (A6)
- Passing JWTs via `?token=` query parameters is **strictly restricted** to media endpoints requiring browser `<img>` or `<video>` streaming (`GET /uploads/*`).
- Any attempt to use `?token=` query authentication on sensitive API routes (`/api/*`, `/auth/*`, `/devices/*`, `/babies/*`) is **explicitly rejected with HTTP 401 Unauthorized**.

---

## 6. Device Security & Provisioning

### 6.1 Device Provisioning Key (A5)
- Device registration (`POST /devices/register`) requires an `x-provisioning-key` header.
- The key is validated in constant time using `crypto.timingSafeEqual` against the pre-shared secret `DEVICE_PROVISIONING_KEY`.
- If `DEVICE_PROVISIONING_KEY` is not configured in production, registration requests fail closed with HTTP 503 Service Unavailable.
- When an invalid or missing key is provided, the server responds with HTTP 401 Unauthorized.

### 6.2 Silent Device Watchdog (A7)
- A background watchdog service runs every 60 seconds.
- Devices marked `ONLINE` with `lastSeen` older than 3 minutes are atomically transitioned to `OFFLINE` using atomic database transactions.
- The service creates an alert (`severity: danger`, `type: device_offline`) with parent-friendly guidance ("Please check cradle power and Wi-Fi"), broadcasts the status over WebSockets, and dispatches urgent FCM push notifications.
- Race conditions and duplicate alerts are prevented using atomic update queries (`updateMany`).

---

## 7. Media & Recording Storage Protection (A4)

### 7.1 Path Traversal Prevention
- `GET /uploads/recordings/:filename` resolves paths strictly using `path.resolve`.
- Filenames containing path traversal tokens (`..`, `/`, `\`) or null bytes (`%00`) are rejected.
- The resolved path is verified to ensure it resides strictly within the configured storage directory:
  ```typescript
  if (!resolvedPath.startsWith(path.resolve(RECORDINGS_DIR))) {
    return res.status(403).json({ error: "Access denied" });
  }
  ```

### 7.2 Database Ownership Validation
- Each recording request looks up the corresponding `MusicTrack` record via `storageUrl`.
- If no track exists in the database, the server returns HTTP 404 Not Found.
- If the track belongs to a private user recording (`ownerId !== null`), access is granted **only** if the requester is the recording owner or an authorized caregiver of the owner's baby.
- Unauthorized requests return HTTP 403 Forbidden.

---

## 8. Mobile Client Security (Flutter)

### 8.1 QR Code Invitation Integrity (B1)
- QR codes for joining shared baby accounts contain only `inviteToken` and `babyId`.
- The client completely ignores any server URL specified inside QR codes, routing all API requests strictly through `ApiConfig.baseUrl`.
- Dynamic base URL mutations from QR codes are permanently disabled.
- Sensitive invite tokens are never logged to console or device debug logs.

### 8.2 Client-Side Access Control (B2)
- Caregiver permissions (`canViewCamera`, `canControlCradle`, `canViewVitals`) are verified locally in Riverpod state before rendering interactive UI controls.
- Restricted buttons (camera feed, cradle rocker toggle) are gracefully hidden or disabled with clear permission tooltips.
- The client never relies on UI hiding alone; backend APIs and WebSockets enforce identical checks.

### 8.3 Screen Security & Sensitive Data Protection (B3)
- Screens containing live camera video, baby vitals, and personal medical data enable OS-level window security (`FLAG_SECURE` on Android).
- Prevents unauthorized background screen capture, task switcher thumbnail retention, and screen recording.

### 8.4 Network Security & In-Memory Secrets (B4)
- Plaintext HTTP is disabled in production builds via Android Network Security Config (`cleartextTrafficPermitted="false"`).
- In-memory JWT access tokens and sensitive encryption keys are stored securely using `flutter_secure_storage` (backed by Android Keystore and iOS Keychain).

---

## 9. AI Safety & Clinical Disclaimers (A10)

- Every AI health insight and sleep report response includes mandatory clinical disclaimers.
- AI reports are explicitly labeled as informational wellness insights, not medical diagnoses.
- Incomplete AI responses are discarded; the system never fabricates default health scores or vitals.
- Parents are guided to contact emergency services or their pediatrician if vital anomalies occur.

---

## 10. Vulnerability Disclosure & Incident Response

To report potential security vulnerabilities in Maatriva, contact the security team:
- **Email**: `security@maatriva.com`
- **PGP Fingerprint**: `E4A2 9B81 33C1 77D9 42F0  81C3 90AA B844 1928 EF10`
- **SLA**: Initial acknowledgment within 24 hours; remediation within 72 hours for critical vulnerabilities.
