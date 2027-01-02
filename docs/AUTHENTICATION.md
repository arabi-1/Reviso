# Phase 3A authentication

## Local configuration

Set `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` in the ignored
`app/config/local.json`. Use the HTTPS project origin for `SUPABASE_URL`.
Set the same origin in the ignored `backend/.env`. The API verifier only needs
that origin to retrieve public verification keys. See [local setup](DEVELOPMENT.md).

Run Flutter from `app/` with one of these commands.

```bash
flutter run -d chrome --web-port=8080 --dart-define-from-file=config/local.json
flutter run -d <android-device-id> --dart-define-from-file=config/local.json
```

## Email confirmation and recovery callbacks

Under **Authentication → URL Configuration** in Supabase, add exact
**Redirect URLs** for the environments you use.

| Environment | Redirect URL |
| --- | --- |
| Local Chrome | `http://localhost:8080/` |
| Android | `com.reviso.reviso://auth-callback/` |
| Future hosted web | The exact HTTPS root of the deployed app |

Set the Supabase **Site URL** to the intended web origin for the environment.
The Flutter SDK processes the PKCE callback. Open confirmation and reset links
on the original device and browser profile so the SDK can access its verifier.
For Android, open the email link on that device and accept the handoff to Reviso.
The default email templates must include Supabase's confirmation URL. For live
mail delivery beyond the project's permitted recipients, configure a supported
SMTP provider. See [Redirect URLs](https://supabase.com/docs/guides/auth/redirect-urls)
and [SMTP configuration](https://supabase.com/docs/guides/auth/auth-smtp).

To verify a real account, register with an address you control, confirm the
email, sign in and restart the app to verify restoration. Check the profile and
sign out. Then request a recovery link, open it in the originating environment,
save a new password and verify that the new credentials work. Keep account
credentials and link contents private.

## Google OAuth

The Android and web clients use Supabase's browser-based Google OAuth flow.
The button is disabled by default. To enable it in an environment:

1. Configure the Google Auth Platform consent screen. Add test users if the
   consent screen is in testing mode.
2. Create a **Web application** OAuth client. Add the **Callback URL** shown in
   the Supabase Google provider settings, normally
   `https://<project-ref>.supabase.co/auth/v1/callback`, as an authorized redirect
   URI in Google. The Reviso Android and web URLs belong in Supabase's redirect
   allowlist, not Google's callback field.
3. Enable Google under **Authentication → Sign In / Providers** in Supabase.
   Enter the Google client ID and client secret there.
4. Run Flutter with the usual configuration and
   `--dart-define=SUPABASE_GOOGLE_ENABLED=true`. Verify the browser return and
   authenticated profile on each platform before enabling this flag for users.

[Supabase Google sign-in guide](https://supabase.com/docs/guides/auth/social-sign-in/auth-google)

## Troubleshoot signup and reset email

Check the failed request in the project's Auth Logs. If the logs show an
email rate limit, wait for the window to reset before retrying. If the
recipient is unauthorized or delivery fails, inspect **Authentication →
Email → SMTP Settings**. The built-in sender only delivers to eligible
project team addresses. Use an eligible address for development or
configure custom SMTP. Keep confirmation enabled while investigating.
[Supabase email troubleshooting](https://supabase.com/kb/troubleshooting/not-receiving-auth-emails-from-the-supabase-project-OFSNzw)

## API boundary

`GET /api/v1/health` stays public. `GET /api/v1/me` accepts a Supabase
user access token as an Authorization bearer and returns the verified user ID.
FastAPI verifies ES256 or RS256 signatures using the configured issuer's public
JWKS, checks expiry, issuer, audience, role and subject, and rejects missing or
invalid auth with HTTP 401. A JWKS connection failure returns HTTP 503. The
configured project publishes an ES256 key. Local JWKS verification requires an
asymmetric signing key and honors a signed token until it expires. Sign-out
clears the client session. [Supabase JWT verification](https://supabase.com/docs/guides/auth/jwts)

## Boundaries and next batch

The existing study screens still use local data. Session persistence and refresh
use Supabase Flutter's default client storage. Google OAuth must be configured and
verified separately. The next batch can introduce the Supabase profile and study
workspace schema and row-level security, then connect the approved Study Library
and desktop workspace.

## Verification

- The automated suites use a fake Flutter authentication repository and a
  locally signed API test token. They cover form validation, confirmation
  state, recovery, session restoration, sign-out, responsive layouts and
  authorization failures.
- Chrome exercised the signed-out flow at 390, 768 and 1440 pixels in light
  and dark. The configured Supabase project rejected a live invalid sign-in.
- Successful live login, email delivery and link redemption require an account
  and inbox controlled by the tester. Google OAuth also requires provider setup.
