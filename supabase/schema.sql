create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  injury text not null,
  age integer not null check (age between 10 and 120),
  pain_baseline integer not null check (pain_baseline between 1 and 5),
  body_parts text[] not null default '{}',
  injury_duration text not null default '',
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.exercises (
  id text primary key,
  name text not null,
  body_part text not null,
  difficulty text not null
);

create table if not exists public.sessions (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  exercise_id text references public.exercises(id) on delete set null,
  exercise_name text not null,
  form_score integer not null check (form_score between 0 and 100),
  reps integer not null default 0,
  duration_seconds integer not null default 0,
  feedback_summary text not null default '',
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.pain_logs (
  id text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  pain_level integer not null check (pain_level between 1 and 5),
  note text not null default '',
  date timestamptz not null default timezone('utc', now())
);
