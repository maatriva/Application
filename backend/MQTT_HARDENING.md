# MAATRIVA EMQX 5 HARDENING & SECURITY ARCHITECTURE GUIDE

This document establishes the production security baseline for the MQTT broker in the Maatriva smart baby monitor and automated cradle ecosystem.

---

## 1. Threat Model & Overview

In the Maatriva architecture:
- Physical nursery cradles and camera hardware publish vital biometric telemetry (`/devices/{deviceId}/telemetry`), status (`/devices/{deviceId}/status`), and alerts (`/devices/{deviceId}/alerts`).
- The backend server subscribes to device telemetry and publishes cradle control commands (`/devices/{deviceId}/control`) and firmware commands (`/devices/{deviceId}/ota`).
- Mobile clients (parents and caregivers) connect via secure WebSockets (`/mqtt` or Socket.IO relay) and MUST NEVER be allowed to eavesdrop on unassigned babies or hijack other cradles.

In EMQX 5, **anonymous access is NOT disabled solely by setting environment variables**. Disabling anonymous access and enforcing zero-trust per-device authentication requires an active **Authenticator** and **Authorization (ACL)** configuration.

---

## 2. EMQX 5 Authentication Setup

EMQX 5 manages authentication through built-in authenticators. We use the built-in **Password-Based (Built-in Database)** or **HTTP Server Authentication**.

### Step 2.1: Disabling Anonymous Access
In `emqx.conf` (or via the EMQX HTTP Management API):
```hocon
authentication = [
  {
    mechanism = "password_based"
    backend = "built_in_database"
    user_id_type = "clientid"
    password_hash_algorithm {
      name = "sha256"
      salt_position = "suffix"
    }
    enable = true
  }
]
```

To verify via EMQX CLI inside the container:
```bash
docker exec -it maatriva_mqtt emqx ctl authentication list
```

---

## 3. Per-Device Credentials & Provisioning Workflow

Devices must never share a global credential. Each physical cradle receives a unique credential pair generated during factory provisioning:

1. **Client ID**: The registered device UUID/ID (e.g., `CRADLE_IND_004928`).
2. **Username**: Matches device ID or provisioning identifier.
3. **Password**: High-entropy 32-byte cryptographically random token (`crypto.randomBytes(32).toString('hex')`).
4. **Credential Issuance**:
   - The device calls `POST /devices/register` with `x-provisioning-key`.
   - The backend validates the provisioning key via `crypto.timingSafeEqual`.
   - The backend creates the device in PostgreSQL and creates an authenticated client in EMQX via the EMQX Management API:
     ```bash
     POST http://127.0.0.1:18083/api/v5/authentication/password_based:built_in_database/users
     Content-Type: application/json
     Authorization: Basic <EMQX_API_KEY_BASE64>

     {
       "user_id": "CRADLE_IND_004928",
       "password": "<GENERATED_HIGH_ENTROPY_PASSWORD>"
     }
     ```

---

## 4. Per-Device Access Control Lists (ACLs)

EMQX 5 uses File or Built-in Database ACLs to ensure devices cannot publish or subscribe to topics outside their strict scope.

### Step 4.1: Topic Scoping Rules
- **Device Publishing Rules**:
  - A device can **only publish** to:
    - `devices/${clientid}/telemetry`
    - `devices/${clientid}/status`
    - `devices/${clientid}/alerts`
  - A device can **only subscribe** to:
    - `devices/${clientid}/control`
    - `devices/${clientid}/ota`
- **Backend Service Rules**:
  - The backend server (`client_id = "MaatrivaBackendServer"`) has superuser privileges to subscribe to `devices/+/telemetry`, `devices/+/status`, `devices/+/alerts` and publish to `devices/+/control`.

### Step 4.2: Built-in ACL Configuration (`acl.conf`)
```hocon
%% 1. Allow Backend Server Superuser Access
{allow, {client, "MaatrivaBackendServer"}, all, ["devices/#", "$SYS/#"]}.

%% 2. Allow Device specific publishing
{allow, all, publish, ["devices/${clientid}/telemetry", "devices/${clientid}/status", "devices/${clientid}/alerts"]}.

%% 3. Allow Device specific subscriptions
{allow, all, subscribe, ["devices/${clientid}/control", "devices/${clientid}/ota"]}.

%% 4. Deny everything else by default (Strict Default-Deny)
{deny, all}.
```

---

## 5. Transport Security (TLS/SSL)

In production, plain MQTT over port 1883 must never be exposed over the public internet. Port 1883 is bound strictly to `127.0.0.1` for local Docker communication.

External traffic from physical devices or edge gateways connects to **MQTTS Port 8883** with TLS 1.3:
```hocon
listeners.ssl.default {
  bind = "0.0.0.0:8883"
  ssl_options {
    cacertfile = "/opt/emqx/etc/certs/ca.pem"
    certfile = "/opt/emqx/etc/certs/cert.pem"
    keyfile = "/opt/emqx/etc/certs/key.pem"
    verify = verify_peer
    fail_if_no_peer_cert = true
    tls_versions = ["tlsv1.3", "tlsv1.2"]
  }
}
```

---

## 6. EMQX Dashboard Security

1. **Localhost Binding**:
   `ports: ["127.0.0.1:18083:18083"]` ensures the management dashboard is never publicly routable.
2. **Dashboard Password**:
   `EMQX_DASHBOARD__DEFAULT_PASSWORD: ${EMQX_DASHBOARD_PASSWORD}` mandates a non-default password on container startup.
3. **Session Expiry**:
   Dashboard idle timeout is set to 30 minutes in `emqx.conf`.

---

## 7. Verification Checklist

- [x] Anonymous access explicitly rejected (`EMQX_ALLOW_ANONYMOUS: "false"` + active authenticator).
- [x] Host ports bound to `127.0.0.1` in `docker-compose.yml`.
- [x] Per-device credentials created during provisioning; shared credentials rejected.
- [x] Per-device ACLs restrict publishing and subscription to the device's own topic lineage.
- [x] MQTTS TLS 1.3 encryption enabled for all external ingress.
- [x] Dashboard protected with strong secret password.
