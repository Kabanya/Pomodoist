-- Exercise the upload lifecycle using synthetic Storage metadata. No network.
begin;
\ir hosted-mode.inc
select plan(1);
create temp table image_buckets(id text, public boolean, file_size_limit bigint);
create temp table image_objects(bucket_id text, name text, metadata jsonb);
insert into image_buckets values('pomodoist-shared',false,20000000);
do $$
declare definition text;
begin
  definition:=pg_get_functiondef('private.pomodoist_files_impl(jsonb,uuid)'::regprocedure);
  execute replace(replace(definition,'storage.buckets','pg_temp.image_buckets'),'storage.objects','pg_temp.image_objects');
end $$;

do $$
declare
  actor uuid:=gen_random_uuid(); client uuid:=gen_random_uuid(); upload_id uuid:=gen_random_uuid();
  session_id uuid:=gen_random_uuid();
  tg bigint:=346725408; result jsonb; path text;
  original jsonb:='{"action":"capabilities","taskId":"photo"}';
  reserve jsonb:=jsonb_build_object('action','reserveUpload','taskId','photo','name','photo.jpg',
    'uploadId',upload_id,'bytes',10,'contentType','image/jpeg');
  finish_upload jsonb:=jsonb_build_object('action','finishUpload','taskId','photo','uploadId',upload_id);
  download jsonb:=jsonb_build_object('action','download','taskId','photo','attachmentId',upload_id);
begin
  assert not has_function_privilege('authenticated','public.pomodoist_telegram_images(bigint,uuid,uuid,jsonb)','execute');
  assert not has_function_privilege('anon','public.pomodoist_telegram_images(bigint,uuid,uuid,jsonb)','execute');
  assert has_function_privilege('service_role','public.pomodoist_telegram_images(bigint,uuid,uuid,jsonb)','execute');
  assert not has_function_privilege('authenticated','private.pomodoist_files_impl(jsonb,uuid)','execute');
  assert not has_function_privilege('service_role','private.pomodoist_files_impl(jsonb,uuid)','execute');
  insert into auth.users(id,email,aud,role,created_at,updated_at)
    values(actor,actor::text||'@example.test','authenticated','authenticated',now(),now());
  insert into public.pomodoist_telegram_accounts(telegram_user_id,user_id,client_id,linked_at)
    values(tg,actor,client,now());
  insert into public.sync_entities(user_id,app_id,entity_type,entity_id,server_revision,client_updated_at,data)
    values(actor,'pomodoist','task','photo',nextval('public.sync_revision_seq'),now(),'{"content":"Photo"}');
  perform set_config('request.jwt.claims',jsonb_build_object('sub',actor,'role','authenticated')::text,true);
  begin
    perform public.pomodoist_files(original);
    raise exception 'Missing session accepted';
  exception when insufficient_privilege then null; end;
  begin
    perform public.pomodoist_telegram_images(tg,gen_random_uuid(),client,original);
    raise exception 'Wrong account accepted';
  exception when insufficient_privilege then null; end;
  result:=public.pomodoist_telegram_images(tg,actor,client,original);
  assert result->>'reason'='pro_required';
  insert into public.user_entitlements(user_id,app_id,entitlement_id,source,purchase_type,status)
    values(actor,'pomodoist','test:photo','app_store','lifetime','active');
  insert into auth.sessions(id,user_id,created_at,updated_at) values(session_id,actor,now(),now());
  perform set_config('request.jwt.claims',jsonb_build_object('sub',actor,'role','authenticated','session_id',session_id)::text,true);
  assert public.pomodoist_files(original)->>'canUpload'='true';
  perform set_config('request.jwt.claims','{"role":"service_role"}',true);
  begin
    perform public.pomodoist_telegram_images(tg,actor,client,reserve||'{"contentType":"image/svg+xml"}'::jsonb);
    raise exception 'Active content accepted';
  exception when sqlstate '22023' then null; end;
  result:=public.pomodoist_telegram_images(tg,actor,client,reserve);
  path:=result->>'objectPath';
  assert path is not null;
  assert (public.pomodoist_telegram_images(tg,actor,client,original)->'images')='[]'::jsonb;
  insert into image_objects values('pomodoist-shared',path,'{"size":10,"mimetype":"image/jpeg"}');
  perform public.pomodoist_telegram_images(tg,actor,client,finish_upload);
  perform public.pomodoist_telegram_images(tg,actor,client,finish_upload);
  result:=public.pomodoist_telegram_images(tg,actor,client,original);
  assert result->>'monthlyUsedBytes'='10' and jsonb_array_length(result->'images')=1;
  assert result->'images'->0->>'id'=upload_id::text;
  assert exists(select from public.sync_entities where user_id=actor and app_id='pomodoist'
    and entity_type='attachment' and entity_id=upload_id::text and data->>'taskId'='photo');
  assert public.pomodoist_telegram_images(tg,actor,client,download)->>'objectPath'=path;
  begin
    perform public.pomodoist_telegram_images(tg,actor,client,download||'{"taskId":"other"}'::jsonb);
    raise exception 'Cross-task download accepted';
  exception when insufficient_privilege then null; end;
  update public.pomodoist_telegram_accounts set linked_at=null where telegram_user_id=tg;
  begin
    perform public.pomodoist_telegram_images(tg,actor,client,download);
    raise exception 'Unlinked download accepted';
  exception when insufficient_privilege then null; end;
end $$;
select pass('Telegram images require a linked identity and reuse personal task file quotas and sync');
select * from finish();
rollback;
