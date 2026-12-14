-- Onboarding de la Founders App: formulario 2 (62 preguntas) · 13/12/2026
-- Base: Supabase hklrjudyhgprzgvfwuph.  ESTADO: PARTE A APLICADA el 13/12/2026 (OK de Teo).
--
-- Qué hace
--   1. enviar_onboarding(): si la fila tiene respuestas.formulario = '2' exige lo del formulario 2; si no, lo mismo que hoy.
--   2. onboarding_formulario_vigente(): la llave de encendido. Devuelve 2 = arranca con las 62. Solo clientes dados de alta
--      desde el 13/12/2026 14:14 UTC; los anteriores reciben 1 aunque no tengan fila.
--      Mientras esta función no exista, la app nueva sigue dando el formulario 1 a todos (a propósito).
-- Qué NO hace: no agrega columnas ni toca filas, permisos de tablas o respuestas.
-- Orden para publicar: primero aceptar y publicar la app; después correr la PARTE A. En cuanto se corre, quedan encendidas las 62.

-- ============ PARTE A · APLICAR ============
begin;
CREATE OR REPLACE FUNCTION public.enviar_onboarding()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_cliente uuid := public.mi_cliente();
  v_r jsonb;
  v_estado text;
  v_faltan text[];
  v_obl text[] := array['chk.entendido','1.1','1.2','1.3','1.4','1.5','1.6','2.1','2.2','2.3','2.4','2.5.q1','2.5.q2','2.5.q3','2.5.q4','5.1','5.2','5.3','5.4','5.5','5.6','3.1','3.2','3.3','3.4','3.5','4.1','4.2','4.3','4.4','4.5','6.1','6.2','6.3','6.4','6.5','6.6','7.1','7.2','7.3','7.4','8.1','8.2','8.3','8.4','8.5','18.1','18.2','18.3','18.4','18.6','18.7','18.8','19.1','19.2','19.3','19.4','19.5','19.6','19.7','9.1','9.2','9.3','9.4','9.5','10.1','10.2','10.3','10.4','10.5','10.6','10.7','11.1','11.9','11.10','11.11','12.1','12.2','12.3','12.4','12.5','13.1','13.2','13.3','16.1.a','16.1.b','16.1.c','16.2','16.3','16.4','14.1','14.2','14.3','15.1','15.2','15.3','17.1','17.2','rec.identidad','rec.material','chk.slack','chk.acepto'];
  v_notion text;
begin
  if v_cliente is null then raise exception 'Sin cliente'; end if;
  select respuestas, estado into v_r, v_estado from onboarding_respuestas where cliente_id = v_cliente for update;
  if not found then raise exception 'No hay onboarding para enviar'; end if;
  if v_estado in ('enviado','aprobado') then return jsonb_build_object('ok', true, 'ya_enviado', true); end if;
  -- Formulario 2 (62 preguntas, semana 0). La 62 es opcional. Si no hay marca, es el formulario 1, sin cambios.
  if v_r->>'formulario' = '2' then
    v_obl := array['chk.entendido','s0.1','s0.2','s0.3','s0.4','s0.5','s0.6','s0.7','s0.8','s0.9','s0.10','s0.11','s0.12','s0.13','s0.14','s0.15','s0.16','s0.17','s0.18','s0.19','s0.20','s0.21','s0.22','s0.23','s0.24','s0.25','s0.26','s0.27','s0.28','s0.29','s0.30','s0.31','s0.32','s0.33','s0.34','s0.35','s0.36','s0.37','s0.38','s0.39','s0.40','s0.41','s0.42','s0.43','s0.44','s0.45','s0.46','s0.47','s0.48','s0.49','s0.50','s0.51','s0.52','s0.53','s0.54','s0.55','s0.56','s0.57','s0.58','s0.59','s0.60','s0.61','rec.identidad','rec.material','chk.slack','chk.acepto'];
  end if;
  select coalesce(array_agg(k), '{}') into v_faltan from unnest(v_obl) k
    where coalesce(trim(v_r->>k), '') in ('', 'No aplica —')
       or (k like 'chk.%' and v_r->>k is distinct from 'si');
  if array_length(v_faltan, 1) > 0 then
    return jsonb_build_object('ok', false, 'faltan', to_jsonb(v_faltan));
  end if;
  perform set_config('app.onboarding_envio', '1', true);
  update onboarding_respuestas set estado = 'enviado', enviado_en = now(), nota_revision = null, version = version + 1 where cliente_id = v_cliente;
  v_notion := nullif(trim(v_r->>'rec.notion'), '');
  if v_notion ~* '^https?://' then
    update clientes set notion_url = v_notion where id = v_cliente;
  end if;
  perform set_config('app.onboarding_envio', '', true);
  insert into actividad (cliente_id, fuente, resumen) values (v_cliente, 'app', 'Completó el onboarding');
  return jsonb_build_object('ok', true);
