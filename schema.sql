-- Run in Supabase SQL Editor. Review before production.
create extension if not exists pgcrypto;
create table if not exists public.tests(
 id uuid primary key default gen_random_uuid(), title_en text not null, title_hi text not null,
 subject text not null default 'GS Paper I', question_count int not null default 0,
 duration_minutes int not null default 60, price_paise int not null default 900,
 level text not null default 'Mixed', is_published boolean not null default false,
 created_at timestamptz default now()
);
create table if not exists public.test_questions(
 id uuid primary key default gen_random_uuid(), test_id uuid not null references public.tests(id) on delete cascade,
 position int not null, question_en text not null, question_hi text not null,
 options_en jsonb not null, options_hi jsonb not null, correct_index int not null check(correct_index between 0 and 3),
 explanation_en text, explanation_hi text, topic text, level text,
 unique(test_id,position)
);
create table if not exists public.payment_orders(
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id),
 test_id uuid not null references public.tests(id), razorpay_order_id text unique not null,
 razorpay_payment_id text, amount_paise int not null, status text not null default 'created',
 created_at timestamptz default now()
);
create table if not exists public.test_access(
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id),
 test_id uuid not null references public.tests(id), payment_order_id uuid references public.payment_orders(id),
 granted_at timestamptz default now(), unique(user_id,test_id)
);
create table if not exists public.attempts(
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id),
 test_id uuid not null references public.tests(id), correct_count int not null, wrong_count int not null,
 skipped_count int not null, score numeric not null, accuracy numeric not null, answers jsonb not null,
 submitted_at timestamptz default now()
);
create table if not exists public.admin_users(
 user_id uuid primary key references auth.users(id) on delete cascade,
 created_at timestamptz default now()
);
create table if not exists public.qr_payment_requests(
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id),
 test_id uuid not null references public.tests(id), utr text not null, status text not null default 'pending',
 created_at timestamptz default now(), unique(user_id,test_id)
);
create table if not exists public.attempt_progress(
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id),
 test_id uuid not null references public.tests(id), answers jsonb not null default '{}'::jsonb,
 question_times jsonb not null default '{}'::jsonb, started_at timestamptz default now(), updated_at timestamptz default now(),
 unique(user_id,test_id)
);
alter table public.attempts add column if not exists question_times jsonb not null default '{}'::jsonb;
create or replace function public.is_mahad_admin() returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.admin_users where user_id=auth.uid());
$$;
create table if not exists public.mistake_diagnoses(
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id),
 test_id uuid not null references public.tests(id), question_id uuid references public.test_questions(id),
 reason text not null, created_at timestamptz default now()
);
alter table public.tests enable row level security;
alter table public.test_questions enable row level security;
alter table public.payment_orders enable row level security;
alter table public.test_access enable row level security;
alter table public.attempts enable row level security;
alter table public.mistake_diagnoses enable row level security;
alter table public.admin_users enable row level security;
alter table public.qr_payment_requests enable row level security;
alter table public.attempt_progress enable row level security;
-- Published test metadata is public. Do NOT expose correct_index to clients in production.
create policy "published tests readable" on public.tests for select using(is_published=true);
-- Remove the earlier starter policy if this SQL is applied over V2.1.
drop policy if exists "published questions readable starter" on public.test_questions;
-- Students must receive questions through get-test Netlify Function, which omits correct_index.
-- No public SELECT policy is created on test_questions.
create policy "admins manage tests" on public.tests for all using(public.is_mahad_admin()) with check(public.is_mahad_admin());
create policy "admins manage questions" on public.test_questions for all using(public.is_mahad_admin()) with check(public.is_mahad_admin());
create policy "admin role self read" on public.admin_users for select using(auth.uid()=user_id);
create policy "own QR requests read" on public.qr_payment_requests for select using(auth.uid()=user_id);
create policy "own QR requests insert" on public.qr_payment_requests for insert with check(auth.uid()=user_id);
create policy "own progress read" on public.attempt_progress for select using(auth.uid()=user_id);
create policy "own progress insert" on public.attempt_progress for insert with check(auth.uid()=user_id);
create policy "own progress update" on public.attempt_progress for update using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "own progress delete" on public.attempt_progress for delete using(auth.uid()=user_id);
create policy "admin grants test access" on public.test_access for insert with check(public.is_mahad_admin());
create policy "admin read QR requests" on public.qr_payment_requests for select using(public.is_mahad_admin());
create policy "admin update QR requests" on public.qr_payment_requests for update using(public.is_mahad_admin()) with check(public.is_mahad_admin());
create policy "own orders read" on public.payment_orders for select using(auth.uid()=user_id);
create policy "own access read" on public.test_access for select using(auth.uid()=user_id);
create policy "own attempts read" on public.attempts for select using(auth.uid()=user_id);
create policy "own attempts insert" on public.attempts for insert with check(auth.uid()=user_id);
create policy "own diagnoses read" on public.mistake_diagnoses for select using(auth.uid()=user_id);
create policy "own diagnoses insert" on public.mistake_diagnoses for insert with check(auth.uid()=user_id);
-- IMPORTANT: before production, remove direct public question select and implement server-side question delivery
-- without answer keys, plus server-side grading. Never ship correct_index in a browser response.

-- ONE-TIME ADMIN SETUP: after creating your account, find its UUID in
-- Supabase -> Authentication -> Users, then run this manually (replace UUID).
-- insert into public.admin_users(user_id) values ('YOUR_AUTH_USER_UUID');
-- Do not expose this insert to the public website.
