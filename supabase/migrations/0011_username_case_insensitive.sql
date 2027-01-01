-- Prezdivka musi byt unikatni bez ohledu na velikost pismen ("Matej" a "matej"
-- jsou stejna prezdivka). Stavajici `unique` na sloupci hlida jen presnou shodu.
--
-- Kdyz tento prikaz selze, v tabulce uz jsou dve prezdivky lisici se jen
-- velikosti pismen. Najdes je dotazem:
--   select lower(username), count(*) from public.users
--   group by 1 having count(*) > 1;
-- a jednu z nich prejmenujes.
create unique index users_username_lower_key
  on public.users (lower(username));
