# Refugio — progreso y próximos pasos

Contexto completo: `../design_handoff_refugio/README.md` (fuente de verdad) y
`../design_handoff_refugio/PROMPT_CLAUDE_CODE.md` (brief original). Ya leídos
enteros — no hace falta releerlos de cero.

## Estado: las 15 pantallas revisadas visualmente, una por una

Pasos 1 y 2 completos. El visor 3D (paso 3) también implementado — se
necesitaba para Detalle/Resultado. `flutter analyze` → 0 issues.

**Las 15 pantallas ya se vieron renderizadas** (capturas reales vía Chrome
DevTools Protocol contra un build `flutter build web --release`, no solo
lectura de código) y se compararon contra `screenshots/*.png` del handoff.
Se encontraron y corrigieron 5 bugs reales:

1. **Copy incorrecto** (`widgets/common.dart`, `EstadoLugar`): "revisa el
   armario" hardcodeado para *cualquier* lugar con puntos sugeridos — solo
   tenía sentido para el único ejemplo del README (Cuarto de Sofía). Ahora:
   "N puntos · M por confirmar".
2. **Mezcla de tema claro/oscuro** (`main.dart`): la nav bar usaba
   `Theme.of(context).colorScheme.primary` dinámico mientras el resto de la
   app usa hex fijo al palette claro; si el SO prefería oscuro quedaba
   inconsistente. Fix: `themeMode: ThemeMode.light` explícito, con nota de
   por qué (el handoff no define un modo oscuro real, solo los tokens
   `AppTheme.dark()`/`RefugioSafety.dark` para el futuro).
3. **Overflow de texto** en Emergencia: "NO AQUÍ: BIBLIOTECA" se salía de su
   caja fija 92×72. Fix: `FittedBox(fit: BoxFit.scaleDown)`.
4. **Borde interno fantasma en todos los campos de texto** (login: Correo/
   Contraseña; editar: nombre del lugar): el `InputDecorationTheme` global
   define `enabledBorder`/`focusedBorder` (píldora redondeada); poner solo
   `border: InputBorder.none` en el campo local NO los tapa — Flutter les da
   prioridad. Cada campo mostraba una píldora interna de más alrededor del
   placeholder. Fix: también poner `enabledBorder`/`focusedBorder`/
   `disabledBorder`/`errorBorder` en `InputBorder.none` explícitamente en los
   dos sitios (`login_screen.dart` → `_Campo`, `editar_screen.dart` → el
   campo de nombre). **Si se agrega otro `TextField` con contenedor propio en
   el futuro, hay que repetir esto o el mismo bug vuelve a aparecer.**
5. **Header flotando en el centro en vez de arriba** (`resultado_screen.dart`):
   el `Stack` del visor usa `fit: StackFit.expand`, y el `SafeArea` con el
   label "modelo 3d · …" + pill "arrastra para girar" estaba puesto como hijo
   directo (no envuelto en `Positioned`) — al expandirse a los 470dp
   completos, el `Row` (cross-axis `center` por defecto) quedaba centrado
   verticalmente en vez de pegado arriba, superponiéndose con el mueble/
   marcadores. Fix: envolver en `Positioned(top:0,left:0,right:0, child: …)`.
   *(Detalle no tenía este bug porque su Row ya usaba
   `crossAxisAlignment: CrossAxisAlignment.start` explícito — pero el fix con
   `Positioned` es más robusto y es el patrón a seguir en pantallas nuevas
   que mezclen `Stack(fit: StackFit.expand)` con overlays de texto.)*

También arreglados antes, durante la primera pasada de `flutter analyze`:
`app_theme.dart` (del handoff, copiado tal cual) le faltaba
`import 'app_dimens.dart';` — se agregó el import solamente, ningún valor de
diseño se tocó; `Viewer3D` no podía tener constructor `const` con default
`mueblesSala` (no es const) — resuelto con `muebles ?? mueblesSala` en el
initializer list.

## Cómo se verificó (por si hay que repetirlo)

No hay emulador Android/iOS en esta máquina, y Windows desktop necesita Visual
Studio (no instalado). Se usó **Flutter Web + Chrome DevTools Protocol**:

```bash
cd refugio_app
flutter build web --release        # build estático en build/web
cd build/web && python -m http.server 8765   # servirlo (en background)
```

Luego un Chrome dedicado (nunca el perfil normal del usuario):

```powershell
Start-Process "C:\Program Files\Google\Chrome\Application\chrome.exe" -ArgumentList @(
  "--remote-debugging-port=57700",
  "--user-data-dir=$env:TEMP\refugio_shot_profile_X",   # perfil nuevo cada vez
  "--no-first-run", "--no-default-browser-check",
  "http://localhost:8765"
)
```

