-- ============================================================
--  EMI & Prepayment Studio — cloud sync schema (Supabase)
--  Run this once in Supabase → SQL Editor → New query → Run.
--  Safe to re-run: everything is guarded with IF NOT EXISTS.
-- ============================================================

-- ---------- loans ----------
create table if not exists public.loans (
  id               uuid primary key,
  user_id          uuid not null references auth.users(id) on delete cascade,
  label            text not null,
  lender           text,
  kind             text default 'home',
  status           text default 'active',        -- active | proposed | closed
  principal        numeric(14,2) not null,
  rate             numeric(6,3)  not null,       -- % per annum
  months           integer       not null,
  first_emi        date          not null,       -- first day of the first EMI month
  mode             text default 'rt',            -- rt = reduce tenure, re = reduce EMI
  bank_outstanding numeric(14,2),
  bank_as_of       date,
  created_at       timestamptz default now()
);

-- ---------- payments (the ledger) ----------
create table if not exists public.payments (
  id         uuid primary key,
  user_id    uuid not null references auth.users(id) on delete cascade,
  loan_id    uuid not null references public.loans(id) on delete cascade,
  paid_on    date          not null,
  amount     numeric(14,2) not null,
  kind       text          not null,             -- emi | extra | prepayment | fee
  note       text,
  created_at timestamptz default now()
);

-- ---------- rate resets (floating-rate loans) ----------
create table if not exists public.rate_events (
  id           uuid primary key,
  user_id      uuid not null references auth.users(id) on delete cascade,
  loan_id      uuid not null references public.loans(id) on delete cascade,
  effective_on date          not null,
  new_rate     numeric(6,3)  not null,
  created_at   timestamptz default now()
);

-- ---------- overdraft park / withdraw events ----------
-- Money parked against the loan. It does not repay principal; it only
-- shrinks the balance interest is charged on, and it stays withdrawable.
create table if not exists public.od_events (
  id         uuid primary key,
  user_id    uuid not null references auth.users(id) on delete cascade,
  loan_id    uuid not null references public.loans(id) on delete cascade,
  moved_on   date          not null,
  kind       text          not null,             -- park | withdraw
  amount     numeric(14,2) not null,
  note       text,
  created_at timestamptz default now()
);

create index if not exists payments_loan_idx    on public.payments(loan_id, paid_on);
create index if not exists rate_events_loan_idx on public.rate_events(loan_id, effective_on);
create index if not exists od_events_loan_idx   on public.od_events(loan_id, moved_on);
create index if not exists loans_user_idx       on public.loans(user_id);

-- ---------- row-level security ----------
-- Each row is readable and writable only by the account that created it.
alter table public.loans       enable row level security;
alter table public.payments    enable row level security;
alter table public.rate_events enable row level security;
alter table public.od_events   enable row level security;

drop policy if exists "own loans" on public.loans;
create policy "own loans" on public.loans
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "own payments" on public.payments;
create policy "own payments" on public.payments
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "own rate events" on public.rate_events;
create policy "own rate events" on public.rate_events
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "own od events" on public.od_events;
create policy "own od events" on public.od_events
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------- privileges ----------
-- RLS decides which rows a user sees; these grants decide whether the role may
-- touch the table at all. Supabase does not add them for new tables, and
-- without them every signed-in query fails with 42501 permission denied.
-- anon is deliberately left out: nothing is readable before sign-in.
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.loans       to authenticated;
grant select, insert, update, delete on public.payments    to authenticated;
grant select, insert, update, delete on public.rate_events to authenticated;
grant select, insert, update, delete on public.od_events   to authenticated;
