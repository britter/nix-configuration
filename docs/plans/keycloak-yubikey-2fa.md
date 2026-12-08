# Keycloak YubiKey 2FA rollout

**Status:** planning

Goal: harden Keycloak (`account.ritter.family`, realm `homelab`) as the SSO gate for the homelab. This matters most for Forgejo (planned future GitOps source) and also covers Proxmox, Home Assistant, Beszel, and any other service gated by the realm.

This plan covers the Keycloak-side authentication policy. It does not cover YubiKey provisioning, LUKS, SSH, SOPS, or account enrollment outside Keycloak.

## Target behavior

- `bene`: password + YubiKey touch on every login. The YubiKey is enrolled as a WebAuthn **second-factor** credential (`webauthn` stack). All three YubiKeys are enrolled (primary, backup, off-site).
- `alina`: passwordless passkey login (`webauthn-passwordless` stack), no 2FA ceremony.
- A user with neither credential: password alone (accepted; family-class blast radius).
- Keycloak break-glass admin route is documented in `docs/homelab.md`.

Non-goals: Vaultwarden passkey vault unlock (deferred until a stable Vaultwarden release supports PRF unlock on real hardware); Tailscale device approval / Tailnet Lock (tracked in `docs/ideas/security-hardening.md`).

## Current state

- Keycloak runs on `srv-prod-1` (`modules/nixos/keycloak.nix`, `modules/hosts/srv-prod-1/services/keycloak.nix`), bound to loopback behind nginx.
- Realm `homelab` is tofu-managed (`tofu/keycloak/`): `realm.tf`, `users.tf` (`bene`, `alina`), `passkey.tf`, one `client-*.tf` per service. Provider: `keycloak/keycloak` 5.11.0, Keycloak 26.8.1 (`tofu/keycloak/provider.tf`), state in the Garage S3 backend.
- Passkeys are already enabled in `realm.tf` via `web_authn_passwordless_policy` (`relying_party_id = "account.ritter.family"`, `passwordless_passkeys_enabled = true`, `user_verification_requirement = "required"`).
- `passkey.tf` registers required action `webauthn-register-passwordless` as enabled with `default_action = true` (users are prompted to enroll a passkey at next login). Confirm the applied state before changing it.
- Missing for this plan: a WebAuthn **2FA** policy (`web_authn_policy`, `webauthn` stack), a `webauthn-register` required action, and a declarative browser-flow binding that enforces 2FA for `bene` without breaking passkey-only login for `alina`.
- The master realm is not a tofu `keycloak_realm` resource. The `tofu` service account is a master-realm client with admin access, so selected master-realm objects can be managed with `realm_id = "master"` if desired.
- `docs/sso.md` documents current SSO behavior; `docs/homelab.md` documents Keycloak operations and break-glass.

## Threat model

The main risk is compromise of Vaultwarden contents (for example an unlocked client session or offline cracking of synced ciphertext). Vault contents may include the SSO password and any vault-resident passkey/TOTP seed. They do not include private key material stored inside a YubiKey.

Implications:

- A vault-resident passkey for the SSO account is unsafe: it turns a vault leak into SSO account takeover.
- A TOTP seed stored in the vault is also unsafe for this threat model.
- WebAuthn 2FA on a YubiKey closes the "password leaked from vault" path only when it is actually enforced at login. The stock `Browser - Conditional 2FA` subflow is opt-in (`Condition - user configured`): a user with no 2FA credential falls through to password-only. That is not an enforcement mechanism.
- `reset_password_allowed = true` means mailbox compromise can reset a password. The recovery mailbox must be hardware-2FA-protected and not vault-backed.

## Design choice

Two viable designs exist. Pick one before binding an enforcing flow.

### Option A (default for this plan): password + enforced YubiKey 2FA for `bene`

- Keep the password as `bene`'s first factor.
- Enforce a YubiKey WebAuthn 2FA challenge for `bene` via a declarative custom browser flow.
- Keep `alina` on passwordless passkey login.
- Keep password-only fallback for users with neither credential.

Pros: matches the intended user experience; no password removal/migration for `bene`; smallest behavior change.

Cons: the SSO password remains a valid first factor, so enforcement must be real (role/flow gated), not opt-in. A mailbox/password-reset path remains relevant unless separately constrained.

### Option B (stronger follow-up): remove `bene`'s password and any vault-resident SSO factor

- Enroll two YubiKeys as passwordless passkeys for `bene`.
- Delete `bene`'s SSO password credential and any vault-resident SSO passkey.
- Rely on the stock browser+passkey flow (no custom 2FA mandate needed for the basic case).
- Treat mailbox hardening as load-bearing.

