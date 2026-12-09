# Option A (docs/plans/keycloak-yubikey-2fa.md): require YubiKey WebAuthn 2FA
# for bene on top of password login, while keeping alina on passwordless
# passkeys and keeping password-only fallback for users with neither credential.
#
# Phase A only: this defines the role, role binding, and browser flow. It does
# NOT bind the flow to the realm. Bind only after bene has enrolled all three
# YubiKeys (Phase B/C in the plan).

resource "keycloak_role" "yubikey_required" {
  realm_id    = keycloak_realm.homelab.id
  name        = "yubikey-required"
  description = "Users who must complete WebAuthn 2FA (YubiKey) during browser login."
}

resource "keycloak_user_roles" "bene_yubikey_required" {
  realm_id   = keycloak_realm.homelab.id
  user_id    = keycloak_user.bene.id
  exhaustive = false

  role_ids = [
    keycloak_role.yubikey_required.id,
  ]
}

resource "keycloak_authentication_flow" "browser_yubikey" {
  realm_id    = keycloak_realm.homelab.id
  alias       = "browser-yubikey"
  description = "Browser flow: password login + mandatory YubiKey 2FA for yubikey-required users."
}

# Top level: cookie, then forms.
resource "keycloak_authentication_execution" "browser_yubikey_cookie" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_flow.browser_yubikey.alias
  authenticator     = "auth-cookie"
  requirement       = "ALTERNATIVE"
  priority          = 10
}

resource "keycloak_authentication_subflow" "browser_yubikey_forms" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_flow.browser_yubikey.alias
  alias             = "browser-yubikey-forms"
  provider_id       = "basic-flow"
  requirement       = "ALTERNATIVE"
  priority          = 20
}

resource "keycloak_authentication_execution" "browser_yubikey_username_password" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_forms.alias
  authenticator     = "auth-username-password-form"
  requirement       = "REQUIRED"
  priority          = 10
}

# Stock-style conditional 2FA replica. The negated role condition skips this
# subflow for yubikey-required users so they are not challenged twice.
resource "keycloak_authentication_subflow" "browser_yubikey_conditional_2fa" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_forms.alias
  alias             = "browser-yubikey-conditional-2fa"
  provider_id       = "basic-flow"
  requirement       = "CONDITIONAL"
  priority          = 20
}

resource "keycloak_authentication_execution" "browser_yubikey_conditional_2fa_user_configured" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_conditional_2fa.alias
  authenticator     = "conditional-user-configured"
  requirement       = "REQUIRED"
  priority          = 10
}

resource "keycloak_authentication_execution" "browser_yubikey_conditional_2fa_not_yubikey_required" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_conditional_2fa.alias
  authenticator     = "conditional-user-role"
  requirement       = "REQUIRED"
  priority          = 20
}

resource "keycloak_authentication_execution_config" "browser_yubikey_conditional_2fa_not_yubikey_required" {
  realm_id     = keycloak_realm.homelab.id
  execution_id = keycloak_authentication_execution.browser_yubikey_conditional_2fa_not_yubikey_required.id
  alias        = "not-yubikey-required"
  config = {
    condUserRole = keycloak_role.yubikey_required.name
    negate       = "true"
  }
}

# Skip this 2FA subflow when the user already authenticated with a passwordless
# passkey credential (alina path). Config keys follow the Keycloak
# conditional-credential authenticator (credentials + included).
resource "keycloak_authentication_execution" "browser_yubikey_conditional_2fa_not_passwordless" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_conditional_2fa.alias
  authenticator     = "conditional-credential"
  requirement       = "REQUIRED"
  priority          = 30
}

resource "keycloak_authentication_execution_config" "browser_yubikey_conditional_2fa_not_passwordless" {
  realm_id     = keycloak_realm.homelab.id
  execution_id = keycloak_authentication_execution.browser_yubikey_conditional_2fa_not_passwordless.id
  alias        = "not-passwordless-passkey"
  config = {
    credentials = "webauthn-passwordless"
    included    = "false"
  }
}

resource "keycloak_authentication_execution" "browser_yubikey_conditional_2fa_otp" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_conditional_2fa.alias
  authenticator     = "auth-otp-form"
  requirement       = "ALTERNATIVE"
  priority          = 40
}

resource "keycloak_authentication_execution" "browser_yubikey_conditional_2fa_webauthn" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_conditional_2fa.alias
  authenticator     = "webauthn-authenticator"
  requirement       = "ALTERNATIVE"
  priority          = 50
}

# Mandate subflow: yubikey-required users must complete WebAuthn 2FA.
# No passwordless-skip condition here by design.
resource "keycloak_authentication_subflow" "browser_yubikey_required_2fa" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_forms.alias
  alias             = "browser-yubikey-required-2fa"
  provider_id       = "basic-flow"
  requirement       = "CONDITIONAL"
  priority          = 30
}

resource "keycloak_authentication_execution" "browser_yubikey_required_2fa_role" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_required_2fa.alias
  authenticator     = "conditional-user-role"
  requirement       = "REQUIRED"
  priority          = 10
}

resource "keycloak_authentication_execution_config" "browser_yubikey_required_2fa_role" {
  realm_id     = keycloak_realm.homelab.id
  execution_id = keycloak_authentication_execution.browser_yubikey_required_2fa_role.id
  alias        = "yubikey-required"
  config = {
    condUserRole = keycloak_role.yubikey_required.name
    negate       = "false"
  }
}

resource "keycloak_authentication_execution" "browser_yubikey_required_2fa_webauthn" {
  realm_id          = keycloak_realm.homelab.id
  parent_flow_alias = keycloak_authentication_subflow.browser_yubikey_required_2fa.alias
  authenticator     = "webauthn-authenticator"
  requirement       = "REQUIRED"
  priority          = 20
}

# Phase C (manual gate, do NOT apply before enrollment is verified):
# bind this flow as the realm browser flow.
#
# resource "keycloak_authentication_bindings" "browser" {
#   realm_id     = keycloak_realm.homelab.id
#   browser_flow = keycloak_authentication_flow.browser_yubikey.alias
# }
