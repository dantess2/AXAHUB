## RU

**busikTSK 7.2** · Бусик ТЦК, Потужнолёт, Герань и FPV

Включи аддон и выбери модель в меню «Транспорт». Нажми на превью, чтобы сменить ракурс. **H** открывает меню AXAHUB. Версия 7.2 видна в заголовке «Снаряжение и объекты».

Для нового дома и навеса выбери «Дом · 1 этаж» или «Сетка · навес». Зелёная модель показывает место установки. Поверни её клавишами **Q / R**, подтверди **ЛКМ** или выйди по **X**. Для нейтрального оформления нажми «С символикой». Выбор действует на твоём экране для всех участников и сохраняется в настройках.

### Общий гараж

В 7.2 взрывы РПГ и дронов повреждают стены и сетки даже при попадании в землю рядом с ними. Урон рассчитывается по расстоянию до каждой секции. Владелец передаёт всем результат. До шести последних взрывов повторно отправляются в течение 4,5 секунды. Повторное подтверждение одного взрыва не добавляет урона. При длительном обрыве связи попадание всё ещё может потеряться.

При движении через WS или HTTP клиент повторно использует подтверждённые списки неподвижных объектов. Если у вас встроенный busikTSK, запускайте сборку хаба с версией 7.2 в заголовке снаряжения. Старая встроенная копия автоматически с GitHub не обновляется.

1. У обоих игроков должны быть AXAHUB с поддержкой Garage 7.2 и аддон 7.2. Зайдите в один экземпляр игры Roblox.
2. Запустите busikTSK. В разделе транспорта нажмите **Синхронизация · ВЫКЛ**. У каждого должна появиться надпись **Синхронизация · ВКЛ**. Дождитесь **Общий гараж · 2 в сети** или большего числа.
3. Проверьте постройку дома, открытие двери по **E** и повреждение стены из РПГ. Повреждения видны и тем, кто подключился позже. Постройки и техника загружаются постепенно, чтобы снизить нагрузку при входе.
4. Нажмите кнопку ещё раз для выхода. Свои объекты останутся локально, чужие исчезнут. При повторном включении вернётся текущая сцена. После перезапуска аддона синхронизация выключена.

Если написано **нужен хаб с Garage 7.1**, старая сборка хаба не передаёт аддону комнату или сетевой канал. Обновите сам хаб. Для своей игры доступен также серверный модуль.

Игроки с версией 7.2 на одном сервере Roblox видят технику друг друга, установку и стартовую площадку, полёты, фары, форму, парашюты, попадания и обломки. В общей сцене также видны оружие, прицеливание, стрельба, перезарядка, питбайк, зенитка и повреждённые постройки. Версия 7.1 подключается к той же комнате, но у неё нет повторной отправки подтверждений взрыва. Версии до 7.1 используют отдельную комнату. Для совместной игры обновите аддон у всех.

**Попадания по игрокам.** Близкий взрыв поражает участников, включая оператора. Радиус FPV равен 6 студов (около 1,7 м), Герани — 16 студов (около 4,5 м). При поражении собственным дроном аддон запрашивает сброс своего персонажа. Если игра не применяет локальный сброс, в аддоне остаётся падение на пять секунд. Для подтверждённого сброса и урона другим участникам в своей игре установи обновлённый [серверный модуль](../../server/busikTSK/GarageRelay.server.lua) и разреши HTTP. Игроки без аддона и здания самой карты не разрушаются аддоном.

