-- ─── 1.1 PROFILES ─────────────────────────────────────────────────────────
-- Menyimpan data user yg extend auth.users (id sama)
create table if not exists public.profiles (
  id            uuid primary key references auth.users(id) on delete cascade,
  name          text not null,
  email         text unique not null,
  username      text unique not null,
  role          text not null default 'user'
                  check (role in ('user', 'helpdesk', 'admin')),
  phone_number  text,
  department    text,
  avatar_url    text,
  is_active     boolean not null default true,
  created_at    timestamptz not null default now()
);

create index if not exists idx_profiles_role on public.profiles(role);


-- ─── 1.2 TICKETS ──────────────────────────────────────────────────────────
-- Tiket bantuan (4 status: open → in_progress → closed, plus 'assigned'
-- sbg legacy yg masih dipakai di CHECK constraint utk kompatibilitas log lama)
create table if not exists public.tickets (
  id           uuid primary key default gen_random_uuid(),
  title        text not null,
  description  text not null,
  status       text not null default 'open'
                  check (status in ('open', 'assigned', 'in_progress', 'closed')),
  category     text not null default 'General',
  image_url    text,                              -- lampiran utama (URL publik)
  attachments  text[],                            -- lampiran tambahan (array URL)
  created_by   uuid not null references public.profiles(id) on delete cascade,
  assigned_to  uuid references public.profiles(id) on delete set null,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz
);

create index if not exists idx_tickets_status      on public.tickets(status);
create index if not exists idx_tickets_created_by  on public.tickets(created_by);
create index if not exists idx_tickets_assigned_to on public.tickets(assigned_to);
create index if not exists idx_tickets_created_at  on public.tickets(created_at desc);


-- ─── 1.3 TICKET_COMMENTS ──────────────────────────────────────────────────
-- Komentar / chat per tiket
create table if not exists public.ticket_comments (
  id          uuid primary key default gen_random_uuid(),
  ticket_id   uuid not null references public.tickets(id) on delete cascade,
  user_id     uuid not null references public.profiles(id) on delete cascade,
  user_name   text not null,                       -- snapshot nama saat komen
  content     text not null,
  created_at  timestamptz not null default now()
);

create index if not exists idx_comments_ticket on public.ticket_comments(ticket_id);


-- ─── 1.4 TICKET_HISTORY ───────────────────────────────────────────────────
-- Audit log timeline (otomatis di-populate via trigger)
create table if not exists public.ticket_history (
  id          uuid primary key default gen_random_uuid(),
  ticket_id   uuid not null references public.tickets(id) on delete cascade,
  status      text not null,
  note        text,
  actor_id    uuid references public.profiles(id) on delete set null,
  actor_name  text,
  created_at  timestamptz not null default now()
);

create index if not exists idx_history_ticket  on public.ticket_history(ticket_id);
create index if not exists idx_history_created on public.ticket_history(created_at);


-- ─── 1.5 NOTIFICATIONS ────────────────────────────────────────────────────
-- In-app bell notification
create table if not exists public.notifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  ticket_id   uuid references public.tickets(id) on delete cascade,
  actor_id    uuid references auth.users(id) on delete set null,
  title       text not null,
  body        text not null,
  kind        text not null,                      -- ticket_created | ticket_assigned | ticket_in_progress | ticket_closed | comment_added
  read_at     timestamptz,
  created_at  timestamptz not null default now()
);

create index if not exists idx_notif_user_created
  on public.notifications(user_id, created_at desc);
create index if not exists idx_notif_unread
  on public.notifications(user_id) where read_at is null;


create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, name, email, username, role, phone_number, department)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', split_part(new.email, '@', 1)),
    new.email,
    coalesce(new.raw_user_meta_data->>'username', split_part(new.email, '@', 1)),
    coalesce(new.raw_user_meta_data->>'role', 'user'),
    new.raw_user_meta_data->>'phone_number',
    new.raw_user_meta_data->>'department'
  )
  on conflict (id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();




alter table public.profiles         enable row level security;
alter table public.tickets          enable row level security;
alter table public.ticket_history   enable row level security;
alter table public.ticket_comments  enable row level security;
alter table public.notifications    enable row level security;


-- ─── PROFILES policies ────────────────────────────────────────────────────
drop policy if exists "Users can view all profiles" on public.profiles;
create policy "Users can view all profiles"
  on public.profiles for select
  using (true);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

drop policy if exists "Admins can update any profile" on public.profiles;
create policy "Admins can update any profile"
  on public.profiles for update
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);


-- ─── TICKETS policies ─────────────────────────────────────────────────────
drop policy if exists "Users can view own tickets" on public.tickets;
create policy "Users can view own tickets"
  on public.tickets for select
  using (
    created_by = auth.uid()
    or assigned_to = auth.uid()
    or exists (
      select 1 from public.profiles
      where id = auth.uid() and role in ('admin', 'helpdesk')
    )
  );

