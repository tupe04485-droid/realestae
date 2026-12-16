create extension if not exists pgcrypto;
create table if not exists public.profiles(
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '', phone text not null default '',
 role text not null default 'buyer' check(role in('owner','broker','buyer')),
 created_at timestamptz not null default now()
);
create or replace function public.new_profile() returns trigger language plpgsql security definer set search_path=public as $$
begin
 insert into public.profiles(id,full_name,phone,role) values(
 new.id,coalesce(new.raw_user_meta_data->>'full_name',''),
 coalesce(new.raw_user_meta_data->>'phone',''),
 case when new.raw_user_meta_data->>'role' in('owner','broker','buyer') then new.raw_user_meta_data->>'role' else 'buyer' end
 ) on conflict(id) do nothing; return new;
end;$$;
drop trigger if exists create_profile_after_signup on auth.users;
create trigger create_profile_after_signup after insert on auth.users for each row execute procedure public.new_profile();
create table if not exists public.properties(
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references public.profiles(id) on delete cascade,
 passport_id text not null unique, title text not null,
 property_type text not null check(property_type in('Plot','Land','House','Flat','Shop','Commercial')),
 location text not null check(location in('Shirdi','Rahata','Shrirampur')),
 price numeric(14,2) not null check(price>0), area text not null, description text not null default '',
 status text not null default 'active' check(status in('active','pending','sold','inactive')),
 created_at timestamptz not null default now()
);
create table if not exists public.property_images(
 id uuid primary key default gen_random_uuid(),property_id uuid not null references public.properties(id) on delete cascade,
 owner_id uuid not null references public.profiles(id) on delete cascade,path text not null,url text not null,created_at timestamptz default now()
);
create table if not exists public.enquiries(
 id uuid primary key default gen_random_uuid(),property_id uuid not null references public.properties(id) on delete cascade,
 buyer_id uuid not null references public.profiles(id) on delete cascade,message text not null default '',
 requested_visit_date date,status text not null default 'pending' check(status in('pending','contacted','visit_scheduled','closed')),
 created_at timestamptz default now(),unique(property_id,buyer_id)
);
alter table public.profiles enable row level security;
alter table public.properties enable row level security;
alter table public.property_images enable row level security;
alter table public.enquiries enable row level security;
create policy "profile self read" on public.profiles for select to authenticated using(id=auth.uid());
create policy "profile self update" on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
create policy "public active listings" on public.properties for select using(status='active' or owner_id=auth.uid());
create policy "owner insert listing" on public.properties for insert to authenticated with check(owner_id=auth.uid() and exists(select 1 from public.profiles where id=auth.uid() and role='owner'));
create policy "owner update listing" on public.properties for update to authenticated using(owner_id=auth.uid()) with check(owner_id=auth.uid());
create policy "owner delete listing" on public.properties for delete to authenticated using(owner_id=auth.uid());
create policy "public listing photos" on public.property_images for select using(exists(select 1 from public.properties p where p.id=property_id and(p.status='active' or p.owner_id=auth.uid())));
create policy "owner add listing photos" on public.property_images for insert to authenticated with check(owner_id=auth.uid() and exists(select 1 from public.properties p where p.id=property_id and p.owner_id=auth.uid()));
create policy "owner delete listing photos" on public.property_images for delete to authenticated using(owner_id=auth.uid());
create policy "buyer create enquiry" on public.enquiries for insert to authenticated with check(buyer_id=auth.uid());
create policy "buyer or owner read enquiry" on public.enquiries for select to authenticated using(buyer_id=auth.uid() or exists(select 1 from public.properties p where p.id=property_id and p.owner_id=auth.uid()));
create policy "owner update enquiry" on public.enquiries for update to authenticated using(exists(select 1 from public.properties p where p.id=property_id and p.owner_id=auth.uid())) with check(exists(select 1 from public.properties p where p.id=property_id and p.owner_id=auth.uid()));
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('property-photos','property-photos',true,5242880,array['image/jpeg','image/png','image/webp']) on conflict(id) do nothing;
create policy "read listing photos" on storage.objects for select using(bucket_id='property-photos');
create policy "upload own listing photos" on storage.objects for insert to authenticated with check(bucket_id='property-photos' and (storage.foldername(name))[1]=auth.uid()::text);
create policy "delete own listing photos" on storage.objects for delete to authenticated using(bucket_id='property-photos' and (storage.foldername(name))[1]=auth.uid()::text);
-- Production note: self-selected roles are for prototype only. Add manual verification/admin controls before launch.
