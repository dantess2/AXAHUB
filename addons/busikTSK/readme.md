## RU

**busikTSK 6.0** · Бусик ТЦК, Потужнолёт, Герань и FPV 🇺🇦

Включи аддон и выбери модель в меню «Транспорт». Нажми на превью, чтобы сменить ракурс. **H** открывает меню AXAHUB.

### Общий гараж

Игроки с версией 6.0 на одном сервере Roblox видят технику друг друга, установку и стартовую площадку, полёты, фары, форму, парашюты, попадания и обломки. В общей сцене также видны оружие, прицеливание, стрельба, перезарядка, питбайк, зенитка и повреждённые постройки. Участникам с версией 4 доступны только прежние модели и события. Для совместной игры обновите аддон у всех.

**Попадания по игрокам.** Когда собственный дрон врезается в персонажа, аддон запрашивает сброс этого персонажа. Если игра не применяет локальный сброс, в аддоне остаётся падение на пять секунд. Для подтверждённого сброса и урона другим участникам в своей игре установи обновлённый [серверный модуль](../../server/busikTSK/GarageRelay.server.lua) и разреши HTTP. Игроки без аддона и здания самой карты не разрушаются аддоном.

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

Бусик останавливается перед стеной дома из аддона. Сильный удар о стену карты, жёсткая посадка или попадание дрона могут вывести технику из строя. У бусика мнётся кузов, вылетают стёкла, панели и колесо. При втором попадании FPV отрываются дополнительные детали кузова и ещё одно колесо. Герань проходит обе стадии за одно попадание. После каждого разрушительного удара транспорт горит 15 секунд. Мелкие обломки остаются и после пропуска повтора. У самолёта ломается крыло и гнётся винт. Разбитая модель остаётся на месте до команды «Вызвать новый», очистки стоянки или отключения аддона.

### Снаряжение и объекты

Открой панель «Снаряжение / Объекты» в гараже. После выбора убери меню клавишей **H**. Цель находится в центре экрана. Если ствол упирается в укрытие, выстрел попадёт в него. На телефоне используй экранные кнопки.

| Действие | Управление |
| --- | --- |
| АК | **1** или кнопка АК. Если хост поддерживает предметы Roblox, АК также появится в рюкзаке после первого выбора. Зажми **ЛКМ** для очереди. В магазине 30 патронов, число магазинов не ограничено. **R** меняет магазин, пустой меняется автоматически. |
| Прицел и камера | Удерживай **ПКМ** или переключай **Z** для увеличения 2× на АК. **C** переключает вид от первого лица и из-за плеча. **X** убирает оружие. |
| РПГ | **2** или «Выдать РПГ». **ЛКМ** запускает снаряд, затем идёт перезарядка. Попадания повреждают технику и секции построек. |
| Зенитка | Поставь установку и нажми **E** рядом. Поворачивай камеру и удерживай **ЛКМ** для непрерывного огня. **E** позволяет отойти и занять место снова. |
| Автозенитка | Сама сопровождает дроны в радиусе 360 студов, включая свои. Огонь возможен при прямой видимости выше 10 студов над поверхностью. Низкий FPV пройдёт под зоной огня. |
| Питбайк | Поставь на земле и нажми **E** рядом. **W / S** разгон, торможение и задний ход, **A / D** руль. **Shift + W** на скорости или «Свеча» поднимает переднее колесо. На ходу доступно оружие. **E** оставляет байк на месте. |
| Дом | Два этажа, комнаты, окна, лестница и 593 разрушаемые секции. **E** возле входа открывает или закрывает дверь. Дверь могут открыть и другие участники. |
| Сетка | Наведи мышь на ровную землю. **Q / R** поворачивают вертикальную сетку на 15°. Зелёный цвет означает, что обе стойки можно установить. **ЛКМ** ставит сетку и сразу показывает следующую. **X** или «Выход» завершает строительство. |
| Удаление | Наведи курсор на свой объект и нажми **Delete**. При заблокированном курсоре наведи центр экрана. «Убрать объекты» очищает все пять видов у тебя. |

У каждого игрока есть по **10** домов, сеток, питбайков, ручных и автоматических зениток. При установке одиннадцатого исчезает самый старый своего вида. Обычный гараж сохраняет отдельные места для бусика, самолёта и пусковой установки. «Очистить стоянку» также убирает транспорт и обломки.

Питбайк и обе зенитки разрушаются при близком взрыве. Обломки остаются до удаления. У Герани радиус повреждения сетки и дома вдвое меньше стандартного. Для одинакового вида сцены у всех участников должна быть версия 6.0. При большом количестве деталей на слабых устройствах может снизиться частота кадров.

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

**busikTSK 6.0** · Van, barrel biplane, Geran and FPV quad 🇺🇦

Choose a vehicle and tap the preview to change the angle. **H** opens AXAHUB.

### Shared garage

