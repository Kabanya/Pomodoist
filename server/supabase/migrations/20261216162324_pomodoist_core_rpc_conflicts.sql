-- PostgREST 14 retries SQLSTATE 40001 with the same arguments. A stale
-- revision, account mapping or recurrence source requires a new decision.
-- Patch the installed definitions to preserve earlier changes and grants.
do $rpc_conflicts$
declare
  target regprocedure;
  definition text;
  conflict_code constant text := $pattern$errcode\s*=\s*'40001'$pattern$;
begin
  foreach target in array array[
    'public.pomodoist_openclaw_action(uuid,uuid,uuid,uuid,text,text,bigint,jsonb,jsonb)'::regprocedure,
    'public.push_pomodoist_telegram_changes(bigint,uuid,uuid,jsonb)'::regprocedure,
    'public.unlink_pomodoist_telegram(bigint,uuid,uuid)'::regprocedure,
    'private.pomodoist_shared_apply(uuid,uuid,text,jsonb)'::regprocedure
  ] loop
    definition := pg_catalog.pg_get_functiondef(target);
    if pg_catalog.regexp_count(definition, conflict_code) <> 1 then
      raise exception 'Expected exactly one application conflict in %', target;
    end if;
    execute pg_catalog.regexp_replace(definition, conflict_code, $new$errcode = 'PT409'$new$);
  end loop;
end
$rpc_conflicts$;
