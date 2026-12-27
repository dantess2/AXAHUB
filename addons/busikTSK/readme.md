## RU

**busikTSK 5.0** · Бусик ТЦК, Потужнолёт, Герань и FPV 🇺🇦

Включи аддон и выбери модель в меню «Транспорт». Нажми на превью, чтобы сменить ракурс. **H** открывает меню AXAHUB.

### Общий гараж

Игроки с версией 5.0 на одном сервере Roblox видят технику друг друга, установку и стартовую площадку, полёты, фары, форму, парашюты, попадания и обломки. В общей сцене также видны оружие, прицеливание, стрельба, перезарядка, питбайк, зенитка и повреждённые постройки. Участникам с версией 4 доступны только прежние модели и события. Для совместной игры обновите аддон у всех.

**Попадания по игрокам.** Прямое попадание дрона в себя или другого участника, а также попадание из оружия в другого участника выводит персонажа из боя. В обычной комнате это падение, блокировка снаряжения и возвращение через 5 секунд. Изменять здоровье Roblox может [серверный модуль](../../server/busikTSK/GarageRelay.server.lua) в собственной игре с разрешёнными HTTP-запросами. Урон и возрождение в ней зависят от правил игры. Игроки без аддона и здания самой карты не являются целями.

- **Общий гараж · N в сети** показывает число участников, включая тебя. WS означает соединение WebSocket, HTTP — обмен снимками состояния. При входе загружается текущая сцена. После обрыва связи аддон пытается подключиться снова.
- **Локально** означает, что другие игроки пока не видят твоих действий. Для связи нужен доступный в AXAHUB WebSocket или HTTP, либо установленный владельцем игры [серверный модуль](../../server/busikTSK/GarageRelay.server.lua). В одиночном режиме без JobId общей комнаты нет.
- В комнате до 32 участников. В Cloudflare передаются идентификаторы игры, сервера и игрока, временный идентификатор сеанса, положение техники, объектов, направление прицеливания, события попаданий и состояния персонажей. Видео с камеры, чат, инвентарь игры и ключ AXAHUB остаются вне обмена. При отключении участника его модели убираются, при потере связи — после тайм-аута около 18 секунд.
- [Проверка Cloudflare](https://axahub-garage-v4.moseevskihnikita0.workers.dev/check) проверяет связь из браузера в отдельной тестовой комнате. Для проверки внутри AXAHUB смотри статус в гараже.

### Транспорт

| Модель | Управление |
| --- | --- |
| Бусик ТЦК | **W / S** вперёд и назад, **A / D** руль, **G** клаксон. Для дрифта разгонись и зажми **левый Ctrl** в повороте. На телефоне удерживай «Занос». Скорость до 48 студов/с при стандартной скорости персонажа. |
| Потужнолёт | **W / S** тяга и торможение, **A / D** поворот, **Пробел / Ctrl** вверх и вниз. До 91 студ/с в воздухе. |
| Оба | **E** рядом с техникой — сесть. **E** на земле — выйти. «Вызвать сюда» перемещает исправную машину со стоянки. |

**E в воздухе** открывает парашют. Направляй его обычными клавишами движения или джойстиком. При приземлении купол убирается. Самолёт продолжает лететь, теряет высоту и разбивается при столкновении. Для мягкой посадки заранее отпусти Ctrl и погаси скорость.

Сильный удар о стену, жёсткая посадка или попадание дрона могут вывести технику из строя. У бусика мнётся кузов, вылетают стёкла, панели и колесо. При втором попадании отрываются дополнительные детали кузова и ещё одно колесо. После каждого разрушительного удара транспорт горит 15 секунд. Мелкие обломки остаются и после пропуска повтора. У самолёта ломается крыло и гнётся винт. Разбитая модель остаётся на месте до команды «Вызвать новый», очистки стоянки или отключения аддона.

### Снаряжение и объекты

Открой панель «Снаряжение / Объекты» в гараже. После выбора убери меню клавишей **H**. Цель находится в центре экрана. На телефоне используй экранные кнопки.

| Действие | Управление |
| --- | --- |
| АК | **1** или кнопка АК. Зажми **ЛКМ** для очереди. В магазине 30 патронов, число магазинов не ограничено. **R** меняет магазин, пустой меняется автоматически. |
| Прицел и камера | Удерживай **ПКМ** или переключай **Z** для увеличения 2× на АК. **C** переключает вид от первого лица и из-за плеча. **X** убирает оружие. |
| РПГ | **2** или «Выдать РПГ». **ЛКМ** запускает снаряд, затем идёт перезарядка. Попадания повреждают технику и секции построек. |
| Зенитка | «Зенитка» ставит установку перед тобой. Наведи камеру и нажми **ЛКМ** для залпа из 8 выстрелов. **E** позволяет отойти и снова занять место рядом с установкой. Зенитка и АК могут сбить летящую Герань или FPV. |
| Питбайк | На ровной земле нажми «Питбайк». **W / S** движение, **A / D** поворот, **Shift + W** или «Свеча» поднимает переднее колесо. Оружие доступно на ходу. **E** убирает байк. |

«Дом · 2 этажа» ставит дом впереди, «Сетка · 5×5 м» натягивает сетку над головой. При попадании дрона или РПГ разрушаются секции в точке удара. Панели дома могут обрушиться вслед за опорами. На участника доступны один дом, одна сетка и одна зенитка. Повторная установка заменяет предыдущую. «Убрать объекты» очищает все три позиции. «Очистить стоянку» также убирает технику, снаряжение и обломки. Много обломков может снижать частоту кадров.

### Герань и FPV

На ровной площадке выбери «Поставить установку», подойди, нажми **F**, затем **R** или кнопку запуска. Персонаж остаётся у пульта. Оба дрона используют одно место под установку.

- **FPV** стартует с видом из камеры и зависает без тяги. **Мышь** меняет направление обзора и тяги, **W / S** вперёд и назад, **A / D** вбок, **Пробел / Ctrl** высота. **Q** тормозит и выравнивает камеру.
- **Герань** летит в 1,5 раза быстрее, чем в версии 4. Крейсерская скорость 96 студов/с, максимальная 151,5. **W / S** разгон и замедление, **мышь** курс и наклон, **A / D** поворот, **Пробел / Ctrl** изменение наклона. **Q** выравнивает полёт.
- **C** переключает бортовую и внешнюю камеру. **V** включает или отключает помехи и радиошум. **ПКМ** освобождает курсор. **X** завершает полёт или показ столкновения.
- На телефоне доступны стрелки и кнопки **+ / −**. Для обзора в FPV веди пальцем по центру экрана. **Q** выравнивает камеру.
- На слабом сигнале появляются полосы, потеря цвета, короткие замирания картинки и треск. На качество влияют расстояние, препятствия и поворот. Внешний вид остаётся чистым.

### Форма и звук

«Надеть форму ВСУ» переключает экипировку R6/R15 со шлемом, очками, гарнитурой, жилетом, рацией, рюкзаком и защитой суставов. Повторное нажатие возвращает прежний вид. Громкость от 0 до 100 % и чувствительность мыши сохраняются.

Столкновения зависят от загруженной части карты. Скорость и управление персонажем зависят от правил игры. Звуки требуют доступных в игре аудиоресурсов. При отсутствии GLB используется встроенная модель бусика.

## EN

**busikTSK 5.0** · Van, barrel biplane, Geran and FPV quad 🇺🇦

Choose a vehicle and tap the preview to change the angle. **H** opens AXAHUB.

### Shared garage

Players running 5.0 on the same Roblox server share vehicles, lights, launch pads, flights, uniforms, parachutes, impacts and wrecks. Equipment, shots, reloads, bike poses, the turret and damaged structures are also shared. Update all participants for these features. A direct drone hit, including a self-hit, or a shot from another participant triggers an addon elimination for five seconds. Actual Roblox character damage requires the optional server script installed in your own experience with HTTP enabled. Players outside the addon and native map structures are excluded.

**Shared garage · N online** includes you. WS uses WebSocket and HTTP uses snapshots. Joining loads the current scene. **Local** means sharing is unavailable or reconnecting. The host must expose WebSocket, HTTP or the optional [server relay](../../server/busikTSK/GarageRelay.server.lua). An empty JobId disables networking. [Test Cloudflare in your browser](https://axahub-garage-v4.moseevskihnikita0.workers.dev/check) separately from the in-game connection.

Rooms have up to 32 participants. Cloudflare receives the game, server and player IDs, a temporary session ID, vehicle and prop poses, aim direction, hit events and state flags. Chat, game inventory, camera video and license keys are excluded. Departing players are removed on disconnect or after about 18 seconds of inactivity.

### Controls

- **Van** — W/S forward and reverse, A/D steering, G horn. Hold left Ctrl or Drift while turning at speed. Target speed 48 studs/s at default walking speed.
- **Biplane** — W/S throttle and brake, A/D turn, Space/Ctrl climb and descend. Airspeed up to 91 studs/s. Ease off Ctrl before landing.
- **E** boards or exits on the ground. **E in flight** deploys a steerable parachute. The plane coasts and crashes independently. Hard impacts and drone hits can wreck vehicles. A second hit tears more parts off the van. Vehicles burn for 15 seconds per destructive hit. Wrecks and fragments stay until replacement, clearing the garage or unloading.
- **Drones** — deploy on level ground, press F nearby, then R to launch. The two drones share one pad slot. The player stays at the console. Hold RMB for the cursor. C changes camera, V toggles interference, X exits the flight or replay.
- **FPV** — mouse to aim, W/S forward and reverse, A/D strafe, Space/Ctrl altitude. Release to hover, Q brakes and levels the camera. On touchscreens swipe the central area to look around, use arrows and +/− to fly.
- **Geran** — 1.5× faster than v4, cruising at 96 studs/s and peaking at 151.5. Use W/S speed adjustment, mouse to steer, A/D turn, Space/Ctrl pitch, Q level. Signal noise, tracking errors, colour loss and short freezes grow with distance, turns and obstructions.
- **Wear AFU uniform** toggles the R6/R15 kit. Inventory stays intact. Volume and mouse sensitivity are saved.

### Equipment and props

Choose the item in the garage and close the menu with H. Aim at screen centre. Touch controls appear when applicable.

- **1 / AK** equips the rifle. Hold LMB to fire, RMB or Z for 2×. R reloads a 30-round magazine with unlimited replacements. Empty magazines reload automatically. C switches between first person and over-the-shoulder view. X holsters.
- **2 / RPG** equips the launcher. LMB fires a projectile and starts reloading.
- **AA turret** deploys and mounts the turret. Aim with the camera and click for an eight-shot burst. Use E to dismount or remount nearby. Both AK and turret can shoot down airborne FPV and Geran drones.
- **Pit bike** uses W/S to ride and A/D to steer. Hold Shift + W to wheelie. Equip a weapon to fire on the move. E dismounts and removes the bike.
- **Two-storey house** places a building ahead. **5×5 m net** deploys overhead. Drones and RPG rounds break sections near the impact and can knock out supports. Each player gets one of each prop and one turret. Remove props clears all three. Clear parking also removes vehicles, equipment and debris. Accumulated fragments may reduce frame rate.

Collision detection depends on loaded scenery. Movement and sound depend on experience permissions. The van falls back to built-in geometry if the GLB is unavailable.

### Roblox Creator Store · SFX

[Chev Studio · Idle](https://create.roblox.com/store/asset/93894279029996) · [Czlopek · Engine](https://create.roblox.com/store/asset/6667206505) · [KonoKore · Propeller](https://create.roblox.com/store/asset/9061990302) · [chaovnhil · Drone](https://create.roblox.com/store/asset/114037851906101) · [Pro Sound Effects · Boom](https://create.roblox.com/store/asset/9117876319) · [Pro Sound Effects · Metal](https://create.roblox.com/store/asset/9125664415)
