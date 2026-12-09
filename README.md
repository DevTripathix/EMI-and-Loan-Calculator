# EMI & Loan Calculator

Interactive EMI calculator, home-loan prepayment planner and loan tracker — a single-file HTML app that runs entirely in your browser, even offline.

**Live app:** https://devtripathix.github.io/EMI-and-Loan-Calculator/

## What it does

Enter your loan (amount, interest rate, tenure, first EMI month) and build a prepayment plan — the dashboard recalculates everything live:

- **EMI calculation** — with sliders and quick-pick chips (₹50 L – ₹1.5 Cr)
- **Reduce tenure vs reduce EMI** — compare both ways a lender can apply prepayments, side by side
- **Prepayment options**
  - Extra amount with every EMI (starting any month)
  - Year-end lumpsum prepayment
  - One-time lumpsums at any month (bonus, maturity, asset sale)
  - Annual EMI step-up — +5%, +10% or custom
- **Overdraft / sweep account** — park ₹1 L, ₹2 L, ₹5 L against the loan (MaxGain, AllSmart, Smart Saver). The principal is untouched; only the balance interest is charged on shrinks, so the EMI stays the same, more of it goes to principal, and the loan closes earlier — while the money stays withdrawable
- **Live results** — payoff date, months saved, interest saved, total interest, extra paid
- **Charts** — outstanding balance, cumulative interest with the savings gap, and a yearly interest / principal / prepayment split; responsive with hover tooltips
- **Scenario lab** — every strategy on its own vs all combined, with one-click *Apply*
- **Amortization schedule** — yearly or monthly view, CSV export for Excel

## Track mode — your real loan, not a projection

The **Plan** tab answers *what if*. The **Track** tab answers *what actually happened* — it keeps a ledger of the EMIs and prepayments you really pay, and measures your plan against it.

- **Two kinds of loan** — one you are already repaying (optionally backfilling the EMIs paid so far) or one you are planning to take
- **Payment ledger** — record an EMI, an extra payment with the EMI, a one-time prepayment or a fee; each row is split into interest and principal with a running balance
- **Repayment progress** — one square per EMI month: paid, prepayment months, due, future
- **Reconciliation** — type the outstanding figure from your bank's app and the app shows its own calculation next to it, with the drift. If they disagree by more than 0.5%, something is missing
- **Ahead or behind** — principal owed today compared with the original schedule
- **Rate resets** — record each floating-rate change so past interest stays right and the projection uses today's rate
- **Overdraft ledger** — record each park and withdrawal with its date, so past interest is charged on the right balance and the projection shortens accordingly
- **Payoff projection** — when the loan actually closes at the current EMI, and how much earlier than the original date

Interest is calculated at monthly rest on the opening balance of each EMI, and a prepayment goes entirely to principal.

### Saving your data

Without signing in, everything stays in the browser's local storage on that device — nothing is uploaded, and nothing survives clearing site data (use **Account → Export JSON** for a backup).

To sync across devices, sign in from **Track → Account**:

1. **Continue with Google**, or use your email and a password (create an account on the same screen).
2. Forgotten passwords are reset by email; a passwordless sign-in link works too.
3. If you have loans saved on this device, click **Copy this device's loans into my account**.

The backend ships with the app — there is nothing to configure. The publishable key in `index.html` is public by design; row-level security is what keeps each account's rows private. Anyone forking this should point it at their own Supabase project with the schema below.

### Running your own backend

1. Create a project at [supabase.com](https://supabase.com) and open **SQL Editor**.
2. Run [`supabase-schema.sql`](supabase-schema.sql) — it creates the four tables, locks each row to its owner with row-level security, and grants the signed-in role access to them.
3. In **Project Settings → API Keys**, copy the **Project URL** and the **publishable** key into `SUPA_URL` and `SUPA_KEY` at the top of the app script.
4. Under **Authentication → URL Configuration**, set the Site URL and add your host to the redirect allow-list.
5. Google sign-in: create an OAuth client in Google Cloud Console (type *Web application*), add `<your-project>.supabase.co/auth/v1/callback` as the authorised redirect URI, then paste the client ID and secret into **Authentication → Providers → Google**. The app's Google button detects whether the provider is on and explains itself if it is not.

The anon key is meant to be public; row-level security is what keeps each account's data private. No PAN, account number or bank credential is ever stored.

## The math

EMI = P·r·(1+r)ⁿ / ((1+r)ⁿ − 1) on monthly rest, rounded to the nearest rupee.

- **Reduce tenure** — the EMI stays fixed; every prepayment shortens the loan (maximum interest savings).
- **Reduce EMI** — the EMI is recalculated after each prepayment to hold the original close date; ongoing extras can still close the loan earlier.
- **Overdraft** — interest is charged on `max(0, outstanding − parked) × r` each month. Parking is not a repayment: it saves the same interest as an equal prepayment, but the loan closes a few months later because the tail is repaid at zero interest, and the cash remains yours to withdraw. Monthly rest is accurate to about 0.2% against a day-by-day calculation.

Amounts use Indian formatting (lakh / crore) and ₹ currency. Processing fees, insurance and other charges are not modelled.

## Run it

Open `index.html` in any modern browser — no install, no server, no internet required (fonts load from Google Fonts when online and fall back gracefully offline).

## Files

| File | Purpose |
|---|---|
| `index.html` | The entire app — HTML + CSS + JS in one file |
| `supabase-schema.sql` | Tables and row-level security for optional cloud sync |
