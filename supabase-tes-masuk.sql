-- Tes Masuk SSK — jalankan sekali di Supabase Dashboard > SQL Editor
-- Project: oqifuiuuiazgazhjazih

create table if not exists public.ssk_tes_masuk (
  id           uuid primary key default gen_random_uuid(),
  created_at   timestamptz not null default now(),
  nama         text not null check (char_length(nama) between 1 and 120),
  username     text not null check (char_length(username) between 1 and 80),
  kota         text not null check (char_length(kota) between 1 and 120),
  status       text not null,
  tujuan       text not null,
  skill_lain   text,
  foto         text check (foto is null or char_length(foto) < 200000), -- data URL JPEG kecil (maks ~150KB)
  jurusan      text[] not null,
  skor         jsonb not null,   -- {"Marketing":[1,3,2], ...}
  portofolio   text not null,
  hasil        jsonb not null,   -- [{"jurusan":"AI","label":"AI","kelas":2,"nama_kelas":"Kelas Praktik"}]
  nomor_induk  text,
  user_agent   text
);

alter table public.ssk_tes_masuk enable row level security;

-- Pengunjung (anon) hanya boleh MENAMBAH data, tidak bisa membaca/mengubah/menghapus.
drop policy if exists "anon bisa insert" on public.ssk_tes_masuk;
create policy "anon bisa insert" on public.ssk_tes_masuk
  for insert to anon, authenticated
  with check (true);

grant insert on public.ssk_tes_masuk to anon, authenticated;

-- View ringkas untuk dibaca di Table Editor / export CSV (tanpa kolom foto)
create or replace view public.ssk_tes_masuk_ringkas
with (security_invoker = true) as
select
  created_at, nama, username, kota, status, tujuan, portofolio,
  array_to_string(jurusan, ', ') as jurusan,
  (select string_agg((h->>'label') || ': Kelas ' || (h->>'kelas'), ' | ')
     from jsonb_array_elements(hasil) h) as hasil_kelas,
  nomor_induk
from public.ssk_tes_masuk
order by created_at desc;

revoke all on public.ssk_tes_masuk_ringkas from anon, authenticated;