- **Общий гараж · N в сети** показывает число участников, включая тебя. WS означает соединение WebSocket, HTTP — обмен снимками состояния. При входе загружается текущая сцена. После обрыва связи аддон пытается подключиться снова.
- **Локально** означает, что другие игроки пока не видят твоих действий. Для связи нужен доступный в AXAHUB WebSocket или HTTP, либо установленный владельцем игры [серверный модуль](../../server/busikTSK/GarageRelay.server.lua). В одиночном режиме без JobId общей комнаты нет.
- В комнате до 32 участников. В Cloudflare передаются идентификаторы игры, сервера и игрока, временный идентификатор сеанса, положение техники, объектов, направление прицеливания, события попаданий и состояния персонажей. Видео с камеры, чат, инвентарь игры и ключ AXAHUB остаются вне обмена. При отключении участника его модели убираются, при потере связи — после тайм-аута около 8 секунд.
- [Проверка Cloudflare](https://axahub-garage-v4.moseevskihnikita0.workers.dev/check) проверяет связь из браузера в отдельной тестовой комнате. Для проверки внутри AXAHUB смотри статус в гараже.

### Транспорт

| Модель | Управление |
| --- | --- |
| Бусик ТЦК | **W / S** вперёд и назад, **A / D** руль, **G** клаксон. Для дрифта разгонись и зажми **левый Ctrl** в повороте. На телефоне удерживай «Занос». Скорость до 48 студов/с при стандартной скорости персонажа. |
| Потужнолёт | **W / S** тяга и торможение, **A / D** поворот, **Пробел / Ctrl** вверх и вниз. До 91 студ/с в воздухе. |
| Оба | **E** рядом с техникой — сесть. **E** на земле — выйти. «Ещё один здесь» создаёт дополнительную машину. У каждого игрока отдельный лимит по 5 бусиков, самолётов, установок FPV и Герани. При шестой установке одного вида удаляется самая старая этого вида. |

**E в воздухе** открывает парашют. Направляй его обычными клавишами движения или джойстиком. При приземлении купол убирается. Самолёт продолжает лететь, теряет высоту и разбивается при столкновении. При посадке с пилотом скорость снижения автоматически ограничивается у земли.

Бусик останавливается перед стенами карты и домов. Выстрел из АК разбивает стекло. Дрон может вывести технику из строя. У бусика мнётся кузов, вылетают стёкла, панели и колесо. При втором попадании FPV отрываются дополнительные детали кузова и ещё одно колесо. Герань проходит обе стадии за одно попадание. После каждого разрушительного удара транспорт горит 15 секунд. Мелкие обломки остаются и после пропуска повтора. У самолёта ломается крыло и гнётся винт. Разбитая модель остаётся на месте до команды «Вызвать новый», очистки стоянки или отключения аддона.

### Снаряжение и объекты

Открой панель «Снаряжение / Объекты» в гараже. После выбора убери меню клавишей **H**. Цель находится в центре экрана. Если ствол упирается в укрытие, выстрел попадёт в него. На телефоне используй экранные кнопки.

| Действие | Управление |
| --- | --- |
| АК | **1** или кнопка АК. Если хост поддерживает предметы Roblox, АК также появится в рюкзаке после первого выбора. Зажми **ЛКМ** для очереди. В магазине 30 патронов, число магазинов не ограничено. **R** меняет магазин, пустой меняется автоматически. |
| Прицел и камера | **C** переключает вид. В первом лице АК и руки рисуются отдельно от персонажа. **ПКМ / Z** дают увеличение 2×, в третьем лице камера слегка приближается без оптики. У очереди небольшой разброс. Счётчик и ход перезарядки видны справа снизу. **X** убирает оружие. |
| РПГ | **2** или «Выдать РПГ». **ЛКМ** запускает снаряд, затем идёт перезарядка. По постройкам радиус составляет 64% от обычного, вторичного обрушения от РПГ нет. |
| Зенитка | Поставь установку и нажми **E** рядом. Поворачивай камеру и удерживай **ЛКМ** для непрерывного огня. **ПКМ / Z** дают 2×. Магазин на 60 патронов закреплён за установкой. **R** перезаряжает за 4,65 с, у АК за 1,52 с. **E** позволяет отойти и занять место снова. |
| Автозенитка | Сама сопровождает дроны в радиусе 50 м, включая свои. Огонь возможен при прямой видимости выше 10 студов над поверхностью. Низкий FPV пройдёт под зоной огня. |
| Питбайк | Поставь на земле и нажми **E** рядом. **W / S** разгон, торможение и задний ход, **A / D** руль. **Ctrl** на скорости или «Свеча» поднимает переднее колесо. Отпусти до 2,65 с, иначе упадёшь. После выхода фара гаснет. На ходу доступно оружие. **E** оставляет байк на месте. |
| Дом | Двухэтажный дом с лестницей и 593 секциями или одноэтажный с крыльцом. У обоих есть комнаты и бьющиеся окна. Для установки используй мышь, **Q / R** и **ЛКМ**. **E** возле входа открывает или закрывает дверь. Дверь могут открыть и другие участники. |
| Сетка | Наведи мышь на ровную землю. **Q / R** поворачивают вертикальную сетку или навес на четырёх опорах на 15°. Зелёный цвет означает, что опоры можно установить. **ЛКМ** ставит сетку и сразу показывает следующую. **X** или «Выход» завершает строительство. |
| Ящик припасов | При разрушении у участников аддона на этом же сервере сверху появляется сообщение с именем владельца. Удаление через меню уведомлений не вызывает. |
| Удаление | Наведи курсор на свой объект и нажми **Delete**. При заблокированном курсоре наведи центр экрана. «Убрать объекты» очищает все шесть видов у тебя. |

На игрока доступно по **10** домов, сеток, питбайков, ручных зениток, автозениток и ящиков. Варианты дома делят лимит домов, обе сетки делят лимит сеток. При установке одиннадцатого исчезает самый старый своего вида. «Очистить стоянку» также убирает транспорт и обломки.

Питбайк и обе зенитки разрушаются при близком взрыве. Обломки остаются до удаления. У Герани радиус повреждения сетки и дома вдвое меньше стандартного. Для одинакового вида сцены у всех участников должна быть версия 7.2. При большом количестве деталей на слабых устройствах может снизиться частота кадров.

### Герань и FPV

На ровной площадке выбери «Поставить установку», подойди, нажми **F**, затем **R** или кнопку запуска. Персонаж остаётся у пульта. Установки можно поставить рядом. После запуска выбери «Пополнить установку» или подойди, нажми **F**, затем **R** для пополнения. Следующее **R** запускает дрон с того же места.

- **FPV** стартует с видом из камеры и зависает без тяги. **Мышь** меняет направление обзора и тяги, **W / S** вперёд и назад, **A / D** вбок, **Пробел / Ctrl** высота. **Q** тормозит и выравнивает камеру.
- **Герань** летит в 1,5 раза быстрее, чем в версии 4. Крейсерская скорость 96 студов/с, максимальная 151,5. **W / S** разгон и замедление, **мышь** курс и наклон, **A / D** поворот, **Пробел / Ctrl** изменение наклона. **Q** выравнивает полёт.
- **C** переключает бортовую и внешнюю камеру. **V** включает или отключает помехи и радиошум. **ПКМ** освобождает курсор. **X** завершает полёт или показ столкновения.
- На телефоне доступны стрелки и кнопки **+ / −**. Для обзора в FPV веди пальцем по центру экрана. **Q** выравнивает камеру.
- На слабом сигнале появляются полосы, потеря цвета, короткие замирания картинки и треск. На качество влияют расстояние, препятствия и поворот. Внешний вид остаётся чистым.

### Форма и звук

«Надеть форму» переключает экипировку R6/R15 со шлемом, очками, гарнитурой, жилетом, рацией, рюкзаком и защитой суставов. Повторное нажатие возвращает прежний вид. Громкость от 0 до 100 % и чувствительность мыши сохраняются.

Столкновения зависят от загруженной части карты. Скорость и управление персонажем зависят от правил игры. Звуки требуют доступных в игре аудиоресурсов. При отсутствии GLB используется встроенная модель бусика.

## EN

**busikTSK 7.2** · Van, barrel biplane, Geran and FPV quad

Choose a vehicle and tap the preview to change the angle. **H** opens AXAHUB. The equipment header shows 7.2. Toggle Marked / Plain to hide insignia on your screen. The setting is saved.

### Shared garage

Use an AXAHUB build with Garage 7.2 and the 7.2 addon on both devices. Join the same Roblox server. Each player must click **Sync · OFF** under Vehicle. Wait for **Shared garage · 2 online** or more. Check the same house and door on both screens. Damage is restored on late join. Models appear over multiple frames to reduce stalls. Turn sync off to remove remote objects and keep your own locally. It starts off each time the addon loads. Version 7.1 shares the room but lacks impact retries. Earlier builds use separate rooms. If the host reports that a Garage 7.1 hub is required, update the hub too.

RPG and drone splash reaches nearby walls and nets. The owner shares the resulting damage. Up to six recent structural impacts are retried for 4.5 seconds and deduplicated. During motion, direct WS and HTTP connections reuse acknowledged object lists. Bundled copies require an updated host with 7.2 in the equipment header.

Players running 7.2 on the same Roblox server share vehicles, lights, launch pads, flights, uniforms, parachutes, impacts and wrecks. Equipment, shots, reloads, bike poses, the turret and damaged structures are also shared. Update all participants for these features. A nearby blast affects the operator and other participants within 6 studs for FPV or 16 for Geran. A hit by your own drone requests a character reset. If local reset is unavailable, the addon shows a five-second elimination. Server-confirmed resets and damage require the updated server script installed in your own experience with HTTP enabled. Players outside the addon and native map structures are excluded.

**Shared garage · N online** includes you. WS uses WebSocket and HTTP uses snapshots. Joining loads the current scene. **Local** means sharing is unavailable or reconnecting. The host must expose WebSocket, HTTP or the optional [server relay](../../server/busikTSK/GarageRelay.server.lua). An empty JobId disables networking. [Test Cloudflare in your browser](https://axahub-garage-v4.moseevskihnikita0.workers.dev/check) separately from the in-game connection.

Rooms have up to 32 participants. Cloudflare receives the game, server and player IDs, a temporary session ID, vehicle and prop poses, aim direction, hit events and state flags. Chat, game inventory, camera video and license keys are excluded. Departing players are removed on disconnect or after about 8 seconds of inactivity.

### Controls

- **Van** — W/S forward and reverse, A/D steering, G horn. Hold left Ctrl or Drift while turning at speed. Target speed 48 studs/s at default walking speed.
- **Biplane** — W/S throttle and brake, A/D turn, Space/Ctrl climb and descend. Airspeed up to 91 studs/s. Ease off Ctrl before landing.
- **E** boards or exits on the ground. **E in flight** deploys a steerable parachute. The plane coasts and crashes independently. The van stops at walls. The biplane reduces descent speed before landing. Drone hits can wreck vehicles. One Geran hit breaks both van stages. A second hit tears more parts off the van. Vehicles burn for 15 seconds per destructive hit. Wrecks and fragments stay until replacement, clearing the garage or unloading.
- **Drones** — deploy on level ground, press F nearby, then R to launch. Deploy both launcher types side by side. Refill a spent pad in place with the button or F and R. Press R again to launch. The player stays at the console. Hold RMB for the cursor. C changes camera, V toggles interference, X exits the flight or replay.
- **FPV** — mouse to aim, W/S forward and reverse, A/D strafe, Space/Ctrl altitude. Release to hover, Q brakes and levels the camera. On touchscreens swipe the central area to look around, use arrows and +/− to fly.
- **Geran** — 1.5× faster than v4, cruising at 96 studs/s and peaking at 151.5. Use W/S speed adjustment, mouse to steer, A/D turn, Space/Ctrl pitch, Q level. Signal noise, tracking errors, colour loss and short freezes grow with distance, turns and obstructions.
- **Wear uniform** toggles the R6/R15 kit. Inventory stays intact. Volume and mouse sensitivity are saved.

### Equipment and props

Choose the item in the garage and close the menu with H. Aim at screen centre. Touch controls appear when applicable.

- **1 / AK** equips the rifle and adds a local Tool where supported. The reticle uses the viewport centre. Cover in front of the barrel still blocks shots. Hold LMB for bursts with slight spread. RMB or Z gives 2× in first person or mild zoom without optics in third person. Bullets break house and van windows. R reloads a 30-round magazine with unlimited replacements. Empty magazines reload automatically. C switches between first person and over-the-shoulder view. X holsters.
- **2 / RPG** equips the launcher. LMB fires a projectile and starts reloading. The blast radius on buildings is reduced to 64% without secondary collapse.
- **AA turret** deploys ahead. Use E to sit or leave, aim with the camera and hold LMB for continuous fire. RMB or Z zooms 2×. The 60-round magazine takes 4.65 s to reload with R. Ammo and reload progress appear at the bottom right.
- **Radar AA** tracks visible drones including your own within 50 metres. Only targets more than 10 studs above a surface are eligible.
- **Pit bike** parks ahead. E mounts or dismounts. W/S accelerates, brakes or reverses. A/D steers. Hold Ctrl at speed to wheelie. Release before 2.65 s to avoid falling. The bike stays parked with lights off when you leave it. Nearby explosions destroy bikes and either turret.
- **House** offers a two-storey building with stairs and 593 sections or a cottage with a porch. Preview either with the mouse, rotate with Q/R and click LMB to place. Anyone nearby can press E to open or close the front door.
- **Vertical net** or **overhead net** on four posts uses Q/R for 15° turns on the ground. LMB confirms a green preview and starts the next placement. Press X or Exit to stop. Geran deals half the usual damage radius to nets and houses.
- **Supply crate** destruction displays its owner’s name to addon users in the same server.
- **Delete** removes your own targeted object. Each player gets ten of each prop type. Houses share one limit across designs, as do nets. Each player also gets five vans, five biplanes, five FPV pads and five Geran launchers. Spawn another adds a vehicle. Exceeding a limit replaces the oldest of that type. Clear parking removes all your models and debris.

Collision detection depends on loaded scenery. Movement and sound depend on experience permissions. The van falls back to built-in geometry if the GLB is unavailable.

### Roblox Creator Store · SFX

[Chev Studio · Idle](https://create.roblox.com/store/asset/93894279029996) · [Czlopek · Engine](https://create.roblox.com/store/asset/6667206505) · [KonoKore · Propeller](https://create.roblox.com/store/asset/9061990302) · [chaovnhil · Drone](https://create.roblox.com/store/asset/114037851906101) · [Pro Sound Effects · Boom](https://create.roblox.com/store/asset/9117876319) · [Pro Sound Effects · Metal](https://create.roblox.com/store/asset/9125664415)

[AK](https://create.roblox.com/store/asset/9114727096) · [AK alternate](https://create.roblox.com/store/asset/9114727327) · [AA](https://create.roblox.com/store/asset/9113189096) · [AA alternate](https://create.roblox.com/store/asset/9113178500)
