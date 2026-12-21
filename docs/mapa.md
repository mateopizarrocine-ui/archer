# Mapa de Archer · rutinas, IDs, conectores y disparadores

## La regla de Servicio (21/12/2026)

Sale de un análisis de 70 pedidos (`cascara-hq/entregables/autonomia-de-aye.md`). El texto que manda está en `prompts/core.md`. Cómo se aplica en cada lado:

| Dónde | Cómo pide Aye | Quién frena lo que es de Teo | Cómo sale | Cómo se deshace |
|---|---|---|---|---|
| CascarApp | #cascarapp-updates | Control automático de GitHub (`cascarapp/.github/servicio`) | Vista previa + «publicar» | Otro pedido, o «deshacer» de Teo |
| Founders App y La Cáscara APP | #operaciones-cáscara | Archer · Apps, leyendo el cambio completo. **No hay control automático** | Borrador de Lovable + «publicar» | Otro borrador que vuelve atrás |
| DESK (sección Programa) | Archer en DESK (`contexto.ruta = 'construir'`) | Archer · Desk deja el PR en borrador | PR `archer/*`, se publica solo | Botón «Deshacer» en DESK → PR que revierte |

- **Aviso diario a Aye:** lo manda solo Archer · Apps, en la pasada de las 9:59, en #operaciones-cáscara, si hay algo. Junta las líneas **Aye** · de «⏳ Esperando a otros» del tablero, más los pedidos de DESK en paso `espera_persona`. Se eligió Apps porque ya lee el tablero entero y ya le escribe ahí.
- **Estados en DESK** (`hq_feedback.contexto`): `paso` = `armando` | `espera_teo` | `espera_persona`, `paso_detalle`, `pr`, `sigue_a`, `deshacer_de`. Los escribe Archer · Desk y los muestra DESK (`FB_PASOS` en `index.html`). Si cambia un nombre, cambia en los dos lados.
- **Estado al 21/12:** desplegado en los tres sectores (`8cf5e6b`). Lo que falta está en `pasos-teo.md`.

### Lovable: por qué borradores

Publicar en Lovable publica toda la versión principal del proyecto. Por eso en Founders App y La Cáscara APP cada cambio se arma en su propio borrador (`create_draft`), que no sale hasta aceptarlo (`accept_draft`). La versión principal solo recibe lo aprobado y se publica en el acto.
- Lovable no informa qué versión está publicada: Archer la anota en un hilo fijo de #monitor-cascara («🔖 Versiones publicadas»). Punto de partida: Founders App `b307d83e` (14/12), La Cáscara APP `3570f2ba` (13/12).
- Si alguien publica o edita esas apps por fuera de Archer (el editor de Lovable, el Claude de Teo), Archer lo nota porque las versiones no coinciden, frena y pregunta una vez.
- El borrador comparte la base de datos con la app en vivo. Las vistas previas usan datos reales: se miran, no se cargan cosas.
- Las vistas previas piden sesión de Lovable (sin sesión contestan 401, probado el 21/12). Aye necesita poder abrirlas.

## Rutinas

