# Pasos a mano para Teo

Cosas que solo podés hacer vos (tokens, Vercel, GitHub, Cowork, git). En orden.

## 1 · Versionar este proyecto (una sola vez)

Creá el repo vacío y privado en GitHub (sin README): https://github.com/new → nombre `archer`, Private.
Después, en la terminal:

```bash
cd ~/Documents/Claude/archer && git init -b main && git add -A && git commit -m "Archer: proyecto inicial (núcleo + sectores Apps y Desk, despliegue, Desk en vivo)"
```

```bash
cd ~/Documents/Claude/archer && git remote add origin https://github.com/mateopizarrocine-ui/archer.git && git push -u origin main
```

## 2 · Token del disparo en vivo de Archer · Desk

1. Entrá a https://claude.ai/code/routines/trig_014ScCRaRYmE9Ggm7Ct5GA7G → **Editar**.
2. En la fila **Disparadores** tocá **+** → **API** → **Generar token**.
3. El token se ve UNA sola vez. Copialo y pegalo directo en el paso 3 (no lo pegues en el chat ni en ningún archivo).

## 3 · Variable en Vercel y deploy de DESK

1. Vercel → proyecto de DESK → **Settings → Environment Variables** → **Add**:
   - Name: `ARCHER_DESK_FIRE_TOKEN`
   - Value: el token del paso 2
   - Environment: Production
2. Commiteá el cambio de DESK (ya está hecho en tu carpeta, sin commitear):

```bash
cd ~/Documents/Claude/cascara-hq && git add api/supabase.js docs/estado.md && git commit -m "Feedback: dispara Archer · Desk en vivo con cada reporte nuevo" && git push
```

3. Si el deploy arrancó antes de cargar la variable, hacé **Redeploy** del último deploy (las variables se congelan por deploy).

Sin token, DESK sigue igual que hoy (el cambio no hace nada); la pasada de cada 2 h sigue.

## 4 · Disparador de GitHub (PR mergeado → Archer verifica y avisa)

1. Si no está, instalá la app de Claude en el repo: https://github.com/apps/claude → Configure → acceso a `cascara-hq`.
2. En https://claude.ai/code/routines/trig_014ScCRaRYmE9Ggm7Ct5GA7G → **Editar** → **Disparadores** → **+** → **GitHub**:
   - Repo: `mateopizarrocine-ui/cascara-hq`
   - Evento: **Pull request → closed**
   - Filtros: **Is merged** = true · **Head branch** starts with `archer/`
3. Guardar.

## 5 · Pegar el prompt nuevo de Archer · Apps

1. Abrí `dist/apps.txt` de esta carpeta (si no está, pedile a Claude «armá los prompts» o corré `node scripts/build.mjs`).
2. Claude → Cowork → tareas programadas → **Archer · Apps** → editar → reemplazá TODO el texto de las instrucciones por el de `dist/apps.txt` → guardar.
3. Qué cambia: firma «Archer · Apps», deja DESK (solo chequea que cargue), saltea los reportes de DESK en #monitor-cascara, y los pedidos de Facu sobre DESK se los pasa a Archer · Desk en vez de armarte prompts para pegar.

## 6 · Probar de punta a punta

Cargá un reporte cualquiera desde DESK (botón de sugerencias/reportes, tipo «duda», ej. «Prueba en vivo: ¿cuántos closers hay cargados?»). En menos de un minuto tiene que aparecer en el hilo de #monitor-cascara una respuesta de «Archer · Desk».

## Archer · CascarApp (encendido el 24/11/2026)

Ya está todo encendido y en uso: control en la app, canal #cascarapp-updates, rutina, llave y Zap. Si el token se regenera alguna vez, se reemplaza en la conexión de Zapier «Archer CascarApp» (nunca en el chat).

## La regla de Servicio: qué falta (21/12/2026)

Hecho el 21/12: control de cascarapp y acciones sobre una persona (mergeados, con la migración aplicada), DESK publicado, los tres sectores de Archer desplegados y el Zap de Apps actualizado.

Falta:

