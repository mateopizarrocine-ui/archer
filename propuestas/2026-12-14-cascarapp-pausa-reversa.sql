-- Reversa de la pausa de cuentas (CascarApp, 14/12/2026): vuelve las 5 reglas de acceso a como estaban antes.
-- La columna pausa_hasta y ca_pausar() quedan sin uso (no hace falta borrarlas).
-- Solo sacar la pausa de una persona: select public.ca_pausar('<id>', null);

CREATE OR REPLACE FUNCTION public.ca_es_completo(_uid uuid DEFAULT auth.uid())
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.ca_usuario where id = _uid
                   and ((plan = 'completo' and (plan_hasta is null or plan_hasta > now())) or equipo
                        or prueba_hasta > now() or tv_hasta > now()))
$function$;

CREATE OR REPLACE FUNCTION public.ca_es_pago(_uid uuid DEFAULT auth.uid())
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (select 1 from public.ca_usuario where id = _uid
                   and ((plan = 'completo' and (plan_hasta is null or plan_hasta > now())) or equipo))
$function$;

CREATE OR REPLACE FUNCTION public.ca_estado()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare me uuid := auth.uid(); u public.ca_usuario; completo boolean; pago boolean; adentro boolean; out jsonb;
begin
  if me is null then raise exception 'sin sesión'; end if;
  select * into u from public.ca_usuario where id = me;
  if found and u.setter is null then
    perform set_config('ca.interno', '1', true);
    update public.ca_usuario set setter = public.ca_elegir_setter() where id = me returning * into u;
    perform set_config('ca.interno', '', true);
  end if;
  pago := u.id is not null and ((u.plan = 'completo' and (u.plan_hasta is null or u.plan_hasta > now())) or u.equipo);
  completo := pago or (u.id is not null and (coalesce(u.prueba_hasta > now(), false) or coalesce(u.tv_hasta > now(), false)));
  adentro := completo or (u.id is not null and u.plan <> 'completo' and u.tv_hasta is null
                          and exists (select 1 from public.ca_onboarding where usuario_id = me));
  select jsonb_build_object(
    'usuario', case when u.id is null then null else jsonb_build_object(
        'id', u.id, 'email', u.email, 'nombre', coalesce(u.nombre, ''), 'whatsapp', coalesce(u.whatsapp, ''),
        'instagram', coalesce(u.instagram, ''), 'proveedor', u.proveedor, 'consentimiento', u.consentimiento,
        'plan', u.plan, 'origen', u.origen, 'created_at', u.created_at, 'foto_url', u.foto_url,
        'bio', coalesce(u.bio, ''), 'mostrar', u.mostrar, 'equipo', u.equipo, 'prueba_hasta', u.prueba_hasta,
        'tv_hasta', u.tv_hasta, 'plan_hasta', u.plan_hasta,
        'acceso', case when u.plan = 'completo' and (u.plan_hasta is null or u.plan_hasta > now()) then 'pago' when u.equipo then 'equipo'
                       when u.tv_hasta > now() then 'tv' when u.prueba_hasta > now() then 'prueba' end,
        'vencio', case when not adentro then case when u.plan = 'completo' and u.plan_hasta <= now() then 'completo'
                       when u.tv_hasta <= now() then 'tv' when u.prueba_hasta <= now() then 'prueba' end end,
        'adentro', adentro) end,
    'respuestas', (select to_jsonb(respuestas) from public.ca_descubrimiento where usuario_id = me),
    'perfil', coalesce((select perfil from public.ca_descubrimiento where usuario_id = me), '{}'::jsonb),
    'profundizado', coalesce((select profundizado_at is not null from public.ca_descubrimiento where usuario_id = me), false),
    'diagnostico', (select jsonb_build_object('rama', rama, 'valores', valores, 'created_at', created_at, 'fuente', fuente)
                      from public.ca_diagnostico where usuario_id = me order by created_at desc limit 1),
    'checkins', coalesce((select jsonb_agg(jsonb_build_object('fecha', fecha, 'energia', energia, 'avance', avance, 'traba', traba, 'nota', coalesce(nota, '')) order by fecha desc)
                      from (select * from public.ca_checkin where usuario_id = me order by fecha desc limit 120) c), '[]'::jsonb),
    'tareas', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'fecha', fecha, 'orden', orden, 'titulo', titulo, 'detalle', coalesce(detalle, ''), 'tipo', tipo, 'done', done))
                      from public.ca_tarea where usuario_id = me and fecha >= current_date - 2), '[]'::jsonb),
    'proposito', coalesce((select jsonb_object_agg(parte, valor) from public.ca_proposito where usuario_id = me), '{}'::jsonb),
    'eventos', coalesce((select jsonb_agg(jsonb_build_object('tipo', tipo, 'detalle', detalle, 'created_at', created_at) order by created_at)
                      from (select * from public.ca_evento where usuario_id = me order by created_at desc limit 300) e), '[]'::jsonb),
    'onboarding', (select to_jsonb(o) - 'usuario_id' - 'airtable_cliente_id' from public.ca_onboarding o where usuario_id = me),
    'setter', (select jsonb_build_object('nombre', s.nombre, 'whatsapp', s.whatsapp) from public.ca_setter s
                where s.codigo = u.setter and s.activo and coalesce(s.whatsapp, '') <> ''),
    'accesos', coalesce((select jsonb_object_agg(clave, cuerpo) from public.ca_contenido
                where plan_requerido = 'gratis' or (completo and ((tipo is distinct from 'llamada' and clave <> 'onb-calendario') or pago))), '{}'::jsonb),
    'llamadas', coalesce((select jsonb_agg(jsonb_build_object('id', l.id, 'titulo', l.titulo, 'tema', l.tema, 'quien', l.quien,
                  'inicio', l.inicio, 'fin', l.fin, 'meet', case when pago or (completo and l.abierta) then l.meet end, 'abierta', l.abierta) order by l.inicio)
                from public.ca_llamada l
                where adentro and coalesce(l.fin, l.inicio + interval '1 hour') > now() and l.inicio < now() + interval '15 days'), '[]'::jsonb),
    'proceso', (select jsonb_build_object(
                  'cfg', jsonb_build_object('avatar', p.avatar, 'inicio', p.inicio, 'dias', to_jsonb(p.dias), 'minutos', p.minutos,
                          'publicaciones', p.publicaciones, 'diaProfundo', p.dia_profundo),
                  'version', p.version,
                  'vistos', to_jsonb(p.logros_vistos),
                  'prog', coalesce((select jsonb_object_agg(s.sesion_id, jsonb_strip_nulls(jsonb_build_object('estado', s.estado, 'fecha', s.fecha, 'link', s.link, 'at', s.updated_at,
                                      'archivos', case when jsonb_array_length(s.archivos) > 0 then s.archivos end)))
                            from public.ca_plan_sesion s where s.usuario_id = me), '{}'::jsonb))
                from public.ca_plan p where p.usuario_id = me),
    'desbloqueos', coalesce((select jsonb_agg(clave) from public.ca_desbloqueo where usuario_id = me), '[]'::jsonb),
    'pasaporte', (select texto from public.ca_nota where usuario_id = me and clave = 'pasaporte'),
    'lectura', jsonb_strip_nulls(jsonb_build_object(
                  '1', (select texto from public.ca_nota where usuario_id = me and clave = 'diagnostico-ia'),
                  '2', (select texto from public.ca_nota where usuario_id = me and clave = 'diagnostico-ia-2'))),
    'rating_pendiente', u.id is not null and u.created_at < now() - interval '3 days'
                  and not exists (select 1 from public.ca_rating r where r.usuario_id = me and r.periodo = public.ca_periodo())
  ) into out;
  return out;
