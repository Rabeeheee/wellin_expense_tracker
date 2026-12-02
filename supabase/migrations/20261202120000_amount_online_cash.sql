-- Split transaction amount into online + cash (amount remains the total)

alter table public.transactions
  add column if not exists amount_online numeric(12, 2) not null default 0
    check (amount_online >= 0);

alter table public.transactions
  add column if not exists amount_cash numeric(12, 2) not null default 0
    check (amount_cash >= 0);

-- Existing rows: treat full amount as online
update public.transactions
set amount_online = amount
where amount_online = 0
  and amount_cash = 0
  and amount > 0;
