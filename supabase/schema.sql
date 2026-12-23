-- TKA SD/MI Kelas 6 - Supabase database foundation
-- Run this file in Supabase SQL Editor after creating a project.
-- IMPORTANT: Never put the service_role key in browser code.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role text not null default 'student' check (role in ('student','teacher','parent','admin')),
  created_at timestamptz not null default now()
);

-- New signups are always students. Promote teachers/parents/admins manually
-- from the Supabase dashboard after verifying their identity.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name',''), 'student')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.class_members (
  class_id uuid not null references public.classes(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (class_id, student_id)
);

create table if not exists public.parent_student (
  parent_id uuid not null references public.profiles(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  verified_at timestamptz,
  primary key (parent_id, student_id),
  check (parent_id <> student_id)
);

create table if not exists public.attempts (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  subject text not null check (subject in ('Bahasa Indonesia','Matematika')),
  score integer not null check (score between 0 and 100),
  total_questions integer not null default 5 check (total_questions > 0),
  correct_answers integer not null check (correct_answers between 0 and total_questions),
  answers jsonb not null default '[]'::jsonb,
  started_at timestamptz,
  finished_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create index if not exists attempts_student_created_idx
on public.attempts(student_id, created_at desc);
create index if not exists class_members_student_idx
on public.class_members(student_id);

alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.class_members enable row level security;
alter table public.parent_student enable row level security;
alter table public.attempts enable row level security;

-- Profiles: users can read/update their own basic profile.
drop policy if exists "profile read own" on public.profiles;
create policy "profile read own" on public.profiles
for select to authenticated using (id = auth.uid());
-- Limit profile edits to the display name; authenticated users cannot change role.
revoke update on public.profiles from authenticated;
grant update (full_name) on public.profiles to authenticated;
drop policy if exists "profile update own name" on public.profiles;
create policy "profile update own name" on public.profiles
for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- Teachers see classes they own; students see classes they joined.
drop policy if exists "class read related" on public.classes;
create policy "class read related" on public.classes
for select to authenticated using (
  teacher_id = auth.uid()
  or exists (select 1 from public.class_members m where m.class_id = id and m.student_id = auth.uid())
);
drop policy if exists "teacher create class" on public.classes;
create policy "teacher create class" on public.classes
for insert to authenticated with check (
  teacher_id = auth.uid()
  and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin'))
);

-- Class membership is readable by the student and owning teacher.
drop policy if exists "membership read related" on public.class_members;
create policy "membership read related" on public.class_members
for select to authenticated using (
  student_id = auth.uid()
  or exists (select 1 from public.classes c where c.id = class_id and c.teacher_id = auth.uid())
);

-- Parent links are readable only by the linked parent/student.
drop policy if exists "parent link read related" on public.parent_student;
create policy "parent link read related" on public.parent_student
for select to authenticated using (parent_id = auth.uid() or student_id = auth.uid());

-- Attempts: student inserts/reads own; assigned teacher and verified parent can read.
drop policy if exists "student insert own attempt" on public.attempts;
create policy "student insert own attempt" on public.attempts
for insert to authenticated with check (student_id = auth.uid());
drop policy if exists "read related attempts" on public.attempts;
create policy "read related attempts" on public.attempts
for select to authenticated using (
  student_id = auth.uid()
  or exists (
    select 1 from public.class_members m
    join public.classes c on c.id = m.class_id
    where m.student_id = attempts.student_id and c.teacher_id = auth.uid()
  )
  or exists (
    select 1 from public.parent_student ps
    where ps.student_id = attempts.student_id
      and ps.parent_id = auth.uid()
      and ps.verified_at is not null
  )
);

-- Link a verified parent to a student and enroll students from the Supabase
-- dashboard/admin workflow. Do not expose unrestricted relationship writes
-- to public signup forms.
