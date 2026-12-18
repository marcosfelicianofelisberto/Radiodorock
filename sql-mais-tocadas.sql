-- Execute no Supabase: Painel > SQL Editor > New query > colar e rodar "Run"
-- Isso ativa a contagem GLOBAL de reproduções das rádios mais tocadas.
create table if not exists public.radio_play_counts (
  station_slug text primary key,
  play_count bigint not null default 0
);

alter table public.radio_play_counts enable row level security;

grant select on table public.radio_play_counts to anon, authenticated;

create policy "leitura publica das reproducoes" on public.radio_play_counts
  for select using (true);

create or replace function public.record_radio_play(p_station_slug text, p_visitor_id text)
returns table(play_count bigint)
language plpgsql security definer set search_path = public as $$
begin
  insert into public.radio_play_counts(station_slug, play_count)
  values (left(p_station_slug, 120), 1)
  on conflict (station_slug) do update
    set play_count = public.radio_play_counts.play_count + 1;
  return query select r.play_count from public.radio_play_counts r
    where r.station_slug = left(p_station_slug, 120);
end $$;

grant execute on function public.record_radio_play(text, text) to anon, authenticated;