drop policy if exists "Users can create tickets" on public.tickets;
create policy "Users can create tickets"
  on public.tickets for insert
  with check (auth.uid() = created_by);

drop policy if exists "Admins can update any ticket" on public.tickets;
create policy "Admins can update any ticket"
  on public.tickets for update
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

drop policy if exists "Helpdesk can update assigned tickets" on public.tickets;
create policy "Helpdesk can update assigned tickets"
  on public.tickets for update
  using (
    assigned_to = auth.uid()
    and exists (
      select 1 from public.profiles where id = auth.uid() and role = 'helpdesk'
    )
  );

drop policy if exists "Admins can delete tickets" on public.tickets;
create policy "Admins can delete tickets"
  on public.tickets for delete
  using (
    exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );


-- ─── TICKET_HISTORY policies ──────────────────────────────────────────────
drop policy if exists "View history of accessible tickets" on public.ticket_history;
create policy "View history of accessible tickets"
  on public.ticket_history for select
  using (
    exists (
      select 1 from public.tickets t
      where t.id = ticket_id
      and (
        t.created_by = auth.uid()
        or t.assigned_to = auth.uid()
        or exists (
          select 1 from public.profiles
          where id = auth.uid() and role in ('admin', 'helpdesk')
        )
      )
    )
  );

drop policy if exists "Insert history" on public.ticket_history;
create policy "Insert history"
  on public.ticket_history for insert
  with check (auth.uid() is not null);


-- ─── TICKET_COMMENTS policies ─────────────────────────────────────────────
drop policy if exists "View comments on accessible tickets" on public.ticket_comments;
create policy "View comments on accessible tickets"
  on public.ticket_comments for select
  using (
    exists (
      select 1 from public.tickets t
      where t.id = ticket_id
      and (
        t.created_by = auth.uid()
        or t.assigned_to = auth.uid()
        or exists (
          select 1 from public.profiles
          where id = auth.uid() and role in ('admin', 'helpdesk')
        )
      )
    )
  );

drop policy if exists "Users can add comments" on public.ticket_comments;
create policy "Users can add comments"
  on public.ticket_comments for insert
  with check (auth.uid() = user_id);


-- ─── NOTIFICATIONS policies ──────────────────────────────────────────────
drop policy if exists "Users read own notif" on public.notifications;
create policy "Users read own notif"
  on public.notifications for select
  using (user_id = auth.uid());

drop policy if exists "Users update own notif" on public.notifications;
create policy "Users update own notif"
  on public.notifications for update
  using (user_id = auth.uid());

drop policy if exists "Allow insert notifications" on public.notifications;
create policy "Allow insert notifications"
  on public.notifications for insert
  with check (auth.uid() is not null);



-- ─── 4.1 Bucket: ticket-attachments (publik) ─────────────────────────────
insert into storage.buckets (id, name, public)
values ('ticket-attachments', 'ticket-attachments', true)
on conflict (id) do nothing;

drop policy if exists "Authenticated users can upload attachments" on storage.objects;
create policy "Authenticated users can upload attachments"
  on storage.objects for insert
  with check (
    bucket_id = 'ticket-attachments'
    and auth.uid() is not null
  );

drop policy if exists "Anyone can view attachments" on storage.objects;
create policy "Anyone can view attachments"
  on storage.objects for select
  using (bucket_id = 'ticket-attachments');


-- ─── 4.2 Bucket: avatars (publik, untuk foto profil) ─────────────────────
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

drop policy if exists "Avatar public read" on storage.objects;
create policy "Avatar public read"
  on storage.objects for select
  using (bucket_id = 'avatars');

drop policy if exists "Avatar owner upload" on storage.objects;
create policy "Avatar owner upload"
  on storage.objects for insert
  with check (
    bucket_id = 'avatars'
    and auth.uid() is not null
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Avatar owner update" on storage.objects;
create policy "Avatar owner update"
  on storage.objects for update
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Avatar owner delete" on storage.objects;
create policy "Avatar owner delete"
  on storage.objects for delete
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );




alter publication supabase_realtime add table public.notifications;
alter publication supabase_realtime add table public.tickets;
alter publication supabase_realtime add table public.ticket_comments;




select 'tables' as check, count(*) as count
from information_schema.tables
where table_schema = 'public'
  and table_name in ('profiles','tickets','ticket_comments','ticket_history','notifications');

select 'policies' as check, count(*) as count
from pg_policies
where schemaname = 'public';

select 'storage_buckets' as check, count(*) as count
from storage.buckets
where id in ('ticket-attachments', 'avatars');