Players running 6.0 on the same Roblox server share vehicles, lights, launch pads, flights, uniforms, parachutes, impacts and wrecks. Equipment, shots, reloads, bike poses, the turret and damaged structures are also shared. Update all participants for these features. Flying your drone into yourself requests a character reset. If local reset is unavailable, the addon shows a five-second elimination. Server-confirmed resets and damage require the updated server script installed in your own experience with HTTP enabled. Players outside the addon and native map structures are excluded.

**Shared garage · N online** includes you. WS uses WebSocket and HTTP uses snapshots. Joining loads the current scene. **Local** means sharing is unavailable or reconnecting. The host must expose WebSocket, HTTP or the optional [server relay](../../server/busikTSK/GarageRelay.server.lua). An empty JobId disables networking. [Test Cloudflare in your browser](https://axahub-garage-v4.moseevskihnikita0.workers.dev/check) separately from the in-game connection.

Rooms have up to 32 participants. Cloudflare receives the game, server and player IDs, a temporary session ID, vehicle and prop poses, aim direction, hit events and state flags. Chat, game inventory, camera video and license keys are excluded. Departing players are removed on disconnect or after about 18 seconds of inactivity.

### Controls

- **Van** — W/S forward and reverse, A/D steering, G horn. Hold left Ctrl or Drift while turning at speed. Target speed 48 studs/s at default walking speed.
- **Biplane** — W/S throttle and brake, A/D turn, Space/Ctrl climb and descend. Airspeed up to 91 studs/s. Ease off Ctrl before landing.
- **E** boards or exits on the ground. **E in flight** deploys a steerable parachute. The plane coasts and crashes independently. The van stops at addon house walls. Hard map impacts and drone hits can wreck vehicles. One Geran hit breaks both van stages. A second hit tears more parts off the van. Vehicles burn for 15 seconds per destructive hit. Wrecks and fragments stay until replacement, clearing the garage or unloading.
- **Drones** — deploy on level ground, press F nearby, then R to launch. The two drones share one pad slot. The player stays at the console. Hold RMB for the cursor. C changes camera, V toggles interference, X exits the flight or replay.
- **FPV** — mouse to aim, W/S forward and reverse, A/D strafe, Space/Ctrl altitude. Release to hover, Q brakes and levels the camera. On touchscreens swipe the central area to look around, use arrows and +/− to fly.
- **Geran** — 1.5× faster than v4, cruising at 96 studs/s and peaking at 151.5. Use W/S speed adjustment, mouse to steer, A/D turn, Space/Ctrl pitch, Q level. Signal noise, tracking errors, colour loss and short freezes grow with distance, turns and obstructions.
- **Wear AFU uniform** toggles the R6/R15 kit. Inventory stays intact. Volume and mouse sensitivity are saved.

### Equipment and props

Choose the item in the garage and close the menu with H. Aim at screen centre. Touch controls appear when applicable.

- **1 / AK** equips the rifle and adds a local Tool where supported. The reticle uses the viewport centre. Cover in front of the barrel still blocks shots. Hold LMB to fire, RMB or Z for 2×. R reloads a 30-round magazine with unlimited replacements. Empty magazines reload automatically. C switches between first person and over-the-shoulder view. X holsters.
- **2 / RPG** equips the launcher. LMB fires a projectile and starts reloading.
- **AA turret** deploys ahead. Use E to sit or leave, aim with the camera and hold LMB for continuous fire.
- **Radar AA** tracks visible drones including your own within 360 studs. Only targets more than 10 studs above a surface are eligible.
- **Pit bike** parks ahead. E mounts or dismounts. W/S accelerates, brakes or reverses. A/D steers. Hold Shift + W at speed to wheelie. The bike stays parked when you leave it. Nearby explosions destroy bikes and either turret.
- **House** has rooms, two floors, stairs and 593 destructible sections. Anyone nearby can press E to open or close the front door.
- **Vertical net** uses Q/R for 15° turns on the ground. LMB confirms a green preview and starts the next placement. Press X or Exit to stop. Geran deals half the usual damage radius to nets and houses.
- **Delete** removes the object you point at if it belongs to you. Each participant can place ten of each of the five types above. Placing an eleventh replaces the oldest of that type. Remove props clears all five categories for you. The van, biplane and launcher retain their separate slots. Clear parking also clears those slots and debris.

Collision detection depends on loaded scenery. Movement and sound depend on experience permissions. The van falls back to built-in geometry if the GLB is unavailable.

### Roblox Creator Store · SFX

[Chev Studio · Idle](https://create.roblox.com/store/asset/93894279029996) · [Czlopek · Engine](https://create.roblox.com/store/asset/6667206505) · [KonoKore · Propeller](https://create.roblox.com/store/asset/9061990302) · [chaovnhil · Drone](https://create.roblox.com/store/asset/114037851906101) · [Pro Sound Effects · Boom](https://create.roblox.com/store/asset/9117876319) · [Pro Sound Effects · Metal](https://create.roblox.com/store/asset/9125664415)
