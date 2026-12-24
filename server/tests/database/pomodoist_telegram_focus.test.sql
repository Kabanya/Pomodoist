-- A native timer reaches a ready interval before Telegram opens.
begin;
\ir hosted-mode.inc
select plan(1);
do $$
declare
  actor uuid:=gen_random_uuid(); client uuid:=gen_random_uuid(); sid uuid:=gen_random_uuid();
  tg bigint:=346725409; result jsonb; s jsonb; cmd jsonb; step text;
  rpc constant text:='public.pomodoist_telegram_focus(bigint,uuid,uuid,jsonb)';
begin
  assert not has_function_privilege('authenticated',rpc,'execute');
  assert not has_function_privilege('anon',rpc,'execute');
  assert has_function_privilege('service_role',rpc,'execute');
  assert not has_function_privilege('authenticated','private.pomodoist_focus_impl(jsonb,uuid)','execute');
  assert not has_function_privilege('service_role','private.pomodoist_focus_impl(jsonb,uuid)','execute');
  insert into auth.users(id,email,aud,role,created_at,updated_at)
    values(actor,actor::text||'@example.test','authenticated','authenticated',now(),now());
  insert into public.pomodoist_telegram_accounts(telegram_user_id,user_id,client_id,linked_at)
    values(tg,actor,client,now());
  perform set_config('request.jwt.claim.sub',actor::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',actor,'role','authenticated','session_id',sid)::text,true);
  begin
    perform public.pomodoist_focus('{"action":"read","deviceId":"native"}');
    raise exception 'Missing session accepted';
  exception when sqlstate 'PT401' then null; end;
  insert into auth.sessions(id,user_id,created_at,updated_at) values(sid,actor,now(),now());
  result:=public.pomodoist_focus('{"action":"start","deviceId":"native","requestId":"first","expectedRevision":0,
    "payload":{"preset":{"id":"classic","workSeconds":1500,"shortBreakSeconds":300,"longBreakSeconds":900,
    "intervalsBeforeLongBreak":4},"targetWorkIntervals":2}}');
  s:=result->'session';
  assert s->'interval'->>'status'='running';
  perform set_config('request.jwt.claims','{}',true);
  perform set_config('request.jwt.claim.sub','',true);
  cmd:=jsonb_build_object('id',gen_random_uuid(),'type','focus.complete','focusRevision',s->'revision',
    'runId',s->'run'->>'id','intervalId',s->'interval'->>'id');
  begin
    perform public.pomodoist_telegram_focus(tg,actor,gen_random_uuid(),cmd);
    raise exception 'Mismatched client accepted';
  exception when insufficient_privilege then null; end;
  begin
    perform public.pomodoist_telegram_focus(tg,actor,client,cmd||'{"type":"focus.skip"}');
    raise exception 'Unsupported action accepted';
  exception when invalid_parameter_value then null; end;
  assert public.pomodoist_telegram_focus(tg,actor,client,cmd)->>'code'='focus_not_elapsed';
  update private.pomodoist_focus_accounts set deadline=now()-interval '2 hours' where user_id=actor;
  assert public.pomodoist_telegram_focus(tg,actor,client,cmd)->>'code' is null;
  assert public.pomodoist_telegram_focus(tg,actor,client,cmd)->>'code'='focus_changed';
  select data into s from public.sync_entities where user_id=actor and app_id='pomodoist' and entity_type='focus_live' and entity_id='current';
  assert s->'interval'->>'status'='ready' and s->'interval'->>'type'='shortBreak';
  cmd:=cmd||jsonb_build_object('focusRevision',s->'revision','intervalId',s->'interval'->>'id');
  assert public.pomodoist_telegram_focus(tg,actor,client,cmd)->>'code'='focus_changed';
  foreach step in array array['startReady','pause','resume','stop'] loop
    cmd:=cmd||jsonb_build_object('id',gen_random_uuid(),'type','focus.'||step,'focusRevision',s->'revision');
    assert public.pomodoist_telegram_focus(tg,actor,client,cmd||'{"focusRevision":0}')->>'code'='focus_changed';
    assert public.pomodoist_telegram_focus(tg,actor,client,cmd||'{"intervalId":"other"}')->>'code'='focus_changed';
    if step='stop' then
      update private.pomodoist_focus_accounts set session=jsonb_set(session,'{preset,strictMode}','true') where user_id=actor;
      assert public.pomodoist_telegram_focus(tg,actor,client,cmd||'{"confirmed":true}')->>'code'='strict_exit_required';
      update private.pomodoist_focus_accounts set session=jsonb_set(session,'{preset,strictMode}','false') where user_id=actor;
    end if;
    assert public.pomodoist_telegram_focus(tg,actor,client,cmd)->>'code' is null;
    assert public.pomodoist_telegram_focus(tg,actor,client,cmd)->>'code' is null;
    select data into s from public.sync_entities where user_id=actor and app_id='pomodoist' and entity_type='focus_live' and entity_id='current';
    assert (s->>'revision')::int=(cmd->>'focusRevision')::int+1;
    assert s->'interval'->>'status'=(case step when 'pause' then 'paused' when 'stop' then 'stopped' else 'running' end);
    if step='startReady' then
      assert (s->'interval'->>'startedAt')::timestamptz>=now();
      assert (select deadline>=now()+interval '300 seconds' from private.pomodoist_focus_accounts where user_id=actor);
    end if;
  end loop;
end $$;
select pass('Linked Telegram controls only the intended shared Focus interval and replays replies');
select * from finish();
rollback;