Pros: strongest against Vaultwarden-content leak; simpler runtime flow.

Cons: different login UX than Option A; requires careful credential audit/scrub; easier to self-lock out if all passkeys are removed.

This plan defaults to **Option A**. Option B can replace Phase C if the vault-leak threat is prioritized over keeping password fallback.

## Decisions to confirm before enforcement

- [ ] Use Option A (password + YubiKey 2FA for `bene`) or Option B (YubiKey passkey only, no password for `bene`).
- [ ] Confirm `alina`'s passkey is not stored in a vault location that reopens the same threat.
- [ ] Confirm `bene`'s recovery mailbox is protected by hardware 2FA and is not vault-backed.
- [ ] Confirm the YubiKeys are 5-series (FIDO2). Set a FIDO2 PIN before enrolling (user verification is required by the passwordless policy).
- [ ] Decide master-realm handling: declarative tofu (`realm_id = "master"` objects) or one-time console steps documented in `docs/homelab.md`.
- [ ] Decide whether to keep `webauthn-register-passwordless` as `default_action = true` (current state: prompts every user on next login).

## Implementation

### Phase A — Tofu, no lockout window

Add the pieces needed for enrollment and enforcement, but do not bind a mandating flow yet.

1. Add a WebAuthn 2FA policy in `tofu/keycloak/realm.tf`:

   ```hcl
   web_authn_policy {
     relying_party_entity_name = "ritter.family SSO"
     relying_party_id          = "account.ritter.family"
   }
   ```

   Keep the relying party ID identical to the passwordless policy. Do not require a PIN on every 2FA login unless deliberately chosen; password is already the first factor and the YubiKey touch provides presence.

2. Add a 2FA required action (opt-in) in `tofu/keycloak/` (extend `passkey.tf` or add `webauthn-2fa.tf`):

   ```hcl
   resource "keycloak_required_action" "webauthn_register" {
     realm_id       = keycloak_realm.homelab.id
     alias          = "webauthn-register"
     name           = "Webauthn Register"
     enabled        = true
     default_action = false
   }
   ```

   `default_action = false` keeps enrollment mandatory only for users targeted by the enforcing flow/role.

3. Model the Option A enforcement declaratively (new `tofu/keycloak/yubikey-2fa.tf`):

   - `keycloak_role.yubikey_required` (`yubikey-required`) in realm `homelab`.
   - `keycloak_user_roles` for `keycloak_user.bene` with `exhaustive = false`.
   - Do **not** set `required_actions` on the user resource. The action is cleared after enrollment; tofu would re-add it and create an enroll loop.
   - A custom flow `browser-yubikey` that replicates the stock browser flow (minus unused Kerberos/IdP redirector/Organization elements) and adds one mandate subflow:

   ```text
   browser-yubikey
   ├── Cookie                           ALTERNATIVE
   └── forms                            ALTERNATIVE
       ├── Username Password Form       REQUIRED
       ├── Browser - Conditional 2FA    CONDITIONAL   (stock-style replica)
       │   ├── Condition - user configured          REQUIRED
       │   ├── Condition - user role (negated, yubikey-required) REQUIRED
       │   ├── Condition - credential (webauthn-passwordless)    REQUIRED
       │   ├── OTP Form                 ALTERNATIVE
       │   └── WebAuthn Authenticator   ALTERNATIVE
       └── YubiKey required             CONDITIONAL   (mandate for bene)
           ├── Condition - user role (yubikey-required)         REQUIRED
           └── WebAuthn Authenticator   REQUIRED
   ```

   Notes:

   - The negated role condition in the replica prevents `bene` from being challenged twice.
   - The replica keeps the passkey-skip condition (`Condition - credential` for `webauthn-passwordless`) so `alina` is not asked for 2FA after a passkey login.
   - The mandate subflow intentionally has no passkey-skip condition.
   - Keep OTP as an alternative in the replica for existing/other users; do not add OTP to the mandate subflow unless deliberately required.
   - Add a recovery-code alternative only as an explicit decision (it creates another factor to protect).

4. Apply PR 1 through the `OpenTofu Keycloak` pipeline. It must contain only policy/required-action/role/flow resources, **not** the browser-flow binding.

5. Optional master-realm parity: add the same policy/required action/flow objects with `realm_id = "master"`, or document the equivalent one-time console configuration. Do not create/import the master realm as a `keycloak_realm` resource.

Expected file changes in Phase A:

- `tofu/keycloak/realm.tf` (add `web_authn_policy`)
- `tofu/keycloak/passkey.tf` or new `tofu/keycloak/webauthn-2fa.tf` (add `webauthn-register`)
- new `tofu/keycloak/yubikey-2fa.tf` (role, role binding, flow, executions/configs; binding added in Phase C)