end $function$;

CREATE OR REPLACE FUNCTION public.ca_proteger_usuario()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v3 uuid;
begin
  if tg_op = 'INSERT' then
    if coalesce(new.email, '') = '' then
      new.email := coalesce((select email from auth.users where id = new.id), '');
    end if;
    v3 := public.ca_alumno_v3(new.id, new.email);
  end if;
  -- sin JWT (service_role, SQL del panel) o staff: puede todo
  if public.ca_es_interno() or public.is_staff() or current_setting('ca.interno', true) = '1' then
    if v3 is not null then
      new.origen := 'alumno_v3'; new.alumno_id := v3; new.setter := 'A';
      new.prueba_hasta := coalesce(new.prueba_hasta, now() + interval '7 days');
    end if;
    new.updated_at := now();
    return new;
  end if;
  if tg_op = 'INSERT' then
    new.plan := 'gratis';
    new.alumno_id := null; new.persona_id := null; new.airtable_record_id := null;
    new.puntos := 0; new.segmento := 'frio'; new.setter := null;
    new.equipo := false; new.prueba_hasta := null; new.tv_desde := null; new.tv_hasta := null; new.plan_hasta := null;
    new.email := coalesce((select email from auth.users where id = new.id), new.email);
    if v3 is not null then
      new.origen := 'alumno_v3'; new.alumno_id := v3; new.setter := 'A';
      new.prueba_hasta := now() + interval '7 days';
    end if;
  else
    new.plan := old.plan; new.alumno_id := old.alumno_id; new.persona_id := old.persona_id;
    new.airtable_record_id := old.airtable_record_id; new.puntos := old.puntos; new.segmento := old.segmento;
    new.setter := old.setter;
    new.email := old.email; new.created_at := old.created_at; new.origen := old.origen;
    new.equipo := old.equipo; new.prueba_hasta := old.prueba_hasta; new.tv_desde := old.tv_desde; new.tv_hasta := old.tv_hasta; new.plan_hasta := old.plan_hasta;
  end if;
  if new.consentimiento and (tg_op = 'INSERT' or not old.consentimiento) then new.consentimiento_at := now(); end if;
  new.updated_at := now();
  return new;
end $function$;

CREATE OR REPLACE FUNCTION public.ca_tiene_acceso(_uid uuid DEFAULT auth.uid())
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select public.ca_es_completo(_uid)
      or exists (select 1 from public.ca_onboarding o join public.ca_usuario u on u.id = o.usuario_id
                  where o.usuario_id = _uid and u.plan <> 'completo' and u.tv_hasta is null)
$function$;
