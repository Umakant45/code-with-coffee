-- Code with Coffee: owner-only menu management permissions
-- Run this in Supabase SQL Editor after confirming profiles.role is present.

grant select, insert, update, delete on table public.menu_items to authenticated;
grant select on table public.categories to authenticated;

alter table public.menu_items enable row level security;
alter table public.categories enable row level security;

drop policy if exists "Owners can manage menu items" on public.menu_items;
create policy "Owners can manage menu items"
on public.menu_items
for all
to authenticated
using (
  exists (
    select 1
    from public.profiles
    where profiles.id = auth.uid()
      and profiles.role = 'owner'
  )
)
with check (
  exists (
    select 1
    from public.profiles
    where profiles.id = auth.uid()
      and profiles.role = 'owner'
  )
);

-- Categories are read by the menu editor; this policy does not permit
-- category changes from the browser.
drop policy if exists "Owners can read menu categories" on public.categories;
create policy "Owners can read menu categories"
on public.categories
for select
to authenticated
using (
  exists (
    select 1
    from public.profiles
    where profiles.id = auth.uid()
      and profiles.role = 'owner'
  )
);

