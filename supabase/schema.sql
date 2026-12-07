-- CPM2 GARAJ database schema. Run in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique check (char_length(username) between 3 and 24),
  role text not null default 'member' check (role in ('member','admin')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, username)
  values (new.id, coalesce(nullif(trim(new.raw_user_meta_data->>'username'),''), 'uye_' || substr(new.id::text,1,8)));
  return new;
end; $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create table if not exists public.listings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null check (char_length(title) between 3 and 80),
  description text not null default '' check (char_length(description) <= 1000),
  status text not null default 'pending' check (status in ('pending','published','rejected')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.listings enable row level security;

-- Profiles: users can read public profile fields, but cannot update role.
create policy "profiles readable" on public.profiles for select using (true);
create policy "user can update own username" on public.profiles for update
using (auth.uid() = id) with check (auth.uid() = id and role = 'member');

-- Listings: public sees approved listings; owners see their own; owners can submit pending.
create policy "published listings public or own" on public.listings for select
using (status = 'published' or auth.uid() = user_id);
create policy "members submit own pending listings" on public.listings for insert
with check (auth.uid() = user_id and status = 'pending');
create policy "owners can edit own pending listings" on public.listings for update
using (auth.uid() = user_id and status = 'pending')
with check (auth.uid() = user_id and status = 'pending');
create policy "admins manage listings" on public.listings for all
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))
with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));

-- IMPORTANT: Promote your own account manually after registering.
-- Replace the email below with the exact admin email:
-- update public.profiles set role = 'admin'
-- where id = (select id from auth.users where email = 'you@example.com');
-- Never expose the Supabase service_role key in the browser or NEXT_PUBLIC variables.