1. **Publicar el cambio del Zap de CascarApp** (abajo). Está guardado como borrador y probado en modo ensayo. Mientras tanto Aye tiene que escribir «publicar»: un «ok» no alcanza.
2. **Ver si Aye puede abrir una vista previa de Lovable.** Pasale este link: https://id-preview-2--34de3ead-dd89-4ae6-9ef1-556c4873a2e2.lovable.app (son las preguntas frecuentes de Founders, sin publicar). Si no puede entrar, hay que darle acceso al espacio de Lovable. Ojo: según el rol, también podría editar y publicar por su cuenta; eso lo decidís vos. Hasta resolverlo, el circuito de Founders y La Cáscara APP no le sirve.
3. **Probar** con un texto chico de CascarApp y otro de Founders.

### Zap 1 · «Archer · CascarApp en vivo»: que «ok», «dale» y «sí» valgan

Está listo como borrador «regla-servicio-ok-dale-si» (`01a2963d-0f2b-76e8-8e68-2ccaec758d64`). Se publica desde https://zapier.com/workflow/01a2096c-3468-7420-899a-dd0088bc4d83, o decile a Claude en esta carpeta: «Publicá el borrador del Zap de CascarApp».

Qué cambia: de Aye valen «publicar», «ok», «dale» y «sí» solo si contestan a una vista previa lista. Si el mensaje trae un «pero», una pregunta o un ajuste, no confirma nada. Para vos también: hoy un «dale, pero cambiá el título» publica la versión vieja.

Detalle técnico (workflow `01a2096c-3468-7420-899a-dd0088bc4d83`, versión de base `01a20b8d-53d2-75dc-b2cb-f49d056e76fd`):

a) Borrar la constante `CONFIRMA` y su comentario. Después de `APRUEBA` y del tipo `SlackMsg` (que hay que subir hasta ahí), sumar:

```ts
const COLA = "(?:[\\s,.!¡]*(?:gracias|genial|perfecto|buen[ií]simo|por favor|archer|publicar|publicalo|publicala|dale|ok|s[ií]|👍|🙌|🙏|🚀|💙))*[\\s.!]*";
const CLARA = new RegExp(`^(?:publicar|publicalo|publicala|publicá|publica|publiquemos)${COLA}$`, "iu");
const CORTA = new RegExp(`^(?:ok|okey|okay|dale|s[ií])${COLA}$`, "iu");
const CON_PERO = /[?¿]|(?:^|[\s,.;])(?:pero|salvo|excepto|aunque|antes|cuando|todav[ií]a|esper[aá]|falta|cambi[aá]|sac[aá]|agreg[aá]|sum[aá]|no)(?=$|[\s,.;:!])/iu;

// Qué pedido confirma este mensaje. 0 = ninguno.
function pedidoQueConfirma(mensajes: SlackMsg[], ts: string, limpio: string, esTeo: boolean): number {
  const previos = mensajes.filter((m) => Number(m.ts ?? 0) < Number(ts));
  let numero = 0, ultimoArcherConPrevia = false, sinAtender = false;
  for (const m of previos) {
    const t = (m.text ?? "").replace(/\*Enviado mediante\*.*$/s, "").trim();
    if (m.bot_id === ARCHER_BOT) {
      const n = [...t.matchAll(PREVIA_RE)].map((x) => Number(x[1]));
      if (n.length) numero = n[n.length - 1];
      ultimoArcherConPrevia = n.length > 0;
      sinAtender = false;
    } else if (m.user === AYE && !CLARA.test(t) && !CORTA.test(t)) sinAtender = true;
  }
  if (!numero || esTeo) return numero;
  if (sinAtender) return 0;
  return CLARA.test(limpio) || ultimoArcherConPrevia ? numero : 0;
}
```

b) Reemplazar las líneas de `esConfirmacion` y `esAprobacion` por:

```ts
const esAprobacion = esRespuesta && usuario === TEO && APRUEBA.test(limpio) && !CON_PERO.test(limpio);
const esConfirmacion = esRespuesta && (CLARA.test(limpio) || CORTA.test(limpio));
```

c) En el paso `buscar-pedido-en-hilo`, reemplazar desde `let numero = 0;` hasta `return { numero };` por:

```ts
return { numero: pedidoQueConfirma(data.messages ?? [], ts, limpio, usuario === TEO) };
```

d) El motivo `sin-pedido-en-el-hilo` pasa a `no-contesta-a-una-vista-previa`. Lo demás queda igual: con el OK de Aye el Zap solo saca el pedido de borrador, y quien publica es el control.

La lógica de a) se probó aparte con 25 respuestas de ejemplo. Dentro de Zapier se corrieron 5 ensayos con `prueba: true` sobre un hilo real, sin tocar nada: dieron lo esperado.