### Archer · Desk
- ID: `trig_014ScCRaRYmE9Ggm7Ct5GA7G` · https://claude.ai/code/routines/trig_014ScCRaRYmE9Ggm7Ct5GA7G
- Tipo: Claude Code en la nube, repo `mateopizarrocine-ui/cascara-hq`, entorno `env_011jX1LSjZBh3oioAoL6Yiuc`, modelo `claude-opus-5-5`.
- Herramientas: Bash, Read, Write, Edit, Glob, Grep, WebFetch.
- Conectores: Zapier, Supabase, Airtable, Slack.
- Disparadores:
  1. **Horario** (red de seguridad): `CRON_TZ=America/Argentina/Buenos_Aires 30 8-18/2 * * 1-5`.
  2. **API · en vivo**: `POST https://api.anthropic.com/v1/claude_code/routines/trig_014ScCRaRYmE9Ggm7Ct5GA7G/fire`, headers `Authorization: Bearer <token>`, `anthropic-version: 2023-06-01`, body `{"text": "reporte_nuevo · hq_feedback id <uuid> · tipo <tipo>"}`. Lo llama DESK desde `api/supabase.js` (`fbArcher`, después de publicar el reporte en Slack). Token en Vercel como `ARCHER_DESK_FIRE_TOKEN`. Límite: 30 disparos por hora por rutina (compartido con «Run now»), 100 por hora por cuenta. Cada disparo = una sesión nueva. Experimental.
  3. **Zapier · respuestas de Teo**: workflow «Archer · Desk en vivo (respuestas de Teo en #monitor-cascara)» (`01a1c586-5be0-7213-b033-2921078ddb2e`, privado, https://zapier.com/workflow/01a1c586-5be0-7213-b033-2921078ddb2e): cada respuesta de Teo dentro de un hilo de #monitor-cascara → `{"text": "respuesta_teo · canal C0C9ZSU166P · hilo <thread_ts> · ts <ts>"}` (modo D). Desk decide si el hilo es suyo; si es de Apps, termina sin escribir. Desde el 12/11/2026 (respaldo; ya no hace falta), si la respuesta de Teo empieza con «dale», «ok», «sí» o «publicalo», ANTES de despertar a Desk el Zap busca en el hilo el último link de PR que dejó Archer y lo publica en DESK con la conexión de GitHub de Teo (`github_teo`, solo PRs abiertos de ramas `archer/*` contra main de cascara-hq). Desk no puede subir a main desde la nube: el control de seguridad lo bloquea aunque haya reglas de permiso en el repo. El token vive en una conexión «API by Zapier» propia de Desk (alias `desk_api`), distinta de la de Apps.
  5. **GitHub Actions · publicación automática** (desde el 12/11/2026, pedido de Teo: sin «dale»): `.github/workflows/archer-publicar.yml` en cascara-hq («Archer · publicar PRs»). Cada vez que Vercel termina una vista previa con éxito, y cada 30 min de 8 a 20 ARG en días hábiles, mergea a main los PRs abiertos de ramas `archer/*` que no son borrador, con Vercel OK, sin conflictos y sin tocar `.github/`. Desk deja como borrador lo que espera a Teo (solo info sensible). Se puede correr a mano desde la pestaña Actions («Run workflow»). El merge dispara el modo B.
  4. **GitHub · PR mergeado**: `pull_request.closed`, filtro «Is merged = true» y «Head branch starts with archer/», repo cascara-hq. Requiere la app de Claude en GitHub instalada en el repo. (Se configura desde la web, ver `pasos-teo.md`.)
- Modos del prompt: D respuesta de Teo en un hilo (actúa sobre esa decisión), A en vivo (solo el ítem del payload), B PR cerrado (revisa merges y hace pasada), C pasada programada.
- No duplicar: cada corrida «toma» el reporte con un update atómico que escribe `contexto.archer_toma` (vale 45 min). Si otra corrida ya lo tomó, no lo toca.

### Archer · CascarApp (encendido el 24/11/2026; en uso por Aye)
- Pedido de Teo: que Servicio (Aye) mejore CascarApp sin depender de él. Aye pide en un canal de Slack, Archer arma el cambio en una rama `servicio/*` del repo `mateopizarrocine-ui/cascarapp`, le pasa la vista previa (Netlify, en modo demo: no toca la base) y con su «publicar» sale.
- Quién publica: la acción «Servicio · publicar cambios» de cascarapp (`.github/workflows/servicio-publicar.yml` + `.github/servicio/`). Publica lo que el control clasifica verde y las urgencias; lo rojo espera a Teo. Desde que se mergee el cambio del control del 21/12 hay un nivel más: sale con el «publicar» de Aye y Teo lo revisa después. Reglas y detalle: `docs/cambios-servicio.md` en cascarapp.
- Rutina: `trig_01GpdK9oWtRv2j6QM2v4qKeE` (https://claude.ai/code/routines/trig_01GpdK9oWtRv2j6QM2v4qKeE), creada el 24/11. Canal: #cascarapp-updates (`C0CL3UWNT9B`, privado). Pasada programada de respaldo: 10:15, 14:15 y 18:15 ARG, lun a vie. Config en `state/cascarapp.config.json` (entorno propio, repo cascarapp, conectores Slack, Zapier y Supabase para leer datos de alumnos; sin Airtable a propósito). Se despliega igual que los otros sectores (`/desplegar cascarapp`).
- Entorno propio desde el 14/12/2026: `env_011WWTqYFeVcsUx89euW19Pf` (Apps y Desk siguen en el Default). Tiene la variable `SLACK_FILES_TOKEN` (app de Slack «Archer · Lector», solo `files:read`, invitada a #cascarapp-updates) para abrir capturas, y red limitada con `slack.com` y `files.slack.com`. La llave la cargó Teo en claude.ai; no está en este repo.
- Zap: workflow «Archer · CascarApp en vivo (#cascarapp-updates)» (`01a2096c-3468-7420-899a-dd0088bc4d83`, privado, https://zapier.com/workflow/01a2096c-3468-7420-899a-dd0088bc4d83). Mensaje raíz de Aye o Teo → `{"text": "pedido_app · canal C0CL3UWNT9B · ts <ts>"}`; respuesta de Aye o Teo en un hilo → `{"text": "respuesta_app · canal … · hilo <thread_ts> · ts <ts>"}`. Si la respuesta es de Teo y empieza con «dale», «1», «ok», «sí» o «publicalo/publicar», ANTES busca en el hilo la última vista previa que dejó Archer (el número del pedido sale del link `deploy-preview-N`) y lo publica con `github_teo`: solo pedidos abiertos, fuera de borrador, de ramas `servicio/*` contra main de cascarapp. Conexiones: `slack_archer`, `github_teo` y `cascarapp_api` (API by Zapier propia, con el token de esta rutina).
- Encendido el 24/11: conexión `cascarapp_api` = «Archer CascarApp» (`02bf61f9-953f-8dad-9937-a6499c6a2d69`, API by Zapier, Static Headers, dominio api.anthropic.com; si se regenera el token, se actualiza ahí). Zap publicado y habilitado, disparador activo; el disparo de prueba devolvió 200. Desde el 21/12/2026 (versión `01a29642-5406-74b0-9ceb-e7febca814e6`; la anterior era `01a20b8d-53d2-75dc-b2cb-f49d056e76fd`) valen de Aye «publicar», «ok», «dale» y «sí», solo si contestan a una vista previa lista: los tres cortos, si lo último que dijo Archer es esa vista previa; «publicar», aunque esté más arriba. Con un «pero», una pregunta o un ajuste no confirma, tampoco si lo escribe Teo. Acepta `prueba: true` para ensayar sin tocar nada.
- **Cambios del 24/11 (tarde), tras el primer pedido de Aye:** (1) desde la nube Archer no puede sacar un pedido de borrador (el control de seguridad de la sesión lo bloquea y `gh pr …` no anda: solo `gh api` REST), así que el «publicar» de Aye o de Teo lo confirma el Zap con `github_teo` (GraphQL `markPullRequestReadyForReview`) antes de despertar a Archer; el payload suma «· pedido N · confirmado si|no · publicado si|no · motivo». Ese paso se probó contra el hilo real solo en ensayo: la confirmación real se ve en el próximo «publicar». (2) Urgencias (decisión de Teo): lo que le corta el uso o el avance a un alumno sale con el «publicar» de Aye aunque sea rojo y va a «🙋 Te toca hacer» para que Teo lo revise; solo código de la app. El prompt ya lo trae; el control que lo habilita es https://github.com/mateopizarrocine-ui/cascarapp/pull/48 mergeado por Teo el 24/11 (`9e72bb8`): la regla está activa. Sin probar todavía con una urgencia real.
- **Lectura de datos blindada (24/11, decisión de Teo):** Archer · CascarApp tiene el conector de Supabase (la plataforma descarta `?read_only=true` y no se pudieron limitar sus herramientas). El blindaje: (1) cada consulta va como `begin read only; set local role archer_lectura; <select>; rollback;` (transacción de solo lectura: no escribe ni con funciones); (2) el rol `archer_lectura` solo puede leer `ca_*` y `clase_vista` (migración `20261124000100_archer_lectura.sql`, https://github.com/mateopizarrocine-ui/cascarapp/pull/50, la aplica Teo a mano en Supabase); (3) si el rol no existe o falla, Archer no consulta de otra forma y lo anota en el tablero; (4) reglas para no equivocarse (cruzar datos con código, decir hipótesis como hipótesis, no elegir entre dos cuentas, fechas en hora ARG) y anotar qué miró en el resumen de cada corrida.

### Archer · Apps (ex «Monitor Cáscara»)
- ID: `trig_018kpSkXfV2Fv7hymCoLBznB` · https://claude.ai/code/routines/trig_018kpSkXfV2Fv7hymCoLBznB · rutina de Claude Code en la nube (desde el 10/11/2026), repo `archer` como carpeta de arranque, entorno `env_011jX1LSjZBh3oioAoL6Yiuc`.
- Conectores: Slack, Zapier, Supabase, Airtable, Lovable, Netlify, n8n (lista fija en `state/apps.config.json`).
- Disparadores:
  1. **Horario**: `CRON_TZ=America/Argentina/Buenos_Aires 59 7-19/2 * * 1-5`. La pasada de las 19:59 publica el resumen diario.
  2. **API · en vivo**: lo llama el workflow de Zapier «Archer · Apps en vivo (#operaciones-cáscara)» (`01a1c4a8-752b-7e6a-a2e9-0ce0c75aa5a5`, privado, https://zapier.com/workflow/01a1c4a8-752b-7e6a-a2e9-0ce0c75aa5a5): cada mensaje nuevo de Facu, Aye o Teo en #operaciones-cáscara (no respuestas en hilo, no bots) → `{"text": "pedido_nuevo · canal C0C4VG94HFH · ts <ts>"}`. Desde el 21/12/2026 (versión `01a2963f-43e4-7425-b30b-706894e31d03`; la anterior era `01a1c4dd-2059-702d-bf23-8efd72fabc60`), una respuesta de Aye o de Teo en un hilo donde Archer dejó una vista previa de Lovable → `{"text": "respuesta_pedido · canal … · hilo <thread_ts> · ts <ts>"}` (modo A2). Lee el hilo con la conexión `slack_archer`. Acepta `prueba: true` para ensayar sin despertar a nadie. El token NO está en el código: vive en la conexión de Zapier «API by Zapier» (`02d17ef4-d3f0-834e-bf94-5e85f5cafc18`, Static Headers `Authorization: Bearer …` + `anthropic-version: 2023-06-01`, dominio api.anthropic.com). Si se regenera el token, se actualiza ahí con «Replace credential».
- Ojo: agregar o editar un disparador desde la web de claude.ai puede borrar el horario (pasó el 10/11). Después de tocar disparadores en la web, verificar `cron_expression` con `RemoteTrigger get`.
- La tarea vieja de Cowork `trig_011P71GnrgQUFeargBjxrStW` quedó **pausada** (respaldo). Nunca actualizarla por API (system prompt de Cowork de ~71k caracteres).

## Integración Calendly → Tracker de Calls

- Vive dentro de la landing **La Cáscara v3** (Lovable `e54d4a50-21ae-4506-a2c4-e01e9c5c99eb`, la.cascaraco.com, la de /booking): Calendly avisa a `/api/public/calendly` (firmado) y la landing crea o actualiza la fila en ☎️ Tracker de Calls (`tblwy6EkOWYgWWVxV`). Reemplazó a un Zap viejo.
- Al cancelar: «👿 Call cancelada (por nosotros)» si canceló alguien del equipo (host), «😡 por ellos» si fue el lead; solo si la fila seguía en «🟢 Agendada» (no pisa lo que cargó el closer). Desde el 10/11/2026.
- Config editable en `/admin` de la landing (calendarios, campos, estados, setters). Registro de cada aviso en `automation_logs` (Lovable Cloud de la landing; se lee con `query_database` de Lovable, no está en el Supabase de Teo).
- Dueño: **Archer · Apps** (la revisa en cada pasada). Desk le pasa lo que dependa de esto con un mensaje raíz «🏹 Para Archer · Apps».
- Riesgo: comparte proyecto con la landing de marketing. Si se rehace o reemplaza la landing, antes pasar la integración a un proyecto propio.

## IDs que usan los prompts

| Qué | ID |
|---|---|
| Slack #monitor-cascara (privado) | `C0C9ZSU166P` |
| Slack #operaciones-cáscara (privado) | `C0C4VG94HFH` |
| Canvas «Tablero de Archer» (ex «Decisiones para Teo») | `F0CB0F7EW9W` |
| Teo / Facu / Aye (Slack) | `U09JX0ZS08N` / `U08QM60TVFC` / `U0C3L3ZTV38` |
| Bot Archer (Slack) | `B0C5ESHP56Y` |
| Zapier · conexión Slack del bot | `02be5195-97ba-8c1c-b4a4-cb64747819dc` (SlackCLIAPI, `private_channel_message`) |
| Supabase v3 + DESK (`hq_feedback`) | `nwpusuytiagfsincbvwd` |
| Supabase Founders App | `hklrjudyhgprzgvfwuph` |
| Airtable Cascara Base | `appPfeNtFS0dCMfPQ` |

## Cómo llega un reporte de DESK a Archer

1. Alguien carga un reporte en DESK → `api/supabase.js` inserta en `hq_feedback` (estado `nuevo`).
2. `fbSlack` publica el mensaje raíz en #monitor-cascara («📥 Desk …» o «🏹 Archer escala a Teo …», termina con `id <uuid>`).
3. `fbArcher` dispara la rutina con el id (si hay token; 4 s de tope; nunca bloquea).
4. Archer · Desk (modo A) lee el reporte por id, lo toma, lo resuelve o abre PR y contesta en el hilo como «Archer · Desk».
5. Si el disparo falló, la pasada de cada 2 h lo encuentra igual.
6. El PR se publica solo (acción «Archer · publicar PRs») cuando la vista previa de Vercel sale bien y no choca con main. El merge dispara a Desk (modo B), que verifica en producción, avisa en el hilo y cierra el reporte. Si chocaba, Desk lo pone al día en la corrida siguiente y sale en la próxima vuelta.