end $function$;

CREATE OR REPLACE FUNCTION public.onboarding_formulario_vigente()
 RETURNS integer
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  -- Las 62 son para los clientes dados de alta desde el 13/12/2026. Los de antes siguen con el formulario 1 (decisión de Teo).
  -- Sin cliente (equipo) devuelve 2.
  select case
    when public.mi_cliente() is null then 2
    when exists (select 1 from public.clientes c where c.id = public.mi_cliente() and c.creado >= timestamptz '2026-12-13 14:14:24+00') then 2
    else 1
  end
$function$;
REVOKE ALL ON FUNCTION public.onboarding_formulario_vigente() FROM public, anon;
GRANT EXECUTE ON FUNCTION public.onboarding_formulario_vigente() TO authenticated, service_role;
notify pgrst, 'reload schema';
commit;

-- ============ PARTE B · REVERSA ============
-- B1 · Apagar (lo normal): los nuevos vuelven al formulario 1 y quien ya empezó el 2 lo termina y lo puede enviar.
/*
CREATE OR REPLACE FUNCTION public.onboarding_formulario_vigente()
 RETURNS integer
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$ select 1 $function$;
*/

-- B2 · Volver todo como estaba el 13/12/2026. Se frena sola si alguien tiene el formulario 2 sin enviar
--      (la función vieja le pediría las 99 y no podría enviar). Para eso está B1.
--      No sacar la app nueva mientras haya filas del formulario 2: la app vieja no sabe mostrar esas respuestas.
/*
begin;
do $$ begin
  if exists (select 1 from public.onboarding_respuestas where respuestas->>'formulario' = '2' and estado = 'borrador') then
    raise exception 'Hay onboardings del formulario 2 sin enviar: usar B1';
  end if;
end $$;
CREATE OR REPLACE FUNCTION public.enviar_onboarding()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_cliente uuid := public.mi_cliente();
  v_r jsonb;
  v_estado text;
  v_faltan text[];
  v_obl text[] := array['chk.entendido','1.1','1.2','1.3','1.4','1.5','1.6','2.1','2.2','2.3','2.4','2.5.q1','2.5.q2','2.5.q3','2.5.q4','5.1','5.2','5.3','5.4','5.5','5.6','3.1','3.2','3.3','3.4','3.5','4.1','4.2','4.3','4.4','4.5','6.1','6.2','6.3','6.4','6.5','6.6','7.1','7.2','7.3','7.4','8.1','8.2','8.3','8.4','8.5','18.1','18.2','18.3','18.4','18.6','18.7','18.8','19.1','19.2','19.3','19.4','19.5','19.6','19.7','9.1','9.2','9.3','9.4','9.5','10.1','10.2','10.3','10.4','10.5','10.6','10.7','11.1','11.9','11.10','11.11','12.1','12.2','12.3','12.4','12.5','13.1','13.2','13.3','16.1.a','16.1.b','16.1.c','16.2','16.3','16.4','14.1','14.2','14.3','15.1','15.2','15.3','17.1','17.2','rec.identidad','rec.material','chk.slack','chk.acepto'];
  v_notion text;
begin
  if v_cliente is null then raise exception 'Sin cliente'; end if;
  select respuestas, estado into v_r, v_estado from onboarding_respuestas where cliente_id = v_cliente for update;
  if not found then raise exception 'No hay onboarding para enviar'; end if;
  if v_estado in ('enviado','aprobado') then return jsonb_build_object('ok', true, 'ya_enviado', true); end if;
  select coalesce(array_agg(k), '{}') into v_faltan from unnest(v_obl) k
    where coalesce(trim(v_r->>k), '') in ('', 'No aplica —')
       or (k like 'chk.%' and v_r->>k is distinct from 'si');
  if array_length(v_faltan, 1) > 0 then
    return jsonb_build_object('ok', false, 'faltan', to_jsonb(v_faltan));
  end if;
  perform set_config('app.onboarding_envio', '1', true);
  update onboarding_respuestas set estado = 'enviado', enviado_en = now(), nota_revision = null, version = version + 1 where cliente_id = v_cliente;
  v_notion := nullif(trim(v_r->>'rec.notion'), '');
  if v_notion ~* '^https?://' then
    update clientes set notion_url = v_notion where id = v_cliente;
  end if;
  perform set_config('app.onboarding_envio', '', true);
  insert into actividad (cliente_id, fuente, resumen) values (v_cliente, 'app', 'Completó el onboarding');
  return jsonb_build_object('ok', true);
end $function$;
DROP FUNCTION IF EXISTS public.onboarding_formulario_vigente();
commit;
*/
