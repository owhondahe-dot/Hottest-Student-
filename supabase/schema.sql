create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  first_name text not null check (char_length(first_name) between 1 and 50),
  gender text not null check (gender in ('male','female','non_binary','prefer_not_to_say')),
  birth_date date not null,
  faculty text not null,
  department text not null,
  level text not null,
  bio text not null default '' check (char_length(bio) <= 300),
  instagram text,
  tiktok text,
  image_url text not null,
  university text not null default 'IAUE' check (university = 'IAUE'),
  status text not null default 'pending' check (status in ('pending','approved','rejected','removed')),
  consent_adult boolean not null check (consent_adult),
  consent_voluntary boolean not null check (consent_voluntary),
  consent_image_ownership boolean not null check (consent_image_ownership),
  consent_version text not null,
  consented_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists profiles_public_rank on public.profiles(status, created_at) where status = 'approved';

create table if not exists public.votes (
  id uuid primary key default gen_random_uuid(),
  voter_id uuid not null references auth.users(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);
create index if not exists votes_profile_time on public.votes(profile_id, created_at desc);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users(id) on delete cascade,
  profile_id uuid references public.profiles(id) on delete set null,
  category text not null,
  details text check (char_length(details) <= 1000),
  status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')),
  created_at timestamptz not null default now()
);
create table if not exists public.moderators (user_id uuid primary key references auth.users(id) on delete cascade);

alter table public.profiles enable row level security;
alter table public.votes enable row level security;
alter table public.reports enable row level security;
alter table public.moderators enable row level security;

create policy "approved profiles are public" on public.profiles for select using (status = 'approved' or user_id = auth.uid() or exists(select 1 from public.moderators m where m.user_id = auth.uid()));
create policy "participants submit their own profile" on public.profiles for insert with check (user_id = auth.uid() and status = 'pending' and consent_adult and consent_voluntary and consent_image_ownership);
create policy "participants can edit pending profile or remove own profile" on public.profiles for update using (user_id = auth.uid() and status in ('pending','approved')) with check (user_id = auth.uid() and status in ('pending','removed'));
create policy "participants can delete own profile" on public.profiles for delete using (user_id = auth.uid());
create policy "vote counts are public" on public.votes for select using (true);
create policy "signed in participants can vote" on public.votes for insert with check (voter_id = auth.uid());
create policy "participants can report" on public.reports for insert with check (reporter_id = auth.uid());
create policy "reporters and moderators can view reports" on public.reports for select using (reporter_id = auth.uid() or exists(select 1 from public.moderators m where m.user_id = auth.uid()));
create policy "moderators manage queue" on public.reports for update using (exists(select 1 from public.moderators m where m.user_id = auth.uid()));
create policy "moderator list private" on public.moderators for select using (user_id = auth.uid());

-- Enforce the rolling 24-hour limit atomically; invoke from a server-side authenticated RPC.
create or replace function public.cast_vote(target_profile uuid)
returns void language plpgsql security definer set search_path = public, pg_temp as $$
begin
  if auth.uid() is null then raise exception 'Sign in required'; end if;
  if not exists(select 1 from public.profiles where id = target_profile and status = 'approved') then raise exception 'Profile unavailable'; end if;
  if exists(select 1 from public.votes where voter_id = auth.uid() and profile_id = target_profile and created_at > now() - interval '24 hours') then raise exception 'You can vote for this profile once every 24 hours'; end if;
  insert into public.votes(voter_id, profile_id) values(auth.uid(), target_profile);
end; $$;
revoke all on function public.cast_vote(uuid) from public;
grant execute on function public.cast_vote(uuid) to authenticated;
