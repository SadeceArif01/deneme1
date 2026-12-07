# CPM2 GARAJ

Next.js + Supabase starter for a Turkish Car Parking Multiplayer 2 community site.

## Included
- Email/password sign-up and sign-in through Supabase Auth
- Profile records created automatically
- User-submitted vehicle listings (pending moderation)
- Public approved listing gallery
- Admin-only moderation panel
- PostgreSQL Row Level Security (RLS) policies

## Setup
1. Create a project at https://supabase.com.
2. In Supabase SQL Editor, run `supabase/schema.sql`.
3. Copy `.env.example` to `.env.local` and fill in the Supabase Project URL and anon/publishable key.
4. In Supabase Authentication settings, configure the site URL and redirect URLs for your local and production domains.
5. Run:
   ```bash
   npm install
   npm run dev
   ```
6. Open http://localhost:3000 and register your own account.
7. Promote your account to admin in Supabase SQL Editor. Replace the email:
   ```sql
   update public.profiles
   set role = 'admin'
   where id = (select id from auth.users where email = 'you@example.com');
   ```
8. Visit `/admin`.

## Security notes
- Never put the Supabase `service_role` key in frontend code or a `NEXT_PUBLIC_` variable.
- Admin authorization is checked on the server and enforced again by database RLS.
- Do not allow users to choose their own role. Admin promotion is a trusted manual database operation.
- Enable email confirmation and configure rate limits / CAPTCHA in Supabase Auth before public launch.
- Add a privacy notice and terms of use before collecting real user information.
- Current gallery cards are text placeholders; image uploads/storage are not included in this starter.
- This starter has not been deployed. You must configure Supabase and hosting before it becomes a live public website.
