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
- **Payoff projection** — when the loan actually closes at the current EMI, and how much earlier than the original date

Interest is calculated at monthly rest on the opening balance of each EMI, and a prepayment goes entirely to principal.

### Saving your data

Without signing in, everything stays in the browser's local storage on that device — nothing is uploaded, and nothing survives clearing site data (use **Account → Export JSON** for a backup).

To sync across devices, connect a free Supabase project:

1. Create a project at [supabase.com](https://supabase.com) and open **SQL Editor**.
2. Run [`supabase-schema.sql`](supabase-schema.sql) — it creates the three tables and locks each row to its owner with row-level security.
3. In **Project Settings → API**, copy the **Project URL** and the **anon public** key.
4. In the app open **Account**, paste both, and click **Save connection**.
5. Sign in with your email — you get a sign-in link (and a 6-digit code if you add `{{ .Token }}` to the Magic Link template under **Authentication → Email Templates**).
6. If you have loans saved on this device, click **Copy this device's loans into my account**.

The anon key is meant to be public; row-level security is what keeps each account's data private. No PAN, account number or bank credential is ever stored.

## The math

EMI = P·r·(1+r)ⁿ / ((1+r)ⁿ − 1) on monthly rest, rounded to the nearest rupee.

- **Reduce tenure** — the EMI stays fixed; every prepayment shortens the loan (maximum interest savings).
- **Reduce EMI** — the EMI is recalculated after each prepayment to hold the original close date; ongoing extras can still close the loan earlier.

Amounts use Indian formatting (lakh / crore) and ₹ currency. Processing fees, insurance and other charges are not modelled.

## Run it

Open `index.html` in any modern browser — no install, no server, no internet required (fonts load from Google Fonts when online and fall back gracefully offline).

## Files

| File | Purpose |
|---|---|
| `index.html` | The entire app — HTML + CSS + JS in one file |
| `supabase-schema.sql` | Tables and row-level security for optional cloud sync |
