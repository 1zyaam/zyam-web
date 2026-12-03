-- Zyam Web — migration 006: JARVIS personal dashboard live snapshot
-- Run this in the Supabase SQL editor (Dashboard -> SQL Editor -> New query)
-- on the SAME project as Zyam Web (ref qiawyevztsvmujzvhuvi, Mumbai).
-- Direct Postgres connections from the assistant VM fail, so this file is
-- applied by hand in the SQL editor. Safe to re-run: CREATE TABLE IF NOT
-- EXISTS + ON CONFLICT upsert on the single seed row.
--
-- What it does:
--   * table public.jarvis_status — ONE row (id = 1) holding the dashboard
--     snapshot JSON (same shape as the embedded dash-data block in
--     src/jarvis/jarvis.html) + updated_at.
--   * RLS on; anyone (anon key) may READ it — the JARVIS page fetches it
--     from the browser with the public anon key. Nobody may write through
--     the API: the assistant updates the row from the SQL editor or with
--     the service_role key, e.g.:
--       update public.jarvis_status
--          set snapshot = '<new json>'::jsonb, updated_at = now()
--        where id = 1;
--   * Until this migration is run, the JARVIS page keeps working on its
--     embedded snapshot (and the last snapshot cached on the device).
-- The PIN is NOT stored here: the lock screen keeps the PIN hash in the
-- browser's localStorage on Zyam's own device, exactly as before.

create table if not exists public.jarvis_status (
  id smallint primary key check (id = 1),
  snapshot jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.jarvis_status enable row level security;

drop policy if exists "jarvis_status: public can read" on public.jarvis_status;
create policy "jarvis_status: public can read"
  on public.jarvis_status for select
  using (true);

-- Seed row: the real snapshot from Thu 3 Dec 2026, 20:00 PKT (10 tasks).
-- Re-running this file refreshes the seed only if the row is still the old
-- one; it never wipes a newer snapshot the assistant has written since.
insert into public.jarvis_status (id, snapshot, updated_at)
values (1, $${"updatedAt":"Thu 3 Dec 2026, 20:00 PKT","dateLine":"Thursday, 3 December 2026","profile":{"firstName":"Zyam","timezone":"Asia/Karachi"},"calendarConnected":false,"agenda":[],"weather":[{"icon":"mist","text":"Mist 17°C now, humidity 81%"},{"icon":"drizzle","text":"Tonight drizzle, low 12°"},{"icon":"aqi","text":"AQI 299 very unhealthy (PM2.5)","warn":true},{"icon":"sun","text":"Sunrise 6:50 AM, sunset 5:04 PM — Fri 4 Dec: 20°/13°, cloudy"}],"items":[{"icon":"clapper","needsYou":true,"badge":"build","status":"Building now","title":"ZYAM POS ad — building now","detail":"Phoenix-style motion-graphics ad, ~50–60s, ZYAM POS, Rs 1,500, WhatsApp +92 320 0025667. Stages: style study → build → verify → deliver.","metric":{"value":"60s","label":"ad length"},"stages":[{"label":"Style study","state":"done"},{"label":"Build","state":"current"},{"label":"Verify","state":"pending"},{"label":"Deliver","state":"pending"}]},{"icon":"split","needsYou":true,"badge":"build","status":"Building now","title":"Demo vs Trial fix — building now","detail":"Demo = one click straight into the fixed demo; Trial = form that creates the visitor's OWN demo account with their chosen name.","metric":{"value":"2","label":"flows split"},"stages":[{"label":"Issue found","state":"done"},{"label":"Build","state":"current"},{"label":"Verify","state":"pending"},{"label":"Deploy","state":"pending"}]},{"icon":"captions","needsYou":true,"badge":"need","status":"Needs your code","title":"Life in China captions — send the consent code","detail":"10 of 12 videos uploaded; captions need the youtube.force-ssl consent code from you. Retry for the 2 failed Shorts fires tonight at midnight.","metric":{"value":"10/12","label":"uploaded"},"stages":[{"label":"Upload","state":"done"},{"label":"Consent code","state":"blocked"},{"label":"Attach captions","state":"pending"},{"label":"Publish","state":"pending"}]},{"icon":"rocket","needsYou":true,"badge":"need","status":"Awaiting approval","title":"ZYAM POS v4 — deploy needs your call","detail":"All 37 Phoenix sections rebuilt as ZYAM POS and verified (build clean, 0 errors) but NOT deployed. Needs your preview check and approval.","metric":{"value":"37","label":"sections"},"stages":[{"label":"Analysis","state":"done"},{"label":"Build","state":"done"},{"label":"Verify","state":"done"},{"label":"Deploy","state":"pending"}]},{"icon":"scissors","needsYou":true,"badge":"stop","status":"Stopped","title":"Textile design — STOPPED","detail":"V6 rejected as completely useless. No more work on it until you say so.","metric":{"value":"V6","label":"rejected"},"stages":[{"label":"V6 built","state":"done"},{"label":"Reviewed","state":"done"},{"label":"Work stopped","state":"stopped"}]},{"icon":"play","needsYou":false,"badge":"track","status":"Tracking","title":"YouTube — 67 views, 0 subs","detail":"Life in China 10/12 uploaded, 7 Shorts going public 3–6 Dec. GTA: 17 clips public. Story 3 and Tiger and Rose Part 3 ready, not uploaded.","metric":{"value":"67","label":"views"},"stages":[{"label":"GTA 17 public","state":"done"},{"label":"Uploads 10/12","state":"current"},{"label":"Shorts 3–6 Dec","state":"pending"},{"label":"Story uploads","state":"pending"}]},{"icon":"briefcase","needsYou":false,"badge":"track","status":"Tracking","title":"Job hunt — 67 applications","detail":"LinkedIn: 485 people messaged, 602 connections. Lahore jobs and GCWUF decisions still pending.","metric":{"value":"67","label":"applied"},"stages":[{"label":"67 applied","state":"done"},{"label":"Outreach","state":"done"},{"label":"Decisions","state":"current"}]},{"icon":"store","needsYou":false,"badge":"track","status":"Monitoring","title":"Fiverr — 4 gigs live, 0 orders","detail":"93 impressions, 0 clicks, 0 orders. Inbox monitored every 30 min.","metric":{"value":"93","label":"impressions"},"stages":[{"label":"4 gigs live","state":"done"},{"label":"Inbox watch","state":"current"},{"label":"First order","state":"pending"}]},{"icon":"zip","needsYou":false,"badge":"pause","status":"Paused","title":"Zipper Short v2 — stopped","detail":"Waiting for your WhatsApp reference video and caption method before rebuilding.","metric":{"value":"v2","label":"on hold"},"stages":[{"label":"V1 done","state":"done"},{"label":"Reference video","state":"blocked"},{"label":"Rebuild","state":"pending"}]},{"icon":"core","needsYou":false,"badge":"build","status":"In progress","title":"JARVIS dashboard rebuild — in progress","detail":"This rebuild: graphs, icons, vectors, motions and animations instead of text.","metric":{"value":"HUD","label":"this page"},"stages":[{"label":"Design","state":"done"},{"label":"Build","state":"current"},{"label":"Verify","state":"pending"},{"label":"Go live","state":"pending"}]}]}$$::jsonb, '2026-12-03 20:00:00+05')
on conflict (id) do nothing;

select id, updated_at, jsonb_array_length(snapshot->'items') as tasks
from public.jarvis_status;
