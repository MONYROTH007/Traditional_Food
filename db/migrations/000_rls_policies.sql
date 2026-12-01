-- Row-Level Security policies on public.entries.
--
-- These were created in the Supabase dashboard before migrations existed.
-- This file records them exactly as they are live (read from pg_policies on
-- 2026-12-01), so they can be reviewed in the repo. Running it again is safe:
-- each policy is dropped and re-created unchanged.
--
-- is_reviewer() checks the caller against public.reviewers. Moving an entry
-- from pending to published or returned is done only by the review_entry RPC,
-- never by these policies.

begin;

alter table public.entries enable row level security;

-- READ: everyone sees published entries. A signed-in owner also sees their own
-- entries in any status (/my-entries, edit page), and a reviewer sees every
-- entry, which is how /review lists the pending ones.
drop policy if exists "anyone can read published entries" on public.entries;
create policy "anyone can read published entries"
  on public.entries for select
  to public
  using (
    status = 'published'
    or (select auth.uid()) = owner
    or (select is_reviewer())
  );

-- ADD: a signed-in user may only add a row they own, and it must start as
-- pending. Nobody can insert an entry that is already published.
drop policy if exists "owners add their own entries" on public.entries;
create policy "owners add their own entries"
  on public.entries for insert
  to authenticated
  with check (
    (select auth.uid()) = owner
    and status = 'pending'
  );

-- EDIT: only the owner may edit, and an edit must leave the row pending, so a
-- returned or published entry goes back into the review queue. The
-- is_reviewer() branch lets a reviewer save their own entry with another
-- status.
drop policy if exists "owner edit their own entries" on public.entries;
create policy "owner edit their own entries"
  on public.entries for update
  to authenticated
  using ((select auth.uid()) = owner)
  with check (
    (select auth.uid()) = owner
    and (status = 'pending' or (select is_reviewer()))
  );

-- DELETE: only the owner. The policy applies to every role, but a logged-out
-- caller has auth.uid() = null, which never equals owner, so it deletes nothing.
drop policy if exists "owner delete their own entries" on public.entries;
create policy "owner delete their own entries"
  on public.entries for delete
  to public
  using (auth.uid() = owner);

commit;
