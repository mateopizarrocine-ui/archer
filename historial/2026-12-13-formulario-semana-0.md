# Formulario de entrada (semana 0) · 13/12/2026

Teo aprobó la propuesta `propuestas/2026-11-22-formulario-semana-0.md`: 62 preguntas, 15 bloques, en ese orden.

## Qué se hizo

- Se dejó el contenido en `propuestas/2026-12-13-formulario-semana-0-carta.json`, con la estructura que usa el repo de Facu para la hoja de una carta (`fichas/plantillas/<codigo>.json`). 15 secciones, 62 campos (uno por pregunta). Las marcas de origen (🟦 🟧 🟩 🔗) y las notas internas («la lee Facu», «la trabaja Juana») no van.
- **No se creó la carta en la Founders App.** No se escribió nada en Supabase, Lovable, GitHub ni Slack.

## Por qué no se creó con datos

- La app no guarda las preguntas: baja el HTML de `cartas.url` y arma el formulario con eso. Las 212 cartas son de origen `repo` y su url apunta al sitio de Facu.
- Una carta sin url muestra un solo bloque de notas. Con una url que no existe, el verificador la marca caída.
- Circuito real: `fichas/inventario.json` + `fichas/plantillas/<codigo>.json` → push a `main` → GitHub Pages publica el HTML y `sync_cartas.py` sube la fila.

## Cuidados al publicarla

- El sync sube toda carta genérica con `oculta = false`. Aparece en la galería del equipo y se puede asignar. La app no se la carga a un cliente sin asignación, pero la regla de lectura de la base sí permite que un usuario con sesión la lea. Además la página es pública para quien tenga el link.
- Dejar solo el archivo en `fichas/plantillas/`, sin sumarlo al inventario, no genera la carta ni la sube.
- Al asignarla como activa: el cliente pasa solo de «onboarding» a «activo», se pausa la otra carta principal activa y se crean sus tareas. Pasar a «activo» apaga el onboarding de la app aunque esté a medias.

## Choque con el onboarding que ya existe

La app tiene desde el 24/11 un onboarding propio (`src/data/onboarding.ts`, tabla `onboarding_respuestas`): 99 preguntas más 4 links. Hoy hay 7 filas en esa tabla. Se superpone con buena parte de estas 62.

## Foto de la base al 13/12 (sin cambios de nuestra parte)

cartas 212 · carta_tareas 866 · asignaciones 103 · respuestas 329 · onboarding_respuestas 7

## Cómo revertir

Borrar `propuestas/2026-12-13-formulario-semana-0-carta.json`. No hay nada más que deshacer.

## Qué no se probó

No se generó el HTML ni se pasó por el lector de la app: el intento de correr el generador de Facu acá fue frenado por los permisos de la sesión.

---

# Las 62 reemplazan al onboarding de la app · vista previa · 13/12/2026

Teo decidió que las 62 preguntas reemplacen las del onboarding que ya tiene la Founders App. Queda armado en un borrador de Lovable. **Sin publicar, sin aceptar y sin cambios intencionales en la base.**

- Borrador: `drft_01m9qmbn6bf1gs69cm0vrzymsb` («Onboarding: 62 preguntas (esperar OK de Teo)»). Sale de main `dfef9b3`; último commit `b877b39`. 9 archivos, solo del onboarding.
- Vista previa: https://id-preview-4--34de3ead-dd89-4ae6-9ef1-556c4873a2e2.lovable.app/app/onboarding?preview=onboarding62 (solo equipo; guarda solo en el navegador).
- SQL sin aplicar: `propuestas/2026-12-13-onboarding-62-migracion.sql`, con su reversa. Prueba con rollback: `propuestas/2026-12-13-onboarding-62-prueba.sql`.

## Cómo quedó

- La versión va dentro de las respuestas: `respuestas.formulario = "2"`. Sin marca es el formulario 1. No hace falta ninguna columna.
- Quien ya tiene fila sigue en el 1. Quien no tiene fila recibe el que diga la base con `onboarding_formulario_vigente()`. Mientras esa función no exista, todos siguen en el 1: aceptar o publicar la app sola no enciende las 62.
- Claves nuevas: `s0.1` a `s0.62`. Se comparten con el 1 solo las que significan lo mismo: `rec.identidad`, `rec.material`, `rec.otros`, `rec.notion`, `chk.entendido`, `chk.slack`, `chk.acepto`.
- Obligatorias del 2: 66 (61 preguntas, 2 links y 3 casilleros). La 62 es opcional, como la misma pregunta en el 1.
- Siguen igual: autoguardado, avance, plazo de 3 días, revisión del equipo, bloqueo hasta enviar, los 4 links y «Cómo trabajamos».

## Quién lee las respuestas

