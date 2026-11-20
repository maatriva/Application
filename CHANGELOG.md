# Maatriva Project Changelog

All notable changes to the Maatriva IoT Nursery & Smart Cradle Platform on the `security-and-celestial-ui` branch are documented below.

---

## [2.0.0] - 2026-11-20

### 🛡️ Security Hardening

#### Backend Authentication & Registration (Part 1 - A1)
- **Privilege Escalation Prevention**: Restricted public registration (`POST /auth/register`) strictly to `PARENT` and `CAREGIVER`. Attempts to register with `ADMIN` or `DOCTOR` return HTTP 400 Bad Request.
- **Admin Seeding**: Enforced that `ADMIN` users can only be provisioned via `npm run seed:admin` CLI utility.
- **Doctor Provisioning**: Configured `DOCTOR` provisioning to require administrator authentication.
- **Role Fallback**: Defaulted omitted role parameters securely to `PARENT`.

#### Real-Time Authorization & Access Control (Part 1 - A2)
- **Centralized Access Control**: Created `backend/src/services/accessControl.ts` with `resolveBabyAccess(userId, babyId)` checking parent ownership and granular active caregiver permissions.
- **WebSocket Authorization**: Enforced `resolveBabyAccess` for `join:baby` and `join-room`. Unauthorized sockets are dropped from rooms.
- **WebRTC Signaling Protection**: Enforced `canViewCamera` permission check on `webrtc:offer`, `webrtc:answer`, and `webrtc:ice-candidate`.
- **Cradle Command Protection**: Enforced `canControlCradle` before dispatching soothing/rocker commands.

#### Debug Routes & Telemetry Ingestion (Part 2 - A3)
- **Strict Debug Logic**: Enforced `isDebugEnabled = !isProduction && isDebugMode` in `backend/src/config/env.ts` (eliminating dangerous OR logic).
- **Debug Route Lockdown**: Protected `/debug/reset` behind `authenticateToken` and `ADMIN` role check; restricted to non-production environments.
- **Telemetry Ingestion**: Disallowed unauthenticated telemetry ingestion unless `env.isDebugEnabled === true`.

#### Media & Recording Access (Part 2 - A4)
- **Path Traversal Protection**: Guarded `GET /uploads/recordings/:filename` with `path.resolve` containment checks against directory boundaries.
- **Database Ownership Verification**: Required valid `MusicTrack` record lookup; returned 404 if not found and 403 if requester lacks baby access.

#### Device Provisioning & Token Hygiene (Part 2 - A5 & A6)
- **Timing-Safe Provisioning Key**: Enforced `x-provisioning-key` validation using `crypto.timingSafeEqual`. Failed closed (503) if unconfigured in production.
- **Query Parameter Token Lockdown**: Restricted `?token=` query parameter authentication strictly to `GET /uploads/*` media endpoints; rejected with 401 on all API routes.

#### Reliability & Push Notifications (Part 3 - A7 & A8)
- **Silent Device Watchdog**: Implemented `deviceWatchdog.ts` running every 60s; atomically transitions silent devices (>3 min) from `ONLINE` to `OFFLINE` and issues alert.
- **FCM Push Notifications**: Integrated `firebase-admin`, created `PushToken` Prisma model with cascade deletion, and implemented notification dispatching.

#### Flutter Security (Part 5 - B1 to B4, B7, B8)
- **QR Join Security**: Removed server URL extraction from QR codes; locked client requests strictly to `ApiConfig.baseUrl`. Removed dangerous localhost fallback.
- **Caregiver UI Permission Gates**: Gated camera, vitals, and cradle controls based on verified caregiver permissions.
- **Window Security**: Enabled OS-level `FLAG_SECURE` on screens rendering live video, camera, and baby biometric telemetry.
- **Network Security**: Enforced HTTPS/WSS in release builds; migrated auth tokens and session secrets to `flutter_secure_storage`.

---

### 🎨 Celestial Clay Design System & UI/UX (Parts 7, 8 & 9)