### Phase B — Enrollment, manual

Perform after Phase A is applied and before any mandating flow is bound.

1. Audit existing credentials for `bene` in both realms (Users -> `bene` -> Credentials). Remove or avoid vault-resident SSO passkeys/TOTP seeds for the SSO account.
2. Enroll all three YubiKeys for `bene` as **Security key / WebAuthn 2FA** credentials in the homelab account console:
   - `https://account.ritter.family/realms/homelab/account`
   - label them clearly (`primary`, `backup`, `off-site`).
3. Enroll the same three keys for `bene` in the master realm account console if master-realm 2FA is in scope.
4. Enroll `alina`'s passkey as a **passwordless passkey** (`webauthn-passwordless`) and verify passkey-only login.
5. Verify in the admin console that `bene` has three `webauthn` credentials and `alina` has the expected `webauthn-passwordless` credential.

### Phase C — Enforce

Only after enrollment is verified.

1. Add the browser-flow binding in tofu so `browser-yubikey` becomes the realm browser flow. Apply as PR 2.
2. If the master realm is managed declaratively, bind its equivalent flow. If not, perform the one-time console change and record it.

Do not make the console and tofu both authoritative for the same flow. Pick one source of truth.

### Phase D — Verify

- [ ] Private window: `bene` logs in with password + YubiKey touch (each enrolled key works).
- [ ] Private window: `alina` logs in with passkey only; no 2FA prompt.
- [ ] Private window: a user with neither credential can log in with password only.
- [ ] End-to-end SSO works for at least one representative service (Forgejo preferred).
- [ ] `bene` can log into the master admin console with the intended second factor (if enabled).
- [ ] Negative: `bene` cannot complete login with password alone after enforcement is bound.
- [ ] Existing SSO sessions are unaffected only where expected; new logins follow the new flow.

### Phase E — Break-glass and docs

1. Document the Keycloak break-glass route in `docs/homelab.md`:
   - local host/root access on `srv-prod-1`;
   - `kc.sh bootstrap-admin ...` against a stopped Keycloak instance (see `tofu/keycloak/README.md` for the existing recovery note);
   - restic backup/restore path for the Keycloak database.
2. Update `docs/sso.md` with the new authentication policy and WebAuthn 2FA policy details.
3. Update `docs/ideas/security-hardening.md` to mark the "WebAuthn/2FA policy for the homelab realm" item as decided/in progress/done, with a link to this plan.
4. Archive this plan when rollout and verification are complete.

## Risks and sharp edges

- **Lockout:** do not bind a mandating flow before `bene` has at least two working enrolled YubiKeys (three planned) and break-glass access is confirmed.
- **Soft enforcement trap:** `Condition - user configured` only checks that *some* 2FA credential exists. It does not enforce YubiKey 2FA for a specific user. Use the role-gated mandate subflow for Option A.
- **Double prompt:** without the negated role condition in the replica subflow, `bene` would hit both the replica and mandate WebAuthn challenges.
- **Passkey skip:** the mandate subflow must not contain the `webauthn-passwordless` credential skip condition, or a passkey login could bypass the intended 2FA challenge for `bene`.
- **Password reset:** `reset_password_allowed = true` means mailbox compromise is dangerous. With Option A, the role-gated mandate still applies after password reset; with opt-in 2FA it would not.
- **Required-action loop:** never manage per-user completed required actions via `required_actions` in tofu.
- **Passkey enrollment prompt:** `webauthn-register-passwordless` currently has `default_action = true`. This is independent of 2FA but affects login UX for all users; confirm before changing.
- **Source of truth:** console-edited flows drift from tofu. Manage the browser flow in tofu once this plan is implemented.
- **Master realm:** avoid importing/creating the master realm resource; manage only specific objects or document manual steps.
- **Provider/schema drift:** verify resource names/fields against the pinned `keycloak/keycloak` provider schema (`tofu providers schema`) before implementation; Keycloak flow config keys are easy to mistype.

## Acceptance criteria

- `tofu plan` contains only the intended Keycloak resources and applies cleanly through the pipeline.
- After enforcement, `bene` cannot complete a new homelab SSO login with password alone.
- `alina` can log in with a passwordless passkey and is not prompted for WebAuthn 2FA.
- A user with neither credential can still log in with password only.
- Forgejo SSO login works end-to-end after the change.
- Break-glass recovery is documented in `docs/homelab.md`.
- No secrets, private keys, or raw YubiKey credential material are committed to the repository.