Ficha del cliente (ver y copiar), Copilot, lista de clientes (porcentaje), inicio del equipo (estado y fechas) y `enviar_onboarding()`. Todos recorren la lista de preguntas: ninguno depende de una pregunta puntual, salvo `rec.notion` (pasa el link a la ficha), que se mantiene. No leen el onboarding: Conexión de IA, informes, sync con la torre.

## Qué se deja de pedir a los nuevos

Claves del formulario 1 sin equivalente en las 62: propósito digital y narrativa del año (2.1 a 2.5); informe comercial (18.x); reporte de servicio (19.x); piezas con más alcance y conversión de Instagram y YouTube (10.x); estrategia actual de historias, reels, YouTube y próximo lanzamiento (11.x). Quedan cubiertas en parte: 18.4 y 18.6 en la 9 y la 30; 19.5 en la 10; 10.1 en la 43; 17.2 en la 41.

## Valores conservadores en lo que faltaba decidir

62 preguntas sin recortar · orden de la Parte 3 como está · plazo de 3 días · todas las respuestas en texto libre · quien viene de La Cáscara ve las 62 (la app no sabe quién viene de ahí ni tiene su pasaporte) · la pregunta 2 dice «Aclarás», tal cual se aprobó.

## Comprobado

- Textos, títulos y orden iguales a la propuesta, por huella en una prueba automática. 62 preguntas, 15 bloques.
- Según Lovable: 36 pruebas bien (14 del onboarding actual sin modificar), tipos y compilación bien. Recorrido en pantalla a 1280 y 390 px, en una página aislada: cero pedidos a Supabase.
- Diff completo leído.
- La función de la reversa es idéntica a la que está viva (misma huella `a05bb5f3aa17d93b5168b33c02e86b2c`).

## NO comprobado

- **El SQL no está probado.** La prueba con rollback se mandó una vez y la conexión con Supabase se cortó antes de devolver el resultado. No tiene `commit` y termina en error a propósito, así que no debería haber quedado nada, pero no se pudo verificar.
- Para verificar: huella de `enviar_onboarding()` = la de arriba; `to_regprocedure('public.onboarding_formulario_vigente()')` vacío; 7 filas en `onboarding_respuestas`, ninguna de demo-presentacion. Foto de las 7 antes de la prueba: `md5(string_agg(respuestas::text||estado||version,'|' order by cliente_id))` = `dd08ee2d6d59eca8098c5f38ca273b09` (cambia si un cliente siguió escribiendo).
- La vista previa con sesión real y el alta de un founder nuevo de punta a punta.

## Verificado después (13/12, solo lectura)

- La prueba cortada no dejó nada: misma huella de `enviar_onboarding()`, `onboarding_formulario_vigente()` no existe, 7 filas con la misma huella, ninguna de demo, ninguna transacción abierta.
- El borrador sigue sin aceptar; main sigue en `dfef9b3`.
- **El SQL sigue sin probar.** La prueba crea funciones y borra una fila de demo dentro de una transacción que se deshace, sobre la base en vivo: se corre recién con el OK de Teo para publicar.

## Cómo revertir

- Antes de publicar: descartar el borrador en Lovable. Nada más.
- Después de publicar: parte B1 del SQL (los nuevos vuelven al 1; quien empezó el 2 lo termina). No volver a la app anterior mientras haya filas del formulario 2: no sabría mostrar esas respuestas.

---

# PUBLICADO · 13/12/2026

Teo lo aprobó en el chat: «publiquémoslo para los próximos clientes, los actuales quedan como lo tenían». **Esta sección reemplaza lo de arriba donde diga «sin publicar» o «sin probar».**

- **Cambio sobre lo propuesto:** las 62 dependen de la fecha de alta, no de tener fila. `onboarding_formulario_vigente()` devuelve 2 solo si `clientes.creado >= 2026-12-13 14:14:24 UTC`. Antes, un cliente actual sin fila (Alejandra Ayala, por ejemplo) habría recibido las 62.
- App: borrador aceptado y publicado, commit `b877b39f` (antes `dfef9b3`). Comprobado en foundersapp.cascaraco.com.
- Base: migraciones `onboarding_62_envio` y `onboarding_62_encender_clientes_nuevos`.
- Probado con rollback: 70 usuarios de clientes actuales reciben el 1, ninguno el 2; alta simulada recibe el 2; obligatorias 102 y 66; envío completo pasa a «enviado» y guarda el Notion. Las 7 filas quedaron con la misma huella.
- Detalle: si alguien del equipo mira como cliente a un actual sin fila, la pantalla puede mostrarle las 62. El cliente ve el suyo.
- No probado: recorrido en pantalla de un cliente nuevo real.
- Apagar: parte B1 del SQL. No volver a la app anterior si ya hay filas del formulario 2.