Y un script PowerShell (`cdp_shot.ps1` — quedó en `%TEMP%\claude\...\
scratchpad\` de la sesión anterior, probablemente ya no exista; es más rápido
rehacerlo que buscarlo) que:
1. Abre una pestaña nueva en la URL exacta con hash vía `PUT
   /json/new?<url-encoded>` — las rutas (`#/home`, `#/lugares/sala-
   apartamento`, `#/emergencia`, etc.) funcionan directo desde cero porque
   `lugaresProvider` siembra datos síncronamente, sin login ni navegación
   previa.
2. Fuerza viewport de teléfono con `Emulation.setDeviceMetricsOverride`
   (402×874 @2x).
3. Captura con `Page.captureScreenshot` (PNG en base64) usando WebSocket +
   CDP, emparejando respuestas por `id` (los eventos sueltos tipo
   `Page.navigatedWithinDocument` rompen un receive-once ingenuo).

Mucho más confiable que simular teclado en la omnibox (se probó primero y
falló: un `{ENTER}` se "filtraba" a la página y activaba el primer elemento
enfocable — así se descubrió el primer falso bug que no era tal).

**Trampas conocidas:**
- Con `--bwsi`, si el único tab se cierra el proceso entero de Chrome se
  cierra con él. No cerrar tabs, o no usar `--bwsi`.
- `Add-Type -AssemblyName System.Net.WebSockets` tira error en PowerShell 5.1
  pero es inofensivo — las clases ya están cargadas por defecto, el script
  sigue funcionando pese al error en pantalla.
- Poner timeout al `ReceiveAsync` del websocket (`AsyncWaitHandle.WaitOne(ms)`
  antes de `GetAwaiter().GetResult()`) — si no, un frame que nunca llega
  cuelga el script para siempre sin ningún mensaje de error.

## Siguiente paso inmediato

Nada roto que arreglar — lo que sigue es avance de alcance:

1. **Nit conocido, no corregido**: en Detalle y Resultado, el marcador del
   Punto 2 (sofá) se superpone visualmente con la etiqueta "SOFÁ" del mueble
   al ángulo de cámara por defecto (54°/-24°/0.78). Ambas posiciones vienen
   de los números exactos del README (`posicionPiso` punto 2 = (-70,26);
   etiqueta sofá = (-152,132)) — no es un bug de implementación, esas dos
   coordenadas caen cerca en pantalla a ese ángulo específico. No toqué los
   números porque son del handoff; si molesta, hay que decidir si ajustar el
   ángulo inicial de cámara o una de las dos posiciones.
2. **No verificado visualmente todavía**: el estado de error del login
   (banner rojo "Esos datos no coinciden…") — requiere simular tipeo en los
   campos vía CDP `Input.dispatchKeyEvent` o similar, más laborioso que
   navegar por hash directo. El código sigue el README al pie de la letra
   (`_LoginScreenState._enviar`) pero nunca se vio renderizado.
3. **Paso 4 (Riverpod ya está; falta persistencia)**: hoy todo vive en
   memoria (`LugaresController` con `StateNotifier`, se resetea al recargar).
   Falta Isar o sqflite para que "un lugar escaneado = fila + malla en
   archivo" sobreviva a cerrar la app. `rutaMalla` en el modelo es un string
   placeholder, no hay archivo real detrás todavía (no hay escaneo real).
4. **Paso 5 (escaneo real)**: interfaz `RoomScanner` + ARKit/RoomPlan +
   ARCore Scene Semantics, con implementación falsa para tests/simulador. Ni
   empezado — el flujo de escaneo hoy es 100% simulado con
   `EscaneoController`/`ProcesandoController` (timers), sin cámara real.
5. **Shake-to-emergency real** (`sensors_plus`): el switch "Agitar para
   emergencia" en Perfil existe (`agitarEmergenciaProvider`) pero no dispara
   nada. Diferido junto con el paso 4/5 desde el principio.

## Decisiones tomadas sin preguntar (documentarlas si el cliente las cuestiona)

- Botones "Continuar con Google/Apple" en login: simulan el mismo éxito que
  el login demo (no hay spec de OAuth real todavía).
- Contenido de puntos para "Oficina piso 8" y "Cuarto de Sofía": genérico,
  solo "Sala del apartamento" tiene copy real en el README.
- Tarjeta de lugar en Home → va directo a Detalle 3D (no a Resultado, que es
  solo para el flujo de escaneo recién terminado). Interpretación del
  diagrama ASCII del README, no estaba 100% explícito.
- `themeMode: ThemeMode.light` fijo (ver bug #2 arriba).
- En Emergencia, "N PASOS" y "A TU IZQUIERDA/DERECHA" se calculan
  (`distanciaPuerta` en metros ÷ 0.7, `posicionPiso.dx` < 0 = izquierda) — el
  README solo da el ejemplo fijo "4 PASOS / A TU IZQUIERDA" para el punto 1
  de Sala del apartamento, no una fórmula. El mueble de "NO AQUÍ" sale de
  `mueblesSala.riesgo == true` (biblioteca), no hardcodeado.

## No tocar / recordar

- `app_theme.dart` / `app_dimens.dart` van tal cual (solo se les agregó el
  import que faltaba) — cualquier valor nuevo se agrega a
  `AppSpace`/`AppRadius`/`AppSize`, nunca un número suelto.
- `#FFD400` (`RefugioSafety.alertHiVis`) nunca es color de marca.
- Pantalla de Editar sigue el mapa plano, no el visor 3D (pendiente de
  confirmación del cliente, no lo migres sin preguntar).
- Todo el copy va en español de Colombia, exacto del README — no parafrasear.
- Si agregas un `TextField` dentro de un contenedor con borde propio, acordate
  del bug #4 (poner `enabledBorder`/`focusedBorder`/etc. en `InputBorder.none`,
  no solo `border`).
- Si agregas overlays de texto dentro de un `Stack(fit: StackFit.expand)`,
  envolvelos en `Positioned` (bug #5) — no confíes en que el widget se va a
  quedar arriba solo porque "así se ve en el código".