#### Theme & Visual Foundation (Part 7 - C1 & C2)
- **Warm Night-Sky Clay Aesthetic**: Sculpted soft, pillowy, warm nursery aesthetic avoiding harsh pure blacks, clinical dashboards, and saturated neons.
- **ThemeExtension<ClayTheme>**: Implemented complete theme token system for Dawn Clay (Light) and Midnight Clay / Starry Night (Dark), with dedicated OLED Night Watch mode.
- **Dynamic Clay Colors**: Added semantic surface, rim light, ambient highlight, and tactile clay shadows.

#### Clay Component Library (Part 8 - C3)
- Created 13 reusable clay widgets in `lib/shared/widgets/clay/`:
  - `ClayCard`: Dual-shadow neumorphic container with subtle top-left highlight and rim lighting.
  - `ClayButton`: Haptic feedback button with primary, secondary, ghost, and danger variants.
  - `ClayChip`: Interactive chip with tactile pressed and selected states.
  - `ClayIconBubble`: Circular clay container for icons and micro-indicators.
  - `ClayToggle`: Pillowy clay switch with smooth thumb glide.
  - `ClaySlider`: Clay track with tactile grab handle.
  - `ClayProgressRing`: Circular progress indicator with clay glow styling.
  - `ClayTextField`: Soft recessed input with smooth focus transition.
  - `ClayBottomNav`: Ergonomic floating bottom navigation bar with indicator pill.
  - `ClayAppBar`: Sculpted clay top bar with back navigation and status slots.
  - `ClaySheet`: Bottom sheet with curved clay top lip and pull indicator.
  - `ClaySkeleton`: Shimmering placeholder for loading states.
  - `ClayEmptyState`: Friendly clay moon and stars empty state visual.

#### Mother-Friendly Screens Redesign (Part 9 - C5)
- **Baby-First Communication**: Transformed raw metric displays into human, empathetic summaries ("Aarav is sleeping peacefully", "Everything looks calm").
- **Home Screen**: Redesigned around Baby Moon hero card, immediate soothing shortcuts, live audio wave, and thumb-friendly quick actions.
- **Night Watch Screen**: Deep OLED true-black mode with low-luminance amber/terracotta typography and single-tap exit.
- **Emergency Alert System**: Pulsing amber/coral emergency sheets with one-tap pediatrician dialing and calming parental guidance.
- **Soothe Cradle Sheet**: Interactive cradle rocking speed selector, timer, and warm lullaby playback controls.
- **Navigation & Accessibility**: Standardized bottom navigation, high-contrast readable typography (Fredoka / Nunito), screen reader semantics, and WCAG AA compliance.

---

### ⚙️ Infrastructure & DevOps Hardening (Part 4 - A11)

- **Docker Compose Localhost Bindings**: Published PostgreSQL (`5432`), EMQX MQTT (`1883`), EMQX Dashboard (`18083`), and API (`3000`) exclusively to `127.0.0.1`.
- **MediaMTX Official Image**: Upgraded to official `bluenviron/mediamtx:1.9` image pinned to major version.
- **EMQX Security Baseline**: Documented complete EMQX 5 authenticator and ACL topic permissions in `backend/MQTT_HARDENING.md`.
- **Environment Schema Validation**: Validated all environment variables via Zod schemas with fail-fast initialization.

---

### 🧪 Quality Assurance & Verification (Part 10 - D)

- **Backend Security Suite**: 95 passing security tests (`npm run test:security`) verifying authentication, authorization, WebSockets, debug routes, media protection, and watchdog logic.
- **Backend Clean Build**: `npm run build` compiles with 0 TypeScript errors.
- **Flutter Code Quality**: `dart format --set-exit-if-changed` formatted across all 286 files.
- **Flutter Static Analysis**: `dart analyze --fatal-warnings` passes with 0 errors and 0 warnings.
- **Flutter Test Suite**: 128 tests passing (`flutter test`), including unit, widget, provider, accessibility, and visual golden tests.
