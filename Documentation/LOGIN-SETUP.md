# Login (Supabase Auth): setup

The app uses real Supabase accounts when `Secrets.plist` has a Supabase URL and key.
Without them it falls back to preview accounts that disappear when the app closes,
so the app always runs.

## 1. Supabase dashboard (once, already done by the team)

- Authentication > Sign In / Providers > Email: enabled, "Allow new users to sign up" on.
- "Confirm email": OFF for now. The built-in email service only sends to team members,
  2 emails per hour. Turn it on before the TestFlight beta, after adding custom SMTP
  (Resend, Brevo, and similar). The app already handles it: sign-up then says
  "Check your email to confirm your account, then sign in."
- Minimum password length: 6 (matches the app).

## 2. Secrets.plist (every machine that builds the app)

1. In `app/Scrap2/Scrap2/Resources/`, copy `Secrets.example.plist` to `Secrets.plist`.
2. Fill in:
   - `SupabaseURL`: Project URL, like `https://abcdefgh.supabase.co` (nothing after `.co`).
   - `SupabaseAnonKey`: the **publishable** key (`sb_publishable_...`). Never the secret key.
3. `Secrets.plist` is gitignored. Share it privately, never through GitHub.

## 3. First build after pulling

Xcode downloads the Supabase package (supabase-swift 2.x) the first time. If it doesn't:
File > Packages > Resolve Package Versions. Commit the `Package.resolved` file Xcode creates under
`Scrap2.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/` so everyone gets the same version.

## 4. Test it

1. Profile > Sign in or create an account > Create account.
2. Check Supabase > Authentication > Users: the new account is listed, with the name under user metadata (`display_name`).
3. Close and reopen the app: you should still be signed in.
4. Sign out, then sign in again. A wrong password shows "That email and password don't match."

## Notes

- Logins are kept in the iPhone Keychain by the Supabase SDK. In the Simulator, Device > Erase All Content and Settings clears them.
- Delete test accounts before the beta under Authentication > Users.
- Not yet connected to Supabase: kitchen, grocery list, favorites, community, and friends still use on-device or sample data.
