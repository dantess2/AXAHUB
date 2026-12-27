## RU

**busikTSK 4.0** · Бусик ТЦК, Потужнолёт, Герань и FPV 🇺🇦

Включи аддон и выбери модель в меню «Транспорт». Нажми на превью, чтобы сменить ракурс. **H** открывает меню AXAHUB.

### Общий гараж

Игроки с версией 4.0 на одном сервере Roblox видят технику друг друга, установку и стартовую площадку, полёты, фары, форму, парашюты, попадания и обломки. Можно попасть в свой или чужой транспорт аддона. Взрыв не отнимает здоровье у персонажей и не разрушает объекты самой игры.

- **Общий гараж · N в сети** показывает число участников, включая тебя. WS означает соединение WebSocket, HTTP — обмен снимками состояния. При входе загружается текущая сцена. После обрыва связи аддон пытается подключиться снова.
- **Локально** означает, что другие игроки пока не видят твоих действий. Для связи нужен доступный в AXAHUB WebSocket или HTTP, либо установленный владельцем игры [серверный модуль](../../server/busikTSK/GarageRelay.server.lua). В одиночном режиме без JobId общей комнаты нет.
- В комнате до 32 участников. В Cloudflare передаются идентификаторы игры, сервера и игрока, временный идентификатор сеанса, положение техники, флаги состояния и события аддона. Камера, чат, инвентарь и ключ AXAHUB остаются вне обмена. При отключении участника его модели убираются, при потере связи — после тайм-аута около 18 секунд.
- [Проверка Cloudflare](https://axahub-garage-v4.moseevskihnikita0.workers.dev/check) проверяет связь из браузера в отдельной тестовой комнате. Для проверки внутри AXAHUB смотри статус в гараже.

### Транспорт

| Модель | Управление |
| --- | --- |
| Бусик ТЦК | **W / S** вперёд и назад, **A / D** руль, **G** клаксон. Скорость до 48 студов/с при стандартной скорости персонажа. |
| Потужнолёт | **W / S** тяга и торможение, **A / D** поворот, **Пробел / Ctrl** вверх и вниз. До 91 студ/с в воздухе. |
| Оба | **E** рядом с техникой — сесть. **E** на земле — выйти. «Вызвать сюда» перемещает исправную машину со стоянки. |

**E в воздухе** открывает парашют. Направляй его обычными клавишами движения или джойстиком. При приземлении купол убирается. Самолёт продолжает лететь, теряет высоту и разбивается при столкновении. Для мягкой посадки заранее отпусти Ctrl и погаси скорость.

Сильный удар о стену, жёсткая посадка или попадание дрона могут вывести технику из строя. У бусика мнётся кузов, вылетают стёкла, панели и колесо. У самолёта ломается крыло и гнётся винт. Разбитая модель остаётся на месте до команды «Вызвать новый», очистки стоянки или отключения аддона.

### Герань и FPV

На ровной площадке выбери «Поставить установку», подойди, нажми **F**, затем **R** или кнопку запуска. Персонаж остаётся у пульта. Оба дрона используют одно место под установку.

- **FPV** стартует с видом из камеры и зависает без тяги. **Мышь** меняет направление обзора и тяги, **W / S** вперёд и назад, **A / D** вбок, **Пробел / Ctrl** высота. **Q** тормозит и выравнивает камеру.
- **Герань** держит крейсерскую скорость. **W / S** разгон и замедление, **мышь** курс и наклон, **A / D** поворот, **Пробел / Ctrl** изменение наклона. **Q** выравнивает полёт.
- **C** переключает бортовую и внешнюю камеру. **V** включает или отключает помехи и радиошум. **ПКМ** освобождает курсор. **X** завершает полёт или показ столкновения.
- На телефоне доступны стрелки и кнопки **+ / −**. Для обзора в FPV веди пальцем по центру экрана. **Q** выравнивает камеру.
- На слабом сигнале появляются полосы, потеря цвета, короткие замирания картинки и треск. На качество влияют расстояние, препятствия и поворот. Внешний вид остаётся чистым.

### Форма и звук

«Надеть форму ВСУ» переключает экипировку R6/R15 со шлемом, очками, гарнитурой, жилетом, рацией, рюкзаком и защитой суставов. Повторное нажатие возвращает прежний вид. Громкость от 0 до 100 % и чувствительность мыши сохраняются.

Столкновения зависят от загруженной части карты. Скорость и управление персонажем зависят от правил игры. Звуки требуют доступных в игре аудиоресурсов. При отсутствии GLB используется встроенная модель бусика.

## EN

**busikTSK 4.0** · Van, barrel biplane, Geran and FPV quad 🇺🇦

Choose a vehicle and tap the preview to change the angle. **H** opens AXAHUB.

### Shared garage

Players running 4.0 on the same Roblox server share vehicles, lights, launch pads, flights, uniforms, parachutes, impacts and wrecks. A drone can hit your own or another participant’s addon vehicle. The effects do not damage characters or game scenery.

**Shared garage · N online** includes you. WS uses WebSocket and HTTP uses snapshots. Joining loads the current scene. **Local** means sharing is unavailable or reconnecting. The host must expose WebSocket, HTTP or the optional [server relay](../../server/busikTSK/GarageRelay.server.lua). An empty JobId disables networking. [Test Cloudflare in your browser](https://axahub-garage-v4.moseevskihnikita0.workers.dev/check) separately from the in-game connection.

Rooms have up to 32 participants. Cloudflare receives the game, server and player IDs, a temporary session ID, vehicle poses, state flags and addon events. Chat, inventory, camera and license keys are excluded. Departing players are removed on disconnect or after about 18 seconds of inactivity.

### Controls

- **Van** — W/S forward and reverse, A/D steering, G horn. Target speed 48 studs/s at default walking speed.
- **Biplane** — W/S throttle and brake, A/D turn, Space/Ctrl climb and descend. Airspeed up to 91 studs/s. Ease off Ctrl before landing.
- **E** boards or exits on the ground. **E in flight** deploys a steerable parachute. The plane coasts and crashes independently. Hard impacts and drone hits can wreck vehicles. Wrecks stay until replacement, clearing the garage or unloading.
- **Drones** — deploy on level ground, press F nearby, then R to launch. The two drones share one pad slot. The player stays at the console. Hold RMB for the cursor. C changes camera, V toggles interference, X exits the flight or replay.
- **FPV** — mouse to aim, W/S forward and reverse, A/D strafe, Space/Ctrl altitude. Release to hover, Q brakes and levels the camera. On touchscreens swipe the central area to look around, use arrows and +/− to fly.
- **Geran** — cruise with W/S speed adjustment, mouse to steer, A/D turn, Space/Ctrl pitch, Q level. Signal noise, tracking errors, colour loss and short freezes grow with distance, turns and obstructions.
- **Wear AFU uniform** toggles the R6/R15 kit. Inventory stays intact. Volume and mouse sensitivity are saved.

Collision detection depends on loaded scenery. Movement and sound depend on experience permissions. The van falls back to built-in geometry if the GLB is unavailable.

### Roblox Creator Store · SFX

[Chev Studio · Idle](https://create.roblox.com/store/asset/93894279029996) · [Czlopek · Engine](https://create.roblox.com/store/asset/6667206505) · [KonoKore · Propeller](https://create.roblox.com/store/asset/9061990302) · [chaovnhil · Drone](https://create.roblox.com/store/asset/114037851906101) · [Pro Sound Effects · Boom](https://create.roblox.com/store/asset/9117876319) · [Pro Sound Effects · Metal](https://create.roblox.com/store/asset/9125664415)
