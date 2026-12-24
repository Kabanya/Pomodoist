-- Share exactly one quota, ownership, metadata and sync implementation. Normal
-- callers still need auth.sessions. Only the locked Telegram mapping below may
-- supply an actor without a Supabase session. Keep the helper owner-only.
do $extract$
declare
  definition text := pg_get_functiondef('private.pomodoist_files(jsonb)'::regprocedure);
  signature text := 'private.pomodoist_files(p_request jsonb)';
  session_check text := $old$or not exists(select 1 from auth.sessions where user_id=actor and id::text=auth.jwt()->>'session_id'
      and (not_after is null or not_after>now())) then$old$;
begin
  if strpos(definition,signature)=0 or strpos(definition,session_check)=0
     or strpos(definition,'actor uuid:=auth.uid();')=0 then
    raise exception 'Unexpected Pomodoist file authorization definition';
  end if;
  definition := replace(definition,signature,'private.pomodoist_files_impl(p_request jsonb, telegram_actor uuid)');
  definition := replace(definition,'actor uuid:=auth.uid();','actor uuid:=coalesce(telegram_actor,auth.uid());');
  definition := replace(definition,session_check,$new$or (telegram_actor is null and not exists(
      select 1 from auth.sessions where user_id=actor and id::text=auth.jwt()->>'session_id'
      and (not_after is null or not_after>now()))) then$new$);
  execute definition;
end $extract$;
revoke all on function private.pomodoist_files_impl(jsonb,uuid) from public,anon,authenticated,service_role;

create or replace function private.pomodoist_files(p_request jsonb) returns jsonb
language sql security definer set search_path='' as $$
  select private.pomodoist_files_impl(p_request,null);
$$;

create function public.pomodoist_telegram_images(
  p_telegram_user_id bigint, p_expected_user_id uuid, p_client_id uuid, p_request jsonb
) returns jsonb language plpgsql security definer set search_path='' as $$
declare
  action text:=p_request->>'action'; task text:=p_request->>'taskId';
  types constant text[]:=array['image/jpeg','image/png','image/webp','image/gif','image/avif','image/bmp'];
  result jsonb;
begin
  perform 1 from public.pomodoist_telegram_accounts
    where telegram_user_id=p_telegram_user_id and user_id=p_expected_user_id and client_id=p_client_id
      and linked_at is not null and user_id is distinct from guest_user_id for update;
  if not found then raise exception using errcode='42501',message='Telegram account unavailable'; end if;
  if action is null or action not in ('capabilities','reserveUpload','finishUpload','download')
     or coalesce(length(task),0) not between 1 and 200
     or p_request ?| array['scopeId','projectId','personalUserId','objectPath','quotaUserId']
     or (action='reserveUpload' and not (coalesce(p_request->>'contentType','')=any(types))) then
    raise exception using errcode='22023',message='Invalid task image request';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('pomodoist-file-lifecycle',0));
  if action in ('finishUpload','download') then
    perform 1 from private.pomodoist_uploads
      where id=(case when action='finishUpload' then p_request->>'uploadId' else p_request->>'attachmentId' end)::uuid
        and personal_user_id=p_expected_user_id and task_id=task and content_type=any(types)
        and deleted_at is null for update;
    if not found then raise exception using errcode='42501',message='Task image inaccessible'; end if;
  end if;
  result:=private.pomodoist_files_impl(p_request,p_expected_user_id);
  if action='capabilities' then
    return result || jsonb_build_object('images',coalesce((
      select jsonb_agg(jsonb_build_object('id',id,'name',name,'bytes',bytes,'contentType',content_type)
        order by finished_at desc,id) from private.pomodoist_uploads
        where personal_user_id=p_expected_user_id and task_id=task and content_type=any(types)
          and finished_at is not null and deleted_at is null
    ),'[]'::jsonb));
  end if;
  return result;
end $$;
revoke all on function public.pomodoist_telegram_images(bigint,uuid,uuid,jsonb) from public,anon,authenticated;
grant execute on function public.pomodoist_telegram_images(bigint,uuid,uuid,jsonb) to service_role;
