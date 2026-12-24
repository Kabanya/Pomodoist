-- Reuse the native revision, deadline, history, strict-mode and replay logic.
-- The owner-only implementation accepts an actor only from the locked mapping
-- below. The native entry point still verifies the caller's active session.
do $extract$
declare
  definition text := pg_get_functiondef('private.pomodoist_focus(jsonb)'::regprocedure);
  signature text := 'private.pomodoist_focus(p_command jsonb)';
  session_check text := 'if actor is null or not private.pomodoist_session_is_active() then';
begin
  if strpos(definition,signature)=0 or strpos(definition,session_check)=0
     or strpos(definition,'actor uuid:=auth.uid();')=0 then
    raise exception 'Unexpected Pomodoist Focus authorization definition';
  end if;
  definition := replace(definition,signature,'private.pomodoist_focus_impl(p_command jsonb, telegram_actor uuid)');
  definition := replace(definition,'actor uuid:=auth.uid();','actor uuid:=coalesce(telegram_actor,auth.uid());');
  definition := replace(definition,session_check,
    'if actor is null or (telegram_actor is null and not private.pomodoist_session_is_active()) then');
  execute definition;
end $extract$;
revoke all on function private.pomodoist_focus_impl(jsonb,uuid) from public,anon,authenticated,service_role;

create or replace function private.pomodoist_focus(p_command jsonb) returns jsonb
language sql security definer set search_path='' as $$
  select private.pomodoist_focus_impl(p_command,null);
$$;

create function public.pomodoist_telegram_focus(
  p_telegram_user_id bigint, p_expected_user_id uuid, p_client_id uuid, p_command jsonb
) returns jsonb language plpgsql security definer set search_path='' as $$
declare
  action text := case p_command->>'type'
    when 'focus.startReady' then 'startReady' when 'focus.pause' then 'pause'
    when 'focus.resume' then 'resume' when 'focus.stop' then 'requestStop'
    -- A device clock can never force a completion. Only a due read may advance.
    when 'focus.complete' then 'read' end;
  cmd jsonb; result jsonb; a private.pomodoist_focus_accounts; s jsonb;
  previous private.pomodoist_focus_requests;
begin
  perform 1 from public.pomodoist_telegram_accounts
    where telegram_user_id=p_telegram_user_id and user_id=p_expected_user_id and client_id=p_client_id
      and linked_at is not null and user_id is distinct from guest_user_id for update;
  if not found then raise exception using errcode='42501',message='Telegram account unavailable'; end if;
  if action is null or coalesce(length(p_command->>'id'),0)<>36
     or jsonb_typeof(p_command->'focusRevision') is distinct from 'number'
     or p_command->>'runId' is null or p_command->>'intervalId' is null then
    raise exception using errcode='22023',message='Invalid Telegram Focus command';
  end if;
  cmd:=jsonb_build_object('deviceId','telegram:'||p_client_id::text,
    'requestId','telegram:'||(p_command->>'id'),'action',action,
    'expectedRevision',p_command->'focusRevision',
    'payload',jsonb_build_object('runId',p_command->>'runId','intervalId',p_command->>'intervalId'));

  -- Take the same locks in the same order as the engine, before checking the
  -- target. A receipt can outlive its interval, including after a lost reply.
  perform pg_advisory_xact_lock_shared(hashtextextended('pomodoist-file-lifecycle',0));
  perform pg_advisory_xact_lock(hashtextextended('pomodoist-google-calendar:'||p_expected_user_id::text,0));
  perform pg_advisory_xact_lock(hashtextextended(p_expected_user_id::text||':pomodoist:focus',0));
  select * into previous from private.pomodoist_focus_requests
    where user_id=p_expected_user_id and request_id=cmd->>'requestId';
  if found then
    if previous.command<>cmd then return '{"code":"focus_changed"}'; end if;
    return jsonb_build_object('code',previous.response->>'code');
  end if;
  select * into a from private.pomodoist_focus_accounts where user_id=p_expected_user_id for update;
  s:=a.session;
  if a.revision is null or to_jsonb(a.revision)<>p_command->'focusRevision'
    or s->'run'->>'id' is distinct from p_command->>'runId'
    or s->'interval'->>'id' is distinct from p_command->>'intervalId'
    or s->'run'->>'status' not in ('active','paused') then
    return '{"code":"focus_changed"}';
  end if;
  if action='read' then
    if s->'interval'->>'status' is distinct from 'running' then return '{"code":"focus_changed"}'; end if;
    if a.deadline is null or a.deadline>clock_timestamp() then return '{"code":"focus_not_elapsed"}'; end if;
  end if;
  -- Strict exit confirmation and countdown remain in the full app.
  if action='requestStop' and s->'preset'->>'strictMode'='true' and s->'interval'->>'status'<>'ready' then
    return '{"code":"strict_exit_required"}';
  end if;
  result:=private.pomodoist_focus_impl(cmd,p_expected_user_id);
  return jsonb_build_object('code',result->>'code');
end $$;
revoke all on function public.pomodoist_telegram_focus(bigint,uuid,uuid,jsonb) from public,anon,authenticated;
grant execute on function public.pomodoist_telegram_focus(bigint,uuid,uuid,jsonb) to service_role;
