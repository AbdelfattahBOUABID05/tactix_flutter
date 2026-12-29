# Tactix Flutter

Tactix uses Supabase for authentication and PostgreSQL for user profiles.
Matches, formations, training, and profile edits remain local to the device;
authentication tokens are not written to the local app-state storage.

## 1. Create the backend and database

1. Create a Supabase project.
2. Apply `supabase/migrations/20261229000000_create_auth_schema.sql` from the
   repository root in the Supabase SQL editor (or with `supabase db push`).
   This creates `public.teams`, `public.profiles`, row-level security policies,
   and the trigger that creates a profile after Auth sign-up.
3. In **Authentication > Providers > Email**, enable email/password sign-up.
   Email confirmation can stay enabled; the register screen then asks the user
   to confirm their email. Disable it only if immediate sign-in after sign-up is
   your chosen product behavior.
4. Create any teams you want to use. The optional Team ID in the register form
   is a UUID of an existing team; invalid or unknown IDs are ignored by the
   profile trigger rather than blocking account creation.

The Flutter SDK calls Supabase Auth (`/auth/v1/signup`,
`/auth/v1/token?grant_type=password`, and `/auth/v1/logout`) and reads the
user's own profile through PostgREST. No service-role key is needed or allowed
in the app.

## 2. Configure Flutter

Copy the Supabase project URL and anon/public key from **Project Settings >
API Keys**, then run:

```bash
cd flutter_app
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

For a web build, pass the same two defines to `flutter build web`. Never put a
`service_role` key, database password, or private key in Flutter source or a
Vercel environment variable.

## 3. Vercel

Set `SUPABASE_URL` and `SUPABASE_ANON_KEY` as Vercel project environment
variables for the environments you use. `flutter_app/vercel.json` passes them
to Flutter with `--dart-define` during the web build. Redeploy after changing
them.

The authentication implementation is included in this branch; applying the
SQL migration and deploying/configuring the hosted Supabase project are the
remaining hosting steps.
