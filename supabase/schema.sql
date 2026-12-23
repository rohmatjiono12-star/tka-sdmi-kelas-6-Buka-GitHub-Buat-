-- Public TKA SD/MI practice site: no student accounts or passwords.
-- Run in Supabase SQL Editor. Do not expose a service_role/secret key in the browser.

create extension if not exists pgcrypto;

create table if not exists public.exam_results (
  id uuid primary key default gen_random_uuid(),
  student_name text not null check (char_length(trim(student_name)) between 2 and 100),
  school_name text not null check (char_length(trim(school_name)) between 2 and 150),
  subject text not null check (subject in ('Bahasa Indonesia','Matematika')),
  score integer not null check (score between 0 and 100),
  total_questions integer not null check (total_questions between 1 and 100),
  correct_answers integer not null check (correct_answers between 0 and total_questions),
  answers jsonb not null default '[]'::jsonb,
  submitted_at timestamptz not null default now()
);

create index if not exists exam_results_submitted_idx
on public.exam_results(submitted_at desc);
create index if not exists exam_results_school_idx
on public.exam_results(school_name);

alter table public.exam_results enable row level security;

-- Visitors may submit a result without registering. They cannot read,
-- change, or delete any submitted record from the public website.
drop policy if exists "public submit exam result" on public.exam_results;
create policy "public submit exam result" on public.exam_results
for insert to anon, authenticated
with check (
  char_length(trim(student_name)) between 2 and 100
  and char_length(trim(school_name)) between 2 and 150
  and subject in ('Bahasa Indonesia','Matematika')
  and score between 0 and 100
  and total_questions between 1 and 100
  and correct_answers between 0 and total_questions
);

revoke all on public.exam_results from anon, authenticated;
grant insert (student_name, school_name, subject, score, total_questions, correct_answers, answers)
on public.exam_results to anon, authenticated;

-- For administrators: inspect records only from the protected Supabase
-- dashboard. Never put the service_role/secret key in client-side JavaScript.
