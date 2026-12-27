local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")




local THEME = {
    Background = Color3.fromRGB(8, 10, 18),
    Surface = Color3.fromRGB(15, 19, 31),
    SurfaceAlt = Color3.fromRGB(23, 28, 45),
    SurfaceHover = Color3.fromRGB(34, 40, 64),
    Border = Color3.fromRGB(69, 78, 112),
    Text = Color3.fromRGB(248, 249, 255),
    Muted = Color3.fromRGB(171, 181, 207),
    Accent = Color3.fromRGB(139, 83, 255),
    AccentLight = Color3.fromRGB(187, 145, 255),
    Success = Color3.fromRGB(75, 218, 157),
    Danger = Color3.fromRGB(255, 91, 119),
    Warning = Color3.fromRGB(255, 192, 92)
}

local Wallpaper = {}

Wallpaper.BaseTheme = table.clone(THEME)
Wallpaper.getContrastColor = function(color)
    local function linear(channel)
        if channel <= 0.04045 then return channel / 12.92 end
        return ((channel + 0.055) / 1.055) ^ 2.4
    end
    local luminance = 0.2126 * linear(color.R) + 0.7152 * linear(color.G) + 0.0722 * linear(color.B)
    return luminance > 0.42 and Color3.fromRGB(18, 20, 28) or Color3.fromRGB(248, 249, 255)
end
Wallpaper.getBrandBlendColor = function()
    local hue, saturation, value = THEME.Accent:ToHSV()
    return Color3.fromHSV(hue, math.clamp(saturation, 0.28, 0.72), math.clamp(value, 0.30, 0.56))
end

local CONFIG_FILE = "axahub_config.json"
local DATA_FILE = "axahub_data.json"
Wallpaper.DefaultUrl = "https://github.com/dantess2/AXAHUB/blob/main/background/sakura.png"
Wallpaper.IconUrl = "https://github.com/dantess2/AXAHUB/blob/main/ic.jpg"
Wallpaper.CanonicalPrefix = "https://github.com/dantess2/AXAHUB/blob/main/background/"
Wallpaper.RawPrefix = "https://raw.githubusercontent.com/dantess2/AXAHUB/main/background/"
Wallpaper.Library = {}
local DEFAULT_CONFIG = {
    GlassEnabled = true,
    AnimationsEnabled = true,
    Language = "en",
    Theme = "Violet",
    WindowSize = 2,
    WallpaperEnabled = true,
    WallpaperUrl = Wallpaper.DefaultUrl,
    WallpaperAutoTheme = false,
    WallpaperPalettes = {},
    ActionKeybinds = {
        ["core:menu-toggle"] = "H"
    },
    HiddenTabs = {
        Main = false,
        Teleports = false,
        ESP = false,
        Performance = false,
        Addons = false,
        Activity = false
    },
    Keybinds = {
        ToggleNoclip = "",
        ToggleFly = "",
        ToggleESP = "",
        ToggleTracers = ""
    }
}

if type(_G.axaHubCleanup) == "function" then
    pcall(_G.axaHubCleanup, true)
end

local Config = table.clone(DEFAULT_CONFIG)
Config.HiddenTabs = table.clone(DEFAULT_CONFIG.HiddenTabs)
Config.Keybinds = table.clone(DEFAULT_CONFIG.Keybinds)
Config.ActionKeybinds = table.clone(DEFAULT_CONFIG.ActionKeybinds)
local SavedCoords = type(_G.PremSavedCoords) == "table" and _G.PremSavedCoords or {}
local SavedAddons = type(_G.PremActiveAddons) == "table" and _G.PremActiveAddons or {}
local SavedAddonTargets = {}
local SavedAddonOrder = {}
local AddonPersistentData = {}
local SavedAddonAutoStart = {}
_G.PremSavedCoords = SavedCoords
_G.PremActiveAddons = SavedAddons

local Connections = {}
local ActiveAddonObjects = {}
local ActiveTracers = {}
local VisualTargets = {}
local PlayerConnections = {}
local TracerRenderConnection = nil
local ActivityEntries = {}
local RefreshActivityLog = nil
local DisabledEffectOriginals = {}
local TextureOriginals = {}
local TerrainTextureOriginals = {}
local ActiveTextureMode = nil 
local SimpleTextureConnection = nil
local SimpleTextureToken = 0
local WireframeFolder = nil
local WireframeConnection = nil
local WireframeToken = 0
local WireframePartCount = 0
local EffectsConnection = nil
local LightingEffectsConnection = nil
local EffectsScanToken = 0
local KeybindButtons = {}
local CapturingBindName = nil
local SearchResults = {}
local FeatureToggles = {}
local RuntimeActions = {}
local setMenuVisible = nil
local SetupModal = nil
local SearchOverlay = nil
local NoclipOriginal = {}
local NoclipPartConnections = {}
local IsMenuVisible = true
local Tabs = {}
local TabButtons = {}
local IsDestroyed = false
local IsNoclipActive = false
local IsFlyActive = false
local IsAntiAfkActive = false
local IsEspActive = false
local AreTracersActive = false
local SelectedPlayerUserId = nil
local EspColorIndex = 1
local TracerColorIndex = 2
local CurrentEspColor = Color3.fromRGB(240, 243, 252)
local CurrentTracerColor = Color3.fromRGB(151, 120, 255)
local FlySpeed = 70
local WalkSpeedValue = 16
local JumpPowerValue = 50
local ActiveTabName = nil
local EditingAddonName = nil
local FlyVelocity = nil
local FlyGyro = nil
local FlyConnection = nil
local NoclipConnection = nil
local NoclipEnforceConnection = nil
local SetupCoordinate = nil
local ActiveSlider = nil
local CurrentPositionText = ""
local LastPosition = UDim2.new(0.5, -240, 0.5, -155)
local ToastQueue = {}
local showAddonError = nil
local KeybindLabels = {
    ToggleNoclip = "Noclip",
    ToggleFly = "Fly",
    ToggleESP = "ESP",
    ToggleTracers = "Tracers"
}

local CurrentLanguage = Config.Language == "ru" and "ru" or "en"
local LocalizationOriginals = setmetatable({}, {__mode = "k"})
local LocalizationBusy = false
local RussianText = {
    ["Addon manager"] = "АДДОНЫ",
    ["Keybind manager"] = "КЛАВИШИ",
    ["Toggle menu"] = "Открыть / закрыть меню",
    ["Appearance settings"] = "ВНЕШНИЙ ВИД",
    ["Activity log"] = "ЖУРНАЛ",
    ["LINES ON"] = "СТРОКИ ВКЛ",
    ["LINES OFF"] = "СТРОКИ ВЫКЛ",
    ["SEARCH"] = "ПОИСК",
    ['Search…'] = 'Поиск…',
    ["Addon name"] = "Имя аддона",
    ["Lua code"] = "Код Lua",
    ['PLAYER: NONE'] = 'ИГРОК: НЕТ',
    ['PLAYER: '] = 'ИГРОК: ',
    ['SAVE POINT'] = 'СОХРАНИТЬ',
    ['ESP: WHITE'] = 'ESP: БЕЛЫЙ',
    ['TRACERS: VIOLET'] = 'TRACERS: ФИОЛЕТОВЫЙ',
    ['ESP: '] = 'ESP: ',
    ['TRACERS: '] = 'TRACERS: ',
    ['RESTORE'] = 'ВОССТАНОВИТЬ',
    ['REFRESH'] = 'ОБНОВИТЬ',
    ['CLEAR'] = 'ОЧИСТИТЬ',
    ['COPY'] = 'КОПИРОВАТЬ',
    ['RESET'] = 'СБРОСИТЬ',
    ['No FX'] = 'БЕЗ ЭФФЕКТОВ',
    ['Glass'] = 'СТЕКЛО',
    ['Animations'] = 'АНИМАЦИИ',
    ['COPY     '] = 'КОПИРОВАТЬ     ',
    ["Lines on"] = "ЛИНИИ ВКЛ",
    ["Lines off"] = "ЛИНИИ ВЫКЛ",
    ["Noclip reattached to the new character"] = "Noclip подключён к новому персонажу",
    ["Tracers unavailable"] = "Tracers недоступны",
    ['Visual effects restored'] = 'ЭФФЕКТЫ ВОССТАНОВЛЕНЫ',
    ['Keybinds restored to defaults'] = 'КЛАВИШИ СБРОШЕНЫ',
    ["Language saved · "] = "Язык сохранён · ",
    ['Location settings saved'] = 'ТОЧКА ОБНОВЛЕНА',
    ["Enter a valid delay from 0 to 3600 seconds"] = "Введи задержку от 0 до 3600 секунд",
    ["Select a player"] = "Выбери игрока",
    ["Player not found"] = "Игрок не найден",
    ['Character is not ready'] = 'ПЕРСОНАЖ НЕ ГОТОВ',
    ["There are no saved locations"] = "Нет сохранённых точек",
    ["Addon source is empty"] = "Код аддона пуст",
    ["This executor does not support loadstring"] = "Исполнитель не поддерживает loadstring",
    ["A restricted addon environment is not available"] = "Ограниченное окружение аддона недоступно",
    ["Noclip enabled"] = "Noclip включён",
    ["Noclip disabled"] = "Noclip выключен",
    ["Fly enabled"] = "Fly включён",
    ["Fly disabled"] = "Fly выключен",
    ["Anti-AFK enabled"] = "Anti-AFK включён",
    ["Anti-AFK disabled"] = "Anti-AFK выключен",
    ["ESP enabled"] = "ESP включён",
    ["ESP disabled"] = "ESP выключен",
    ["Tracers enabled"] = "Tracers включены",
    ["Tracers disabled"] = "Tracers выключены",
    ["Addon saved"] = "Аддон сохранён",
    ["Addon removed"] = "Аддон удалён",
    ["Addon enabled"] = "Аддон включён",
    ["Addon stopped"] = "Аддон остановлен",
    ["Key assignment cancelled"] = "Назначение отменено",
    ["Press a key for "] = "Нажми клавишу для ",
    ["That key is already assigned to "] = "Эта клавиша уже назначена: ",
    ["Enter a name and Lua code"] = "Введи имя и код Lua",
    ["Invalid addon name"] = "Некорректное имя аддона",
    ["Code error: "] = "Ошибка кода: ",
    ["Addon compile failed: "] = "Ошибка компиляции аддона: ",
    ["Addon load failed: "] = "Ошибка запуска аддона: ",
    ["Addon init failed: "] = "Ошибка инициализации аддона: ",
    ["Clipboard read is unavailable"] = "Буфер обмена недоступен",
    ["Clipboard read failed"] = "Не удалось прочитать буфер обмена",
    ['Clipboard access failed'] = 'ОШИБКА БУФЕРА ОБМЕНА',
    ['No results'] = 'НЕТ РЕЗУЛЬТАТОВ',
    ["Interface transparency"] = "Прозрачность",
    ['Language'] = 'ЯЗЫК',
    ['English'] = 'ENGLISH',
    ['Russian'] = 'РУССКИЙ',
    ["Keybinds restored to default"] = "Клавиши сброшены",
    ["Keyboard shortcut saved: "] = "Клавиша сохранена: ",
    ["Editing "] = "Редактирование: ",
    [" enabled"] = " включён",
    [" stopped"] = " остановлен",
    ["CONTROL CENTER  /  DESKTOP"] = "ЦЕНТР УПРАВЛЕНИЯ  /  ПК",
    ["●  READY"] = "●  ГОТОВО",
    ["WORKSPACE"] = "РАЗДЕЛЫ",
    ["Main"] = "Главная",
    ["Teleports"] = "Телепорты",
    ["Performance"] = "Производительность",
    ["Addons"] = "Аддоны",
    ["Activity"] = "Журнал",
    ["Settings"] = "Настройки",
    ['Main dashboard'] = 'ГЛАВНАЯ',
    ["Movement controls, character options and useful tools"] = "Управление персонажем и быстрые инструменты",
    ["Adjust your character movement values"] = "Настрой параметры передвижения",
    ['Walk speed'] = 'СКОРОСТЬ ХОДЬБЫ',
    ['Jump power'] = 'СИЛА ПРЫЖКА',
    ['Fly speed'] = 'СКОРОСТЬ FLY',
    ["Noclip"] = "Прохождение сквозь стены",
    ["Fly"] = "Режим полёта",
    ["Anti-AFK"] = "Анти-AFK",
    ["Temporarily disables character part collisions"] = "Временно отключает столкновения частей персонажа",
    ["Current coordinates are refreshed automatically"] = "Координаты обновляются автоматически",
    ["Coordinates copied to clipboard"] = "Координаты скопированы",
    ["Teleport locations and manage player destinations"] = "Сохранённые точки и перемещение",
    ["Save locations and manage player destinations"] = "Сохраняй точки и управляй переходами",
    ['Visual controls'] = 'ВИЗУАЛЫ',
    ["Configure local player highlights and screen tracers"] = "Настрой подсветку игроков и линии",
    ["ESP"] = "Подсветка игроков",
    ["Tracers"] = "Линии до игроков",
    ["Highlights other characters through the world"] = "Подсвечивает персонажей сквозь объекты",
    ["Draws a line from the bottom of the screen to each player"] = "Рисует линию от нижней части экрана до игрока",
    ['Performance center'] = 'ПРОИЗВОДИТЕЛЬНОСТЬ',
    ["Reversible local visual cleanup without changing server state"] = "Обратимая локальная оптимизация без изменения сервера",
    ["These options only hide local visuals and can be restored instantly"] = "Эти функции скрывают эффекты только локально и могут быть отменены",
    ['Extension studio'] = 'АДДОНЫ',
    ["Create, validate, install and manage small AXAHUB extensions"] = "Создавай, проверяй и управляй расширениями AXAHUB",
    ["Extension name"] = "Название расширения",
    ["Paste or write your addon code here…"] = "Вставь или напиши код расширения…",
    ['Preferences'] = 'НАСТРОЙКИ',
    ["Customize the interface and manage workspace navigation"] = "Настрой интерфейс и навигацию",
    ["APPEARANCE"] = "ВНЕШНИЙ ВИД",
    ["Adds a subtle translucent effect to panels"] = "Добавляет лёгкую прозрачность панелям",
    ["Enable smooth transitions and button feedback"] = "Включает плавные переходы и анимации кнопок",
    ["NAVIGATION"] = "НАВИГАЦИЯ",
    ["Choose which workspace tabs appear in the sidebar"] = "Выбери вкладки, видимые в боковом меню",
    ["Click a key field, then press the key you want to assign"] = "Нажми на поле и выбери нужную клавишу",
    ["Toggle noclip"] = "Переключить прохождение сквозь стены",
    ["Toggle fly"] = "Переключить полёт",
    ["Toggle player highlights"] = "Переключить подсветку игроков",
    ["Toggle screen tracers"] = "Переключить линии до игроков",
    ["QUICK SEARCH"] = "БЫСТРЫЙ ПОИСК",
    ["Activity log"] = "Журнал событий",
    ["ERROR"] = "ОШИБКА",
    ["WARNING"] = "ВНИМАНИЕ",
    ["INFO"] = "ИНФО",
    ["EVENTS  "] = "СОБЫТИЯ  ",
    ["ISSUES  "] = "ПРОБЛЕМЫ  ",
    ["SUCCESS  "] = "УСПЕШНО  ",
    ["ALL"] = "ВСЕ",
    ["ISSUES"] = "ПРОБЛЕМЫ",
    ["SUCCESS"] = "УСПЕШНО",
    ["CLEAR HISTORY"] = "ОЧИСТИТЬ ЖУРНАЛ",
    ["EXPORT LOG"] = "ЭКСПОРТ ЖУРНАЛА",
    ["Search events, categories or event IDs..."] = "Поиск событий, категорий или ID...",
    ["XYZ  ·  "] = "XYZ  ·  ",
    ["ANGLE  ·  "] = "УГОЛ  ·  ",
    ["Recent actions, warnings and diagnostics"] = "Последние действия, предупреждения и ошибки",
    ["Clear activity log"] = "Очистить журнал",
    ["Copy activity log"] = "Скопировать журнал",
    ["Language saved"] = "Язык сохранён",
    ["Set an optional delay before teleporting"] = "Задай задержку перед перемещением",
    ["Seconds (0–3600)"] = "Секунды (0–3600)",
    ["ENABLE ALL SAVED ADDONS"] = "ВКЛЮЧИТЬ ВСЕ СОХРАНЁННЫЕ АДДОНЫ",
    ["DISABLE ALL ADDONS"] = "ВЫКЛЮЧИТЬ ВСЕ АДДОНЫ",
    ["＋   INSERT STARTER TEMPLATE"] = "＋   ВСТАВИТЬ СТАРТОВЫЙ ШАБЛОН",
    ["＋  INSERT STARTER TEMPLATE"] = "＋  ВСТАВИТЬ СТАРТОВЫЙ ШАБЛОН",
    ["＋  SAVE / UPDATE ADDON"] = "＋  СОХРАНИТЬ / ОБНОВИТЬ АДДОН",
    ["CHECK CODE"] = "ПРОВЕРИТЬ КОД",
    ["PRESS KEY"] = "НАЖМИ КЛАВИШУ",
    ["RUNNING"] = "РАБОТАЕТ",
    ["DISABLED"] = "ВЫКЛЮЧЕН",
    ["ENABLED"] = "ВКЛЮЧЁН",
    ["No saved locations yet"] = "Сохранённых точек пока нет",
    ["No addons saved yet"] = "Аддоны пока не сохранены",
    ["TELEPORT"] = "ПЕРЕМЕЩЕНИЕ",
    ["APPLY"] = "ПРИМЕНИТЬ",
    ["LOCATION SETTINGS"] = "НАСТРОЙКИ ТОЧКИ",
    ["SAVE"] = "СОХРАНИТЬ",
    ["CANCEL"] = "ОТМЕНА",
    ["EDIT"] = "ИЗМЕНИТЬ",
    ["Search saved addons…"] = "Поиск сохранённых аддонов…",
    ["Search features, tabs and tools…"] = "Поиск функций, вкладок и инструментов…",
    ["No matching features found"] = "Подходящих функций не найдено",
    ["CHARACTER STATUS"] = "СОСТОЯНИЕ ПЕРСОНАЖА",
    ["PLAYER DESTINATION"] = "ЦЕЛЬ ПЕРЕМЕЩЕНИЯ",
    ["SAVED LOCATIONS"] = "СОХРАНЁННЫЕ ТОЧКИ",
    ["PLAYER VISUALS"] = "ВИЗУАЛЬНЫЕ ЭФФЕКТЫ",
    ["WORLD CLEANUP"] = "ОЧИСТКА МИРА",
    ["PRESERVE BASE COLOURS · REMOVE TEXTURES"] = "СОХРАНИТЬ БАЗОВЫЕ ЦВЕТА · УБРАТЬ ТЕКСТУРЫ",
    ["SOFT WHITE WORLD · REMOVE ALL TEXTURES"] = "СВЕТЛЫЙ ОДНОТОННЫЙ МИР · УБРАТЬ ТЕКСТУРЫ",
    ["Show object bounds"] = "Показать границы объектов",
    ["World textures hidden; original base colours preserved"] = "Текстуры мира скрыты; исходные цвета объектов сохранены",
    ["World simplified to soft white"] = "Мир переведён в мягкий светлый цвет",
    ["World textures restored"] = "Текстуры мира восстановлены",
    ["ESP PERFORMANCE"] = "ПРОИЗВОДИТЕЛЬНОСТЬ ESP",
    ["RECENT EVENTS"] = "ПОСЛЕДНИЕ СОБЫТИЯ",
    ["ADDON EDITOR"] = "РЕДАКТОР АДДОНОВ",
    ["BUILT-IN ADDON API"] = "ВСТРОЕННЫЙ API АДДОНОВ",
    ["KEYBIND MANAGER"] = "ГОРЯЧИЕ КЛАВИШИ",
    ["LANGUAGE"] = "ЯЗЫК",
    ["KEYBINDS"] = "КЛАВИШИ",
    ["Floating restore icon"] = "Плавающая кнопка возврата",
    ["Teleport manager"] = "Телепорты",
    ["Activity center"] = "Журнал",
    ["Player destination"] = "Игрок",
    ["Saved locations"] = "Сохранённые точки",
    ["Location saved"] = "Точка сохранена",
    ["Location removed"] = "Точка удалена",
    ["PASTE"] = "ВСТАВИТЬ",
    ["UPDATE"] = "ОБНОВИТЬ",
    ["DELETE"] = "УДАЛИТЬ",
    ["RUN"] = "ЗАПУСТИТЬ",
    ["STOP"] = "ОСТАНОВИТЬ",
    ['LINES ON'] = 'СТРОКИ ВКЛ',
    ['LINES OFF'] = 'СТРОКИ ВЫКЛ',
    ['HIGHLIGHT ON'] = 'ПОДСВЕТКА ВКЛ',
    ['HIGHLIGHT OFF'] = 'ПОДСВЕТКА ВЫКЛ',
    ["Name"] = "Название",
    ["Delay"] = "Задержка",
    ["Search"] = "Поиск",
    ["ESP COLOR"] = "ЦВЕТ ESP",
    ["TRACER COLOR"] = "ЦВЕТ TRACERS",
    ["Restore all visuals"] = "Восстановить эффекты",
    ["Location name"] = "Название точки",
    ["Seconds"] = "Секунды",
    ['LOCATION'] = 'ТОЧКА',
    ['Delay (0–3600 s)'] = 'ЗАДЕРЖКА (0–3600 С)',
    ["WALLPAPER"] = "ОБОИ",
    ["Paste a direct HTTPS image link, then press Load"] = "Вставь HTTPS-ссылку на изображение и нажми ЗАГРУЗИТЬ",
    ["Paste an image URL, a Google Images link, or a webpage containing wallpapers, then press Load"] = "Вставь ссылку на изображение, Google Картинки или страницу с обоями и нажми ЗАГРУЗИТЬ",
    ["Image URL (PNG / JPG / WebP)"] = "Ссылка на изображение (PNG / JPG / WebP)",
    ["Image URL, Google link, or wallpaper page (HTTPS)"] = "Ссылка на фото, Google или страницу с обоями (HTTPS)",
    ["Image, Google link, or wallpaper page (HTTPS)"] = "Фото, ссылка Google или страница с обоями (HTTPS)",
    ["LOAD IMAGE"] = "ЗАГРУЗИТЬ ОБОИ",
    ["LOAD IMAGE / PAGE"] = "ЗАГРУЗИТЬ ОБОИ / СТРАНИЦУ",
    ["SHOW EXTERNAL WALLPAPER"] = "ПОКАЗЫВАТЬ ВНЕШНИЕ ОБОИ",
    ["AUTO MATCH THEME TO WALLPAPER"] = "АВТОПОДБОР ТЕМЫ ПОД ОБОИ",
    ["RESET ALL SAVED WALLPAPER THEMES"] = "СБРОСИТЬ ВСЕ СОХРАНЁННЫЕ ТЕМЫ ОБОЕВ",
    ["Glass / interface transparency"] = "Стекло / прозрачность интерфейса",
    ["MATCH COLORS TO WALLPAPER"] = "ПОДОГНАТЬ ЦВЕТА ПОД ОБОИ",
    ["Previous wallpaper"] = "Предыдущие обои",
    ["Next wallpaper"] = "Следующие обои",
    ["Gallery wallpapers"] = "Обои из галереи",
    ["AXAHUB"] = "AXAHUB",
    ["LOADING AXAHUB..."] = "ЗАГРУЗКА AXAHUB...",
    ["Palette analysis uploads this wallpaper to aisenseapi.com; the result link is kept for up to 24 hours."] = "Для анализа обои отправляются на aisenseapi.com; ссылка на результат хранится до 24 часов.",
    ["Wallpaper loaded"] = "Обои загружены",
    ["Wallpaper hidden"] = "Обои скрыты",
    ["Wallpaper shown"] = "Обои включены",
    ["Wallpaper palette applied and saved"] = "Цветовая схема применена и сохранена",
    ["Wallpaper palette service unavailable"] = "Сервис анализа палитры недоступен",
    ["Saved wallpaper theme restored"] = "Сохранённая тема обоев восстановлена",
    ["Standard violet theme restored"] = "Стандартная фиолетовая тема восстановлена",
    ["All saved wallpaper themes were cleared"] = "Все сохранённые темы обоев сброшены",
    ["Enter an HTTPS image link, Google image link, or webpage containing images"] = "Введи HTTPS-ссылку на изображение, Google Картинки или страницу с изображениями",
    ["The input contains more than one URL. Clear the field and paste a single link."] = "В поле несколько ссылок. Очисти поле и вставь только одну ссылку.",
}


RussianText["OPEN CODE EDITOR"] = "ОТКРЫТЬ РЕДАКТОР КОДА"
RussianText["CLOSE CODE EDITOR"] = "СВЕРНУТЬ РЕДАКТОР КОДА"
RussianText["BROWSE ONLINE LIBRARY"] = "ОТКРЫТЬ КАТАЛОГ МОДОВ"
RussianText["ADDON LIBRARY"] = "КАТАЛОГ МОДОВ"
RussianText["BACK"] = "НАЗАД"
RussianText["DOWNLOAD"] = "СКАЧАТЬ"
RussianText["UPDATE MOD"] = "ОБНОВИТЬ МОД"
RussianText["LOADING…"] = "ЗАГРУЗКА…"
RussianText["NO IMAGE"] = "НЕТ ФОТО"
RussianText["No description has been added yet."] = "Описание пока не добавлено."
RussianText["No games were found in the addon repository."] = "В каталоге пока нет игр."
RussianText["No addons were found in this game."] = "В этой игре пока нет модов."
RussianText["Could not load the repository catalog"] = "Не удалось загрузить каталог модов"
RussianText["The addon file could not be downloaded"] = "Не удалось скачать файл мода"
RussianText["Installed addon removed"] = "Установленный мод удалён"
RussianText["Addon installed locally. Use Run in the addon manager when ready."] = "Мод сохранён. Для запуска используй кнопку запуска в менеджере аддонов."

local PreservedFunctionNames = {
    Noclip = true,
    Fly = true,
    ["Anti-AFK"] = true,
    ESP = true,
    Tracers = true,
    ["Fly"] = true,
    ["Tracers"] = true,
    ["ESP"] = true
}

local function translateText(value)
    if type(value) ~= "string" or CurrentLanguage ~= "ru" or PreservedFunctionNames[value] then
        return value
    end
    if RussianText[value] then
        return RussianText[value]
    end
    local showName = string.match(value, "^Show (.+)$")
    if showName then
        return "Показать " .. (RussianText[showName] or showName)
    end
    local selectedName = string.match(value, "^SELECTED  ·  (.+)$")
    if selectedName then
        return "ВЫБРАН  ·  " .. selectedName
    end
    local activeAddonName = string.match(value, "^ACTIVE ADDON  /  (.+)$")
    if activeAddonName then
        return "АКТИВНЫЙ АДДОН  /  " .. activeAddonName
    end
    local colorName = string.match(value, "^COLOR  ·  (.+)$")
    if colorName then
        local colors = {WHITE = "БЕЛЫЙ", VIOLET = "ФИОЛЕТОВЫЙ", CYAN = "ГОЛУБОЙ", MINT = "МЯТНЫЙ", CORAL = "КОРАЛЛОВЫЙ", GOLD = "ЗОЛОТОЙ"}
        return "ЦВЕТ  ·  " .. (colors[colorName] or colorName)
    end
    if string.sub(value, 1, #"Interface language:") == "Interface language:" then
        return "Язык интерфейса: " .. (CurrentLanguage == "ru" and "Русский" or "English")
    end
    local savedLanguage = string.match(value, "^Language saved · (.+)$")
    if savedLanguage then
        return "Язык сохранён · " .. (savedLanguage == "Russian" and "Русский" or "Английский")
    end
    for source, translated in pairs(RussianText) do
        if #source > 0 and string.sub(value, 1, #source) == source then
            return translated .. string.sub(value, #source + 1)
        end
    end
    return value
end

local function applyLanguage(language)
    CurrentLanguage = language == "ru" and "ru" or "en"
    Config.Language = CurrentLanguage
    LocalizationBusy = true
    for object, originals in pairs(LocalizationOriginals) do
        if object and object.Parent then
            if originals.Text ~= nil then
                pcall(function()
                    object.Text = translateText(originals.Text)
                end)
            end
            if originals.PlaceholderText ~= nil then
                pcall(function()
                    object.PlaceholderText = translateText(originals.PlaceholderText)
                end)
            end
        end
    end
    LocalizationBusy = false
end

local function trackLocalizedObject(object)
    if not (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
        return
    end
    local originals = {
        Text = object.Text,
        PlaceholderText = object:IsA("TextBox") and object.PlaceholderText or nil
    }
    LocalizationOriginals[object] = originals
    object:GetPropertyChangedSignal("Text"):Connect(function()
        if LocalizationBusy then
            return
        end
        originals.Text = object.Text
        LocalizationBusy = true
        object.Text = translateText(originals.Text)
        LocalizationBusy = false
    end)
    if object:IsA("TextBox") then
        object:GetPropertyChangedSignal("PlaceholderText"):Connect(function()
            if LocalizationBusy then
                return
            end
            originals.PlaceholderText = object.PlaceholderText
            LocalizationBusy = true
            object.PlaceholderText = translateText(originals.PlaceholderText)
            LocalizationBusy = false
        end)
    end
    if CurrentLanguage == "ru" then
        LocalizationBusy = true
        object.Text = translateText(originals.Text)
        if originals.PlaceholderText ~= nil then
            object.PlaceholderText = translateText(originals.PlaceholderText)
        end
        LocalizationBusy = false
    end
end

local function trackConnection(connection)
    table.insert(Connections, connection)
    return connection
end

local function safeCall(callback, ...)
    local ok, result, extra = pcall(callback, ...)
    if not ok then
        warn("[axaHub] " .. tostring(result))
    end
    return ok, result, extra
end

local UiFontMap = {}
pcall(function()
    UiFontMap[Enum.Font.Gotham] = Enum.Font.BuilderSans
    UiFontMap[Enum.Font.GothamMedium] = Enum.Font.BuilderSansMedium
    UiFontMap[Enum.Font.GothamBold] = Enum.Font.BuilderSansBold
    UiFontMap[Enum.Font.GothamBlack] = Enum.Font.BuilderSansExtraBold
end)

local function create(className, parent, properties)
    local object = Instance.new(className)
    local skipLocalization = properties and properties.SkipLocalization == true
    for property, value in pairs(properties or {}) do
        if property ~= "SkipLocalization" then
            if property == "TextSize" and type(value) == "number" then

                value = math.clamp(value, 14, 48)
            elseif property == "Font" and UiFontMap[value] then
                value = UiFontMap[value]
            end
            object[property] = value
        end
    end
    if not Config.GlassEnabled and object:IsA("GuiObject")
        and object.BackgroundTransparency < 0.999
        and not (properties and properties.Name == "WallpaperShade") then
        object.BackgroundTransparency = 0
    end
    if not skipLocalization then
        trackLocalizedObject(object)
    end
    if object:IsA("TextLabel") or object:IsA("TextButton") then
        object.TextTruncate = Enum.TextTruncate.AtEnd
        object.AutoLocalize = false
    end
    pcall(function()
        object.ToolTip = ""
    end)
    object.Parent = parent
    return object
end

local function addCorner(object, radius)
    return create("UICorner", object, {

        CornerRadius = UDim.new(0, math.clamp(tonumber(radius) or 6, 0, 24))
    })
end

local function addStroke(object, color, transparency, thickness)
    return create("UIStroke", object, {
        Color = color or THEME.Border,
        Transparency = transparency == nil and 0.35 or transparency,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    })
end

local function addGradient(object, firstColor, secondColor, rotation)
    return create("UIGradient", object, {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, firstColor),
            ColorSequenceKeypoint.new(1, secondColor)
        }),
        Rotation = rotation or 0
    })
end

local function addPadding(object, left, right, top, bottom)
    return create("UIPadding", object, {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0)
    })
end

local function animate(object, duration, properties, style, direction)
    if not Config.AnimationsEnabled then
        for property, value in pairs(properties) do
            object[property] = value
        end
        return nil
    end
    local tween = TweenService:Create(object, TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    ), properties)
    tween:Play()
    return tween
end

local function readJson(path)
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        return nil
    end
    local ok, exists = pcall(isfile, path)
    if not ok or not exists then
        return nil
    end
    local success, result = pcall(function()
        return HttpService:JSONDecode(readfile(path))
    end)
    if success and type(result) == "table" then
        return result
    end
    return nil
end

local function writeJson(path, data)
    if type(writefile) ~= "function" then
        return false
    end
    local ok = pcall(function()
        writefile(path, HttpService:JSONEncode(data))
    end)
    return ok
end

Wallpaper.trimString = function(value)
    return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

Wallpaper.urlDecode = function(value)
    if type(value) ~= "string" then return "" end
    value = value:gsub("%+", " ")
    value = value:gsub("%%(%x%x)", function(hex)
        return string.char(tonumber(hex, 16))
    end)
    return value
end

Wallpaper.htmlDecode = function(value)
    if type(value) ~= "string" then return "" end
    value = value:gsub("&amp;", "&"):gsub("&quot;", '"'):gsub("&#39;", "'")
    value = value:gsub("&#x2[fF];", "/"):gsub("&#47;", "/")
    value = value:gsub("\\/", "/")
    return value
end

Wallpaper.getQueryParameters = function(url)
    local result = {}
    local query = string.match(url, "%?([^#]+)") or ""
    for pair in query:gmatch("[^&]+") do
        local key, value = pair:match("^([^=]*)=(.*)$")
        if key and value then
            key = string.lower(Wallpaper.urlDecode(key))
            value = Wallpaper.urlDecode(value)
            for _ = 1, 2 do
                local decoded = Wallpaper.urlDecode(value)
                if decoded == value then break end
                value = decoded
            end
            result[key] = value
        end
    end
    return result
end

Wallpaper.unwrapGoogleUrl = function(value)
    for _ = 1, 4 do
        local host = string.lower(string.match(value, "^https://([^/?#]+)") or "")
        if host ~= "google.com" and host ~= "www.google.com"
            and not host:match("^[%w%-]+%.google%.com$") then
            break
        end
        local path = string.lower(string.match(value, "^https://[^/]+(/[^?#]*)") or "/")
        if path ~= "/url" and path ~= "/imgres" then break end
        local query = Wallpaper.getQueryParameters(value)
        local target = query.imgurl or query.url or query.mediaurl or query.q
        if type(target) ~= "string" or target == "" or not target:match("^https?://") then break end
        value = Wallpaper.htmlDecode(target)
        if value:sub(1, 7) == "http://" then value = "https://" .. value:sub(8) end
    end
    return value
end

Wallpaper.normalizeUrl = function(value)
    if type(value) ~= "string" then return nil end
    value = Wallpaper.trimString(value)
    value = value:gsub("^<", ""):gsub(">$", "")
    value = value:gsub('^"', ""):gsub('"$', ""):gsub("^'", ""):gsub("'$", "")
    value = value:gsub("\\&", "&")
    if value == "" or #value > 4096 or value:find("[%c%s]") then return nil end
    if value:sub(1, 7) == "http://" then value = "https://" .. value:sub(8) end
    if value:sub(1, 8) ~= "https://" then return nil end

    value = Wallpaper.unwrapGoogleUrl(value)
    value = Wallpaper.htmlDecode(value)
    value = value:gsub("#.*$", "")

    if value == "" or #value > 4096 or value:find("[%c%s]") or value:sub(1, 8) ~= "https://"
        or value:find("https://", 9, true) or value:find("http://", 9, true) then
        return nil
    end

    local owner, repo, branch, path = string.match(value,
        "^https://github%.com/([^/]+)/([^/]+)/blob/([^/]+)/(.+)$")
    local downloadUrl = value
    if owner and repo and branch and path then
        local cleanPath = string.match(path, "^[^?#]+") or path
        downloadUrl = "https://raw.githubusercontent.com/" .. owner .. "/" .. repo .. "/" .. branch .. "/" .. cleanPath
        local query = string.match(path, "([?].*)$")
        if query then downloadUrl = downloadUrl .. query end
    end

    local urlPath = string.match(downloadUrl, "^https://[^/]+(/[^?#]*)") or ""
    local extension = string.lower(string.match(urlPath, "%.([%w]+)$") or "")
    return value, downloadUrl, extension
end

Wallpaper.isSupportedImagePath = function(path)
    if type(path) ~= "string" then return false end
    local cleanPath = string.match(path, "^[^?#]+") or path
    local extension = string.lower(string.match(cleanPath, "%.([%w]+)$") or "")
    return extension == "png" or extension == "jpg" or extension == "jpeg" or extension == "webp"
end

Wallpaper.isGalleryUrl = function(url)
    if type(url) ~= "string" or not Wallpaper.isSupportedImagePath(url) then return false end
    return string.sub(url, 1, #Wallpaper.CanonicalPrefix) == Wallpaper.CanonicalPrefix
        or string.sub(url, 1, #Wallpaper.RawPrefix) == Wallpaper.RawPrefix
end

Wallpaper.simpleHash = function(value)
    local hash = 5381
    for index = 1, #value do
        hash = (hash * 33 + string.byte(value, index)) % 2147483647
    end
    return string.format("%08x", hash)
end

Wallpaper.getHttpRequestFunctions = function()
    local candidates = {}
    local seen = {}
    local function add(label, callback)
        if type(callback) == "function" and not seen[callback] then
            seen[callback] = true
            table.insert(candidates, {Name = label, Callback = callback})
        end
    end

    if type(syn) == "table" then add("syn.request", syn.request) end
    if type(http_request) == "function" then add("http_request", http_request) end
    if type(request) == "function" then add("request", request) end
    if type(http) == "table" then add("http.request", http.request) end

    pcall(function()
        if type(getgenv) == "function" then
            local environment = getgenv()
            if type(environment) == "table" then
                add("getgenv().syn.request", type(environment.syn) == "table" and environment.syn.request or nil)
                add("getgenv().http_request", environment.http_request)
                add("getgenv().request", environment.request)
                add("getgenv().http.request", type(environment.http) == "table" and environment.http.request or nil)
            end
        end
    end)
    pcall(function()
        if type(getfenv) == "function" then
            local environment = getfenv(0)
            if type(environment) == "table" then
                add("getfenv().syn.request", type(environment.syn) == "table" and environment.syn.request or nil)
                add("getfenv().http_request", environment.http_request)
                add("getfenv().request", environment.request)
                add("getfenv().http.request", type(environment.http) == "table" and environment.http.request or nil)
            end
        end
    end)
    return candidates
end

Wallpaper.getHttpRequestFunction = function()
    local candidates = Wallpaper.getHttpRequestFunctions()
    return candidates[1] and candidates[1].Callback or nil
end

Wallpaper.performHttp = function(url, method, headers, body)
    method = string.upper(method or "GET")
    headers = headers or {}
    local errors = {}
    local function addError(message)
        message = tostring(message or "unknown error")
        if #message > 180 then message = string.sub(message, 1, 180) .. "..." end
        table.insert(errors, message)
    end
    local function unpackResponse(response, source)
        if type(response) == "string" then
            return response, nil, nil
        end
        if type(response) ~= "table" then
            return nil, source .. " returned an unsupported response type: " .. type(response)
        end
        local status = tonumber(response.StatusCode or response.Status or response.status_code or response.statusCode)
        local responseBody = response.Body or response.body or response.ResponseBody
        if status and (status < 200 or status >= 300) then
            return nil, source .. " returned HTTP " .. tostring(status) .. " " .. tostring(response.StatusMessage or response.status_message or "")
        end
        if response.Success == false and not status then
            return nil, source .. " failed: " .. tostring(response.StatusMessage or response.Error or response.error or "request rejected")
        end
        if type(responseBody) ~= "string" then
            return nil, source .. " returned no response body"
        end
        return responseBody, nil, status
    end

    local requestFunctions = Wallpaper.getHttpRequestFunctions()
    for _, candidate in ipairs(requestFunctions) do

        local variants = {
            {Url = url, Method = method, Headers = headers, Body = body},
            {url = url, method = method, headers = headers, body = body},
            {URL = url, Method = method, Headers = headers, Body = body}
        }
        for _, options in ipairs(variants) do
            local callOk, response = pcall(candidate.Callback, options)
            if callOk then
                local responseBody, responseError, status = unpackResponse(response, candidate.Name)
                if responseBody then return responseBody, nil, status end
                addError(responseError)
            else
                addError(candidate.Name .. ": " .. tostring(response))
            end
        end
    end

    if method == "GET" then
        local gameGetOk, gameBody = pcall(function() return game:HttpGet(url) end)
        if gameGetOk and type(gameBody) == "string" and #gameBody > 0 then
            return gameBody
        elseif not gameGetOk then
            addError("game:HttpGet: " .. tostring(gameBody))
        else
            addError("game:HttpGet returned an empty body")
        end

        local serviceGetOk, serviceBody = pcall(function()
            return HttpService:GetAsync(url, false)
        end)
        if serviceGetOk and type(serviceBody) == "string" and #serviceBody > 0 then
            return serviceBody
        elseif not serviceGetOk then
            addError("HttpService:GetAsync: " .. tostring(serviceBody))
        else
            addError("HttpService:GetAsync returned an empty body")
        end
    end

    if #errors == 0 then
        return nil, "No compatible HTTPS request function is available in this executor"
    end
    local detail = table.concat(errors, " | ")
    if #detail > 700 then detail = string.sub(detail, 1, 700) .. "..." end
    return nil, "HTTPS " .. method .. " failed: " .. detail
end

Wallpaper.getImageMime = function(bytes)
    if type(bytes) ~= "string" or #bytes < 16 then return nil end
    if string.sub(bytes, 1, 8) == "\137PNG\r\n\26\n" then return "image/png", "png" end
    if string.sub(bytes, 1, 3) == "\255\216\255" then return "image/jpeg", "jpg" end
    if string.sub(bytes, 1, 4) == "RIFF" and string.sub(bytes, 9, 12) == "WEBP" then
        return "image/webp", "webp"
    end
    return nil
end

Wallpaper.resolveRelativeUrl = function(baseUrl, candidate)
    if type(candidate) ~= "string" then return nil end
    candidate = Wallpaper.htmlDecode(candidate):gsub("^%s+", ""):gsub("%s+$", "")
    candidate = candidate:gsub("^[\"']", ""):gsub("[\"']$", "")
    if candidate == "" or candidate:match("^data:") or candidate:match("^blob:")
        or candidate:match("^javascript:") then return nil end
    candidate = candidate:gsub("\\&", "&")
    if candidate:sub(1, 2) == "//" then
        candidate = "https:" .. candidate
    elseif candidate:sub(1, 8) == "https://" then

    elseif candidate:sub(1, 7) == "http://" then
        candidate = "https://" .. candidate:sub(8)
    elseif candidate:sub(1, 1) == "/" then
        local origin = string.match(baseUrl, "^(https://[^/]+)")
        if not origin then return nil end
        candidate = origin .. candidate
    else
        local directory = string.match(baseUrl, "^(https://.*/)" )
        if not directory then return nil end
        candidate = directory .. candidate
    end
    return Wallpaper.normalizeUrl(candidate)
end

Wallpaper.getTagAttributes = function(tag)
    local attrs = {}
    for key, value in tag:gmatch('([%w_:%-]+)%s*=%s*"([^"]*)"') do
        attrs[string.lower(key)] = value
    end
    for key, value in tag:gmatch("([%w_:%-]+)%s*=%s*'([^']*)'") do
        attrs[string.lower(key)] = value
    end
    for key, value in tag:gmatch("([%w_:%-]+)%s*=%s*([^%s>]+)") do
        key = string.lower(key)
        if attrs[key] == nil then attrs[key] = value end
    end
    return attrs
end

Wallpaper.extractPageImageCandidates = function(html, pageUrl)
    local candidates = {}
    local seen = {}
    local function add(raw, score, width, height)
        if type(raw) ~= "string" then return end
        raw = Wallpaper.htmlDecode(raw)
        raw = raw:gsub("\\u0026", "&"):gsub("\\x26", "&")
        raw = raw:gsub("\\/", "/")
        local resolved = Wallpaper.resolveRelativeUrl(pageUrl, raw)
        if not resolved or seen[resolved] then return end
        seen[resolved] = true
        local w = tonumber(width) or 0
        local h = tonumber(height) or 0
        local dimensionBonus = math.min((w * h) / 1000000, 8)
        table.insert(candidates, {Url = resolved, Score = (score or 0) + dimensionBonus})
    end

    for tag in html:gmatch("<[^>]+>") do
        local lowerTag = string.lower(tag)
        if lowerTag:match("^<meta[%s>]" ) then
            local attrs = Wallpaper.getTagAttributes(tag)
            local key = string.lower(attrs.property or attrs.name or attrs.itemprop or "")
            if key == "og:image" or key == "og:image:url" or key == "twitter:image"
                or key == "twitter:image:src" or key == "image" then
                add(attrs.content, 120, attrs.width, attrs.height)
            end
        elseif lowerTag:match("^<link[%s>]" ) then
            local attrs = Wallpaper.getTagAttributes(tag)
            local rel = string.lower(attrs.rel or "")
            if rel:find("image_src", 1, true) or (rel:find("preload", 1, true)
                and string.lower(attrs.as or "") == "image") then
                add(attrs.href, 105, attrs.width, attrs.height)
            end
        elseif lowerTag:match("^<source[%s>]" ) then
            local attrs = Wallpaper.getTagAttributes(tag)
            local srcset = attrs.srcset
            if srcset then
                for entry in srcset:gmatch("[^,]+") do
                    local src = entry:match("^%s*(%S+)")
                    local descriptor = entry:match("[%s]+([%d%.]+)w") or entry:match("[%s]+([%d%.]+)x")
                    add(src, 92 + (tonumber(descriptor) or 0) / 1000, attrs.width, attrs.height)
                end
            end
        elseif lowerTag:match("^<img[%s>]" ) then
            local attrs = Wallpaper.getTagAttributes(tag)
            local source = attrs["data-original"] or attrs["data-lazy-src"]
                or attrs["data-src"] or attrs["data-original-src"] or attrs.src
            add(source, 85, attrs.width, attrs.height)
            local srcset = attrs["data-srcset"] or attrs.srcset
            if srcset then
                for entry in srcset:gmatch("[^,]+") do
                    local src = entry:match("^%s*(%S+)")
                    local descriptor = entry:match("[%s]+([%d%.]+)w") or entry:match("[%s]+([%d%.]+)x")
                    add(src, 88 + (tonumber(descriptor) or 0) / 1000, attrs.width, attrs.height)
                end
            end
        elseif lowerTag:match("^<a[%s>]" ) then
            local attrs = Wallpaper.getTagAttributes(tag)
            local href = attrs.href
            if href then
                local path = string.lower(string.match(href, "^[^?#]+") or href)
                if path:match("%.png$") or path:match("%.jpe?g$") or path:match("%.webp$") then
                    add(href, 100)
                end
            end
        end
    end

    for raw in html:gmatch("url%(%s*[\"']?(.-)[\"']?%s*%)") do
        add(raw, 45)
    end
    for encoded in html:gmatch("imgurl=([^&%\"']+)") do
        add(Wallpaper.urlDecode(encoded), 110)
    end
    for encoded in html:gmatch('[\"\']ou[%"\']%s*:%s*[\"\']([^\"\']+)[\"\']') do
        add(encoded, 115)
    end
    for encoded in html:gmatch('[\"\']imgurl[%"\']%s*:%s*[\"\']([^\"\']+)[\"\']') do
        add(encoded, 110)
    end
    for raw in html:gmatch('[\"\'](https?://[^\"\']+)[\"\']') do
        local lower = string.lower(raw)
        if lower:match("%.png[%?&]") or lower:match("%.jpe?g[%?&]") or lower:match("%.webp[%?&]")
            or lower:match("%.png$") or lower:match("%.jpe?g$") or lower:match("%.webp$") then
            add(raw, 75)
        end
    end

    table.sort(candidates, function(a, b) return a.Score > b.Score end)
    return candidates
end

Wallpaper.resolveImageBytes = function(url, depth, visited)
    depth = depth or 0
    visited = visited or {}
    local normalized, downloadUrl = Wallpaper.normalizeUrl(url)
    if not normalized or not downloadUrl then return nil, nil, nil, nil, "Invalid HTTPS image/page URL" end
    if visited[downloadUrl] then return nil, nil, nil, nil, "A redirect loop was detected while resolving the image" end
    visited[downloadUrl] = true

    local urlPath = string.lower(string.match(downloadUrl, "^https://[^/]+(/[^?#]*)") or "")
    local directExtension = string.match(urlPath, "%.([%w]+)$") or ""
    local isDirectImage = directExtension == "png" or directExtension == "jpg"
        or directExtension == "jpeg" or directExtension == "webp"
    local origin = string.match(downloadUrl, "^(https://[^/]+)")
    local headers = {
        ["Accept"] = "image/png,image/jpeg,image/webp,*/*;q=0.8",
        ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36",
        ["Cache-Control"] = "no-cache",
        ["Pragma"] = "no-cache"
    }
    if origin then headers["Referer"] = origin .. "/" end
    local bytes, requestError = Wallpaper.performHttp(downloadUrl, "GET", headers)
    if not bytes then return nil, nil, nil, nil, requestError or "The server did not return a response" end
    if #bytes > 10 * 1024 * 1024 then
        return nil, nil, nil, nil, "The downloaded response is larger than 10 MB"
    end

    local mime, extension = Wallpaper.getImageMime(bytes)
    if mime then return bytes, mime, extension, downloadUrl end

    if isDirectImage then
        return nil, nil, nil, nil, "The direct image URL did not return PNG/JPG/WebP bytes. The host may have blocked the request or returned an error page; no substitute image was selected."
    end

    local sample = string.lower(string.sub(bytes, 1, 4000))
    local isHtml = sample:find("<html", 1, true) or sample:find("<!doctype html", 1, true)
        or sample:find("<meta", 1, true) or sample:find("<img", 1, true)
    if not isHtml then
        return nil, nil, nil, nil, "The URL returned a file, but it is not a supported PNG, JPG or WebP image or an HTML page containing images"
    end
    if depth >= 2 then
        return nil, nil, nil, nil, "The image page links to another page instead of a direct image"
    end
    if #bytes > 4 * 1024 * 1024 then
        return nil, nil, nil, nil, "The image page is larger than 4 MB and cannot be safely parsed"
    end

    local candidates = Wallpaper.extractPageImageCandidates(bytes, normalized)
    if #candidates == 0 then
        return nil, nil, nil, nil, "The page contains no recognizable image links"
    end
    local errors = {}
    local attempts = math.min(#candidates, 12)
    for index = 1, attempts do
        local candidate = candidates[index]
        local imageBytes, imageMime, imageExtension, finalUrl, candidateError =
            Wallpaper.resolveImageBytes(candidate.Url, depth + 1, visited)
        if imageBytes then
            return imageBytes, imageMime, imageExtension, finalUrl
        end
        if candidateError and #errors < 3 then table.insert(errors, candidateError) end
    end
    return nil, nil, nil, nil, "Could not extract an image from this page. " .. table.concat(errors, " | ")
end

Wallpaper.loadLocalAsset = function(path)
    local loaders = {}
    if type(getcustomasset) == "function" then table.insert(loaders, getcustomasset) end
    if type(getsynasset) == "function" and getsynasset ~= getcustomasset then table.insert(loaders, getsynasset) end
    local lastError = "No supported local asset loader is available"
    for _, loader in ipairs(loaders) do
        local ok, assetUri = pcall(loader, path)
        if ok and type(assetUri) == "string" and assetUri ~= "" then
            return assetUri
        end
        lastError = tostring(assetUri or "asset loader failed")
    end
    return nil, lastError
end

Wallpaper.getAsset = function(url, forceReload)
    local normalized, _, requestedExtension = Wallpaper.normalizeUrl(url)
    if not normalized then return nil, nil, nil, nil, "Enter an HTTPS image link, Google image link, or webpage containing images" end

    local cacheBase = "axahub_wallpaper_v3_" .. Wallpaper.simpleHash(normalized)
    local cacheName = cacheBase .. "." .. ((requestedExtension ~= "" and requestedExtension) or "img")
    local hasAssetLoader = type(getcustomasset) == "function" or type(getsynasset) == "function"

    if not forceReload and type(isfile) == "function" and hasAssetLoader then
        local extensions = {requestedExtension, "png", "jpg", "jpeg", "webp"}
        local checked = {}
        for _, extension in ipairs(extensions) do
            if type(extension) == "string" and extension ~= "" and not checked[extension] then
                checked[extension] = true
                local candidatePath = cacheBase .. "." .. extension
                local existsOk, exists = pcall(isfile, candidatePath)
                if existsOk and exists then
                    local cachedBytes
                    if type(readfile) == "function" then
                        local readOk, result = pcall(readfile, candidatePath)
                        if readOk and type(result) == "string" then cachedBytes = result end
                    end
                    local mime = cachedBytes and Wallpaper.getImageMime(cachedBytes) or nil
                    if (not cachedBytes or mime) then
                        local assetUri = Wallpaper.loadLocalAsset(candidatePath)
                        if assetUri then
                            return assetUri, cachedBytes, mime, candidatePath
                        end
                    end
                end
            end
        end
    end

    local bytes, mime, actualExtension, resolvedImageUrl, requestError =
        Wallpaper.resolveImageBytes(normalized, 0, {})
    if not bytes then return nil, nil, nil, nil, requestError or "Could not download an image" end
    if type(writefile) ~= "function" then
        return nil, nil, nil, nil, "This executor cannot cache downloaded image files (writefile is unavailable)"
    end
    if not hasAssetLoader then
        return nil, nil, nil, nil, "This executor cannot display downloaded images (getcustomasset/getsynasset is unavailable)"
    end

    cacheName = cacheBase .. "." .. actualExtension
    local writeOk, writeError = pcall(writefile, cacheName, bytes)
    if not writeOk then return nil, nil, nil, nil, "Could not save the image to the local cache: " .. tostring(writeError) end
    local assetUri, assetError = Wallpaper.loadLocalAsset(cacheName)
    if not assetUri then
        return nil, nil, nil, nil, "The image was downloaded, but the executor could not load its local asset: " .. tostring(assetError)
    end
    return assetUri, bytes, mime, cacheName, nil, resolvedImageUrl
end

Wallpaper.readRgbEntry = function(entry)
    if type(entry) ~= "table" then return nil end
    local r = tonumber(entry.r or entry.R or entry[1])
    local g = tonumber(entry.g or entry.G or entry[2])
    local b = tonumber(entry.b or entry.B or entry[3])
    if not r or not g or not b then return nil end
    return Color3.fromRGB(math.clamp(math.floor(r + 0.5), 0, 255),
        math.clamp(math.floor(g + 0.5), 0, 255), math.clamp(math.floor(b + 0.5), 0, 255))
end

Wallpaper.colorFromHex = function(value)
    if type(value) ~= "string" then return nil end
    local hex = string.gsub(value, "#", "")
    if #hex ~= 6 or not string.match(hex, "^%x%x%x%x%x%x$") then return nil end
    local r = tonumber(string.sub(hex, 1, 2), 16)
    local g = tonumber(string.sub(hex, 3, 4), 16)
    local b = tonumber(string.sub(hex, 5, 6), 16)
    return Color3.fromRGB(r, g, b)
end

Wallpaper.buildTheme = function(accent, backgroundColor)
    local source = typeof(backgroundColor) == "Color3" and backgroundColor or accent
    local hue, saturation, value = source:ToHSV()
    local luminance = 0.2126 * source.R + 0.7152 * source.G + 0.0722 * source.B
    local neutral = saturation < 0.18
    if neutral and luminance >= 0.60 then
        Wallpaper.PaletteMode = "LIGHT_NEUTRAL"
        return {
            Background = Color3.fromRGB(249, 250, 252),
            Surface = Color3.fromRGB(255, 255, 255),
            SurfaceAlt = Color3.fromRGB(241, 243, 246),
            SurfaceHover = Color3.fromRGB(228, 231, 236),
            Border = Color3.fromRGB(198, 202, 209),
            Text = Color3.fromRGB(16, 18, 22),
            Muted = Color3.fromRGB(72, 77, 86),
            Accent = Color3.fromRGB(80, 85, 95),
            AccentLight = Color3.fromRGB(112, 117, 128),
            Success = Color3.fromRGB(67, 103, 82),
            Danger = Color3.fromRGB(132, 67, 72),
            Warning = Color3.fromRGB(117, 93, 53)
        }
    end
    if neutral and luminance <= 0.27 then
        Wallpaper.PaletteMode = "DARK_NEUTRAL"
        return {
            Background = Color3.fromRGB(15, 17, 21),
            Surface = Color3.fromRGB(23, 25, 30),
            SurfaceAlt = Color3.fromRGB(32, 35, 41),
            SurfaceHover = Color3.fromRGB(46, 50, 58),
            Border = Color3.fromRGB(76, 82, 92),
            Text = Color3.fromRGB(246, 247, 250),
            Muted = Color3.fromRGB(178, 183, 192),
            Accent = Color3.fromRGB(159, 165, 175),
            AccentLight = Color3.fromRGB(199, 203, 211),
            Success = Color3.fromRGB(116, 168, 143),
            Danger = Color3.fromRGB(210, 125, 132),
            Warning = Color3.fromRGB(202, 171, 111)
        }
    end
    local paletteAccent = accent
    if typeof(paletteAccent) ~= "Color3" then paletteAccent = source end
    local accentHue, accentSaturation = paletteAccent:ToHSV()
    if accentSaturation < 0.16 then accentHue = hue end
    local isGreen = accentHue >= 0.19 and accentHue <= 0.46
    local accentS = isGreen and math.clamp(accentSaturation * 0.30, 0.16, 0.26) or math.clamp(accentSaturation * 0.62, 0.22, 0.52)
    Wallpaper.PaletteSaturationLimit = isGreen and 0.24 or 0.38
    local surfaceS = math.min(accentS * 0.22, 0.10)
    local function tone(s, v)
        return Color3.fromHSV(accentHue, s, v)
    end
    Wallpaper.PaletteMode = "DARK_COLOR"
    return {
        Background = tone(surfaceS, 0.065),
        Surface = tone(surfaceS, 0.105),
        SurfaceAlt = tone(surfaceS, 0.155),
        SurfaceHover = tone(surfaceS, 0.235),
        Border = tone(surfaceS, 0.36),
        Text = Color3.fromRGB(248, 249, 252),
        Muted = Color3.fromRGB(184, 190, 204),
        Accent = tone(accentS, isGreen and 0.78 or 0.88),
        AccentLight = tone(math.min(accentS * 0.58, isGreen and 0.22 or 0.34), 0.96),
        Success = Color3.fromRGB(75, 176, 132),
        Danger = Color3.fromRGB(220, 93, 112),
        Warning = Color3.fromRGB(218, 176, 94)
    }
end

Wallpaper.applyPaletteToTheme = function(accent, backgroundColor)
    if typeof(accent) ~= "Color3" then return false end
    local palette = Wallpaper.buildTheme(accent, backgroundColor)
    for key, value in pairs(palette) do
        THEME[key] = value
    end
    Config.Theme = "Wallpaper"
    return true
end

local function isValidKeyCodeName(keyName)
    if type(keyName) ~= "string" or keyName == "" then
        return false
    end
    local ok, keyCode = pcall(function()
        return Enum.KeyCode[keyName]
    end)
    return ok and keyCode ~= nil
end

local function loadConfig()
    local loaded = readJson(CONFIG_FILE)
    if not loaded then
        return
    end
    for key, value in pairs(loaded) do
        if key == "HiddenTabs" and type(value) == "table" then
            for tabName, hidden in pairs(value) do
                if Config.HiddenTabs[tabName] ~= nil and type(hidden) == "boolean" then
                    Config.HiddenTabs[tabName] = hidden
                end
            end
        elseif key == "Keybinds" and type(value) == "table" then
            for action, keyName in pairs(value) do
                if type(action) == "string" and type(keyName) == "string" and (keyName == "" or isValidKeyCodeName(keyName)) then
                    Config.Keybinds[action] = keyName
                end
            end
        elseif key == "ActionKeybinds" and type(value) == "table" then
            for actionId, keyName in pairs(value) do
                if type(actionId) == "string" and type(keyName) == "string" and (keyName == "" or isValidKeyCodeName(keyName)) then
                    Config.ActionKeybinds[actionId] = keyName
                end
            end
        elseif DEFAULT_CONFIG[key] ~= nil and key ~= "HiddenTabs" and key ~= "Keybinds" and key ~= "ActionKeybinds" and type(value) == type(DEFAULT_CONFIG[key]) then
            Config[key] = value
        end
    end
end

local function saveConfig()
    local saved = writeJson(CONFIG_FILE, Config)
    if not saved then
        RuntimeActions.StorageWriteFailed = true
        if RuntimeActions.Notify and not RuntimeActions.StorageWarningShown then
            RuntimeActions.StorageWarningShown = true
            RuntimeActions.Notify("Local settings could not be saved. Check executor writefile permissions/support.", "warning")
        end
    end
    return saved
end

local function loadData()
    local loaded = readJson(DATA_FILE) or readJson("PremiumMenu_SaveData.json")
    if not loaded then
        return
    end
    if type(loaded.addonData) == "table" then
        AddonPersistentData = loaded.addonData
    end
    if type(loaded.addonAutoStart) == "table" then
        SavedAddonAutoStart = loaded.addonAutoStart
    end
    if type(loaded.coords) == "table" then
        SavedCoords = {}
        for _, coordinate in ipairs(loaded.coords) do
            if type(coordinate) == "table" then
                local savedCFrame
                if type(coordinate.cframe) == "table" and #coordinate.cframe >= 12 then
                    local components = {}
                    for index = 1, 12 do
                        components[index] = tonumber(coordinate.cframe[index])
                    end
                    local complete = true
                    for index = 1, 12 do
                        if type(components[index]) ~= "number" then
                            complete = false
                            break
                        end
                    end
                    if complete then
                        local ok, result = pcall(function()
                            return CFrame.new(table.unpack(components))
                        end)
                        if ok then
                            savedCFrame = result
                        end
                    end
                end
                if not savedCFrame and type(coordinate.x) == "number" and type(coordinate.y) == "number" and type(coordinate.z) == "number" then
                    savedCFrame = CFrame.new(coordinate.x, coordinate.y, coordinate.z)
                end
                if savedCFrame then
                    table.insert(SavedCoords, {
                        name = tostring(coordinate.name or "Saved point"),
                        cframe = savedCFrame,
                        delay = math.clamp(tonumber(coordinate.delay) or 0, 0, 3600)
                    })
                end
            end
        end
    end
    if type(loaded.addons) == "table" then
        SavedAddons = {}
        for name, code in pairs(loaded.addons) do
            if type(name) == "string" and type(code) == "string" then
                SavedAddons[name] = code
            end
        end
    end
    if type(loaded.addonTargets) == "table" then
        SavedAddonTargets = {}
        for name, target in pairs(loaded.addonTargets) do
            if type(name) == "string" and type(target) == "string" then
                SavedAddonTargets[name] = target
            end
        end
    end
    if type(loaded.addonOrder) == "table" then
        SavedAddonOrder = {}
        for _, name in ipairs(loaded.addonOrder) do
            if type(name) == "string" and type(SavedAddons[name]) == "string" and not table.find(SavedAddonOrder, name) then
                table.insert(SavedAddonOrder, name)
            end
        end
    end
    for name in pairs(SavedAddons) do
        if not table.find(SavedAddonOrder, name) then
            table.insert(SavedAddonOrder, name)
        end
    end
    _G.PremSavedCoords = SavedCoords
    _G.PremActiveAddons = SavedAddons
end

local function saveData()
    local data = {
        coords = {},
        addons = {},
        addonTargets = {},
        addonOrder = {},
        addonData = AddonPersistentData,
        addonAutoStart = SavedAddonAutoStart
    }
    for _, coordinate in ipairs(SavedCoords) do
        local position = coordinate.cframe.Position
        table.insert(data.coords, {
            name = coordinate.name,
            cframe = {coordinate.cframe:GetComponents()},
            x = position.X,
            y = position.Y,
            z = position.Z,
            delay = coordinate.delay or 0
        })
    end
    for name, code in pairs(SavedAddons) do
        data.addons[name] = code
    end
    for name, target in pairs(SavedAddonTargets) do
        data.addonTargets[name] = target
    end
    for _, name in ipairs(SavedAddonOrder) do
        if SavedAddons[name] then
            table.insert(data.addonOrder, name)
        end
    end
    local saved = writeJson(DATA_FILE, data)
    if not saved then
        RuntimeActions.StorageWriteFailed = true
        if RuntimeActions.Notify and not RuntimeActions.StorageWarningShown then
            RuntimeActions.StorageWarningShown = true
            RuntimeActions.Notify("Local data could not be saved. Check executor writefile permissions/support.", "warning")
        end
    end
    return saved
end

loadConfig()
loadData()
-- TCK BUNDLED ADDON / 1.0
do
    local id = "TCK Van GLB"
    if not SavedAddons[id] then
        SavedAddons[id] = [====[
-- AXAHUB / TCK Van GLB 1.0
-- Точная карта вершин для TCK_Models.glb, Git blob 3837551058b5898614f194c9416fe342002f2112.
-- Из модели читаются габариты, позиции, повороты, цвета и центры колёс.
-- Для этой версии в AXAHUB нужен api.Assets:LoadTCKModel().
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local rgb, material = Color3.fromRGB, Enum.Material
local smooth,metal,neon=material.SmoothPlastic,material.Metal,material.Neon
local pi,clamp,abs=math.pi,math.clamp,math.abs
local ZERO,UP=V(0,0,0),V(0,1,0)
local black,ink,bulb=rgb(12,15,20),rgb(241,244,249),rgb(255,246,218)
local chrome,red=rgb(199,211,217),rgb(163,24,30)
local function make(class,parent,props)
    local obj=Instance.new(class)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end

-- node, primitive (1-based), shape, vertex indices in POSITION (0-based), part name.
-- B = box, W = wedge, C = cylinder. No baked coordinates in this table.
local map=[==[
1 1 B 1 14 4 11 Frame
1 2 B 2 12 5 11 Pan
1 3 C 0 49 25 -1 Axle
1 1 C 25 96 61 -1 Wheel well
1 1 C 169 240 205 -1 Wheel well
1 3 C 97 145 120 -1 Axle
1 1 C 313 384 348 -1 Wheel well
1 1 C 456 529 493 -1 Wheel well
1 4 B 1 12 5 10 Skirt
1 2 B 24 37 29 33 Rocker
1 5 B 2 13 5 10 Rub strip
1 1 B 601 614 603 611 Lower lip
1 4 B 25 37 27 35 Skirt
1 2 B 48 61 51 59 Rocker
1 5 B 26 38 27 35 Rub strip
1 1 B 626 636 627 634 Lower lip
1 4 B 50 61 141 57 Skirt
1 2 B 73 86 77 82 Rocker
1 5 B 49 62 53 57 Rub strip
1 1 B 649 660 651 659 Lower lip
1 4 W 8 20 75 74 Arch shoulder
1 5 B 74 85 75 83 Fender lip
1 5 B 98 108 100 105 Fender lip
1 5 B 121 132 123 130 Fender lip
1 5 B 144 156 147 153 Fender lip
1 5 B 168 182 172 179 Fender lip
1 1 B 674 684 677 681 Splash guard
1 4 W 41 27 94 91 Arch shoulder
1 5 B 193 205 196 201 Fender lip
1 5 B 216 230 220 227 Fender lip
1 5 B 241 253 244 251 Fender lip
1 5 B 266 277 269 275 Fender lip
1 5 B 290 300 293 298 Fender lip
1 1 B 696 710 700 706 Splash guard
1 4 W 30 125 111 110 Arch shoulder
1 5 B 314 326 317 321 Fender lip
1 5 B 336 348 341 347 Fender lip
1 5 B 361 372 363 370 Fender lip
1 5 B 386 396 389 393 Fender lip
1 5 B 410 420 412 417 Fender lip
1 1 B 722 733 725 731 Splash guard
1 4 W 132 141 131 126 Arch shoulder
1 5 B 434 445 437 442 Fender lip
1 5 B 456 468 460 466 Fender lip
1 5 B 482 492 484 490 Fender lip
1 5 B 504 517 509 514 Fender lip
1 5 B 529 540 533 539 Fender lip
1 1 B 746 758 747 753 Splash guard
1 4 B 145 157 149 153 Cargo
1 4 B 168 182 173 179 Nose
1 4 B 192 206 197 201 Cab
1 4 W 223 231 221 173 Bonnet
1 4 W 241 249 237 234 Pillars
1 2 B 97 110 101 106 Roof gutter
1 6 B 2 13 5 11 Roof return
1 4 B 253 266 257 261 Roof
1 4 W 283 292 280 277 Roof bevel
1 2 B 122 133 125 129 Drain
1 6 B 25 36 28 35 Pressed rib
1 6 B 49 61 51 57 Pressed rib
1 6 B 72 84 75 82 Pressed rib
1 4 W 300 309 297 294 Roof bevel
1 2 B 146 157 148 153 Drain
1 6 B 98 108 99 105 Pressed rib
1 6 B 120 134 125 130 Pressed rib
1 6 B 144 156 148 155 Pressed rib
1 4 W 320 329 316 312 Roof cap
1 4 W 337 347 333 331 Roof cap
1 1 B 770 782 771 779 Front seal
1 7 B 1 12 5 11 Windscreen
1 8 B 2 14 5 9 Sun strip
1 5 B 553 565 556 563 Scuttle
1 4 B 348 362 351 357 Hood skin
1 6 B 170 180 171 177 Hood center
1 6 B 194 205 195 201 A pillar
1 2 B 168 181 171 178 Bonnet crease
1 1 B 794 804 795 802 Wiper
1 1 B 816 830 821 826 Wiper arm
1 1 B 840 853 844 849 Side rubber
1 1 W 872 880 868 866 Quarter rubber
1 7 B 24 36 27 35 Side glass
1 7 W 24 36 27 48 Quarter glass
1 9 B 1 13 5 9 Window trim
1 8 B 24 36 28 33 Division bar
1 10 B 1 12 5 9 Beltline
1 2 B 193 204 197 203 B pillar
1 1 B 882 895 885 893 Shut line
1 1 B 906 918 910 915 Door handle
1 10 B 26 36 28 33 Grip
1 1 B 932 944 933 939 Arm
1 2 B 217 228 220 227 Mirror case
1 2 B 240 252 244 249 Cap
1 5 B 577 588 581 587 Mirror tip
1 5 B 602 612 604 610 Mirror cap
1 11 B 1 14 3 11 Mirror
1 12 B 0 12 5 11 Convex
1 13 B 1 14 4 9 Repeater
1 1 B 954 966 959 965 Slider
1 2 B 266 277 269 273 Track
1 2 B 288 300 291 297 Recess
1 2 B 312 325 317 323 Rear seam
1 13 B 26 36 27 35 Side marker
1 13 B 48 62 51 58 Side marker
1 2 B 338 350 340 346 Lower channel
1 5 B 626 636 629 635 Step trim
1 1 B 980 990 983 989 Cab vent
1 10 B 48 61 51 58 Louvre
1 10 B 73 85 75 82 Louvre
1 10 B 97 109 101 105 Louvre
1 14 B 1 14 5 10 Letter
1 14 B 26 36 28 33 Letter
1 14 B 48 62 53 59 Letter
1 14 B 72 85 75 83 Letter
1 14 B 98 108 100 107 Letter
1 14 B 122 132 123 130 Letter
1 14 B 144 156 147 155 Letter
1 14 B 170 181 173 177 Letter
1 14 B 194 206 196 201 Letter
1 6 B 216 229 220 225 A pillar
1 2 B 361 374 365 371 Bonnet crease
1 1 B 1002 1015 1007 1012 Wiper
1 1 B 1028 1039 1031 1037 Wiper arm
1 1 B 1050 1064 1055 1061 Side rubber
1 1 W 1082 1089 1079 1075 Quarter rubber
1 7 B 66 80 71 77 Side glass
1 7 W 66 80 71 90 Quarter glass
1 9 B 24 38 28 33 Window trim
1 8 B 50 60 51 57 Division bar
1 10 B 121 134 125 129 Beltline
1 2 B 385 397 387 393 B pillar
1 1 B 1093 1106 1096 1101 Shut line
1 1 B 1118 1128 1121 1125 Door handle
1 10 B 146 156 149 155 Grip
1 1 B 1140 1153 1144 1149 Arm
1 2 B 408 420 411 418 Mirror case
1 2 B 433 444 437 443 Cap
1 5 B 650 661 653 658 Mirror tip
1 5 B 672 685 675 682 Mirror cap
1 11 B 25 36 28 33 Mirror
1 12 B 24 38 29 35 Convex
1 13 B 72 84 76 82 Repeater
1 1 B 1166 1178 1167 1174 Slider
1 2 B 458 468 460 465 Track
1 2 B 482 494 485 491 Recess
1 2 B 506 516 508 513 Rear seam
1 13 B 96 108 100 107 Side marker
1 13 B 120 134 123 130 Side marker
1 2 B 529 542 531 538 Lower channel
1 5 B 697 708 699 705 Step trim
1 1 B 1188 1200 1192 1197 Cab vent
1 10 B 169 181 172 178 Louvre
1 10 B 194 206 197 203 Louvre
1 10 B 216 228 219 227 Louvre
1 14 B 218 230 221 226 Letter
1 14 B 241 254 243 249 Letter
1 14 B 264 276 267 274 Letter
1 14 B 288 301 292 297 Letter
1 14 B 314 326 315 322 Letter
1 14 B 336 348 341 345 Letter
1 14 B 360 374 364 369 Letter
1 14 B 386 397 389 395 Letter
1 14 B 409 420 411 417 Letter
1 4 B 374 384 377 381 Front panel
1 1 B 1212 1225 1215 1222 Upper grille
1 12 B 50 61 51 59 Grille slat
1 12 B 72 84 75 83 Grille slat
1 12 B 98 110 99 106 Grille slat
1 12 B 120 133 124 130 Grille slat
1 15 B 1 12 5 11 Grille header
1 15 B 26 38 27 33 Badge trim
1 16 B 1 14 5 11 Badge
1 14 B 433 445 437 441 Badge mark
1 14 B 456 469 460 465 Badge mark
1 14 B 482 494 485 490 Badge mark
1 5 B 722 734 725 730 Front bumper
1 17 B 1 14 5 11 Impact strip
1 1 B 1238 1250 1239 1246 Intake
1 1 B 1260 1272 1264 1269 Front splitter
1 5 B 746 756 749 753 Intake fin
1 5 B 768 781 771 778 Intake fin
1 5 B 794 804 797 802 Intake fin
1 1 B 1284 1298 1289 1294 Light frame
1 12 B 144 156 149 153 Reflector
1 9 B 49 60 51 59 Upper lens
1 18 B 2 14 5 9 Running light
1 18 B 24 38 27 34 Projector
1 13 B 145 158 147 154 Indicator
1 10 B 242 254 245 250 Wrap
1 13 B 169 180 171 179 Wrap indicator
1 5 B 818 829 820 825 Bumper end
1 5 W 847 855 843 840 Front corner
1 1 B 1310 1320 1311 1317 Fog socket
1 18 C 49 96 73 -1 Fog light
1 1 B 1333 1346 1337 1343 Light frame
1 12 B 169 180 171 178 Reflector
1 9 B 74 85 77 82 Upper lens
1 18 B 145 158 147 154 Running light
1 18 B 170 180 173 177 Projector
1 13 B 192 204 197 203 Indicator
1 10 B 264 278 269 274 Wrap
1 13 B 216 228 219 226 Wrap indicator
1 5 B 858 872 861 867 Bumper end
1 5 W 888 897 885 884 Front corner
1 1 B 1356 1368 1361 1367 Fog socket
1 18 C 193 240 217 -1 Fog light
1 1 B 1381 1392 1383 1391 Plate frame
1 14 B 505 516 507 515 AX 0681
1 19 B 0 13 3 11 Band
1 20 B 0 13 3 11 Band
1 2 B 553 565 557 563 Rear sill
1 5 B 900 912 905 909 Rear bumper
1 5 B 926 938 929 935 Rear bumper return
1 5 W 955 965 953 949 Rear corner
1 5 B 966 978 971 977 Rear bumper return
1 5 W 997 1005 995 991 Rear corner
1 1 B 1589 1602 1593 1597 Step
1 10 B 290 300 293 297 Tread
1 10 B 312 326 317 322 Tread
1 10 B 336 350 340 345 Tread
1 10 B 361 372 365 369 Tread
1 10 B 384 398 389 394 Tread
1 10 B 409 420 412 417 Tread
1 10 B 432 446 435 442 Tread
1 10 B 457 469 460 467 Tread
1 10 B 480 492 485 489 Tread
1 1 B 1613 1625 1616 1622 Seam
1 4 B 397 408 399 406 Rear door
1 2 B 577 590 581 587 Pressed panel
1 4 B 422 434 423 429 Door inset
1 6 B 240 252 245 251 Door lip
1 2 B 602 612 605 611 Rear crease
1 5 B 1010 1020 1013 1017 Hinge
1 12 B 194 204 196 203 Pin
1 5 B 1032 1044 1035 1042 Hinge
1 12 B 218 230 220 226 Pin
1 1 B 1637 1648 1639 1647 Tail unit
1 21 B 0 12 4 10 Stop
1 13 B 241 254 243 249 Turn
1 22 B 1 12 5 11 Backup
1 23 B 1 14 3 11 Tail
1 21 B 24 36 27 35 Corner lens
1 21 B 49 62 53 57 Reflector
1 4 B 446 458 449 453 Rear door
1 2 B 626 638 628 634 Pressed panel
1 4 B 468 480 471 478 Door inset
1 6 B 266 278 267 275 Door lip
1 2 B 648 660 651 658 Rear crease
1 5 B 1056 1070 1061 1065 Hinge
1 12 B 241 252 245 251 Pin
1 5 B 1082 1092 1085 1091 Hinge
1 12 B 264 277 269 275 Pin
1 1 B 1662 1673 1663 1670 Tail unit
1 21 B 73 85 76 81 Stop
1 13 B 264 278 267 273 Turn
1 22 B 24 38 27 35 Backup
1 23 B 25 36 28 33 Tail
1 21 B 96 110 101 105 Corner lens
1 21 B 120 134 123 131 Reflector
1 14 B 530 540 533 538 Letter
1 14 B 554 565 557 562 Letter
1 14 B 578 588 579 587 Letter
1 14 B 601 614 605 609 Letter
1 14 B 626 636 628 634 Letter
1 14 B 648 662 653 658 Letter
1 14 B 674 686 676 681 Letter
1 14 B 698 710 699 706 Letter
1 14 B 722 734 724 731 Letter
1 15 B 50 60 52 57 Rear badge
1 2 B 674 685 677 681 Mark
1 2 B 697 708 700 705 Mark
1 2 B 720 733 724 730 Mark
1 1 B 1685 1697 1689 1693 Handle
1 10 B 506 517 509 514 Latch
1 5 B 1105 1116 1109 1115 Plate light
1 21 B 146 157 149 153 High stop
1 12 C 289 312 301 -1 Exhaust
1 1 C 1708 1732 1720 -1 Exhaust hollow
1 1 B 1758 1769 1761 1765 Plate frame
1 14 B 744 756 747 753 AX 0681
1 19 B 25 37 27 35 Band
1 20 B 25 38 27 33 Band
2 1 C 0 72 36 -1 Tire tread
2 1 C 145 216 181 -1 Shoulder
2 2 C 0 73 36 -1 Sidewall
2 1 C 289 360 325 -1 Bead
2 3 C 1 72 36 -1 Rim lip
2 4 C 0 73 36 -1 Dish
2 3 C 145 192 169 -1 Wheel face
2 1 C 432 456 445 -1 Vent
2 1 C 480 505 493 -1 Vent
2 1 C 528 552 541 -1 Vent
2 1 C 576 600 589 -1 Vent
2 1 C 625 648 636 -1 Vent
2 1 C 672 697 685 -1 Vent
2 1 C 720 745 732 -1 Vent
2 1 C 769 792 780 -1 Vent
2 1 C 816 840 828 -1 Vent
2 1 C 865 888 877 -1 Vent
2 4 C 145 192 169 -1 Hub ring
2 2 C 144 192 168 -1 Hub cap
2 5 C 1 25 12 -1 Bolt
2 5 C 49 73 60 -1 Bolt
2 5 C 97 121 109 -1 Bolt
2 5 C 145 169 157 -1 Bolt
2 5 C 192 217 205 -1 Bolt
2 3 C 241 265 253 -1 Center
3 1 C 1 72 36 -1 Tire tread
3 1 C 144 216 181 -1 Shoulder
3 2 C 1 72 37 -1 Sidewall
3 1 C 289 361 324 -1 Bead
3 3 C 1 72 36 -1 Rim lip
3 4 C 0 73 36 -1 Dish
3 3 C 145 192 169 -1 Wheel face
3 1 C 433 456 445 -1 Vent
3 1 C 481 504 493 -1 Vent
3 1 C 528 552 540 -1 Vent
3 1 C 577 601 588 -1 Vent
3 1 C 625 648 636 -1 Vent
3 1 C 672 697 685 -1 Vent
3 1 C 720 745 733 -1 Vent
3 1 C 769 792 780 -1 Vent
3 1 C 816 841 828 -1 Vent
3 1 C 864 888 876 -1 Vent
3 4 C 145 192 169 -1 Hub ring
3 2 C 145 193 168 -1 Hub cap
3 5 C 1 25 12 -1 Bolt
3 5 C 49 73 60 -1 Bolt
3 5 C 97 121 109 -1 Bolt
3 5 C 145 169 157 -1 Bolt
3 5 C 192 217 205 -1 Bolt
3 3 C 241 265 253 -1 Center
4 1 C 1 72 36 -1 Tire tread
4 1 C 144 216 180 -1 Shoulder
4 2 C 0 72 37 -1 Sidewall
4 1 C 289 361 325 -1 Bead
4 3 C 1 72 36 -1 Rim lip
4 4 C 1 72 37 -1 Dish
4 3 C 144 193 168 -1 Wheel face
4 1 C 432 456 444 -1 Vent
4 1 C 481 505 492 -1 Vent
4 1 C 528 552 540 -1 Vent
4 1 C 577 601 589 -1 Vent
4 1 C 624 649 636 -1 Vent
4 1 C 673 696 685 -1 Vent
4 1 C 721 744 732 -1 Vent
4 1 C 768 793 780 -1 Vent
4 1 C 817 840 829 -1 Vent
4 1 C 865 889 877 -1 Vent
4 4 C 145 193 168 -1 Hub ring
4 2 C 145 192 169 -1 Hub cap
4 5 C 1 25 12 -1 Bolt
4 5 C 49 73 60 -1 Bolt
4 5 C 97 121 109 -1 Bolt
4 5 C 145 169 157 -1 Bolt
4 5 C 192 217 205 -1 Bolt
4 3 C 240 265 252 -1 Center
5 1 C 0 73 37 -1 Tire tread
5 1 C 144 217 181 -1 Shoulder
5 2 C 1 73 37 -1 Sidewall
5 1 C 289 360 325 -1 Bead
5 3 C 1 72 36 -1 Rim lip
5 4 C 1 72 37 -1 Dish
5 3 C 144 193 168 -1 Wheel face
5 1 C 433 457 444 -1 Vent
5 1 C 480 505 492 -1 Vent
5 1 C 529 552 541 -1 Vent
5 1 C 576 601 588 -1 Vent
5 1 C 624 649 636 -1 Vent
5 1 C 673 696 685 -1 Vent
5 1 C 721 744 732 -1 Vent
5 1 C 769 792 781 -1 Vent
5 1 C 816 840 828 -1 Vent
5 1 C 864 889 877 -1 Vent
5 4 C 145 193 168 -1 Hub ring
5 2 C 145 193 168 -1 Hub cap
5 5 C 1 25 12 -1 Bolt
5 5 C 49 73 60 -1 Bolt
5 5 C 97 121 109 -1 Bolt
5 5 C 145 169 157 -1 Bolt
5 5 C 192 217 205 -1 Bolt
5 3 C 240 265 252 -1 Center
7 1 B 1 14 4 11 Frame
7 2 B 2 12 5 11 Pan
7 3 C 0 49 25 -1 Axle
7 1 C 25 96 61 -1 Wheel well
7 1 C 169 240 205 -1 Wheel well
7 3 C 97 145 120 -1 Axle
7 1 C 313 384 348 -1 Wheel well
7 1 C 456 529 493 -1 Wheel well
7 4 B 1 12 5 10 Skirt
7 2 B 24 37 29 33 Rocker
7 5 B 2 13 5 10 Rub strip
7 1 B 601 614 603 611 Lower lip
7 4 B 25 37 27 35 Skirt
7 2 B 48 61 51 59 Rocker
7 5 B 26 38 27 35 Rub strip
7 1 B 626 636 627 634 Lower lip
7 4 B 50 61 141 57 Skirt
7 2 B 73 86 77 82 Rocker
7 5 B 49 62 53 57 Rub strip
7 1 B 649 660 651 659 Lower lip
7 4 W 8 20 75 74 Arch shoulder
7 5 B 74 85 75 83 Fender lip
7 5 B 98 108 100 105 Fender lip
7 5 B 121 132 123 130 Fender lip
7 5 B 144 156 147 153 Fender lip
7 5 B 168 182 172 179 Fender lip
7 1 B 674 684 677 681 Splash guard
7 4 W 41 27 94 91 Arch shoulder
7 5 B 193 205 196 201 Fender lip
7 5 B 216 230 220 227 Fender lip
7 5 B 241 253 244 251 Fender lip
7 5 B 266 277 269 275 Fender lip
7 5 B 290 300 293 298 Fender lip
7 1 B 696 710 700 706 Splash guard
7 4 W 30 125 111 110 Arch shoulder
7 5 B 314 326 317 321 Fender lip
7 5 B 336 348 341 347 Fender lip
7 5 B 361 372 363 370 Fender lip
7 5 B 386 396 389 393 Fender lip
7 5 B 410 420 412 417 Fender lip
7 1 B 722 733 725 731 Splash guard
7 4 W 132 141 131 126 Arch shoulder
7 5 B 434 445 437 442 Fender lip
7 5 B 456 468 460 466 Fender lip
7 5 B 482 492 484 490 Fender lip
7 5 B 504 517 509 514 Fender lip
7 5 B 529 540 533 539 Fender lip
7 1 B 746 758 747 753 Splash guard
7 4 B 145 157 149 153 Cargo
7 4 B 168 182 173 179 Nose
7 4 B 192 206 197 201 Cab
7 4 W 223 231 221 173 Bonnet
7 4 W 241 249 237 234 Pillars
7 2 B 97 110 101 106 Roof gutter
7 6 B 2 13 5 11 Roof return
7 4 B 253 266 257 261 Roof
7 4 W 283 292 280 277 Roof bevel
7 2 B 122 133 125 129 Drain
7 6 B 25 36 28 35 Pressed rib
7 6 B 49 61 51 57 Pressed rib
7 6 B 72 84 75 82 Pressed rib
7 4 W 300 309 297 294 Roof bevel
7 2 B 146 157 148 153 Drain
7 6 B 98 108 99 105 Pressed rib
7 6 B 120 134 125 130 Pressed rib
7 6 B 144 156 148 155 Pressed rib
7 4 W 320 329 316 312 Roof cap
7 4 W 337 347 333 331 Roof cap
7 1 B 770 782 771 779 Front seal
7 7 B 1 12 5 11 Windscreen
7 8 B 2 14 5 9 Sun strip
7 5 B 553 565 556 563 Scuttle
7 4 B 348 362 351 357 Hood skin
7 6 B 170 180 171 177 Hood center
7 6 B 194 205 195 201 A pillar
7 2 B 168 181 171 178 Bonnet crease
7 1 B 794 804 795 802 Wiper
7 1 B 816 830 821 826 Wiper arm
7 1 B 840 853 844 849 Side rubber
7 1 W 872 880 868 866 Quarter rubber
7 7 B 24 36 27 35 Side glass
7 7 W 24 36 27 48 Quarter glass
7 9 B 1 13 5 9 Window trim
7 8 B 24 36 28 33 Division bar
7 10 B 1 12 5 9 Beltline
7 2 B 193 204 197 203 B pillar
7 1 B 882 895 885 893 Shut line
7 1 B 906 918 910 915 Door handle
7 10 B 26 36 28 33 Grip
7 1 B 932 944 933 939 Arm
7 2 B 217 228 220 227 Mirror case
7 2 B 240 252 244 249 Cap
7 5 B 577 588 581 587 Mirror tip
7 5 B 602 612 604 610 Mirror cap
7 11 B 1 14 3 11 Mirror
7 12 B 0 12 5 11 Convex
7 13 B 1 14 4 9 Repeater
7 1 B 954 966 959 965 Slider
7 2 B 266 277 269 273 Track
7 2 B 288 300 291 297 Recess
7 2 B 312 325 317 323 Rear seam
7 13 B 26 36 27 35 Side marker
7 13 B 48 62 51 58 Side marker
7 2 B 338 350 340 346 Lower channel
7 5 B 626 636 629 635 Step trim
7 1 B 980 990 983 989 Cab vent
7 10 B 48 61 51 58 Louvre
7 10 B 73 85 75 82 Louvre
7 10 B 97 109 101 105 Louvre
7 14 B 2 14 5 11 Cobalt
7 15 B 2 14 5 11 Yellow
7 16 B 1 14 5 10 Letter
7 16 B 26 36 28 33 Letter
7 16 B 48 62 53 58 Letter
7 16 B 72 85 75 83 Letter
7 16 B 98 108 100 106 Letter
7 16 B 122 132 123 130 Letter
7 16 B 144 156 147 155 Letter
7 16 B 170 181 173 177 Letter
7 16 B 194 206 196 201 Letter
7 6 B 216 229 220 225 A pillar
7 2 B 361 374 365 371 Bonnet crease
7 1 B 1002 1015 1007 1012 Wiper
7 1 B 1028 1039 1031 1037 Wiper arm
7 1 B 1050 1064 1055 1061 Side rubber
7 1 W 1082 1089 1079 1075 Quarter rubber
7 7 B 66 80 71 77 Side glass
7 7 W 66 80 71 90 Quarter glass
7 9 B 24 38 28 33 Window trim
7 8 B 50 60 51 57 Division bar
7 10 B 121 134 125 129 Beltline
7 2 B 385 397 387 393 B pillar
7 1 B 1093 1106 1096 1101 Shut line
7 1 B 1118 1128 1121 1125 Door handle
7 10 B 146 156 149 155 Grip
7 1 B 1140 1153 1144 1149 Arm
7 2 B 408 420 411 418 Mirror case
7 2 B 433 444 437 443 Cap
7 5 B 650 661 653 658 Mirror tip
7 5 B 672 685 675 682 Mirror cap
7 11 B 25 36 28 33 Mirror
7 12 B 24 38 29 35 Convex
7 13 B 72 84 76 82 Repeater
7 1 B 1166 1178 1167 1174 Slider
7 2 B 458 468 460 465 Track
7 2 B 482 494 485 491 Recess
7 2 B 506 516 508 513 Rear seam
7 13 B 96 108 100 107 Side marker
7 13 B 120 134 123 130 Side marker
7 2 B 529 542 531 538 Lower channel
7 5 B 697 708 699 705 Step trim
7 1 B 1188 1200 1192 1197 Cab vent
7 10 B 169 181 172 178 Louvre
7 10 B 194 206 197 203 Louvre
7 10 B 216 228 219 227 Louvre
7 14 B 24 37 29 35 Cobalt
7 15 B 24 37 29 35 Yellow
7 16 B 216 230 221 227 Letter
7 16 B 241 254 243 251 Letter
7 16 B 264 276 267 274 Letter
7 16 B 288 301 292 297 Letter
7 16 B 314 326 315 322 Letter
7 16 B 336 349 341 347 Letter
7 16 B 361 372 364 369 Letter
7 16 B 386 397 389 395 Letter
7 16 B 409 420 411 417 Letter
7 4 B 374 384 377 381 Front panel
7 1 B 1212 1225 1215 1222 Upper grille
7 12 B 50 61 51 59 Grille slat
7 12 B 72 84 75 83 Grille slat
7 12 B 98 110 99 106 Grille slat
7 12 B 120 133 124 130 Grille slat
7 17 B 1 12 5 11 Grille header
7 17 B 26 38 27 33 Badge trim
7 18 B 1 14 5 11 Badge
7 16 B 433 445 437 441 Badge mark
7 16 B 456 469 460 465 Badge mark
7 16 B 482 494 485 490 Badge mark
7 5 B 722 734 725 730 Front bumper
7 19 B 1 14 5 11 Impact strip
7 1 B 1238 1250 1239 1246 Intake
7 1 B 1260 1272 1264 1269 Front splitter
7 5 B 746 756 749 753 Intake fin
7 5 B 768 781 771 778 Intake fin
7 5 B 794 804 797 802 Intake fin
7 1 B 1284 1298 1289 1294 Light frame
7 12 B 144 156 149 153 Reflector
7 9 B 49 60 51 59 Upper lens
7 20 B 2 14 5 9 Running light
7 20 B 24 38 27 34 Projector
7 13 B 145 158 147 154 Indicator
7 10 B 242 254 245 250 Wrap
7 13 B 169 180 171 179 Wrap indicator
7 5 B 818 829 820 825 Bumper end
7 5 W 847 855 843 840 Front corner
7 1 B 1310 1320 1311 1317 Fog socket
7 20 C 49 96 73 -1 Fog light
7 1 B 1333 1346 1337 1343 Light frame
7 12 B 169 180 171 178 Reflector
7 9 B 74 85 77 82 Upper lens
7 20 B 145 158 147 154 Running light
7 20 B 170 180 173 177 Projector
7 13 B 192 204 197 203 Indicator
7 10 B 264 278 269 274 Wrap
7 13 B 216 228 219 226 Wrap indicator
7 5 B 858 872 861 867 Bumper end
7 5 W 888 897 885 884 Front corner
7 1 B 1356 1368 1361 1367 Fog socket
7 20 C 193 240 217 -1 Fog light
7 1 B 1381 1392 1383 1391 Plate frame
7 16 B 505 516 507 515 AX 0681
7 14 B 48 61 51 57 Band
7 15 B 48 61 52 57 Band
7 2 B 553 565 557 563 Rear sill
7 5 B 900 912 905 909 Rear bumper
7 5 B 926 938 929 935 Rear bumper return
7 5 W 955 965 953 949 Rear corner
7 5 B 966 978 971 977 Rear bumper return
7 5 W 997 1005 995 991 Rear corner
7 1 B 1589 1602 1593 1597 Step
7 10 B 290 300 293 297 Tread
7 10 B 312 326 317 322 Tread
7 10 B 336 350 340 345 Tread
7 10 B 361 372 365 369 Tread
7 10 B 384 398 389 394 Tread
7 10 B 409 420 412 417 Tread
7 10 B 432 446 435 442 Tread
7 10 B 457 469 460 467 Tread
7 10 B 480 492 485 489 Tread
7 1 B 1613 1625 1616 1622 Seam
7 4 B 397 408 399 406 Rear door
7 2 B 577 590 581 587 Pressed panel
7 4 B 422 434 423 429 Door inset
7 6 B 240 252 245 251 Door lip
7 2 B 602 612 605 611 Rear crease
7 5 B 1010 1020 1013 1017 Hinge
7 12 B 194 204 196 203 Pin
7 5 B 1032 1044 1035 1042 Hinge
7 12 B 218 230 220 226 Pin
7 1 B 1637 1648 1639 1647 Tail unit
7 21 B 0 12 4 10 Stop
7 13 B 241 254 243 249 Turn
7 22 B 1 12 5 11 Backup
7 23 B 1 14 3 11 Tail
7 21 B 24 36 27 35 Corner lens
7 21 B 49 62 53 57 Reflector
7 14 B 72 84 75 83 Blue
7 15 B 72 84 75 83 Yellow
7 4 B 446 458 449 453 Rear door
7 2 B 626 638 628 634 Pressed panel
7 4 B 468 480 471 478 Door inset
7 6 B 266 278 267 275 Door lip
7 2 B 648 660 651 658 Rear crease
7 5 B 1056 1070 1061 1065 Hinge
7 12 B 241 252 245 251 Pin
7 5 B 1082 1092 1085 1091 Hinge
7 12 B 264 277 269 275 Pin
7 1 B 1662 1673 1663 1670 Tail unit
7 21 B 73 85 76 81 Stop
7 13 B 264 278 267 273 Turn
7 22 B 24 38 27 35 Backup
7 23 B 25 36 28 33 Tail
7 21 B 96 110 101 105 Corner lens
7 21 B 120 134 123 131 Reflector
7 14 B 98 110 101 106 Blue
7 15 B 98 110 101 106 Yellow
7 16 B 530 540 533 538 Letter
7 16 B 554 565 557 562 Letter
7 16 B 578 588 579 587 Letter
7 16 B 601 614 605 609 Letter
7 16 B 626 636 628 634 Letter
7 16 B 648 662 653 658 Letter
7 16 B 674 686 676 681 Letter
7 16 B 698 708 699 706 Letter
7 16 B 722 734 724 731 Letter
7 17 B 50 60 52 57 Rear badge
7 2 B 674 685 677 681 Mark
7 2 B 697 708 700 705 Mark
7 2 B 720 733 724 730 Mark
7 1 B 1685 1697 1689 1693 Handle
7 10 B 506 517 509 514 Latch
7 5 B 1105 1116 1109 1115 Plate light
7 21 B 146 157 149 153 High stop
7 12 C 289 312 301 -1 Exhaust
7 1 C 1708 1732 1720 -1 Exhaust hollow
7 1 B 1758 1769 1761 1765 Plate frame
7 16 B 744 756 747 753 AX 0681
7 14 B 121 134 123 131 Band
7 15 B 121 134 124 131 Band
8 1 C 0 72 36 -1 Tire tread
8 1 C 145 216 181 -1 Shoulder
8 2 C 0 73 36 -1 Sidewall
8 1 C 289 360 325 -1 Bead
8 3 C 1 72 36 -1 Rim lip
8 4 C 0 73 36 -1 Dish
8 3 C 145 192 169 -1 Wheel face
8 1 C 432 456 445 -1 Vent
8 1 C 480 505 493 -1 Vent
8 1 C 528 552 541 -1 Vent
8 1 C 576 600 589 -1 Vent
8 1 C 625 648 636 -1 Vent
8 1 C 672 697 685 -1 Vent
8 1 C 720 745 732 -1 Vent
8 1 C 769 792 780 -1 Vent
8 1 C 816 840 828 -1 Vent
8 1 C 865 888 877 -1 Vent
8 4 C 145 192 169 -1 Hub ring
8 2 C 144 192 168 -1 Hub cap
8 5 C 1 25 12 -1 Bolt
8 5 C 49 73 60 -1 Bolt
8 5 C 97 121 109 -1 Bolt
8 5 C 145 169 157 -1 Bolt
8 5 C 192 217 205 -1 Bolt
8 3 C 241 265 253 -1 Center
9 1 C 1 72 36 -1 Tire tread
9 1 C 144 216 181 -1 Shoulder
9 2 C 1 72 37 -1 Sidewall
9 1 C 289 361 324 -1 Bead
9 3 C 1 72 36 -1 Rim lip
9 4 C 0 73 36 -1 Dish
9 3 C 145 192 169 -1 Wheel face
9 1 C 433 456 445 -1 Vent
9 1 C 481 504 493 -1 Vent
9 1 C 528 552 540 -1 Vent
9 1 C 577 601 588 -1 Vent
9 1 C 625 648 636 -1 Vent
9 1 C 672 697 685 -1 Vent
9 1 C 720 745 733 -1 Vent
9 1 C 769 792 780 -1 Vent
9 1 C 816 841 828 -1 Vent
9 1 C 864 888 876 -1 Vent
9 4 C 145 192 169 -1 Hub ring
9 2 C 145 193 168 -1 Hub cap
9 5 C 1 25 12 -1 Bolt
9 5 C 49 73 60 -1 Bolt
9 5 C 97 121 109 -1 Bolt
9 5 C 145 169 157 -1 Bolt
9 5 C 192 217 205 -1 Bolt
9 3 C 241 265 253 -1 Center
10 1 C 1 72 36 -1 Tire tread
10 1 C 144 216 180 -1 Shoulder
10 2 C 0 72 37 -1 Sidewall
10 1 C 289 361 325 -1 Bead
10 3 C 1 72 36 -1 Rim lip
10 4 C 1 72 37 -1 Dish
10 3 C 144 193 168 -1 Wheel face
10 1 C 432 456 444 -1 Vent
10 1 C 481 505 492 -1 Vent
10 1 C 528 552 540 -1 Vent
10 1 C 577 601 589 -1 Vent
10 1 C 624 649 636 -1 Vent
10 1 C 673 696 685 -1 Vent
10 1 C 721 744 732 -1 Vent
10 1 C 768 793 780 -1 Vent
10 1 C 817 840 829 -1 Vent
10 1 C 865 889 877 -1 Vent
10 4 C 145 193 168 -1 Hub ring
10 2 C 145 192 169 -1 Hub cap
10 5 C 1 25 12 -1 Bolt
10 5 C 49 73 60 -1 Bolt
10 5 C 97 121 109 -1 Bolt
10 5 C 145 169 157 -1 Bolt
10 5 C 192 217 205 -1 Bolt
10 3 C 240 265 252 -1 Center
11 1 C 0 73 37 -1 Tire tread
11 1 C 144 217 181 -1 Shoulder
11 2 C 1 73 37 -1 Sidewall
11 1 C 289 360 325 -1 Bead
11 3 C 1 72 36 -1 Rim lip
11 4 C 1 72 37 -1 Dish
11 3 C 144 193 168 -1 Wheel face
11 1 C 433 457 444 -1 Vent
11 1 C 480 505 492 -1 Vent
11 1 C 529 552 541 -1 Vent
11 1 C 576 601 588 -1 Vent
11 1 C 624 649 636 -1 Vent
11 1 C 673 696 685 -1 Vent
11 1 C 721 744 732 -1 Vent
11 1 C 769 792 781 -1 Vent
11 1 C 816 840 828 -1 Vent
11 1 C 864 889 877 -1 Vent
11 4 C 145 193 168 -1 Hub ring
11 2 C 145 193 168 -1 Hub cap
11 5 C 1 25 12 -1 Bolt
11 5 C 49 73 60 -1 Bolt
11 5 C 97 121 109 -1 Bolt
11 5 C 145 169 157 -1 Bolt
11 5 C 192 217 205 -1 Bolt
11 3 C 240 265 252 -1 Center
]==]

local function u32(bytes,i)
    local a,b,c,d=string.byte(bytes,i,i+3)
    return a+256*(b+256*(c+256*d))
end
local function f32(bytes,i)
    local n=u32(bytes,i)
    local exponent=math.floor(n/8388608)%256
    assert(exponent<255,"GLB / non-finite value")
    local fraction=n%8388608
    local x=exponent==0 and fraction*2^(-149) or (1+fraction/8388608)*2^(exponent-127)
    return n>=2147483648 and -x or x
end
local function toStuds(x,y,z)
    return V(-x,y,-z)/.395
end
local function decode(bytes)
    local jsonLength=u32(bytes,13)
    local bin=29+jsonLength
    assert(u32(bytes,9)==#bytes and jsonLength==51868 and u32(bytes,bin-8)==#bytes-bin+1,"GLB / size")
    local doc=game:GetService("HttpService"):JSONDecode(bytes:sub(21,20+jsonLength))
    assert(doc.asset.version=="2.0" and #doc.nodes==12 and #doc.meshes==10,"GLB / layout")
    local palette={}
    for i,mat in ipairs(doc.materials) do
        local group,r,g,b=mat.name:match("^(%a+)(%d+) (%d+) (%d+)$")
        assert(group,"GLB / material")
        palette[i]={color=rgb(tonumber(r),tonumber(g),tonumber(b)),material=group=="Metal" and metal or smooth}
    end
    local nodes={}
    for i,node in ipairs(doc.nodes) do
        if node.mesh then
            local mesh=doc.meshes[node.mesh+1]
            local offset=node.translation or {0,0,0}
            local item={pos=toStuds(offset[1],offset[2],offset[3]),parts={},sources={}}
            nodes[i]=item
            for j,prim in ipairs(mesh.primitives) do
                local acc=doc.accessors[prim.attributes.POSITION+1]
                local view=doc.bufferViews[acc.bufferView+1]
                assert(acc.componentType==5126 and acc.type=="VEC3" and view.buffer==0,"GLB / positions")
                local first=bin+(acc.byteOffset or 0)+(view.byteOffset or 0)
                local stride=view.byteStride or 12
                assert(first>=bin and stride>=12 and first+stride*(acc.count-1)+11<=#bytes,"GLB / bounds")
                item.sources[j]={offset=first,step=stride,n=acc.count,paint=palette[prim.material+1]}
            end
        end
    end
    local function vertex(src,idx)
        local k=tonumber(idx)
        assert(k>=0 and k<src.n,"GLB / vertex index")
        local p=src.offset+src.step*k
        return toStuds(f32(bytes,p),f32(bytes,p+4),f32(bytes,p+8))
    end
    local count=0
    for line in map:gmatch("[^\r\n]+") do
        local node,prim,shape,i,j,k,l,name=line:match("^(%d+) (%d+) (%a) (%d+) (%d+) (%d+) (%-?%d+) (.+)$")
        local section=nodes[tonumber(node)]
        local src=section.sources[tonumber(prim)]
        local a,b,c=vertex(src,i),vertex(src,j),vertex(src,k)
        local dx,dy=b-a,c-a
        local pos,depth
        if shape=="C" then
            pos=(b+c)*.5
            dy=-dy
            depth=dy.Magnitude
        else
            local dz=vertex(src,l)-a
            pos=a+(dx+dy+dz)*.5
            depth=dz.Magnitude
        end
        local x=dx.Unit
        local z=x:Cross(dy).Unit
        local y=z:Cross(x).Unit
        local size=V(dx.Magnitude,dy.Magnitude,depth)
        assert(math.min(size.X,size.Y,size.Z)>.001 and size.Magnitude<25 and pos.Magnitude<15,"GLB / part")
        local part={name=name,pos=pos,size=size,rot=CFrame.fromMatrix(ZERO,x,y,z),shape=shape,paint=src.paint}
        section.parts[#section.parts+1]=part
        if name=="Tire tread" then section.radius=size.Y*.5 end
        count=count+1
    end
    assert(count==770 and #nodes[1].parts==281 and #nodes[7].parts==289,"GLB / incomplete")
    for _,i in ipairs({2,3,4,5,8,9,10,11}) do
        assert(nodes[i].radius and #nodes[i].parts==25,"GLB / wheel")
    end
    return nodes
end

local geometry
local lamps={
    ["Running light"]={"drl",nil,ink},Projector={"head",nil,chrome},["Fog light"]={"fog",nil,chrome},
    Stop={"stop",rgb(255,43,32)},["High stop"]={"stop",rgb(255,50,36)},
    Tail={"tail",nil,red},Backup={"reverse",ink}
}
local function build(container,striped,scale,preview)
    local start=striped and 7 or 1
    local rig={root=container,wheels={},lamps={},scale=scale,radius=geometry[start+1].radius}
    local labels={"Panel van","FrontL","FrontR","RearL","RearR"}
    for i,label in ipairs(labels) do
        local node=geometry[start+i-1]
        local model=make("Model",container,{Name=label})
        for _,def in ipairs(node.parts) do
            local p=Instance.new(def.shape=="W" and "WedgePart" or "Part")
            local name=def.name
            p.Name=name
            if def.shape=="C" then p.Shape=Enum.PartType.Cylinder end
            p.Anchored=true
            p.CanCollide=false
            p.CanTouch=false
            p.CanQuery=false
            p.CastShadow=not preview and math.min(def.size.X,def.size.Y,def.size.Z)>.065
            p.Size=def.size*scale
            p.CFrame=CF(def.pos*scale)*def.rot
            p.Material=def.paint.material
            p.Color=def.paint.color
            p.TopSurface=Enum.SurfaceType.Smooth
            p.BottomSurface=Enum.SurfaceType.Smooth
            if name=="Windscreen" or name=="Side glass" or name=="Quarter glass" then p.Reflectance=.16
            elseif name=="Cargo" or name=="Bonnet" or name=="Roof" then p.Reflectance=.055 end
            p.Parent=model
            local lamp=lamps[name]
            if lamp then
                local light
                if name=="Projector" and not preview then
                    light=make("SpotLight",p,{Name="Dipped beam",Enabled=false,Brightness=2.2,Range=42*scale,
                        Angle=68,Color=bulb,Face=Enum.NormalId.Front,Shadows=false})
                end
                table.insert(rig.lamps,{p=p,mode=lamp[1],on=lamp[2] or p.Color,off=lamp[3] or p.Color,light=light})
            elseif name=="AX 0681" and not preview then
                local surface=make("SurfaceGui",p,{Name="Registration",
                    Face=def.pos.Z<0 and Enum.NormalId.Front or Enum.NormalId.Back,
                    CanvasSize=Vector2.new(360,80),LightInfluence=.25,MaxDistance=75})
                make("TextLabel",surface,{BackgroundTransparency=1,Font=Enum.Font.GothamBold,
                    Size=UDim2.fromScale(.88,.9),Position=UDim2.fromScale(.1,.05),
                    Text=name,TextColor3=black,TextScaled=true})
            end
        end
        model.WorldPivot=CFrame.identity
        if i==1 then rig.body=model else
            local at=CF(node.pos*scale)
            model:PivotTo(at)
            table.insert(rig.wheels,{model=model,at=at,steer=i<=3})
        end
    end
    return rig
end

local function newRig(striped, scale, preview)
    local folder=Instance.new("Folder")
    folder.Name=preview and "Showroom" or "TCK_LocalVan"
    local ok,result=pcall(build,folder,striped,scale,preview)
    if not ok then
        folder:Destroy()
        error(result)
    end
    return result
end

local function illuminate(rig,on,braking,reversing)
    if rig.head==on and rig.stop==braking and rig.reverse==reversing then return end
    rig.head,rig.stop,rig.reverse=on,braking,reversing
    local states={drl=on,head=on,fog=on,tail=on,stop=braking,reverse=reversing}
    for _,l in ipairs(rig.lamps) do
        local lit=states[l.mode]
        l.p.Material=lit and neon or (l.mode=="fog" and metal or smooth)
        l.p.Color=lit and l.on or l.off
        if l.light then l.light.Enabled=lit end
    end
end

-- Прячем только локальный аватар. Сохраняем исходные значения в том числе
-- для аксессуаров и инструментов, появившихся уже после включения.
local function visibility()
    local current,added,removing
    local changes={}
    local function hide(o)
        if changes[o] then return end
        local prop,value
        if o:IsA("BasePart") or o:IsA("Decal") then
            prop,value="LocalTransparencyModifier",1
        elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam")
            or o:IsA("Fire") or o:IsA("Sparkles") or o:IsA("Smoke")
            or o:IsA("BillboardGui") or o:IsA("SurfaceGui") or o:IsA("Highlight")
            or o:IsA("Light") then
            prop,value="Enabled",false
        elseif o:IsA("ForceField") then
            prop,value="Visible",false
        end
        if not prop then return end
        pcall(function()
            local old=o[prop]
            o[prop]=value
            changes[o]={prop,old,value}
        end)
    end
    local function restore(o)
        local entry=changes[o]
        if not entry then return end
        changes[o]=nil
        pcall(function()
            if o[entry[1]]==entry[3] then o[entry[1]]=entry[2] end
        end)
    end
    local function release()
        if added then added:Disconnect() end
        if removing then removing:Disconnect() end
        current,added,removing=nil,nil,nil
        for o in pairs(changes) do restore(o) end
    end
    local function mask(char)
        if current~=char then
            release()
            current=char
            added=char.DescendantAdded:Connect(hide)
            removing=char.DescendantRemoving:Connect(restore)
            for _,o in ipairs(char:GetDescendants()) do hide(o) end
        else
            -- Штатная камера Roblox также обновляет прозрачность деталей.
            for o,entry in pairs(changes) do
                if entry[1]=="LocalTransparencyModifier" and o[entry[1]]~=1 then
                    o[entry[1]]=1
                end
            end
        end
    end
    return mask,release
end

local function damp(value,target,rate,dt)
    return value+(target-value)*(1-math.exp(-rate*dt))
end

local function wheelPose(rig,base,spin,steer,pitch,roll)
    local pivot=1.37*rig.scale
    rig.body:PivotTo(base*CF(0,pivot,0)*A(pitch,0,roll)*CF(0,-pivot,0))
    local rotation=A(spin,0,0)
    local front=A(0,steer,0)*rotation
    for _,wheel in ipairs(rig.wheels) do
        wheel.model:PivotTo(base*wheel.at*(wheel.steer and front or rotation))
    end
end

local function height(hum,root,char)
    local h=root.Size.Y*.5+hum.HipHeight
    if hum.RigType==Enum.HumanoidRigType.R6 then
        local leg=char:FindFirstChild("Left Leg") or char:FindFirstChild("Right Leg")
        h=h+(leg and leg.Size.Y or 2)
    end
    return clamp(h,.4,20)
end

local function init(api)
    local user=game:GetService("Players").LocalPlayer
    local run=game:GetService("RunService")
    local en=api:GetLanguage()=="en"
    local function tr(ru,eng) return en and eng or ru end
    local closed=false
    local loading=false
    local retry
    local meter=api:CreateLabel("",{Id="tck_download"})
    meter.Size=UDim2.new(1,0,0,48)
    meter.TextColor3=api.Colors.AccentLight or ink
    local track=make("Frame",meter,{Position=UDim2.new(0,0,1,-5),
        Size=UDim2.new(1,0,0,5),BorderSizePixel=0,BackgroundColor3=rgb(54,63,83)})
    make("UICorner",track,{CornerRadius=UDim.new(0,3)})
    local fill=make("Frame",track,{Size=UDim2.fromScale(0,1),BorderSizePixel=0,
        BackgroundColor3=api.Colors.Accent})
    make("UICorner",fill,{CornerRadius=UDim.new(0,3)})
    local pulse=false
    local function progress(text,fraction,color)
        if closed then return end
        pulse=fraction==nil
        meter.Text=text
        meter.TextColor3=color or api.Colors.AccentLight or ink
        fill.BackgroundColor3=color or api.Colors.Accent
        fill.Position=UDim2.fromScale(0,0)
        fill.Size=UDim2.fromScale(clamp(fraction or .24,0,1),1)
    end
    api:Connect(run.RenderStepped,function()
        if pulse and loading and not closed then
            fill.Position=UDim2.fromScale(.38*(1+math.sin(os.clock()*4)),0)
        end
    end)
    local function transfer(stage,done,total)
        if closed then return false end
        if stage=="check" then
            progress(tr("Проверяю локальную копию…","Checking local copy…"))
        elseif stage=="repair" then
            progress(tr("Кэш повреждён. Скачиваю заново…","Bad cache. Downloading again…"),0)
            task.wait()
        elseif stage=="fetch" or stage=="single" then
            if done>0 then
                local totalText=string.format("%.1f",total/1024)
                if not en then totalText=totalText:gsub("%.",",") end
                progress(string.format("GitHub  ·  %d%%  ·  %d / %s %s",
                    math.floor(100*done/total),math.floor(done/1024),totalText,tr("КиБ","KiB")),done/total)
            else
                local msg=tr("Скачиваю с GitHub  ·  816,2 КиБ","Downloading from GitHub  ·  816.2 KiB")
                progress(msg)
                if stage=="fetch" then api:Notify(msg,"info") end
            end
        elseif stage=="verify" then
            progress(tr("Проверяю скачанный GLB…","Verifying downloaded GLB…"),math.min(1,done/total))
        elseif stage=="disk" then
            progress(tr("Файл прочитан с диска","Read from disk"),1)
        elseif stage=="write" then
            progress(tr("Сохраняю и проверяю копию…","Saving and checking local copy…"),1)
        end
        return not closed
    end
    local saved=api:LoadData("garage")
    if type(saved)~="table" then saved={} end
    local sizes={1,.85,.7,1.15}
    local size=sizes[saved.size] and saved.size or 1
    local striped=saved.striped==true
    local headlights=saved.lights~=false
    local function save()
        api:SaveData("garage",{striped=striped,lights=headlights,size=size})
    end
    local mask,release=visibility()
    local active,display
    local motion={}
    local status,action,lightButton
    local viewport,cam
    local ray=RaycastParams.new()
    ray.FilterType=Enum.RaycastFilterType.Exclude
    ray.RespectCanCollide=true
    ray.IgnoreWater=true

    local function showStatus(text)
        if status and status.Text~=text then status.Text=text end
    end
    local function buttons()
        if action and geometry then
            action.Text=active and tr("Вернуть персонажа","Restore avatar")
                or tr("Стать фургоном","Become a van")
            action.BackgroundColor3=active and rgb(44,55,75) or api.Colors.Accent
        end
        if lightButton then
            lightButton.Text=headlights and tr("Фары  •  включены","Headlights  •  on")
                or tr("Фары  •  выключены","Headlights  •  off")
            lightButton.TextColor3=headlights and rgb(255,215,119) or api.Colors.Muted
        end
    end
    local function park(reason)
        if active and active.root.Parent then active.root.Parent=nil end
        if motion.char then motion={} end
        release()
        if reason then showStatus(reason) end
    end
    local function stop()
        park(tr("Персонаж  /  видишь только ты","Avatar  /  local view only"))
        if active then active.root:Destroy() end
        active=nil
        buttons()
    end
    api:AddCleanup(function()
        closed=true
        stop()
        if display then display.root:Destroy() end
        display,geometry=nil,nil
    end)

    -- Рисуем фургон независимо от скелета и физики игрока.
    local function drive(dt)
        local char=user.Character
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        local root=hum and (char:FindFirstChild("HumanoidRootPart") or hum.RootPart)
        if not root or not root.Parent or not char.Parent or hum.Health<=0 then
            park(tr("Ожидание персонажа","Waiting for avatar"))
            return
        end
        if hum.Sit or hum.SeatPart then
            park(tr("Пауза  /  персонаж сидит","Paused  /  seated"))
            return
        end
        local rig=active
        local s=rig.scale
        local pos=root.Position
        local look=root.CFrame.LookVector
        local yaw=math.atan2(-look.X,-look.Z)
        dt=clamp(dt,.001,.1)
        if motion.char~=char or motion.root~=root or (pos-motion.pos).Magnitude>14 then
            ray.FilterDescendantsInstances={char,rig.root}
            motion={char=char,root=root,pos=pos,yaw=yaw,spin=0,steer=0,
                normal=UP,pitch=0,roll=0,speed=0,brake=0}
        end
        local m=motion
        local delta=pos-m.pos
        m.pos=pos
        local diff=yaw-m.yaw
        diff=math.atan2(math.sin(diff),math.cos(diff))
        local turn=diff*(1-math.exp(-13*dt))
        m.yaw=m.yaw+turn
        local fwd=V(-math.sin(m.yaw),0,-math.cos(m.yaw))
        local foot=height(hum,root,char)
        local floor=pos-UP*foot
        local normal=UP
        if hum.FloorMaterial~=material.Air then
            local hit=workspace:Raycast(pos,-UP*(foot+1.15),ray)
            if hit and hit.Normal.Y>.56 and abs(hit.Position.Y-floor.Y)<1.12 then
                floor=hit.Position
                normal=hit.Normal
            end
        end
        m.normal=m.normal:Lerp(normal,m.last and (1-math.exp(-17*dt)) or 1).Unit
        local along=fwd-m.normal*fwd:Dot(m.normal)
        local base=CFrame.lookAt(floor,floor+along,m.normal)
        local camera=workspace.CurrentCamera
        if camera then
            local p=base:PointToObjectSpace(camera.CFrame.Position)/s
            if abs(p.X)<2.78 and abs(p.Z)<6.64 and p.Y>-.32 and p.Y<5.55 then
                park(tr("Отдали камеру, чтобы увидеть фургон","Zoom out to see the van"))
                return
            end
        end
        local distance=delta:Dot(base.LookVector)
        local speed=clamp(distance/dt,-100,100)
        local previous=m.speed
        m.speed=damp(previous,speed,14,dt)
        local decel=(abs(previous)-abs(m.speed))/dt
        m.brake=math.max(m.brake-dt,0)
        if decel>12 and abs(previous)>2 then m.brake=.32 end
        local steer=clamp(turn/dt*.092,-.44,.44)
        if m.speed<-.6 then steer=-steer end
        m.steer=damp(m.steer,steer,14,dt)
        m.spin=(m.spin-distance/(rig.radius*s))%(2*pi)
        m.roll=damp(m.roll,clamp(-m.steer*m.speed*.005,-.043,.043),9,dt)
        m.pitch=damp(m.pitch,clamp((m.speed-previous)/dt*.00048,-.033,.033),10,dt)
        illuminate(rig,headlights,m.brake>0,m.speed< -1.5)

        -- Не двигаем сотни неподвижных деталей, когда игрок стоит.
        if not m.last or (m.last.Position-floor).Magnitude>.0003
            or (m.last.LookVector-base.LookVector).Magnitude>.0003
            or (m.last.UpVector-base.UpVector).Magnitude>.0003
            or abs(m.lastSteer-m.steer)>.0005 or abs(m.lastSpin-m.spin)>.0005
            or abs(m.lastRoll-m.roll)>.0003 or abs(m.lastPitch-m.pitch)>.0003 then
            wheelPose(rig,base,m.spin,m.steer,m.pitch,m.roll)
            m.last,m.lastSteer,m.lastSpin=base,m.steer,m.spin
            m.lastRoll,m.lastPitch=m.roll,m.pitch
        end
        if rig.root.Parent~=workspace then rig.root.Parent=workspace end
        mask(char)
        showStatus(tr("Фургон  /  видишь только ты","Van  /  local view only"))
    end

    local function update(dt)
        if closed or not active then return end
        local ok,err=pcall(drive,dt)
        if not ok then
            stop()
            api:Notify(tr("Фургон отключён. ","Van stopped. ")..tostring(err),"error")
        end
    end
    local function toggle()
        if closed then return end
        if not geometry then if retry then retry() end return end
        if active then stop() return end
        active=newRig(striped,sizes[size],false)
        buttons()
        update(1/60)
    end

    -- Витрина в панели аддона. Камера перерисовывается только по нажатию
    -- или при изменении размеров окна.
    local view=1
    local angles={V(.88,.31,-.59),V(1,.055,0),V(-.84,.32,.61),V(0,.27,1)}
    local function reframe()
        if not cam then return end
        local px=viewport.AbsoluteSize
        local aspect=px.Y>1 and math.max(.6,px.X/px.Y) or 2
        local target=V(0,2.52,0)
        local dist=math.max(19.7,30.9/aspect)
        cam.CFrame=CFrame.lookAt(target+angles[view].Unit*dist,target)
    end
    local function refreshDisplay()
        if not viewport or not geometry then return end
        local nextRig=newRig(striped,1,true)
        nextRig.root.Parent=viewport
        illuminate(nextRig,headlights,false,false)
        if display then display.root:Destroy() end
        display=nextRig
    end
    local function gallery()
        local panel=api:CreateLabel("",{Id="garage_preview"})
        panel.Size=UDim2.new(1,0,0,182)
        panel.BackgroundTransparency=0
        panel.BackgroundColor3=rgb(23,30,44)
        panel.ClipsDescendants=true
        make("UICorner",panel,{CornerRadius=UDim.new(0,10)})
        make("UIGradient",panel,{Rotation=90,Color=ColorSequence.new(rgb(134,157,191),ink)})
        viewport=make("ViewportFrame",panel,{Name="TCK_View",BackgroundTransparency=1,
            Size=UDim2.new(1,0,1,-14),Position=UDim2.fromOffset(0,7),
            LightDirection=V(-.63,-1,.54),Ambient=rgb(164,173,196),LightColor=rgb(255,246,230)})
        cam=make("Camera",viewport,{FieldOfView=29})
        viewport.CurrentCamera=cam
        make("TextLabel",panel,{Text="ТЦК   /   VAN",TextColor3=ink,TextSize=12,
            BackgroundTransparency=1,Font=Enum.Font.GothamBold,Size=UDim2.fromOffset(112,25),
            Position=UDim2.fromOffset(12,2),TextXAlignment=Enum.TextXAlignment.Left})
        local click=make("TextButton",panel,{Size=UDim2.fromScale(1,1),Text="",
            Name="ChangeView",BackgroundTransparency=1,AutoButtonColor=false})
        make("TextLabel",click,{Text=tr("Сменить ракурс   ›","Change view   ›"),
            TextColor3=rgb(186,201,224),Size=UDim2.fromOffset(145,24),
            BackgroundTransparency=1,Font=Enum.Font.GothamMedium,TextSize=12,
            TextXAlignment=Enum.TextXAlignment.Right,Position=UDim2.new(1,-157,1,-26)})
        api:Connect(click.Activated,function()
            view=view%#angles+1
            reframe()
        end)
        api:Connect(viewport:GetPropertyChangedSignal("AbsoluteSize"),reframe)
        reframe()
        refreshDisplay()
    end

    -- Управление доступно и в штатном меню клавиш AXAHUB.
    local previewOK=pcall(gallery)
    if not previewOK then
        if viewport then viewport.Visible=false end
        viewport,cam=nil,nil
        api:Notify(tr("Предпросмотр недоступен. Кнопки работают.",
            "Preview unavailable. Controls are still active."),"warning")
    end
    status=api:CreateLabel(tr("Персонаж  /  видишь только ты","Avatar  /  local view only"),{Id="van_state"})
    status.Size=UDim2.new(1,0,0,24)
    action=api:CreateButton(tr("Стать фургоном","Become a van"),toggle,
        {Id="van",Color=api.Colors.Accent,AutoButtonColor=true,TextSize=16})
    local function rebuild()
        if not active then return end
        local nextRig=newRig(striped,sizes[size],false)
        local previous=active
        active=nextRig
        motion={}
        previous.root:Destroy()
        update(1/60)
    end
    api:CreateDropdown(tr("Окраска","Paint"),{tr("Чёрная","Black"),tr("Зелёная","Green")},
        striped and 2 or 1,function(_,index)
            striped=index==2
            rebuild()
            refreshDisplay()
            save()
        end,{Id="van_paint"})
    api:CreateDropdown(tr("Размер","Scale"),{"100 %","85 %","70 %","115 %"},size,
        function(_,index)
            size=index
            rebuild()
            save()
        end,{Id="van_size"})
    lightButton=api:CreateButton(tr("Фары","Headlights"),function()
        headlights=not headlights
        buttons()
        if display then illuminate(display,headlights,false,false) end
        if active then illuminate(active,headlights,active.stop,active.reverse) end
        save()
    end,{Id="van_lights",AutoButtonColor=true,Size=UDim2.new(1,0,0,40)})
    buttons()
    api:Connect(user.CharacterRemoving,function()
        if active then park(tr("Ожидание персонажа","Waiting for avatar")) end
    end)
    api:Connect(run.RenderStepped,update)
    local function finishLoad()
        if not api.Assets or type(api.Assets.LoadTCKModel)~="function" then return "core" end
        local bytes,source=api.Assets:LoadTCKModel(transfer)
        if closed then return "cancel" end
        if not bytes then return source end
        progress(tr("Собираю модель…","Building model…"),1)
        task.wait()
        if closed then return "cancel" end
        geometry=decode(bytes)
        bytes=nil
        if viewport then
            local ok=pcall(refreshDisplay)
            if not ok then
                viewport.Visible=false
                viewport,cam=nil,nil
                api:Notify(tr("Предпросмотр недоступен. Кнопки работают.",
                    "Preview unavailable. Controls are still active."),"warning")
            end
        end
        return source
    end

    local results={
        disk=tr("Готово  ·  Загружено с диска","Ready  ·  Loaded from disk"),
        saved=tr("Готово  ·  Скачано и сохранено на диск","Ready  ·  Downloaded and saved"),
        memory=tr("Готово в памяти. Нет доступа к файлам.","In memory only. File access unavailable."),
        write_error=tr("Готово в памяти. Копия на диске не подтверждена.",
            "In memory only. Could not verify disk copy."),
        network=tr("GitHub недоступен. Проверь подключение.","GitHub unavailable. Check your connection."),
        invalid=tr("Файл повреждён или версия GLB изменилась.","Corrupt or different GLB version."),
        core=tr("Нужна версия AXAHUB с загрузчиком TCK.","This requires AXAHUB with the TCK loader."),
        decode=tr("Ошибка чтения модели GLB.","Could not read the GLB model.")
    }
    retry=function()
        if loading or closed or geometry then return end
        loading=true
        progress(tr("Проверяю локальную копию…","Checking local copy…"))
        api:UpdateButton("van",{Enabled=false,Text=tr("Загрузка…","Loading…"),Color=rgb(44,55,75)})
        api:Spawn(function()
            task.wait()
            if closed then return end
            local ok,how=pcall(finishLoad)
            if closed then return end
            loading=false
            if not ok then
                api:Notify(tostring(how):sub(1,160),"warning")
                how="decode"
                geometry=nil
            end
            if not geometry then
                progress(results[how] or results.decode,0,api.Colors.Danger or red)
                api:Notify(results[how] or results.decode,"error")
                api:UpdateButton("van",{Enabled=true,Text=tr("Повторить загрузку","Retry download"),Color=api.Colors.Accent})
                return
            end
            local stored=how=="disk" or how=="saved"
            progress(results[how] or results.memory,1,stored and rgb(83,212,162) or rgb(255,193,85))
            api:Notify(results[how] or results.memory,stored and "success" or "warning")
            api:UpdateButton("van",{Enabled=true})
            buttons()
        end)
    end
    retry()
end

return {Init=init}
]====]
        if not table.find(SavedAddonOrder,id) then table.insert(SavedAddonOrder,id) end
        _G.PremActiveAddons=SavedAddons
    end
end
-- END TCK BUNDLED ADDON
do
    local targetName = "Автопобеда"
    local oldNames = {}
    for addonName in pairs(SavedAddons) do
        local lowered = string.lower(addonName)
        local isAutoWin = string.find(lowered, "автопобеда", 1, true) or string.find(lowered, "autopobeda", 1, true)
        local isSurvivor = string.find(lowered, "выжив", 1, true) or string.find(lowered, "vyzhiv", 1, true) or string.find(lowered, "surviv", 1, true)
        if isAutoWin and isSurvivor then
            table.insert(oldNames, addonName)
        end
    end
    for _, oldName in ipairs(oldNames) do
        if SavedAddons[targetName] == nil then
            SavedAddons[targetName] = SavedAddons[oldName]
        end
        SavedAddons[oldName] = nil
        if SavedAddonTargets[oldName] ~= nil then
            if SavedAddonTargets[targetName] == nil then
                SavedAddonTargets[targetName] = SavedAddonTargets[oldName]
            end
            SavedAddonTargets[oldName] = nil
        end
        if AddonPersistentData[oldName] ~= nil then
            if AddonPersistentData[targetName] == nil then
                AddonPersistentData[targetName] = AddonPersistentData[oldName]
            end
            AddonPersistentData[oldName] = nil
        end
        if SavedAddonAutoStart[oldName] ~= nil then
            if SavedAddonAutoStart[targetName] == nil then
                SavedAddonAutoStart[targetName] = SavedAddonAutoStart[oldName]
            end
            SavedAddonAutoStart[oldName] = nil
        end
        for index, orderedName in ipairs(SavedAddonOrder) do
            if orderedName == oldName then
                SavedAddonOrder[index] = targetName
            end
        end
    end
    local deduplicatedOrder = {}
    for _, addonName in ipairs(SavedAddonOrder) do
        if SavedAddons[addonName] and not table.find(deduplicatedOrder, addonName) then
            table.insert(deduplicatedOrder, addonName)
        end
    end
    for addonName in pairs(SavedAddons) do
        if not table.find(deduplicatedOrder, addonName) then
            table.insert(deduplicatedOrder, addonName)
        end
    end
    SavedAddonOrder = deduplicatedOrder
    _G.PremActiveAddons = SavedAddons
    if #oldNames > 0 then
        saveData()
    end
end
Config.WindowSize = math.clamp(math.floor(tonumber(Config.WindowSize) or 2), 2, 3)
Config.WallpaperEnabled = Config.WallpaperEnabled ~= false
Config.WallpaperAutoTheme = Config.WallpaperAutoTheme == true
Config.WallpaperUrl = Wallpaper.normalizeUrl(Config.WallpaperUrl) or Wallpaper.DefaultUrl
Wallpaper.AxahubLoading = false
Wallpaper.LastAxahubUrl = nil
Wallpaper.ThemeRevision = 0

Wallpaper.CleanPalettes = {}
if type(Config.WallpaperPalettes) == "table" then
    local accepted = 0
    for savedUrl, savedPalette in pairs(Config.WallpaperPalettes) do
        local normalizedUrl = Wallpaper.normalizeUrl(savedUrl)
        local accent = type(savedPalette) == "table" and Wallpaper.readRgbEntry(savedPalette.Accent) or nil
        if normalizedUrl and accent and accepted < 40 then
            local background = type(savedPalette) == "table" and Wallpaper.readRgbEntry(savedPalette.Background) or nil
            local cleanEntry = {
                Accent = {
                    math.floor(accent.R * 255 + 0.5),
                    math.floor(accent.G * 255 + 0.5),
                    math.floor(accent.B * 255 + 0.5)
                }
            }
            if background then
                cleanEntry.Background = {
                    math.floor(background.R * 255 + 0.5),
                    math.floor(background.G * 255 + 0.5),
                    math.floor(background.B * 255 + 0.5)
                }
            end
            Wallpaper.CleanPalettes[normalizedUrl] = cleanEntry
            accepted = accepted + 1
        end
    end
end
Config.WallpaperPalettes = Wallpaper.CleanPalettes
Wallpaper.SavedPalette = Config.WallpaperPalettes[Config.WallpaperUrl]
Wallpaper.SavedAccent = Wallpaper.SavedPalette and Wallpaper.readRgbEntry(Wallpaper.SavedPalette.Accent) or nil
Wallpaper.SavedBackground = Wallpaper.SavedPalette and Wallpaper.readRgbEntry(Wallpaper.SavedPalette.Background) or Wallpaper.SavedAccent
if (Config.Theme == "Wallpaper" or Config.WallpaperAutoTheme) and Wallpaper.SavedAccent then
    Wallpaper.applyPaletteToTheme(Wallpaper.SavedAccent, Wallpaper.SavedBackground)
end
saveConfig()

-- Legacy /verify license dialog removed; the unified /activate gate follows.


do
-- AXAHUB license gate. Uses the original AXAHUB key window design with FREE/BUY actions.
-- No Cloudflare or Work.ink API secrets are stored in this client script.
if type(_G.axaHubCleanup) == "function" then
    pcall(_G.axaHubCleanup, true)
end

local AXAHUB_AUTH = {
    active = false,
    sessionToken = nil,
    expiresAt = nil,
    deviceId = nil,
    released = false,
    monitorStarted = false
}
local AXAHUB_LICENSE_API = "https://axahub-license-api.moseevskihnikita0.workers.dev"
local AXAHUB_DEVICE_FILE = "axahub_device.id"
local AXAHUB_LICENSE_FILE = "axahub_license.key"
local AXAHUB_FREE_URL = "https://work.ink/3dyJ/6-hours"
local AXAHUB_BUY_URL = "https://t.me/axagenn"
local AXAHUB_AUTH_BACKGROUND = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTiTEajGU8S5JpVyMN4u_g4EzzVFZvS4lEU_pmhIJlE3oniDmP4GPB-fHc&s=10"

local function axaGetExecutorValue(name)
    -- Executor APIs may be exposed through _G, getgenv(), or the current
    -- chunk environment. Search each available environment without assuming
    -- that all executors publish their functions in the same place.
    local environments = {}
    local seenEnvironments = {}
    local function addEnvironment(environment)
        if type(environment) == "table" and not seenEnvironments[environment] then
            seenEnvironments[environment] = true
            table.insert(environments, environment)
        end
    end

    pcall(function() addEnvironment(_G) end)

    local getEnvironment = nil
    for _, environment in ipairs(environments) do
        if type(environment.getgenv) == "function" then
            getEnvironment = environment.getgenv
            break
        end
    end
    if not getEnvironment then
        pcall(function() getEnvironment = getgenv end)
    end
    if type(getEnvironment) == "function" then
        local ok, environment = pcall(getEnvironment)
        if ok then addEnvironment(environment) end
    end

    local getFunctionEnvironment = nil
    for _, environment in ipairs(environments) do
        if type(environment.getfenv) == "function" then
            getFunctionEnvironment = environment.getfenv
            break
        end
    end
    if not getFunctionEnvironment then
        pcall(function() getFunctionEnvironment = getfenv end)
    end
    if type(getFunctionEnvironment) == "function" then
        pcall(function() addEnvironment(getFunctionEnvironment(0)) end)
        pcall(function() addEnvironment(getFunctionEnvironment(1)) end)
    end

    for _, environment in ipairs(environments) do
        local value = nil
        pcall(function() value = environment[name] end)
        if value ~= nil then return value end

        for _, containerName in ipairs({"syn", "clipboard", "Clipboard"}) do
            local container = nil
            pcall(function() container = environment[containerName] end)
            if type(container) == "table" then
                pcall(function() value = container[name] end)
                if value ~= nil then return value end
            end
        end
    end
    return nil
end

local function axaReadLocalFile(path)
    local readFunction = axaGetExecutorValue("readfile")
    if type(readFunction) ~= "function" then return nil end
    local ok, value = pcall(readFunction, path)
    if ok and type(value) == "string" then return value end
    return nil
end

local function axaWriteLocalFile(path, value)
    local writeFunction = axaGetExecutorValue("writefile")
    if type(writeFunction) ~= "function" then
        return false, "This executor does not expose writefile."
    end
    local ok, err = pcall(writeFunction, path, value)
    if not ok then return false, tostring(err) end
    local saved = axaReadLocalFile(path)
    if saved ~= value then return false, "The local file could not be verified after writing." end
    return true
end

-- Clear only the locally saved AXAHUB license key. The installation ID and
-- server-side license remain untouched. Prefer deleting the file; if the
-- executor has no delete-file API, clear its contents as a safe fallback.
local function axaClearSavedLicenseKey()
    local deleteNames = {"delfile", "deletefile", "removefile"}
    for _, apiName in ipairs(deleteNames) do
        local deleteFunction = axaGetExecutorValue(apiName)
        if type(deleteFunction) == "function" then
            local callOk, callResult = pcall(deleteFunction, AXAHUB_LICENSE_FILE)
            if callOk and callResult ~= false then
                local isFileFunction = axaGetExecutorValue("isfile")
                if type(isFileFunction) == "function" then
                    local checkOk, exists = pcall(isFileFunction, AXAHUB_LICENSE_FILE)
                    if checkOk and exists == false then
                        return true, "deleted"
                    end
                end

                local readFunction = axaGetExecutorValue("readfile")
                if type(readFunction) == "function" then
                    local remaining = axaReadLocalFile(AXAHUB_LICENSE_FILE)
                    if remaining == nil then
                        return true, "deleted"
                    elseif remaining == "" then
                        return true, "cleared"
                    end
                else
                    -- The executor accepted the delete call and provides no
                    -- read API for a secondary verification.
                    return true, "deleted_unverified"
                end
            end
        end
    end

    local writeFunction = axaGetExecutorValue("writefile")
    if type(writeFunction) == "function" then
        local writeOk = pcall(writeFunction, AXAHUB_LICENSE_FILE, "")
        if writeOk then
            local readFunction = axaGetExecutorValue("readfile")
            if type(readFunction) == "function" then
                local remaining = axaReadLocalFile(AXAHUB_LICENSE_FILE)
                if remaining == "" then
                    return true, "cleared"
                end
            else
                return true, "cleared_unverified"
            end
        end
    end

    return false, "This executor does not provide a working delfile/deletefile or writefile API."
end

-- The addon system is initialized after this license-gate scope, so expose a
-- fixed-purpose bridge. It cannot accept an arbitrary path or delete other files.
_G.axaHubClearSavedLicenseKey = function()
    return axaClearSavedLicenseKey()
end

local function axaTrim(value)
    return tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function axaHttpPostJson(path, payload)
    local url = AXAHUB_LICENSE_API .. path
    local body = HttpService:JSONEncode(payload)
    local headers = {
        ["Content-Type"] = "application/json",
        ["Accept"] = "application/json",
        ["Cache-Control"] = "no-store"
    }
    local requestFunctions = {}
    local function addRequest(name, callback)
        if type(callback) ~= "function" then return end
        for _, candidate in ipairs(requestFunctions) do
            if candidate.Callback == callback then return end
        end
        table.insert(requestFunctions, {Name = name, Callback = callback})
    end

    local environment = nil
    local getEnvironment = axaGetExecutorValue("getgenv")
    if type(getEnvironment) == "function" then
        local ok, value = pcall(getEnvironment)
        if ok and type(value) == "table" then environment = value end
    end
    addRequest("request", axaGetExecutorValue("request"))
    addRequest("http_request", axaGetExecutorValue("http_request"))
    if environment then
        addRequest("getgenv.request", environment.request)
        addRequest("getgenv.http_request", environment.http_request)
        if type(environment.syn) == "table" then addRequest("syn.request", environment.syn.request) end
        if type(environment.http) == "table" then addRequest("http.request", environment.http.request) end
    end

    for _, candidate in ipairs(requestFunctions) do
        local optionsList = {
            {Url = url, Method = "POST", Headers = headers, Body = body},
            {url = url, method = "POST", headers = headers, body = body},
            {URL = url, Method = "POST", Headers = headers, Body = body}
        }
        for _, options in ipairs(optionsList) do
            local ok, response = pcall(candidate.Callback, options)
            if ok then
                local responseBody, status = nil, nil
                if type(response) == "string" then
                    responseBody = response
                elseif type(response) == "table" then
                    responseBody = response.Body or response.body or response.ResponseBody
                    status = tonumber(response.StatusCode or response.Status or response.status_code or response.statusCode)
                    if response.Success == false and not status then responseBody = nil end
                end
                if type(responseBody) == "string" then
                    if status and (status < 200 or status >= 300) then
                        return nil, "HTTP " .. tostring(status)
                    end
                    local decodeOk, decoded = pcall(function() return HttpService:JSONDecode(responseBody) end)
                    if decodeOk and type(decoded) == "table" then return decoded end
                    return nil, "The license server returned invalid JSON."
                end
            end
        end
    end

    local requestAsyncOk, response = pcall(function()
        return HttpService:RequestAsync({Url = url, Method = "POST", Headers = headers, Body = body})
    end)
    if requestAsyncOk and type(response) == "table" then
        if response.Success and type(response.Body) == "string" then
            local decodeOk, decoded = pcall(function() return HttpService:JSONDecode(response.Body) end)
            if decodeOk and type(decoded) == "table" then return decoded end
            return nil, "The license server returned invalid JSON."
        end
        return nil, "HTTP " .. tostring(response.StatusCode or "request failed")
    end
    return nil, "No compatible HTTPS request function is available: " .. tostring(response)
end

local function axaGetDeviceId()
    local saved = axaTrim(axaReadLocalFile(AXAHUB_DEVICE_FILE))
    if #saved >= 24 and #saved <= 160 then return saved end
    local generated = HttpService:GenerateGUID(false) .. HttpService:GenerateGUID(false)
    local savedOk, saveError = axaWriteLocalFile(AXAHUB_DEVICE_FILE, generated)
    if not savedOk then return nil, saveError end
    return generated
end

local function axaReasonText(reason, retryAfter)
    if reason == "invalid_key" then return "That key is invalid or has already expired." end
    if reason == "expired" then return "This license has expired." end
    if reason == "revoked" then return "This license has been revoked." end
    if reason == "already_redeemed" then return "This Work.ink key has already been used." end
    if reason == "device_locked" then return "This Work.ink key is permanently bound to another installation." end
    if reason == "already_in_use" then
        local seconds = math.max(1, tonumber(retryAfter) or 1)
        return "This key is active on another device. Close it there and retry in about " .. tostring(seconds) .. " seconds."
    end
    if reason == "workink_unavailable" then return "Work.ink is temporarily unavailable. Please try again." end
    if reason == "client_update_required" then return "Please use the latest AXAHUB script." end
    if reason == "database_error" or reason == "database_unavailable" then return "The license database is temporarily unavailable." end
    return "Could not verify the key. Check your connection and try again."
end

local function axaReleaseSession()
    if AXAHUB_AUTH.released then return end
    AXAHUB_AUTH.released = true
    AXAHUB_AUTH.active = false
    local sessionToken = AXAHUB_AUTH.sessionToken
    AXAHUB_AUTH.sessionToken = nil
    if type(sessionToken) == "string" and #sessionToken >= 32 then
        task.spawn(function()
            pcall(function() axaHttpPostJson("/release", {sessionToken = sessionToken}) end)
        end)
    end
end

local function axaStartLicenseMonitor()
    if AXAHUB_AUTH.monitorStarted then return end
    AXAHUB_AUTH.monitorStarted = true
    task.spawn(function()
        local missedChecks = 0
        while AXAHUB_AUTH.active do
            task.wait(60)
            if not AXAHUB_AUTH.active then break end
            if AXAHUB_AUTH.expiresAt and os.time() >= AXAHUB_AUTH.expiresAt then
                warn("[axaHub] License expired. Shutting down all AXAHUB features.")
                local cleanupFunction = _G.axaHubCleanup
                if type(cleanupFunction) == "function" then pcall(cleanupFunction, true) else axaReleaseSession() end
                break
            end
            local response, requestError = axaHttpPostJson("/heartbeat", {sessionToken = AXAHUB_AUTH.sessionToken})
            if response and response.valid == true then
                missedChecks = 0
                if response.expiresAt ~= nil then AXAHUB_AUTH.expiresAt = tonumber(response.expiresAt) end
            elseif response and response.valid == false then
                warn("[axaHub] License session is no longer valid (" .. tostring(response.reason or "unknown") .. ").")
                local cleanupFunction = _G.axaHubCleanup
                if type(cleanupFunction) == "function" then pcall(cleanupFunction, true) else axaReleaseSession() end
                break
            else
                missedChecks += 1
                if missedChecks >= 3 then
                    warn("[axaHub] License server could not be reached. Shutting down safely: " .. tostring(requestError))
                    local cleanupFunction = _G.axaHubCleanup
                    if type(cleanupFunction) == "function" then pcall(cleanupFunction, true) else axaReleaseSession() end
                    break
                end
                task.wait(8)
            end
        end
        AXAHUB_AUTH.monitorStarted = false
    end)
end

local function axaSetActivated(key, response)
    AXAHUB_AUTH.sessionToken = response.sessionToken
    AXAHUB_AUTH.expiresAt = tonumber(response.expiresAt)
    AXAHUB_AUTH.released = false
    AXAHUB_AUTH.active = true
    local savedOk = axaWriteLocalFile(AXAHUB_LICENSE_FILE, key)
    if not savedOk then
        warn("[axaHub] License is active, but the key could not be saved locally. You may need to enter it next time.")
    end
    axaStartLicenseMonitor()
end

-- Original AXAHUB license window: same backdrop image, card, key field and arrow button.
local AuthGui = create("ScreenGui", nil, {
    Name = "axaHubLicenseGUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999999
})
local AuthParent = CoreGui
pcall(function()
    if type(gethui) == "function" then
        local hiddenGui = gethui()
        if hiddenGui then AuthParent = hiddenGui end
    end
end)
local oldAuthGui = AuthParent:FindFirstChild("axaHubLicenseGUI")
if oldAuthGui then oldAuthGui:Destroy() end
local authParentOk = pcall(function() AuthGui.Parent = AuthParent end)
if not authParentOk then AuthGui.Parent = PlayerGui end

local AuthShade = create("Frame", AuthGui, {
    Name = "BackdropShade",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundColor3 = Color3.fromRGB(3, 5, 13),
    BackgroundTransparency = 0.18,
    BorderSizePixel = 0,
    ZIndex = 1
})
local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
local initialScale = math.clamp(math.min(viewport.X / 560, viewport.Y / 290), 0.70, 1)
local AuthFrame = create("Frame", AuthGui, {
    Name = "MinimalLicenseCard",
    Size = UDim2.fromOffset(520, 250),
    Position = UDim2.new(0.5, -260, 0.5, -125),
    BackgroundColor3 = Color3.fromRGB(8, 11, 23),
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 10
})
addCorner(AuthFrame, 20)
local AuthScale = create("UIScale", AuthFrame, {Scale = initialScale})
local AuthStroke = addStroke(AuthFrame, THEME.Accent, 0.05, 1.8)
local AuthBackground = create("ImageLabel", AuthFrame, {
    Name = "ArtworkBackground",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundTransparency = 1,
    Image = "",
    ImageTransparency = 0.40,
    ScaleType = Enum.ScaleType.Crop,
    BorderSizePixel = 0,
    ZIndex = 10
})
addCorner(AuthBackground, 20)
local AuthImageShade = create("Frame", AuthFrame, {
    Name = "ArtworkShade",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundColor3 = Color3.fromRGB(5, 8, 18),
    BackgroundTransparency = 0.17,
    BorderSizePixel = 0,
    ZIndex = 11
})
addCorner(AuthImageShade, 20)
local AuthEnterLabel = create("TextLabel", AuthFrame, {
    Name = "EnterKeyLabel",
    Size = UDim2.new(1, -56, 0, 36),
    Position = UDim2.new(0, 28, 0, 62),
    BackgroundTransparency = 1,
    Text = "ENTER KEY",
    TextColor3 = Color3.fromRGB(250, 250, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 23,
    TextXAlignment = Enum.TextXAlignment.Center,
    TextYAlignment = Enum.TextYAlignment.Center,
    ZIndex = 22
})
local AuthInputShell = create("Frame", AuthFrame, {
    Name = "InputShell",
    Size = UDim2.new(1, -56, 0, 58),
    Position = UDim2.fromOffset(28, 116),
    BackgroundColor3 = Color3.fromRGB(7, 11, 25),
    BackgroundTransparency = 0.10,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 22
})
addCorner(AuthInputShell, 13)
local AuthInputStroke = addStroke(AuthInputShell, Color3.fromRGB(109, 119, 164), 0.30, 1.2)
local AuthKeyBox = create("TextBox", AuthInputShell, {
    Name = "LicenseKey",
    Size = UDim2.new(1, -76, 1, 0),
    Position = UDim2.fromOffset(15, 0),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "",
    TextColor3 = Color3.fromRGB(248, 249, 255),
    PlaceholderColor3 = Color3.fromRGB(130, 140, 169),
    Font = Enum.Font.Code,
    TextSize = 14,
    TextWrapped = false,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center,
    ZIndex = 24
})
local AuthButton = create("TextButton", AuthInputShell, {
    Name = "VerifyButton",
    Size = UDim2.fromOffset(42, 42),
    Position = UDim2.new(1, -50, 0, 8),
    BackgroundColor3 = THEME.Accent,
    BorderSizePixel = 0,
    Text = "→",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 24,
    AutoButtonColor = false,
    ZIndex = 26
})
addCorner(AuthButton, 11)
local AuthButtonGradient = addGradient(AuthButton, Color3.fromRGB(116, 68, 238), Color3.fromRGB(38, 176, 218), 0)
local AuthButtonStroke = addStroke(AuthButton, Color3.fromRGB(203, 178, 255), 0.48, 1)

-- The two added buttons use the same rounded, glowing visual language as the original arrow button.
local function makeAuthLinkButton(name, label, position, baseColor, gradientA, gradientB)
    local button = create("TextButton", AuthFrame, {
        Name = name,
        Size = UDim2.fromOffset(132, 32),
        Position = position,
        BackgroundColor3 = baseColor,
        BorderSizePixel = 0,
        Text = label,
        TextColor3 = Color3.fromRGB(250, 250, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
        ZIndex = 26
    })
    addCorner(button, 10)
    local gradient = addGradient(button, gradientA, gradientB, 0)
    local stroke = addStroke(button, Color3.fromRGB(203, 178, 255), 0.55, 1)
    return button, gradient, stroke
end
local AuthFreeButton, AuthFreeGradient, AuthFreeStroke = makeAuthLinkButton(
    "FreeButton", "FREE", UDim2.fromOffset(112, 190), Color3.fromRGB(24, 92, 83),
    Color3.fromRGB(35, 139, 113), Color3.fromRGB(31, 91, 137)
)
local AuthBuyButton, AuthBuyGradient, AuthBuyStroke = makeAuthLinkButton(
    "BuyButton", "BUY", UDim2.fromOffset(276, 190), THEME.Accent,
    Color3.fromRGB(116, 68, 238), Color3.fromRGB(38, 176, 218)
)
local AuthNotice = create("TextLabel", AuthFrame, {
    Name = "AuthNotice",
    Size = UDim2.new(1, -36, 0, 18),
    Position = UDim2.fromOffset(18, 226),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = Color3.fromRGB(170, 224, 202),
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Center,
    TextYAlignment = Enum.TextYAlignment.Center,
    Visible = false,
    ZIndex = 27
})

local AuthParticles = {}
for index = 1, 9 do
    local particle = create("Frame", AuthFrame, {
        Name = "AmbientParticle" .. index,
        Size = UDim2.fromOffset(index % 3 == 0 and 4 or 3, index % 3 == 0 and 4 or 3),
        Position = UDim2.new(0, 24 + ((index * 53) % 470), 0, 24 + ((index * 19) % 194)),
        BackgroundColor3 = index % 2 == 0 and Color3.fromRGB(121, 218, 255) or Color3.fromRGB(190, 151, 255),
        BackgroundTransparency = 0.34,
        BorderSizePixel = 0,
        ZIndex = 18
    })
    addCorner(particle, 4)
    table.insert(AuthParticles, particle)
end

local noticeRevision = 0
local function showAuthNotice(message, color)
    noticeRevision += 1
    local currentRevision = noticeRevision
    AuthNotice.Text = tostring(message or "")
    AuthNotice.TextColor3 = color or Color3.fromRGB(170, 224, 202)
    AuthNotice.Visible = AuthNotice.Text ~= ""
    task.delay(2.8, function()
        if noticeRevision == currentRevision and AuthNotice and AuthNotice.Parent then
            AuthNotice.Visible = false
        end
    end)
end

local function setAuthStatus(message, color)
    if AuthInputStroke and AuthInputStroke.Parent then
        local targetColor = color or Color3.fromRGB(109, 119, 164)
        TweenService:Create(AuthInputStroke, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Color = targetColor,
            Transparency = 0.05,
            Thickness = 1.9
        }):Play()
    end
    if message and message ~= "" then showAuthNotice(message, color) end
end

local function setAuthEntryVisible(visible)
    AuthInputShell.Visible = visible
    AuthButton.Visible = visible
    AuthFreeButton.Visible = visible
    AuthBuyButton.Visible = visible
    AuthEnterLabel.Text = visible and "ENTER KEY" or "CHECKING LICENSE..."
end

local function axaCopyLink(url)
    -- Clipboard APIs differ by executor. The supported names below include
    -- common global, Synapse-style, and Clipboard-library variants.
    local writers = {}
    local readers = {}
    local seenWriters = {}
    local seenReaders = {}

    local function addWriter(callback, owner)
        if type(callback) == "function" and not seenWriters[callback] then
            seenWriters[callback] = true
            table.insert(writers, {callback = callback, owner = owner})
        end
    end
    local function addReader(callback, owner)
        if type(callback) == "function" and not seenReaders[callback] then
            seenReaders[callback] = true
            table.insert(readers, {callback = callback, owner = owner})
        end
    end

    -- Resolve the actual runtime globals (including aliases used by some executors).
    for _, name in ipairs({
        "setclipboard", "toclipboard", "writeclipboard", "set_clipboard",
        "syn_clipboard_set", "clipboard_set"
    }) do
        addWriter(axaGetExecutorValue(name))
    end
    for _, name in ipairs({"getclipboard", "readclipboard", "get_clipboard", "syn_clipboard_get", "clipboard_get"}) do
        addReader(axaGetExecutorValue(name))
    end

    local synApi = axaGetExecutorValue("syn")
    if type(synApi) == "table" then
        addWriter(synApi.write_clipboard, synApi)
        addWriter(synApi.setclipboard, synApi)
        addWriter(synApi.clipboard_set, synApi)
        addReader(synApi.read_clipboard, synApi)
        addReader(synApi.getclipboard, synApi)
        addReader(synApi.clipboard_get, synApi)
    end

    local clipboardApi = axaGetExecutorValue("clipboard")
    if type(clipboardApi) == "table" then
        addWriter(clipboardApi.set, clipboardApi)
        addWriter(clipboardApi.write, clipboardApi)
        addReader(clipboardApi.get, clipboardApi)
        addReader(clipboardApi.read, clipboardApi)
    end

    local capitalClipboardApi = axaGetExecutorValue("Clipboard")
    if type(capitalClipboardApi) == "table" then
        addWriter(capitalClipboardApi.set, capitalClipboardApi)
        addWriter(capitalClipboardApi.write, capitalClipboardApi)
        addReader(capitalClipboardApi.get, capitalClipboardApi)
        addReader(capitalClipboardApi.read, capitalClipboardApi)
    end

    local function callApi(entry, value)
        local ok, result = pcall(entry.callback, value)
        if ok and result ~= false then return true end
        -- A few table-based APIs are methods and expect their table as self.
        if entry.owner then
            local methodOk, methodResult = pcall(entry.callback, entry.owner, value)
            if methodOk and methodResult ~= false then return true end
        end
        return false
    end

    local function verifyClipboard(expected)
        if #readers == 0 then return nil end
        for _, reader in ipairs(readers) do
            local ok, value = pcall(reader.callback)
            if not ok and reader.owner then
                ok, value = pcall(reader.callback, reader.owner)
            end
            if ok then return tostring(value or "") == expected end
        end
        return nil
    end

    for _, writer in ipairs(writers) do
        if callApi(writer, url) then
            local verified = verifyClipboard(url)
            if verified ~= false then
                showAuthNotice("Link copied! Paste it into your browser.", Color3.fromRGB(170, 224, 202))
                return true
            end
        end
    end

    showAuthNotice("Copy failed: this executor has no working clipboard API.", Color3.fromRGB(255, 192, 92))
    return false
end

local activationBusy = false
local function axaTryActivate(rawKey, fromAutoLoad)
    if activationBusy or AXAHUB_AUTH.active then return end
    if type(AXAHUB_AUTH.deviceId) ~= "string" or #AXAHUB_AUTH.deviceId < 24 then
        setAuthEntryVisible(true)
        setAuthStatus("Device ID could not be saved. Enable local file access in the executor and restart.", THEME.Warning)
        return
    end
    local key = axaTrim(rawKey)
    if #key < 8 or #key > 128 then
        setAuthStatus("Enter a valid license key.", THEME.Warning)
        AuthKeyBox:CaptureFocus()
        return
    end
    activationBusy = true
    AuthButton.Active = false
    AuthButton.Text = "…"
    if not fromAutoLoad then AuthEnterLabel.Text = "CHECKING LICENSE..." end
    setAuthStatus("Checking license...", Color3.fromRGB(195, 205, 235))

    task.spawn(function()
        local response, requestError = axaHttpPostJson("/activate", {
            key = key,
            deviceId = AXAHUB_AUTH.deviceId
        })
        if response and response.valid == true and type(response.sessionToken) == "string" then
            axaSetActivated(key, response)
            pcall(function() AuthGui:Destroy() end)
            return
        end

        local reason = response and response.reason or "network_error"
        local message = reason == "network_error"
            and ("Could not reach the license server: " .. tostring(requestError or "unknown network error"))
            or axaReasonText(reason, response and response.retryAfterSeconds)
        if fromAutoLoad and reason ~= "network_error" then
            axaWriteLocalFile(AXAHUB_LICENSE_FILE, "")
        end
        activationBusy = false
        AuthButton.Active = true
        AuthButton.Text = "→"
        AuthKeyBox.Text = key
        setAuthEntryVisible(true)
        setAuthStatus(message, reason == "network_error" and THEME.Warning or THEME.Danger)
    end)
end

trackConnection(AuthKeyBox.Focused:Connect(function()
    TweenService:Create(AuthInputStroke, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Color = THEME.AccentLight, Transparency = 0.05, Thickness = 1.8
    }):Play()
end))
trackConnection(AuthKeyBox.FocusLost:Connect(function(enterPressed)
    TweenService:Create(AuthInputStroke, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Color = Color3.fromRGB(109, 119, 164), Transparency = 0.36, Thickness = 1.1
    }):Play()
    if enterPressed and not activationBusy and not AXAHUB_AUTH.active then
        axaTryActivate(AuthKeyBox.Text, false)
    end
end))
trackConnection(AuthButton.MouseEnter:Connect(function()
    if not activationBusy and not AXAHUB_AUTH.active then
        TweenService:Create(AuthButton, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = Color3.fromRGB(151, 104, 255)
        }):Play()
        TweenService:Create(AuthButtonStroke, TweenInfo.new(0.16), {Transparency = 0.12}):Play()
    end
end))
trackConnection(AuthButton.MouseLeave:Connect(function()
    TweenService:Create(AuthButton, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundColor3 = THEME.Accent
    }):Play()
    TweenService:Create(AuthButtonStroke, TweenInfo.new(0.18), {Transparency = 0.48}):Play()
end))
trackConnection(AuthFreeButton.MouseButton1Click:Connect(function() axaCopyLink(AXAHUB_FREE_URL) end))
trackConnection(AuthBuyButton.MouseButton1Click:Connect(function() axaCopyLink(AXAHUB_BUY_URL) end))
trackConnection(AuthButton.MouseButton1Click:Connect(function() axaTryActivate(AuthKeyBox.Text, false) end))

for _, linkButton in ipairs({AuthFreeButton, AuthBuyButton}) do
    trackConnection(linkButton.MouseEnter:Connect(function()
        TweenService:Create(linkButton, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0.08
        }):Play()
    end))
    trackConnection(linkButton.MouseLeave:Connect(function()
        TweenService:Create(linkButton, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0
        }):Play()
    end))
end

-- Original entrance, border pulse, particles and artwork background.
AuthFrame.Position = UDim2.new(0.5, -260, 0.5, -108)
AuthScale.Scale = initialScale * 0.90
AuthShade.BackgroundTransparency = 1
TweenService:Create(AuthShade, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
    BackgroundTransparency = 0.18
}):Play()
TweenService:Create(AuthFrame, TweenInfo.new(0.58, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
    Position = UDim2.new(0.5, -260, 0.5, -125)
}):Play()
TweenService:Create(AuthScale, TweenInfo.new(0.62, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Scale = initialScale
}):Play()
local strokePulse = TweenService:Create(AuthStroke, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
    Color = Color3.fromRGB(55, 207, 240), Transparency = 0.12, Thickness = 2.4
})
strokePulse:Play()
TweenService:Create(AuthButtonGradient, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
    Rotation = 180
}):Play()
for index, particle in ipairs(AuthParticles) do
    TweenService:Create(particle, TweenInfo.new(1.25 + (index * 0.17), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        BackgroundTransparency = 0.82,
        Position = particle.Position + UDim2.fromOffset((index % 2 == 0) and 7 or -7, (index % 3 == 0) and -9 or 9)
    }):Play()
end
task.spawn(function()
    local ok, assetUri = pcall(Wallpaper.getAsset, AXAHUB_AUTH_BACKGROUND, false)
    if ok and type(assetUri) == "string" and AuthBackground and AuthBackground.Parent then
        AuthBackground.Image = assetUri
        AuthBackground.ImageTransparency = 1
        TweenService:Create(AuthBackground, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            ImageTransparency = 0.40
        }):Play()
    elseif not ok then
        warn("[AXAHUB License] Background image could not be loaded: " .. tostring(assetUri))
    end
end)

local deviceId = axaGetDeviceId()
if not deviceId then
    -- Keep the complete key-entry panel visible even when this executor cannot
    -- persist the installation ID. Activation will show a small status message.
    AuthEnterLabel.Text = "ENTER KEY"
    setAuthEntryVisible(true)
else
    AXAHUB_AUTH.deviceId = deviceId
    local savedKey = axaTrim(axaReadLocalFile(AXAHUB_LICENSE_FILE))
    if #savedKey > 0 then
        setAuthEntryVisible(false)
        task.spawn(function()
            axaTryActivate(savedKey, true)
        end)
    else
        setAuthEntryVisible(true)
    end
end

-- Do not create the main AXAHUB interface until the license has been accepted.
while not AXAHUB_AUTH.active do task.wait(0.2) end
_G.axaHubReleaseSession = axaReleaseSession
end

-- End AXAHUB license gate.

local oldCoreGui = CoreGui:FindFirstChild("axaHubGUI")
if oldCoreGui then
    oldCoreGui:Destroy()
end
local oldPlayerGui = PlayerGui:FindFirstChild("axaHubGUI")
if oldPlayerGui then
    oldPlayerGui:Destroy()
end

local ScreenGui = create("ScreenGui", nil, {
    Name = "axaHubGUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 1000000
})
local GuiParent = CoreGui
if type(gethui) == "function" then
    local ok, result = pcall(gethui)
    if ok and result then
        GuiParent = result
    end
end
local previousGui = GuiParent:FindFirstChild("axaHubGUI")
if previousGui then
    previousGui:Destroy()
end
local guiParented = pcall(function()
    ScreenGui.Parent = GuiParent
end)
if not guiParented then
    ScreenGui.Parent = PlayerGui
end

RuntimeActions.TracerLayer = create("Frame", ScreenGui, {
    Name = "TracerLayer",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Active = false,
    Selectable = false,
    ZIndex = 1
})

local MainFrame = create("Frame", ScreenGui, {
    Name = "MainFrame",
    Size = UDim2.fromOffset(({480, 640, 800})[Config.WindowSize], ({310, 420, 560})[Config.WindowSize]),
    Position = LastPosition,
    BackgroundColor3 = THEME.Background,
    BackgroundTransparency = Config.GlassEnabled and 0.08 or 0,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 20,
    Active = false,
    Selectable = false
})
addCorner(MainFrame, 12)

Wallpaper.Image = create("ImageLabel", MainFrame, {
    Name = "WallpaperImage",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundTransparency = 1,
    Image = "",
    ScaleType = Enum.ScaleType.Crop,
    ImageTransparency = 0.04,
    Visible = false,
    Active = false,
    ZIndex = 1
})
Wallpaper.Shade = create("Frame", MainFrame, {
    Name = "WallpaperShade",
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(0, 0),
    BackgroundColor3 = THEME.Background,
    BackgroundTransparency = 0.38,
    BorderSizePixel = 0,
    Visible = false,
    Active = false,
    ZIndex = 1
})

local MainScale = create("UIScale", MainFrame, {
    Scale = 1
})
do
    local camera = workspace.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        MainFrame.Size = UDim2.fromOffset(
            math.min(MainFrame.Size.X.Offset, math.max(320, viewport.X - 24)),
            math.min(MainFrame.Size.Y.Offset, math.max(240, viewport.Y - 24))
        )
    end
    LastPosition = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
    MainFrame.Position = LastPosition
end

local TopBar = create("Frame", MainFrame, {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = THEME.Surface,
    BackgroundTransparency = Config.GlassEnabled and 0.20 or 0,
    BorderSizePixel = 0
})
addPadding(TopBar, 20, 16, 0, 0)

local BrandMark = create("Frame", TopBar, {
    Size = UDim2.fromOffset(36, 36),
    Position = UDim2.new(0, 0, 0.5, -18),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 2
})
addCorner(BrandMark, 8)
Wallpaper.BrandOuterStroke = nil
Wallpaper.BrandInnerStroke = nil
local BrandLetter = create("TextLabel", BrandMark, {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "A",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBlack,
    TextSize = 19,
    ZIndex = 3
})
local BrandImage = create("ImageLabel", BrandMark, {
    Name = "BrandImage",
    Size = UDim2.new(1, -2, 1, -2),
    Position = UDim2.fromOffset(1, 1),
    BackgroundTransparency = 1,
    Image = "",
    ScaleType = Enum.ScaleType.Fit,
    ResampleMode = Enum.ResamplerMode.Default,
    ImageColor3 = Color3.new(1, 1, 1),
    ImageTransparency = 0,
    Visible = false,
    ClipsDescendants = true,
    ZIndex = 3
})
addCorner(BrandImage, 2)
Wallpaper.BrandMark = BrandMark
Wallpaper.BrandLetter = BrandLetter
Wallpaper.BrandImage = BrandImage
Wallpaper.getAdaptiveBrandColor = function()

    local source = (Config.Theme == "Wallpaper" and (Wallpaper.SavedBackground or Wallpaper.SavedAccent or THEME.Accent)) or THEME.SurfaceAlt
    if typeof(source) ~= "Color3" then source = THEME.SurfaceAlt end
    local function linear(channel)
        if channel <= 0.04045 then return channel / 12.92 end
        return ((channel + 0.055) / 1.055) ^ 2.4
    end
    local luminance = 0.2126 * linear(source.R) + 0.7152 * linear(source.G) + 0.0722 * linear(source.B)
    local hue, saturation, value = source:ToHSV()
    if luminance >= 0.68 then
        return Color3.fromRGB(88, 94, 106) 
    elseif luminance <= 0.18 then
        return Color3.fromRGB(230, 233, 241) 
    elseif saturation >= 0.18 then
        
        return Color3.fromHSV((hue + 0.5) % 1, math.clamp(saturation * 0.62, 0.24, 0.58), math.clamp(value * 0.82, 0.42, 0.78))
    end
    return Wallpaper.getContrastColor(source)
end

Wallpaper.updateBrandAppearance = function()
    local iconColor = Wallpaper.getAdaptiveBrandColor()
    if Wallpaper.BrandMark then
        Wallpaper.BrandMark.BackgroundTransparency = 1
        Wallpaper.BrandMark.BackgroundColor3 = Color3.new(1, 1, 1)
    end
    if Wallpaper.BrandImage then
        Wallpaper.BrandImage.ImageColor3 = Color3.new(1, 1, 1)
        Wallpaper.BrandImage.ImageTransparency = 0
    end
    if Wallpaper.BrandLetter then
        Wallpaper.BrandLetter.TextColor3 = iconColor
    end
end
task.spawn(function()
    local ok, assetUri, imageBytes, mime, cachePath, loadError =
        pcall(Wallpaper.getAsset, Wallpaper.IconUrl, false)
    if not ok then
        loadError = assetUri
        assetUri = nil
    end
    if type(assetUri) == "string" and assetUri ~= "" and not IsDestroyed
        and BrandImage and BrandImage.Parent then
        BrandImage.Image = assetUri
        BrandImage.Visible = true
        BrandLetter.Visible = false
        if Wallpaper.updateBrandAppearance then Wallpaper.updateBrandAppearance() end
    elseif not IsDestroyed then
        warn("[axaHub] Brand icon could not be loaded: " .. tostring(loadError or
            "image download or local asset loading is unavailable; the text logo remains visible"))
    end
end)

local TitleLabel = create("TextLabel", TopBar, {
    Size = UDim2.new(0, 230, 1, 0),
    Position = UDim2.new(0, 46, 0, 0),
    BackgroundTransparency = 1,
    Text = "AXAHUB",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextStrokeColor3 = Color3.fromRGB(5, 7, 12),
    TextStrokeTransparency = 0.58
})

local CloseButton = create("TextButton", TopBar, {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -8, 0, 8),
    AnchorPoint = Vector2.new(1, 0),
    BackgroundColor3 = THEME.SurfaceAlt,
    BackgroundTransparency = 0.08,
    Text = "×",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    AutoButtonColor = false,
    Modal = false
})
addCorner(CloseButton, 10)
trackConnection(CloseButton.MouseEnter:Connect(function()
    animate(CloseButton, 0.14, {BackgroundColor3 = THEME.Danger, TextColor3 = Color3.new(1, 1, 1)})
end))
trackConnection(CloseButton.MouseLeave:Connect(function()
    animate(CloseButton, 0.16, {BackgroundColor3 = THEME.SurfaceAlt, TextColor3 = THEME.Muted})
end))

local Sidebar = create("Frame", MainFrame, {
    Name = "Sidebar",
    Size = UDim2.new(0, 126, 1, -45),
    Position = UDim2.new(0, 0, 0, 45),
    BackgroundColor3 = THEME.Surface,
    BackgroundTransparency = Config.GlassEnabled and 0.18 or 0,
    BorderSizePixel = 0
})
local NavHolder = create("ScrollingFrame", Sidebar, {
    Name = "NavigationScroll",
    Size = UDim2.new(1, -12, 1, -12),
    Position = UDim2.new(0, 6, 0, 6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = THEME.Accent,
    ScrollBarImageTransparency = 0.22,
    ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
    Active = true
})

local SidebarList = create("UIListLayout", NavHolder, {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center
})
trackConnection(SidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    if NavHolder and NavHolder.Parent then
        NavHolder.CanvasSize = UDim2.new(0, 0, 0, SidebarList.AbsoluteContentSize.Y + 10)
    end
end))

local ContentArea = create("Frame", MainFrame, {
    Name = "ContentArea",
    Size = UDim2.new(1, -140, 1, -58),
    Position = UDim2.new(0, 134, 0, 52),
    BackgroundColor3 = THEME.Background,
    BackgroundTransparency = Config.GlassEnabled and 0.72 or 0,
    BorderSizePixel = 0
})

Wallpaper.Loaded = false
Wallpaper.LoadedUrl = nil
Wallpaper.Bytes = nil
Wallpaper.Mime = nil
Wallpaper.RequestToken = 0
Wallpaper.Loading = false
Wallpaper.PaletteRunning = false
Wallpaper.getMainFrameTransparency = function()
    if Config.WallpaperEnabled and Wallpaper.Loaded then return 1 end
    return Config.GlassEnabled and 0.08 or 0
end
Wallpaper.getTopBarTransparency = function()
    return Config.GlassEnabled and 0.20 or 0
end
Wallpaper.refreshBackdrop = function(useTween)
    local showWallpaper = Config.WallpaperEnabled == true and Wallpaper.Loaded == true
    Wallpaper.BackdropToken = (Wallpaper.BackdropToken or 0) + 1
    local token = Wallpaper.BackdropToken
    Wallpaper.Shade.BackgroundColor3 = THEME.Background
    if showWallpaper then
        Wallpaper.Image.Visible = true
        Wallpaper.Shade.Visible = true
        if useTween and Config.AnimationsEnabled then
            Wallpaper.Image.ImageTransparency = 1
            Wallpaper.Shade.BackgroundTransparency = 1
            animate(Wallpaper.Image, 0.34, {ImageTransparency = 0.04}, Enum.EasingStyle.Quint)
            animate(Wallpaper.Shade, 0.34, {BackgroundTransparency = Config.GlassEnabled and 0.55 or 0}, Enum.EasingStyle.Quint)
        else
            Wallpaper.Image.ImageTransparency = 0.04
            Wallpaper.Shade.BackgroundTransparency = Config.GlassEnabled and 0.55 or 0
        end
    elseif useTween and Config.AnimationsEnabled and (Wallpaper.Image.Visible or Wallpaper.Shade.Visible) then
        local fade = animate(Wallpaper.Image, 0.24, {ImageTransparency = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        animate(Wallpaper.Shade, 0.24, {BackgroundTransparency = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        if fade then
            fade.Completed:Connect(function()
                if Wallpaper.BackdropToken == token and not (Config.WallpaperEnabled and Wallpaper.Loaded) then
                    Wallpaper.Image.Visible = false
                    Wallpaper.Shade.Visible = false
                end
            end)
        else
            Wallpaper.Image.Visible = false
            Wallpaper.Shade.Visible = false
        end
    else
        Wallpaper.Image.Visible = false
        Wallpaper.Shade.Visible = false
    end
    local mainTransparency = Config.GlassEnabled and 0.08 or 0
    local topTransparency = Wallpaper.getTopBarTransparency()
    local sideTransparency = Config.GlassEnabled and 0.18 or 0
    local contentTransparency = Config.GlassEnabled and 0.72 or 0
    ContentArea.BackgroundColor3 = THEME.Background
    if useTween and Config.AnimationsEnabled then
        animate(MainFrame, 0.28, {BackgroundTransparency = mainTransparency}, Enum.EasingStyle.Quint)
        animate(TopBar, 0.28, {BackgroundTransparency = topTransparency}, Enum.EasingStyle.Quint)
        animate(Sidebar, 0.28, {BackgroundTransparency = sideTransparency}, Enum.EasingStyle.Quint)
        animate(ContentArea, 0.28, {BackgroundTransparency = contentTransparency}, Enum.EasingStyle.Quint)
    else
        MainFrame.BackgroundTransparency = mainTransparency
        TopBar.BackgroundTransparency = topTransparency
        Sidebar.BackgroundTransparency = sideTransparency
        ContentArea.BackgroundTransparency = contentTransparency
    end
end

Wallpaper.applyGlassToUi = function(useTween)
    if not ScreenGui then return end
    for _, object in ipairs(ScreenGui:GetDescendants()) do
        if object:IsA("GuiObject") and object ~= Wallpaper.Image and object ~= Wallpaper.Shade
            and object ~= MainFrame and object ~= TopBar and object ~= Sidebar and object ~= ContentArea then
            local current = object.BackgroundTransparency

            if current < 0.999 then
                local target = 0
                if Config.GlassEnabled then
                    local color = object.BackgroundColor3
                    if color == THEME.SurfaceAlt then
                        target = 0.16
                    elseif color == THEME.Surface then
                        target = 0.18
                    elseif color == THEME.SurfaceHover then
                        target = 0.12
                    else
                        target = 0.10
                    end
                end
                if useTween and Config.AnimationsEnabled then
                    animate(object, 0.24, {BackgroundTransparency = target}, Enum.EasingStyle.Quint)
                else
                    object.BackgroundTransparency = target
                end
            end
        end
    end
end

local ToastLayer = create("Frame", ScreenGui, {
    Name = "ToastLayer",
    Size = UDim2.fromOffset(320, 220),
    Position = UDim2.new(1, -336, 1, -236),
    BackgroundTransparency = 1
})
create("UIListLayout", ToastLayer, {
    Padding = UDim.new(0, 8),
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    SortOrder = Enum.SortOrder.LayoutOrder
})

local function pushActivity(message, kind)
    table.insert(ActivityEntries, 1, {
        message = tostring(message),
        kind = kind or "info",
        time = os.date("%H:%M:%S")
    })
    while #ActivityEntries > 120 do
        table.remove(ActivityEntries)
    end
    if RefreshActivityLog and ActiveTabName == "Activity" then
        pcall(RefreshActivityLog)
    end
end

local function notify(message, kind)
    message = tostring(message)
    if IsDestroyed then
        return
    end
    pushActivity(message, kind)
    local color = kind == "error" and THEME.Danger or kind == "success" and THEME.Success or kind == "warning" and THEME.Warning or THEME.AccentLight
    local toast = create("Frame", ToastLayer, {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = THEME.SurfaceAlt,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0
    })
    addCorner(toast, 10)
    addStroke(toast, color, 0.45, 1)
    create("Frame", toast, {
        Size = UDim2.new(0, 3, 1, -14),
        Position = UDim2.new(0, 8, 0, 7),
        BackgroundColor3 = color,
        BorderSizePixel = 0
    })
    create("TextLabel", toast, {
        Size = UDim2.new(1, -28, 1, 0),
        Position = UDim2.new(0, 20, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(message),
        TextColor3 = THEME.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    toast.BackgroundTransparency = 1
    if Config.AnimationsEnabled then
        animate(toast, 0.2, {BackgroundTransparency = 0.04}, Enum.EasingStyle.Quart)
    else
        toast.BackgroundTransparency = 0.04
    end
    task.delay(2.8, function()
        if toast.Parent then
            local fade = animate(toast, 0.18, {BackgroundTransparency = 1})
            if fade then
                fade.Completed:Connect(function()
                    if toast.Parent then
                        toast:Destroy()
                    end
                end)
            else
                toast:Destroy()
            end
        end
    end)
end

RuntimeActions.Notify = notify
if RuntimeActions.StorageWriteFailed and not RuntimeActions.StorageWarningShown then
    RuntimeActions.StorageWarningShown = true
    notify("Local settings/data could not be saved. Check executor writefile permissions/support.", "warning")
elseif type(readfile) ~= "function" or type(isfile) ~= "function" then
    notify("Local settings may not reload after restart: readfile/isfile is unavailable.", "warning")
end

local function makePageHeader(parent, heading, description)
    return create("TextLabel", parent, {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        Text = heading,
        TextColor3 = THEME.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 22,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    })
end

local TabCounter = 0
local AddonTabDivider = nil

local function createTab(tabName, glyph, description, ownerName, displayTitle)
    if Tabs[tabName] then
        return Tabs[tabName].Page
    end
    TabCounter = TabCounter + 1
    if ownerName and not AddonTabDivider then
        AddonTabDivider = create("Frame", NavHolder, {
            Name = "AddonTabsDivider",
            Size = UDim2.new(1, -12, 0, 2),
            Position = UDim2.fromOffset(6, 0),
            BackgroundColor3 = THEME.Border,
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            LayoutOrder = TabCounter
        })
        addCorner(AddonTabDivider, 2)
        TabCounter = TabCounter + 1
    end
    local button = create("TextButton", NavHolder, {
        Name = tabName .. "TabButton",
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = THEME.SurfaceAlt,
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Visible = Config.HiddenTabs[tabName] ~= true,
        LayoutOrder = TabCounter
    })
    addCorner(button, 7)
    local indicator = create("Frame", button, {
        Size = UDim2.new(0, 3, 0, 0),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = THEME.AccentLight,
        BorderSizePixel = 0
    })
    addCorner(indicator, 2)
    local glyphBadge = create("Frame", button, {
        Size = UDim2.fromOffset(25, 25),
        Position = UDim2.new(0, 4, 0.5, -12),
        BackgroundColor3 = THEME.SurfaceAlt,
        BorderSizePixel = 0
    })
    addCorner(glyphBadge, 7)
    addStroke(glyphBadge, THEME.Border, 0.55, 1)
    create("TextLabel", glyphBadge, {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = glyph or "*",
        TextColor3 = THEME.AccentLight,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Center
    })
    local label = create("TextLabel", button, {
        Size = UDim2.new(1, -38, 1, 0),
        Position = UDim2.new(0, 34, 0, 0),
        BackgroundTransparency = 1,
        Text = displayTitle or tabName,
        TextColor3 = THEME.Muted,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    local page = create("ScrollingFrame", ContentArea, {
        Name = tabName .. "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = THEME.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false
    })
    addPadding(page, 2, 7, 2, 8)
    local pageLayout = create("UIListLayout", page, {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder
    })
    local tabConnections = {}
    table.insert(tabConnections, pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if page.Parent then
            page.CanvasSize = UDim2.new(0, 0, 0, pageLayout.AbsoluteContentSize.Y + 18)
        end
    end))
    Tabs[tabName] = {
        Id = tabName,
        Owner = ownerName,
        DisplayName = displayTitle or tabName,
        Button = button,
        Label = label,
        Indicator = indicator,
        Page = page,
        Description = description,
        Connections = tabConnections
    }
    TabButtons[tabName] = button
    table.insert(tabConnections, button.MouseButton1Click:Connect(function()
        if button.Visible then
            for name, data in pairs(Tabs) do
                data.Page.Visible = false
                animate(data.Button, 0.16, {BackgroundTransparency = 1})
                animate(data.Label, 0.16, {TextColor3 = THEME.Muted})
                animate(data.Indicator, 0.16, {
                    Size = UDim2.new(0, 3, 0, 0),
                    Position = UDim2.new(0, 0, 0.5, 0)
                })
            end
            page.Visible = true
            page.Position = UDim2.new(0, 12, 0, 0)
            animate(page, 0.24, {Position = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Quart)
            ActiveTabName = tabName
            animate(button, 0.18, {BackgroundTransparency = 0.1})
            animate(label, 0.18, {TextColor3 = THEME.Text})
            animate(indicator, 0.22, {
                Size = UDim2.new(0, 3, 0, 18),
                Position = UDim2.new(0, 0, 0.5, -9)
            }, Enum.EasingStyle.Back)
        end
    end))
    return page
end

local MainPage = createTab("Main", "M", "Movement, character controls and quick utilities")
local TeleportPage = createTab("Teleports", "T", "Save locations and manage player destinations")
local EspPage = createTab("ESP", "E", "Visual indicators and player highlighting")
local PerformancePage = createTab("Performance", "F", "Reversible local visual cleanup and performance options")
local AddonsPage = createTab("Addons", "A", "Manage your saved extensions")
local ActivityPage = createTab("Activity", "L", "Recent actions, warnings and diagnostics")
local SettingsPage = createTab("Settings", "S", "Interface preferences and visibility")

local function selectTab(tabName)
    local tab = Tabs[tabName]
    if not tab or not tab.Button.Visible then
        tab = nil
        for _, name in ipairs({"Main", "Teleports", "ESP", "Performance", "Addons", "Activity", "Settings"}) do
            local candidate = Tabs[name]
            if candidate and candidate.Button.Visible then
                tabName = name
                tab = candidate
                break
            end
        end
    end
    if tab then
        if ActiveTabName ~= tabName then
            for name, data in pairs(Tabs) do
                data.Page.Visible = name == tabName
                if name == tabName then
                    data.Page.Position = UDim2.new(0, 12, 0, 0)
                    animate(data.Page, 0.24, {Position = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Quart)
                end
                data.Button.BackgroundTransparency = name == tabName and 0.1 or 1
                data.Label.TextColor3 = name == tabName and THEME.Text or THEME.Muted
                data.Indicator.Size = name == tabName and UDim2.new(0, 3, 0, 18) or UDim2.new(0, 3, 0, 0)
                data.Indicator.Position = name == tabName and UDim2.new(0, 0, 0.5, -9) or UDim2.new(0, 0, 0.5, 0)
            end
            ActiveTabName = tabName
            if tabName == "Activity" and RefreshActivityLog then
                pcall(RefreshActivityLog)
            end
        end
    end
end

local function removeTab(tabName, ownerName)
    local tab = Tabs[tabName]
    if not tab or (ownerName and tab.Owner ~= ownerName) then
        return false
    end
    if tab.Connections then
        for _, connection in ipairs(tab.Connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
    end
    if tab.Page and tab.Page.Parent then
        tab.Page:Destroy()
    end
    if tab.Button and tab.Button.Parent then
        tab.Button:Destroy()
    end
    Tabs[tabName] = nil
    TabButtons[tabName] = nil
    local hasAddonTabs = false
    for _, remainingTab in pairs(Tabs) do
        if remainingTab.Owner then
            hasAddonTabs = true
            break
        end
    end
    if not hasAddonTabs and AddonTabDivider then
        AddonTabDivider:Destroy()
        AddonTabDivider = nil
    end
    if ActiveTabName == tabName then
        ActiveTabName = nil
        selectTab("Main")
    end
    return true
end

local function createSection(parent, title, note)
    local holder = create("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1
    })
    create("TextLabel", holder, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = THEME.Muted,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    })
    return holder
end

RuntimeActions.ActionBindings = RuntimeActions.ActionBindings or {}
RuntimeActions.InputInterceptors = RuntimeActions.InputInterceptors or {}
RuntimeActions.ActionCounter = RuntimeActions.ActionCounter or 0
RuntimeActions.RegisterAction = function(id, label, callback, owner)
    id = tostring(id)
    local ownerRecord = owner and ActiveAddonObjects[owner]
    if ownerRecord and ownerRecord.Destroying then
        return nil
    end
    RuntimeActions.ActionBindings[id] = {
        Label = tostring(label or id),
        Callback = callback,
        Owner = owner
    }
    if Config.ActionKeybinds[id] == nil then
        Config.ActionKeybinds[id] = ""
    end
    if RuntimeActions.RefreshActionBindingUI then
        task.defer(RuntimeActions.RefreshActionBindingUI)
    end
    return id
end
RuntimeActions.UnregisterOwnerActions = function(owner)
    for id, action in pairs(RuntimeActions.ActionBindings) do
        if action.Owner == owner then
            RuntimeActions.ActionBindings[id] = nil
            if KeybindButtons[id] then
                KeybindButtons[id] = nil
            end
        end
    end
    if RuntimeActions.RefreshActionBindingUI then
        task.defer(RuntimeActions.RefreshActionBindingUI)
    end
end

local function createButton(parent, text, callback, options)
    options = options or {}
    local initialBaseColor = options.Color or THEME.SurfaceAlt
    local baseThemeKey, hoverThemeKey
    for key, themeColor in pairs(THEME) do
        if typeof(themeColor) == "Color3" and themeColor == initialBaseColor then
            baseThemeKey = key
            break
        end
    end
    local initialHoverColor = options.HoverColor or THEME.SurfaceHover
    for key, themeColor in pairs(THEME) do
        if typeof(themeColor) == "Color3" and themeColor == initialHoverColor then
            hoverThemeKey = key
            break
        end
    end
    local function baseColor()
        return (baseThemeKey and THEME[baseThemeKey]) or options.Color or THEME.SurfaceAlt
    end
    local function hoverColor()
        return (hoverThemeKey and THEME[hoverThemeKey]) or options.HoverColor or THEME.SurfaceHover
    end
    local button = create("TextButton", parent, {
        Size = UDim2.new(1, 0, 0, options.Height or 42),
        BackgroundColor3 = initialBaseColor,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0
    })
    addCorner(button, 9)
    local stroke = addStroke(button, options.StrokeColor or THEME.Border, 0.55, 1)
    local buttonScale = create("UIScale", button, {Scale = 1})
    create("TextLabel", button, {
        Size = UDim2.new(1, -24, 1, 0),
        Position = UDim2.new(0, 13, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = THEME.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = math.max(options.TextSize or 15, 15),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    })
    trackConnection(button.MouseEnter:Connect(function()
        animate(button, 0.16, {BackgroundColor3 = hoverColor()})
        animate(stroke, 0.16, {Transparency = 0.18})
        animate(buttonScale, 0.16, {Scale = 1.012}, Enum.EasingStyle.Back)
    end))
    trackConnection(button.MouseLeave:Connect(function()
        animate(button, 0.18, {BackgroundColor3 = baseColor()})
        animate(stroke, 0.18, {Transparency = 0.55})
        animate(buttonScale, 0.18, {Scale = 1}, Enum.EasingStyle.Quart)
    end))
    trackConnection(button.MouseButton1Down:Connect(function()
        animate(buttonScale, 0.08, {Scale = 0.975}, Enum.EasingStyle.Quad)
    end))
    trackConnection(button.MouseButton1Up:Connect(function()
        animate(buttonScale, 0.16, {Scale = 1.012}, Enum.EasingStyle.Back)
    end))
    if callback then
        trackConnection(button.MouseButton1Click:Connect(function()
            callback(button)
        end))
        if options.Keybind ~= false then
            RuntimeActions.ActionCounter = RuntimeActions.ActionCounter + 1
            local actionId = options.ActionId or ("ui:" .. tostring(parent.Name) .. ":" .. tostring(text) .. ":" .. tostring(RuntimeActions.ActionCounter))
            RuntimeActions.RegisterAction(actionId, text, function()
                if button and button.Parent then callback(button) end
            end)
        end
    end
    return button
end

local function createToggle(parent, title, defaultValue, callback, description)
    local card = create("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundColor3 = THEME.SurfaceAlt,
        BackgroundTransparency = Config.GlassEnabled and 0.16 or 0,
        BorderSizePixel = 0
    })
    addCorner(card, 7)
    addStroke(card, THEME.Border, 0.66, 1)
    create("TextLabel", card, {
        Size = UDim2.new(1, -82, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = THEME.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd
    })
    local switch = create("TextButton", card, {
        Size = UDim2.fromOffset(42, 24),
        Position = UDim2.new(1, -56, 0.5, -12),
        BackgroundColor3 = defaultValue and THEME.Accent or Color3.fromRGB(57, 63, 80),
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0
    })
    addCorner(switch, 12)
    local knob = create("Frame", switch, {
        Size = UDim2.fromOffset(18, 18),
        Position = defaultValue and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0
    })
    addCorner(knob, 9)
    local enabled = defaultValue == true
    local function setState(value, shouldCallback)
        enabled = value == true
        animate(switch, 0.2, {
            BackgroundColor3 = enabled and THEME.Accent or Color3.fromRGB(57, 63, 80)
        })
        animate(knob, 0.24, {
            Position = enabled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        }, Enum.EasingStyle.Back)
        if shouldCallback and callback then
            callback(enabled, switch)
        end
    end
    trackConnection(switch.MouseButton1Click:Connect(function()
        setState(not enabled, true)
    end))
    RuntimeActions.ActionCounter = RuntimeActions.ActionCounter + 1
    local toggleActionId = "toggle:" .. tostring(parent.Name) .. ":" .. tostring(title) .. ":" .. tostring(RuntimeActions.ActionCounter)
    RuntimeActions.RegisterAction(toggleActionId, title, function()
        if switch and switch.Parent then setState(not enabled, true) end
    end)
    return {
        Set = setState,
        Get = function()
            return enabled
        end,
        Button = switch
    }
end

local function createSlider(parent, title, minimum, maximum, defaultValue, callback, suffix, connectionRegistry)
    local function registerConnection(connection)
        if connectionRegistry then
            table.insert(connectionRegistry, connection)
            return connection
        end
        return trackConnection(connection)
    end
    local card = create("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundColor3 = THEME.SurfaceAlt,
        BackgroundTransparency = Config.GlassEnabled and 0.16 or 0,
        BorderSizePixel = 0
    })
    addCorner(card, 9)
    addStroke(card, THEME.Border, 0.66, 1)
    local titleLabel = create("TextLabel", card, {
        Size = UDim2.new(1, -100, 0, 22),
        Position = UDim2.new(0, 13, 0, 5),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = THEME.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    local valueLabel = create("TextLabel", card, {
        Size = UDim2.fromOffset(76, 22),
        Position = UDim2.new(1, -88, 0, 5),
        BackgroundTransparency = 1,
        Text = tostring(defaultValue) .. (suffix or ""),
        TextColor3 = THEME.AccentLight,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right
    })
    local track = create("Frame", card, {
        Size = UDim2.new(1, -116, 0, 6),
        Position = UDim2.new(0, 13, 0, 43),
        BackgroundColor3 = Color3.fromRGB(55, 61, 78),
        BorderSizePixel = 0
    })
    addCorner(track, 4)
    local initialScale = math.clamp((defaultValue - minimum) / (maximum - minimum), 0, 1)
    local fill = create("Frame", track, {
        Size = UDim2.new(initialScale, 0, 1, 0),
        BackgroundColor3 = THEME.Accent,
        BorderSizePixel = 0
    })
    addCorner(fill, 4)
    local knob = create("Frame", track, {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(initialScale, -7, 0.5, -7),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 2
    })
    addCorner(knob, 7)
    addStroke(knob, THEME.Accent, 0.15, 2)
    local apply = create("TextButton", card, {
        Size = UDim2.fromOffset(78, 27),
        Position = UDim2.new(1, -91, 0, 34),
        BackgroundColor3 = THEME.Accent,
        Text = "APPLY",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = false,
        BorderSizePixel = 0
    })
    addCorner(apply, 7)
    local hitbox = create("TextButton", track, {
        Size = UDim2.new(1, 0, 0, 22),
        Position = UDim2.new(0, 0, 0.5, -11),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 5
    })
    local currentValue = defaultValue
    local dragging = false
    local function updateFromX(x)
        local width = math.max(track.AbsoluteSize.X, 1)
        local scale = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        currentValue = math.floor(minimum + (maximum - minimum) * scale + 0.5)
        valueLabel.Text = tostring(currentValue) .. (suffix or "")
        fill.Size = UDim2.new(scale, 0, 1, 0)
        knob.Position = UDim2.new(scale, -7, 0.5, -7)
    end
    registerConnection(hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            ActiveSlider = updateFromX
            updateFromX(input.Position.X)
        end
    end))
    registerConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateFromX(input.Position.X)
        end
    end))
    registerConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            if ActiveSlider == updateFromX then
                ActiveSlider = nil
            end
        end
    end))
    registerConnection(apply.MouseButton1Click:Connect(function()
        if callback then
            callback(currentValue)
        end
        notify(title .. " updated to " .. tostring(currentValue) .. (suffix or ""), "success")
    end))
    return {
        Instance = card,
        TitleLabel = titleLabel,
        Get = function()
            return currentValue
        end,
        Set = function(value)
            currentValue = math.clamp(tonumber(value) or minimum, minimum, maximum)
            local scale = (currentValue - minimum) / (maximum - minimum)
            valueLabel.Text = tostring(currentValue) .. (suffix or "")
            fill.Size = UDim2.new(scale, 0, 1, 0)
            knob.Position = UDim2.new(scale, -7, 0.5, -7)
        end,
        SetRange = function(newMinimum, newMaximum, value)
            minimum = tonumber(newMinimum) or minimum
            maximum = tonumber(newMaximum) or maximum
            if maximum <= minimum then maximum = minimum + 1 end
            currentValue = math.clamp(tonumber(value) or currentValue, minimum, maximum)
            local scale = (currentValue - minimum) / (maximum - minimum)
            valueLabel.Text = tostring(currentValue) .. (suffix or "")
            fill.Size = UDim2.new(scale, 0, 1, 0)
            knob.Position = UDim2.new(scale, -7, 0.5, -7)
        end
    }
end

local function getCharacterParts(player)
    local character = player and player.Character
    if not character then
        return nil, nil, nil
    end
    return character, character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart")
end

local MovementOriginals = setmetatable({}, {__mode = "k"})
local function applyMovementSettings(character)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return
    end
    if not MovementOriginals[humanoid] then
        MovementOriginals[humanoid] = {
            WalkSpeed = humanoid.WalkSpeed,
            UseJumpPower = humanoid.UseJumpPower,
            JumpPower = humanoid.JumpPower,
            JumpHeight = humanoid.JumpHeight
        }
    end
    humanoid.WalkSpeed = WalkSpeedValue
    humanoid.UseJumpPower = true
    humanoid.JumpPower = JumpPowerValue
end

local function restoreNoclip()
    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end
    if NoclipEnforceConnection then
        NoclipEnforceConnection:Disconnect()
        NoclipEnforceConnection = nil
    end
    for part, connection in pairs(NoclipPartConnections) do
        pcall(function() connection:Disconnect() end)
        NoclipPartConnections[part] = nil
    end
    for part, canCollide in pairs(NoclipOriginal) do
        if part and part.Parent then
            pcall(function()
                part.CanCollide = canCollide
            end)
        end
    end
    table.clear(NoclipOriginal)
end

local function applyNoclipToPart(part)
    if not part or not part:IsA("BasePart") then
        return
    end
    if NoclipOriginal[part] == nil then
        NoclipOriginal[part] = part.CanCollide
        NoclipPartConnections[part] = part:GetPropertyChangedSignal("CanCollide"):Connect(function()
            if IsNoclipActive and part.Parent and part.CanCollide then
                part.CanCollide = false
            end
        end)
    end
    if part.CanCollide then
        part.CanCollide = false
    end
end

local function attachNoclip(character)
    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end
    if NoclipEnforceConnection then
        NoclipEnforceConnection:Disconnect()
        NoclipEnforceConnection = nil
    end
    if not character then
        return
    end
    for _, part in ipairs(character:GetDescendants()) do
        applyNoclipToPart(part)
    end
    NoclipConnection = character.DescendantAdded:Connect(applyNoclipToPart)
    local physicsSignal
    pcall(function()
        physicsSignal = RunService.PreSimulation
    end)
    physicsSignal = physicsSignal or RunService.Stepped
    NoclipEnforceConnection = physicsSignal:Connect(function()
        if not IsNoclipActive or LocalPlayer.Character ~= character or not character.Parent then
            return
        end
        for part in pairs(NoclipOriginal) do
            if part and part.Parent and part:IsA("BasePart") and part.CanCollide then
                pcall(function()
                    part.CanCollide = false
                end)
            end
        end
    end)
end

local function setNoclip(enabled)
    IsNoclipActive = enabled == true
    if not IsNoclipActive then
        restoreNoclip()
        return
    end
    restoreNoclip()
    attachNoclip(LocalPlayer.Character)
end

local function stopFly()
    IsFlyActive = false
    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end
    if FlyVelocity then
        FlyVelocity:Destroy()
        FlyVelocity = nil
    end
    if FlyGyro then
        FlyGyro:Destroy()
        FlyGyro = nil
    end
end

local function startFly()
    local _, humanoid, root = getCharacterParts(LocalPlayer)
    if not root or not humanoid then
        notify("Character is not ready", "warning")
        return false
    end
    stopFly()
    IsFlyActive = true
    humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
    FlyVelocity = Instance.new("BodyVelocity")
    FlyVelocity.Name = "axaHubFlyVelocity"
    FlyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    FlyVelocity.P = 15000
    FlyVelocity.Velocity = Vector3.zero
    FlyVelocity.Parent = root
    FlyGyro = Instance.new("BodyGyro")
    FlyGyro.Name = "axaHubFlyGyro"
    FlyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    FlyGyro.P = 12000
    FlyGyro.CFrame = workspace.CurrentCamera.CFrame
    FlyGyro.Parent = root
    FlyConnection = RunService.RenderStepped:Connect(function()
        if not IsFlyActive or not root.Parent or not FlyVelocity or not FlyGyro then
            stopFly()
            return
        end
        local camera = workspace.CurrentCamera
        if not camera then
            return
        end
        local direction = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            direction = direction + camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            direction = direction - camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            direction = direction + camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            direction = direction - camera.CFrame.RightVector
        end
        local vertical = 0
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            vertical = vertical + 1
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            vertical = vertical - 1
        end
        if direction.Magnitude > 0 then
            direction = direction.Unit
        end
        FlyVelocity.Velocity = direction * FlySpeed + Vector3.new(0, vertical * FlySpeed, 0)
        FlyGyro.CFrame = camera.CFrame
    end)
    return true
end

local function stopTracers()
    for _, line in pairs(ActiveTracers) do
        pcall(function()
            line.Visible = false
            line:Destroy()
        end)
    end
    table.clear(ActiveTracers)
end

local function removePlayerVisuals(player)
    local character = player and player.Character
    if character then
        local highlight = character:FindFirstChild("axaHubHighlight")
        if highlight then
            highlight:Destroy()
        end
    end
    local line = player and ActiveTracers[player.UserId]
    if line then
        pcall(function()
            line.Visible = false
            line:Destroy()
        end)
        ActiveTracers[player.UserId] = nil
    end
    if player then
        VisualTargets[player] = nil
    end
end

local function refreshPlayerHighlight(player)
    if player == LocalPlayer then
        return
    end
    local character = player.Character
    if not character then
        return
    end
    local highlight = character:FindFirstChild("axaHubHighlight")
    if IsEspActive then
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "axaHubHighlight"
            highlight.Adornee = character
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = character
        end
        highlight.FillColor = CurrentEspColor
        highlight.OutlineColor = CurrentEspColor
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.Enabled = true
    elseif highlight then
        highlight:Destroy()
    end
end

local function updateVisualTarget(player, character)
    if not player or player == LocalPlayer then
        return
    end
    character = character or player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart") or nil
    VisualTargets[player] = {
        Character = character,
        Root = root
    }
    if character and not root then
        task.spawn(function()
            local foundRoot = character:WaitForChild("HumanoidRootPart", 8)
            if foundRoot and player.Character == character and VisualTargets[player] then
                VisualTargets[player].Root = foundRoot
            end
        end)
    end
end

local function ensureTracer(player)
    if not AreTracersActive then
        return nil
    end
    local line = ActiveTracers[player.UserId]
    if not line then
        line = create("Frame", RuntimeActions.TracerLayer, {
            Name = "axaHubTracer_" .. tostring(player.UserId),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromOffset(0, 2),
            BackgroundColor3 = CurrentTracerColor,
            BackgroundTransparency = 0.04,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 1
        })
        addCorner(line, 1)
        ActiveTracers[player.UserId] = line
    end
    return line
end

local function segmentTouchesRect(a, b, rectPosition, rectSize)
    local minX = math.min(a.X, b.X)
    local maxX = math.max(a.X, b.X)
    local minY = math.min(a.Y, b.Y)
    local maxY = math.max(a.Y, b.Y)
    return not (
        maxX < rectPosition.X or
        minX > rectPosition.X + rectSize.X or
        maxY < rectPosition.Y or
        minY > rectPosition.Y + rectSize.Y
    )
end

local function updateVisuals()
    if not AreTracersActive then
        return
    end
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local blocked = (SetupModal and SetupModal.Visible) or (SearchOverlay and SearchOverlay.Visible)
    for player, target in pairs(VisualTargets) do
        local line = ensureTracer(player)
        local root = target and target.Root
        if root and (not root.Parent or not target.Character or player.Character ~= target.Character) then
            target.Root = nil
            root = nil
        end
        if line and root and root:IsA("BasePart") and not blocked then
            local point, onScreen = camera:WorldToViewportPoint(root.Position)
            if onScreen and point.Z > 0 then
                local origin = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y)
                local destination = Vector2.new(point.X, point.Y)
                local delta = destination - origin
                local length = delta.Magnitude
                local midpoint = (origin + destination) * 0.5
                if length > 2 then
                    line.AnchorPoint = Vector2.new(0.5, 0.5)
                    line.Position = UDim2.fromOffset(midpoint.X, midpoint.Y)
                    line.Size = UDim2.fromOffset(length, 2)
                    line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                    line.BackgroundColor3 = CurrentTracerColor
                    line.Visible = true
                else
                    line.Visible = false
                end
            else
                line.Visible = false
            end
        elseif line then
            line.Visible = false
        end
    end
end

local function bindPlayer(player)
    if player == LocalPlayer or PlayerConnections[player] then
        return
    end
    updateVisualTarget(player)
    PlayerConnections[player] = player.CharacterAdded:Connect(function(character)
        updateVisualTarget(player, character)
        task.spawn(function()
            local root = character:WaitForChild("HumanoidRootPart", 8)
            if root and player.Character == character and VisualTargets[player] then
                VisualTargets[player].Root = root
            end
            if IsEspActive and player.Character == character then
                refreshPlayerHighlight(player)
            end
        end)
    end)
end

for _, player in ipairs(Players:GetPlayers()) do
    bindPlayer(player)
end
trackConnection(Players.PlayerAdded:Connect(bindPlayer))
trackConnection(Players.PlayerRemoving:Connect(function(player)
    removePlayerVisuals(player)
    if PlayerConnections[player] then
        PlayerConnections[player]:Disconnect()
        PlayerConnections[player] = nil
    end
    if SelectedPlayerUserId == player.UserId then
        SelectedPlayerUserId = nil
    end
end))

local function setEsp(enabled)
    IsEspActive = enabled
    for _, player in ipairs(Players:GetPlayers()) do
        refreshPlayerHighlight(player)
    end
end

local function setTracers(enabled)
    AreTracersActive = enabled == true
    if AreTracersActive then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                updateVisualTarget(player)
            end
        end
        if not TracerRenderConnection then
            TracerRenderConnection = RunService.RenderStepped:Connect(updateVisuals)
        end
    else
        if TracerRenderConnection then
            TracerRenderConnection:Disconnect()
            TracerRenderConnection = nil
        end
        stopTracers()
    end
    return true
end

do
makePageHeader(MainPage, "Main dashboard", "Movement controls, character options and useful tools")

local WalkSlider = createSlider(MainPage, "Walk speed", 16, 250, 16, function(value)
    WalkSpeedValue = value
    applyMovementSettings(LocalPlayer.Character)
end)

local JumpSlider = createSlider(MainPage, "Jump power", 50, 300, 50, function(value)
    JumpPowerValue = value
    applyMovementSettings(LocalPlayer.Character)
end)

createSlider(MainPage, "Fly speed", 20, 180, FlySpeed, function(value)
    FlySpeed = value
end)

local FlyToggle
local NoclipToggle
local AntiAfkToggle

NoclipToggle = createToggle(MainPage, "Noclip", false, function(enabled)
    setNoclip(enabled)
    notify(enabled and "Noclip enabled" or "Noclip disabled", enabled and "success" or "info")
end)
FeatureToggles.Noclip = NoclipToggle

FlyToggle = createToggle(MainPage, "Fly", false, function(enabled)
    if enabled then
        if not startFly() then
            FlyToggle.Set(false, false)
            return
        end
    else
        stopFly()
    end
    notify(enabled and "Fly enabled" or "Fly disabled", enabled and "success" or "info")
end)
FeatureToggles.Fly = FlyToggle

AntiAfkToggle = createToggle(MainPage, "Anti-AFK", false, function(enabled)
    IsAntiAfkActive = enabled
    notify(enabled and "Anti-AFK enabled" or "Anti-AFK disabled", enabled and "success" or "info")
end)

trackConnection(LocalPlayer.Idled:Connect(function()
    if IsAntiAfkActive then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end
end))

trackConnection(LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(0.35)
    applyMovementSettings(character)
    if IsNoclipActive then
        restoreNoclip()
        attachNoclip(character)
        notify("Noclip reattached to the new character", "info")
    end
    if IsFlyActive then
        stopFly()
        if FlyToggle then
            FlyToggle.Set(false, false)
        end
    end
end))

local CoordinatesButton = createButton(MainPage, "XYZ / ANGLE", function(button)
    if CurrentPositionText ~= "" then
        if type(setclipboard) == "function" then
            local ok = pcall(setclipboard, CurrentPositionText)
            if ok then
                notify("Coordinates copied to clipboard", "success")
            else
                notify("Clipboard access failed", "error")
            end
        else
            notify("Clipboard API is unavailable", "warning")
        end
    end
end, {
    Height = 60,
    Color = Color3.fromRGB(24, 42, 40),
    HoverColor = Color3.fromRGB(31, 57, 51),
    StrokeColor = Color3.fromRGB(57, 116, 91),
    Keybind = false
})
local CoordinateLabel = CoordinatesButton:FindFirstChildOfClass("TextLabel")
if CoordinateLabel then
    CoordinateLabel.Text = "XYZ  ·  —\nANGLE  ·  —"
    CoordinateLabel.TextWrapped = true
    CoordinateLabel.TextYAlignment = Enum.TextYAlignment.Center
end

local positionAccumulator = 0
trackConnection(RunService.Heartbeat:Connect(function(deltaTime)
    positionAccumulator = positionAccumulator + deltaTime
    if positionAccumulator < 0.15 then
        return
    end
    positionAccumulator = 0
    local _, _, root = getCharacterParts(LocalPlayer)
    if root then
        local position = root.Position
        local rx, ry, rz = root.CFrame:ToOrientation()
        local xyz = string.format("%.1f, %.1f, %.1f", position.X, position.Y, position.Z)
        local function formatAngle(radians)
            local degrees = math.deg(radians)
            -- Avoid displaying negative zero after rounding to one decimal place.
            if math.abs(degrees) < 0.05 then
                degrees = 0
            end
            return string.format("%.1f°", degrees)
        end
        local angles = table.concat({formatAngle(rx), formatAngle(ry), formatAngle(rz)}, ", ")
        CurrentPositionText = xyz .. ", " .. angles
        local label = CoordinatesButton:FindFirstChildOfClass("TextLabel")
        if label then
            local angleTitle = CurrentLanguage == "ru" and "УГОЛ" or "ANGLE"
            label.Text = "XYZ  ·  " .. xyz .. "\n" .. angleTitle .. "  ·  " .. angles
        end
    else
        CurrentPositionText = ""
    end
end))

do
end

do
makePageHeader(TeleportPage, "Teleport manager", "")
createSection(TeleportPage, "PLAYER DESTINATION", "")

local PlayerRow = create("Frame", TeleportPage, {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundTransparency = 1
})
local PlayerSelectButton = create("TextButton", PlayerRow, {
    Size = UDim2.new(0.73, -5, 1, 0),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "PLAYER: NONE",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamMedium,
    TextSize = 14,
    AutoButtonColor = false
})
addCorner(PlayerSelectButton, 6)
addStroke(PlayerSelectButton, THEME.Border, 0.5, 1)
local TeleportPlayerButton = create("TextButton", PlayerRow, {
    Size = UDim2.new(0.27, 0, 1, 0),
    Position = UDim2.new(0.73, 5, 0, 0),
    BackgroundColor3 = THEME.Accent,
    Text = "TELEPORT",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false
})
addCorner(TeleportPlayerButton, 6)

local PlayerDropdown = create("ScrollingFrame", TeleportPage, {
    Size = UDim2.new(1, 0, 0, 124),
    BackgroundColor3 = THEME.Surface,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = THEME.Accent,
    Visible = false,
    CanvasSize = UDim2.new(0, 0, 0, 0)
})
addCorner(PlayerDropdown, 6)
addStroke(PlayerDropdown, THEME.Border, 0.4, 1)
addPadding(PlayerDropdown, 6, 6, 6, 6)
local PlayerDropdownLayout = create("UIListLayout", PlayerDropdown, {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.Name
})

local function updatePlayerDropdown()
    for _, child in ipairs(PlayerDropdown:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local button = create("TextButton", PlayerDropdown, {
                Size = UDim2.new(1, 0, 0, 32),
                BackgroundColor3 = THEME.SurfaceAlt,
                Text = player.DisplayName .. "  ·  @" .. player.Name,
                TextColor3 = THEME.Text,
                Font = Enum.Font.GothamMedium,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false
            })
            addCorner(button, 6)
            addPadding(button, 10, 8, 0, 0)
            button.MouseButton1Click:Connect(function()
                SelectedPlayerUserId = player.UserId
                PlayerSelectButton.Text = "PLAYER: " .. player.Name
                PlayerDropdown.Visible = false
            end)
        end
    end
    PlayerDropdown.CanvasSize = UDim2.new(0, 0, 0, PlayerDropdownLayout.AbsoluteContentSize.Y + 12)
end

trackConnection(PlayerDropdownLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    PlayerDropdown.CanvasSize = UDim2.new(0, 0, 0, PlayerDropdownLayout.AbsoluteContentSize.Y + 12)
end))
trackConnection(PlayerSelectButton.MouseButton1Click:Connect(function()
    PlayerDropdown.Visible = not PlayerDropdown.Visible
    if PlayerDropdown.Visible then updatePlayerDropdown() end
end))
trackConnection(TeleportPlayerButton.MouseButton1Click:Connect(function()
    local target
    for _, player in ipairs(Players:GetPlayers()) do
        if player.UserId == SelectedPlayerUserId then target = player break end
    end
    local _, _, localRoot = getCharacterParts(LocalPlayer)
    local _, _, targetRoot = getCharacterParts(target)
    if not localRoot or not targetRoot then
        notify("Selected player or character is unavailable", "warning")
        return
    end
    localRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
    notify("Teleported near " .. target.Name, "success")
end))

createSection(TeleportPage, "SAVED LOCATIONS", "")
local refreshCoordinateList
local SaveCoordinateButton = createButton(TeleportPage, "SAVE POINT", function()
    local _, _, root = getCharacterParts(LocalPlayer)
    if not root then
        notify("Character is not ready", "warning")
        return
    end
    local position = root.Position
    local name = string.format("Point %02d  ·  %d, %d, %d", #SavedCoords + 1, math.round(position.X), math.round(position.Y), math.round(position.Z))
    table.insert(SavedCoords, 1, {name = name, cframe = root.CFrame, delay = 0})
    saveData()
    notify("Location saved", "success")
    if refreshCoordinateList then refreshCoordinateList() end
end, {Height = 42, Color = Color3.fromRGB(26, 54, 45), HoverColor = Color3.fromRGB(35, 72, 58), StrokeColor = Color3.fromRGB(58, 119, 88)})

local CoordinateList = create("Frame", TeleportPage, {
    Size = UDim2.new(1, 0, 0, 10),
    BackgroundTransparency = 1
})
local CoordinateListLayout = create("UIListLayout", CoordinateList, {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
})

SetupModal = create("Frame", ScreenGui, {
    Size = UDim2.fromOffset(420, 292),
    Position = UDim2.new(0.5, -210, 0.5, -146),
    BackgroundColor3 = THEME.Surface,
    BorderSizePixel = 0,
    Visible = false,
    Active = true,
    ZIndex = 30
})
addCorner(SetupModal, 6)
addStroke(SetupModal, THEME.Accent, 0.22, 1.2)
create("TextLabel", SetupModal, {
    Size = UDim2.new(1, -40, 0, 30),
    Position = UDim2.fromOffset(20, 12),
    BackgroundTransparency = 1,
    Text = "LOCATION",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 31
})
local CoordinateNameBox = create("TextBox", SetupModal, {
    Size = UDim2.new(1, -40, 0, 34),
    Position = UDim2.fromOffset(20, 48),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "",
    PlaceholderText = "Name",
    PlaceholderColor3 = THEME.Muted,
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamMedium,
    TextSize = 15,
    ClearTextOnFocus = false,
    ZIndex = 31
})
addCorner(CoordinateNameBox, 6)
addStroke(CoordinateNameBox, THEME.Border, 0.4, 1)
addPadding(CoordinateNameBox, 10, 10, 0, 0)
create("TextLabel", SetupModal, {
    Size = UDim2.new(1, -40, 0, 18),
    Position = UDim2.fromOffset(20, 88),
    BackgroundTransparency = 1,
    Text = "POSITION  ·  X / Y / Z",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 31
})
local CoordInputs = {}
local function createCoordInput(name, x, y, width, placeholder)
    local box = create("TextBox", SetupModal, {
        Size = UDim2.new(width, -18, 0, 34),
        Position = UDim2.new(x, 16, 0, y),
        BackgroundColor3 = THEME.SurfaceAlt,
        Text = "0",
        PlaceholderText = placeholder,
        PlaceholderColor3 = THEME.Muted,
        TextColor3 = THEME.Text,
        Font = Enum.Font.Code,
        TextSize = 15,
        ClearTextOnFocus = false,
        ZIndex = 31
    })
    addCorner(box, 6)
    addStroke(box, THEME.Border, 0.4, 1)
    CoordInputs[name] = box
    return box
end
createCoordInput("X", 0, 108, 1 / 3, "X")
createCoordInput("Y", 1 / 3, 108, 1 / 3, "Y")
createCoordInput("Z", 2 / 3, 108, 1 / 3, "Z")
create("TextLabel", SetupModal, {
    Size = UDim2.new(1, -40, 0, 18),
    Position = UDim2.fromOffset(20, 148),
    BackgroundTransparency = 1,
    Text = "ROTATION  ·  PITCH / YAW / ROLL",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 31
})
createCoordInput("Pitch", 0, 168, 1 / 3, "Pitch°")
createCoordInput("Yaw", 1 / 3, 168, 1 / 3, "Yaw°")
createCoordInput("Roll", 2 / 3, 168, 1 / 3, "Roll°")
local DelayBox = create("TextBox", SetupModal, {
    Size = UDim2.new(1, -40, 0, 32),
    Position = UDim2.fromOffset(20, 208),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "0",
    PlaceholderText = "Delay",
    TextColor3 = THEME.Text,
    PlaceholderColor3 = THEME.Muted,
    Font = Enum.Font.GothamMedium,
    TextSize = 14,
    ClearTextOnFocus = false,
    ZIndex = 31
})
addCorner(DelayBox, 6)
addStroke(DelayBox, THEME.Border, 0.4, 1)
local SaveDelayButton = create("TextButton", SetupModal, {
    Size = UDim2.new(0.5, -25, 0, 34),
    Position = UDim2.new(0, 20, 1, -46),
    BackgroundColor3 = THEME.Accent,
    Text = "SAVE",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
    ZIndex = 31
})
addCorner(SaveDelayButton, 6)
local CancelDelayButton = create("TextButton", SetupModal, {
    Size = UDim2.new(0.5, -25, 0, 34),
    Position = UDim2.new(0.5, 5, 1, -46),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "CANCEL",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
    ZIndex = 31
})
addCorner(CancelDelayButton, 6)

local function applyCoordinatePaste(text)
    local values = {}
    for value in tostring(text):gmatch("[-+]?%d*%.?%d+") do
        values[#values + 1] = tonumber(value)
        if #values >= 6 then break end
    end
    if #values >= 3 then
        CoordInputs.X.Text = tostring(values[1])
        CoordInputs.Y.Text = tostring(values[2])
        CoordInputs.Z.Text = tostring(values[3])
        if values[4] then CoordInputs.Pitch.Text = tostring(values[4]) end
        if values[5] then CoordInputs.Yaw.Text = tostring(values[5]) end
        if values[6] then CoordInputs.Roll.Text = tostring(values[6]) end
    end
end
for _, box in pairs(CoordInputs) do
    box.FocusLost:Connect(function()
        if box.Text:find(",") or box.Text:find(" ") then applyCoordinatePaste(box.Text) end
    end)
end

refreshCoordinateList = function()
    for _, child in ipairs(CoordinateList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for index, coordinate in ipairs(SavedCoords) do
        local row = create("Frame", CoordinateList, {
            Size = UDim2.new(1, 0, 0, 42),
            BackgroundColor3 = THEME.SurfaceAlt,
            BorderSizePixel = 0,
            LayoutOrder = index
        })
        addCorner(row, 6)
        addStroke(row, THEME.Border, 0.7, 1)
        local teleportButton = create("TextButton", row, {
            Size = UDim2.new(1, -112, 1, 0),
            Position = UDim2.fromOffset(10, 0),
            BackgroundTransparency = 1,
            Text = coordinate.name .. ((coordinate.delay or 0) > 0 and "  ·  " .. tostring(coordinate.delay) .. "s" or ""),
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false
        })
        local editButton = create("TextButton", row, {
            Size = UDim2.fromOffset(40, 26),
            Position = UDim2.new(1, -88, 0.5, -13),
            BackgroundColor3 = Color3.fromRGB(48, 53, 72),
            Text = "EDIT",
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            AutoButtonColor = false
        })
        addCorner(editButton, 6)
        local deleteButton = create("TextButton", row, {
            Size = UDim2.fromOffset(28, 26),
            Position = UDim2.new(1, -38, 0.5, -13),
            BackgroundColor3 = Color3.fromRGB(67, 35, 44),
            Text = "×",
            TextColor3 = THEME.Danger,
            Font = Enum.Font.GothamBold,
            TextSize = 17,
            AutoButtonColor = false
        })
        addCorner(deleteButton, 6)
        teleportButton.MouseButton1Click:Connect(function()
            local function teleport()
                local _, _, root = getCharacterParts(LocalPlayer)
                if root then
                    root.CFrame = coordinate.cframe
                    notify("Teleported to " .. coordinate.name, "success")
                else
                    notify("Character is not ready", "warning")
                end
            end
            local delaySeconds = math.clamp(tonumber(coordinate.delay) or 0, 0, 3600)
            if delaySeconds > 0 then
                notify("Teleport scheduled in " .. tostring(delaySeconds) .. " seconds", "info")
                task.delay(delaySeconds, function()
                    if not IsDestroyed then teleport() end
                end)
            else
                teleport()
            end
        end)
        editButton.MouseButton1Click:Connect(function()
            SetupCoordinate = coordinate
            CoordinateNameBox.Text = coordinate.name or ""
            DelayBox.Text = tostring(coordinate.delay or 0)
            local position = coordinate.cframe.Position
            local rx, ry, rz = coordinate.cframe:ToOrientation()
            CoordInputs.X.Text = string.format("%.1f", position.X)
            CoordInputs.Y.Text = string.format("%.1f", position.Y)
            CoordInputs.Z.Text = string.format("%.1f", position.Z)
            CoordInputs.Pitch.Text = string.format("%.1f", math.deg(rx))
            CoordInputs.Yaw.Text = string.format("%.1f", math.deg(ry))
            CoordInputs.Roll.Text = string.format("%.1f", math.deg(rz))
            SetupModal.Visible = true
            IsMenuVisible = true
            MainFrame.Visible = true
            UserInputService.MouseIconEnabled = true
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end)
        deleteButton.MouseButton1Click:Connect(function()
            local position = table.find(SavedCoords, coordinate)
            if position then
                table.remove(SavedCoords, position)
                saveData()
                refreshCoordinateList()
                notify("Location removed", "success")
            end
        end)
    end
    CoordinateList.Size = UDim2.new(1, 0, 0, math.max(CoordinateListLayout.AbsoluteContentSize.Y, 8))
end
trackConnection(CoordinateListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    CoordinateList.Size = UDim2.new(1, 0, 0, math.max(CoordinateListLayout.AbsoluteContentSize.Y, 8))
end))
trackConnection(SaveDelayButton.MouseButton1Click:Connect(function()
    if not SetupCoordinate then SetupModal.Visible = false return end
    local values = {}
    for _, key in ipairs({"X", "Y", "Z", "Pitch", "Yaw", "Roll"}) do
        values[key] = tonumber(CoordInputs[key].Text)
        if not values[key] then
            notify("Enter valid coordinate and rotation values", "error")
            return
        end
    end
    local delayValue = tonumber(DelayBox.Text)
    if not delayValue or delayValue < 0 or delayValue > 3600 then
        notify("Enter a valid delay from 0 to 3600 seconds", "error")
        return
    end
    local updatedName = CoordinateNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if updatedName ~= "" then SetupCoordinate.name = updatedName:sub(1, 48) end
    SetupCoordinate.cframe = CFrame.new(values.X, values.Y, values.Z) * CFrame.fromOrientation(math.rad(values.Pitch), math.rad(values.Yaw), math.rad(values.Roll))
    SetupCoordinate.delay = delayValue
    saveData()
    refreshCoordinateList()
    SetupCoordinate = nil
    SetupModal.Visible = false
    notify("Location settings saved", "success")
end))
trackConnection(CancelDelayButton.MouseButton1Click:Connect(function()
    SetupCoordinate = nil
    SetupModal.Visible = false
end))
refreshCoordinateList()
end

end

do
makePageHeader(EspPage, "Visual controls", "")
createSection(EspPage, "PLAYER VISUALS", "")

FeatureToggles.ESP = createToggle(EspPage, "ESP", false, function(enabled)
    setEsp(enabled)
    notify(enabled and "ESP enabled" or "ESP disabled", enabled and "success" or "info")
end)

local EspColors = {
    {Name = "White", Color = Color3.fromRGB(240, 243, 252)},
    {Name = "Violet", Color = Color3.fromRGB(151, 120, 255)},
    {Name = "Cyan", Color = Color3.fromRGB(75, 210, 225)},
    {Name = "Mint", Color = Color3.fromRGB(92, 220, 164)},
    {Name = "Coral", Color = Color3.fromRGB(255, 115, 125)},
    {Name = "Gold", Color = Color3.fromRGB(246, 190, 83)}
}
local function updateEspColor()
    for _, player in ipairs(Players:GetPlayers()) do
        if IsEspActive then refreshPlayerHighlight(player) end
    end
end
createButton(EspPage, "ESP: WHITE", function(button)
    EspColorIndex = EspColorIndex % #EspColors + 1
    local selected = EspColors[EspColorIndex]
    CurrentEspColor = selected.Color
    local label = button:FindFirstChildOfClass("TextLabel")
    if label then label.Text = "ESP: " .. string.upper(selected.Name) end
    updateEspColor()
end, {Height = 38, Color = THEME.SurfaceAlt, Keybind = false})

local TracersToggle
TracersToggle = createToggle(EspPage, "Tracers", false, function(enabled)
    local applied = setTracers(enabled)
    if not applied then
        TracersToggle.Set(false, false)
        notify("Tracers unavailable", "warning")
    else
        notify(enabled and "Tracers enabled" or "Tracers disabled", enabled and "success" or "info")
    end
end)
FeatureToggles.Tracers = TracersToggle
createButton(EspPage, "TRACERS: VIOLET", function(button)
    TracerColorIndex = TracerColorIndex % #EspColors + 1
    local selected = EspColors[TracerColorIndex]
    CurrentTracerColor = selected.Color
    local label = button:FindFirstChildOfClass("TextLabel")
    if label then label.Text = "TRACERS: " .. string.upper(selected.Name) end
end, {Height = 38, Color = THEME.SurfaceAlt, Keybind = false})

end

do
makePageHeader(PerformancePage, "Performance center", "Reversible local visual cleanup without changing server state")
createSection(PerformancePage, "WORLD CLEANUP", "World visuals only")

local function isCharacterOrToolDescendant(instance)
    local ancestor = instance
    while ancestor and ancestor ~= workspace do
        if ancestor:IsA("Tool") then
            return true
        end
        if ancestor:IsA("Model") then
            if Players:GetPlayerFromCharacter(ancestor) or ancestor:FindFirstChildOfClass("Humanoid") then
                return true
            end
        end
        ancestor = ancestor.Parent
    end
    return false
end

local VisualEffectClasses = {
    "ParticleEmitter",
    "Trail",
    "Beam",
    "Fire",
    "Smoke",
    "Sparkles",
    "PointLight",
    "SpotLight",
    "SurfaceLight",
    "Highlight",
    "BloomEffect",
    "BlurEffect",
    "ColorCorrectionEffect",
    "DepthOfFieldEffect",
    "SunRaysEffect"
}

local function isVisualEffect(instance)
    if isCharacterOrToolDescendant(instance) then
        return false
    end
    if instance.Name == "axaHubHighlight" or instance.Name == "axaHubMenuBlur" then
        return false
    end
    for _, className in ipairs(VisualEffectClasses) do
        if instance:IsA(className) then
            return true
        end
    end
    return false
end

local function disableVisualEffect(instance)
    if instance:IsA("Atmosphere") then
        if DisabledEffectOriginals[instance] == nil then
            DisabledEffectOriginals[instance] = {
                Atmosphere = true,
                Density = instance.Density,
                Haze = instance.Haze,
                Glare = instance.Glare
            }
        end
        instance.Density = 0
        instance.Haze = 0
        instance.Glare = 0
        return
    end
    if not isVisualEffect(instance) then
        return
    end
    local ok, enabled = pcall(function()
        return instance.Enabled
    end)
    if not ok then
        return
    end
    if DisabledEffectOriginals[instance] == nil then
        DisabledEffectOriginals[instance] = enabled
    end
    pcall(function()
        instance.Enabled = false
    end)
end

local function setVisualEffectsDisabled(enabled)
    EffectsScanToken = EffectsScanToken + 1
    local token = EffectsScanToken
    if EffectsConnection then
        EffectsConnection:Disconnect()
        EffectsConnection = nil
    end
    if LightingEffectsConnection then
        LightingEffectsConnection:Disconnect()
        LightingEffectsConnection = nil
    end
    if not enabled then
        for effect, original in pairs(DisabledEffectOriginals) do
            if effect then
                pcall(function()
                    if type(original) == "table" and original.Atmosphere then
                        effect.Density = original.Density
                        effect.Haze = original.Haze
                        effect.Glare = original.Glare
                    else
                        effect.Enabled = original
                    end
                end)
            end
        end
        table.clear(DisabledEffectOriginals)
        notify("Visual effects restored", "success")
        return
    end
    EffectsConnection = workspace.DescendantAdded:Connect(function(instance)
        if not isCharacterOrToolDescendant(instance) then
            disableVisualEffect(instance)
        end
    end)
    LightingEffectsConnection = Lighting.DescendantAdded:Connect(disableVisualEffect)
    task.spawn(function()
        local sources = {workspace:GetDescendants(), Lighting:GetDescendants()}
        local processed = 0
        for _, descendants in ipairs(sources) do
            for index, instance in ipairs(descendants) do
                if token ~= EffectsScanToken then
                    return
                end
                disableVisualEffect(instance)
                processed = processed + 1
                if index % 180 == 0 then
                    task.wait()
                end
            end
        end
        if token == EffectsScanToken then
            notify("Disabled " .. tostring(processed) .. " visual instances checked", "success")
        end
    end)
end

local function restoreSimpleTextures()
    SimpleTextureToken = SimpleTextureToken + 1
    ActiveTextureMode = nil
    if SimpleTextureConnection then
        SimpleTextureConnection:Disconnect()
        SimpleTextureConnection = nil
    end

    for instance, original in pairs(TextureOriginals) do
        if instance and instance.Parent then
            pcall(function()
                if original.Kind == "Part" then
                    instance.Color = original.Color
                    instance.Material = original.Material
                    if original.MaterialVariant ~= nil then instance.MaterialVariant = original.MaterialVariant end
                    instance.Reflectance = original.Reflectance
                    if original.TextureID ~= nil and instance:IsA("MeshPart") then instance.TextureID = original.TextureID end
                elseif original.Kind == "Texture" then
                    instance.Transparency = original.Transparency
                elseif original.Kind == "SpecialMesh" then
                    instance.TextureId = original.TextureId
                elseif original.Kind == "SurfaceAppearance" then
                    instance.ColorMap = original.ColorMap
                    instance.NormalMap = original.NormalMap
                    instance.RoughnessMap = original.RoughnessMap
                    instance.MetalnessMap = original.MetalnessMap
                elseif original.Kind == "Image" then
                    instance.ImageTransparency = original.ImageTransparency
                elseif original.Kind == "AssetTexture" then
                    instance[original.Property] = original.Value
                end
            end)
        end
    end
    table.clear(TextureOriginals)

    local terrain = workspace:FindFirstChildOfClass("Terrain")
    local terrainOriginal = terrain and TerrainTextureOriginals[terrain]
    if terrain and terrainOriginal then
        pcall(function()
            for material, color in pairs(terrainOriginal.MaterialColors) do
                terrain:SetMaterialColor(material, color)
            end
            terrain.WaterColor = terrainOriginal.WaterColor
            if terrainOriginal.Decoration ~= nil then terrain.Decoration = terrainOriginal.Decoration end
            
        end)
    end
    table.clear(TerrainTextureOriginals)
end

local function simplifyTerrain(terrain, color)
    if not terrain or not terrain:IsA("Terrain") then return end
    if TerrainTextureOriginals[terrain] == nil then
        local materialColors = {}
        for _, material in ipairs(Enum.Material:GetEnumItems()) do
            if material ~= Enum.Material.Air then
                local ok, originalColor = pcall(function() return terrain:GetMaterialColor(material) end)
                if ok then materialColors[material] = originalColor end
            end
        end
        TerrainTextureOriginals[terrain] = {
            MaterialColors = materialColors,
            WaterColor = terrain.WaterColor,
            Decoration = terrain.Decoration,
        }
    end
    if color then
        for material in pairs(TerrainTextureOriginals[terrain].MaterialColors) do
            pcall(function() terrain:SetMaterialColor(material, color) end)
        end
        pcall(function() terrain.WaterColor = color end)
    end
    pcall(function() terrain.Decoration = false end)
    
end

local function simplifyTextureInstance(instance, mode)
    if isCharacterOrToolDescendant(instance) then return end
    if instance:IsA("Terrain") then
        local color = mode == "WHITE" and Color3.fromRGB(238, 239, 242) or nil
        simplifyTerrain(instance, color)
        return
    end

    local solidColor = mode == "WHITE" and Color3.fromRGB(238, 239, 242) or nil
    if instance:IsA("BasePart") then
        if TextureOriginals[instance] == nil then
            local original = {
                Kind = "Part",
                Color = instance.Color,
                Material = instance.Material,
                Reflectance = instance.Reflectance
            }
            pcall(function() original.MaterialVariant = instance.MaterialVariant end)
            if instance:IsA("MeshPart") then original.TextureID = instance.TextureID end
            TextureOriginals[instance] = original
        end
        instance.Material = Enum.Material.SmoothPlastic
        instance.Reflectance = 0
        if instance:IsA("MeshPart") then instance.TextureID = "" end
        if solidColor then instance.Color = solidColor end
    elseif instance:IsA("SpecialMesh") then
        if TextureOriginals[instance] == nil then
            TextureOriginals[instance] = {Kind = "SpecialMesh", TextureId = instance.TextureId}
        end
        instance.TextureId = ""
    elseif instance:IsA("Texture") or instance:IsA("Decal") then
        if TextureOriginals[instance] == nil then
            TextureOriginals[instance] = {Kind = "Texture", Transparency = instance.Transparency}
        end
        instance.Transparency = 1
    elseif instance:IsA("SurfaceAppearance") then
        if TextureOriginals[instance] == nil then
            TextureOriginals[instance] = {
                Kind = "SurfaceAppearance",
                ColorMap = instance.ColorMap,
                NormalMap = instance.NormalMap,
                RoughnessMap = instance.RoughnessMap,
                MetalnessMap = instance.MetalnessMap
            }
        end
        instance.ColorMap = ""
        instance.NormalMap = ""
        instance.RoughnessMap = ""
        instance.MetalnessMap = ""
    elseif instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
        if TextureOriginals[instance] == nil then
            TextureOriginals[instance] = {Kind = "Image", ImageTransparency = instance.ImageTransparency}
        end
        instance.ImageTransparency = 1
    elseif instance:IsA("ParticleEmitter") or instance:IsA("Trail") or instance:IsA("Beam")
        or instance:IsA("Fire") or instance:IsA("Smoke") then
        if TextureOriginals[instance] == nil then
            TextureOriginals[instance] = {Kind = "AssetTexture", Property = "Texture", Value = instance.Texture}
        end
        instance.Texture = ""
    end
end

local function setSimpleTextures(mode)
    restoreSimpleTextures()
    if mode ~= "BASE" and mode ~= "WHITE" then return end
    ActiveTextureMode = mode
    SimpleTextureToken = SimpleTextureToken + 1
    local token = SimpleTextureToken
    SimpleTextureConnection = workspace.DescendantAdded:Connect(function(instance)
        task.defer(function()
            if SimpleTextureConnection and token == SimpleTextureToken and ActiveTextureMode == mode and instance.Parent then
                pcall(simplifyTextureInstance, instance, mode)
            end
        end)
    end)
    task.spawn(function()
        local descendants = workspace:GetDescendants()
        for index, instance in ipairs(descendants) do
            if token ~= SimpleTextureToken or ActiveTextureMode ~= mode then return end
            pcall(simplifyTextureInstance, instance, mode)
            if index % 220 == 0 then task.wait() end
        end
    end)
end

local function clearWireframe()
    WireframeToken = WireframeToken + 1
    if WireframeConnection then
        WireframeConnection:Disconnect()
        WireframeConnection = nil
    end
    if WireframeFolder and WireframeFolder.Parent then
        WireframeFolder:Destroy()
    end
    WireframeFolder = nil
    WireframePartCount = 0
end

local function setWireframe(enabled)
    clearWireframe()
    if not enabled then return end

    local token = WireframeToken
    local folder = Instance.new("Folder")
    folder.Name = "AXAHUB_BOUNDS_WIREFRAME"
    folder.Parent = workspace
    WireframeFolder = folder

    local function addBounds(instance)
        if token ~= WireframeToken or not WireframeFolder or not instance:IsA("BasePart") then return end
        if WireframePartCount >= 6000 then return end
        local box = Instance.new("SelectionBox")
        box.Name = "AXAHUB_PartBounds"
        box.Adornee = instance
        box.Color3 = THEME.AccentLight
        box.LineThickness = 0.025
        box.SurfaceTransparency = 1
        box.Parent = folder
        WireframePartCount = WireframePartCount + 1
    end

    WireframeConnection = workspace.DescendantAdded:Connect(function(instance)
        task.defer(function()
            if token == WireframeToken then addBounds(instance) end
        end)
    end)

    task.spawn(function()
        local descendants = workspace:GetDescendants()
        for index, instance in ipairs(descendants) do
            if token ~= WireframeToken then return end
            addBounds(instance)
            if index % 240 == 0 then task.wait() end
        end
        if token == WireframeToken then
            notify("Bounds overlay enabled for " .. tostring(WireframePartCount) .. " parts (6,000 part safety limit)", "info")
        end
    end)
end

local DisableEffectsToggle = createToggle(PerformancePage, "No FX", false, function(enabled)
    setVisualEffectsDisabled(enabled)
end, "Turns off particles, lights, beams and post-processing locally")
local TextureBaseButton
local TextureWhiteButton
local function refreshTextureModeButtons()
    local selectedColor = THEME.Accent
    local idleColor = THEME.SurfaceAlt
    if TextureBaseButton then
        TextureBaseButton.BackgroundColor3 = ActiveTextureMode == "BASE" and selectedColor or idleColor
        local label = TextureBaseButton:FindFirstChildOfClass("TextLabel")
        if label then label.TextColor3 = THEME.Text end
    end
    if TextureWhiteButton then
        TextureWhiteButton.BackgroundColor3 = ActiveTextureMode == "WHITE" and selectedColor or idleColor
        local label = TextureWhiteButton:FindFirstChildOfClass("TextLabel")
        if label then label.TextColor3 = THEME.Text end
    end
end
TextureBaseButton = createButton(PerformancePage, "PRESERVE BASE COLOURS · REMOVE TEXTURES", function()
    if ActiveTextureMode == "BASE" then
        setSimpleTextures(nil)
    else
        setSimpleTextures("BASE")
    end
    refreshTextureModeButtons()
    notify(ActiveTextureMode == "BASE" and "World textures hidden; original base colours preserved" or "World textures restored", "success")
end, {Height = 44, Keybind = false, TextSize = 13})
TextureWhiteButton = createButton(PerformancePage, "SOFT WHITE WORLD · REMOVE ALL TEXTURES", function()
    if ActiveTextureMode == "WHITE" then
        setSimpleTextures(nil)
    else
        setSimpleTextures("WHITE")
    end
    refreshTextureModeButtons()
    notify(ActiveTextureMode == "WHITE" and "World simplified to soft white" or "World textures restored", "success")
end, {Height = 44, Keybind = false, TextSize = 13})
refreshTextureModeButtons()
local WireframeToggle = createToggle(PerformancePage, "Show object bounds", false, function(enabled)
    setWireframe(enabled)
end, "Draws a wireframe box around world parts. Roblox does not expose raw mesh-triangle edges at runtime")

createButton(PerformancePage, "RESTORE", function()
    DisableEffectsToggle.Set(false, true)
    setSimpleTextures(nil)
    refreshTextureModeButtons()
    WireframeToggle.Set(false, true)
end, {Height = 42, Color = Color3.fromRGB(26, 54, 45), StrokeColor = THEME.Success})
FeatureToggles.DisableEffects = DisableEffectsToggle
FeatureToggles.Wireframe = WireframeToggle
RuntimeActions.RestoreVisuals = function()
    setVisualEffectsDisabled(false)
    restoreSimpleTextures()
    clearWireframe()
    DisableEffectsToggle.Set(false, false)
    setSimpleTextures(nil)
    refreshTextureModeButtons()
    WireframeToggle.Set(false, false)
end

createSection(PerformancePage, "ESP PERFORMANCE", "The existing highlight style and tracer layout are preserved")
createButton(PerformancePage, "REFRESH", function()
    for _, player in ipairs(Players:GetPlayers()) do
        updateVisualTarget(player)
        if IsEspActive then
            refreshPlayerHighlight(player)
        end
    end
    notify("Player visual cache refreshed", "success")
end, {Height = 38})

makePageHeader(ActivityPage, "Activity center", "A compact history of actions, notifications and addon diagnostics")
createSection(ActivityPage, "RECENT EVENTS", "The newest 120 events are kept in this session")
local ActivityActions = create("Frame", ActivityPage, {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundTransparency = 1
})
local ClearActivityButton = create("TextButton", ActivityActions, {
    Size = UDim2.new(0.5, -4, 1, 0),
    BackgroundColor3 = Color3.fromRGB(67, 35, 44),
    Text = "CLEAR",
    TextColor3 = THEME.Danger,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false
})
addCorner(ClearActivityButton, 8)
local CopyActivityButton = create("TextButton", ActivityActions, {
    Size = UDim2.new(0.5, -4, 1, 0),
    Position = UDim2.new(0.5, 8, 0, 0),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "COPY",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false
})
addCorner(CopyActivityButton, 8)
local ActivityList = create("Frame", ActivityPage, {
    Size = UDim2.new(1, 0, 0, 8),
    BackgroundTransparency = 1
})
local ActivityListLayout = create("UIListLayout", ActivityList, {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
})

local CP1251ByteByCodepoint = {
    [0x00A0] = 0xA0,
    [0x00A4] = 0xA4,
    [0x00A6] = 0xA6,
    [0x00A7] = 0xA7,
    [0x00A9] = 0xA9,
    [0x00AB] = 0xAB,
    [0x00AC] = 0xAC,
    [0x00AD] = 0xAD,
    [0x00AE] = 0xAE,
    [0x00B0] = 0xB0,
    [0x00B1] = 0xB1,
    [0x00B5] = 0xB5,
    [0x00B6] = 0xB6,
    [0x00B7] = 0xB7,
    [0x00BB] = 0xBB,
    [0x0401] = 0xA8,
    [0x0402] = 0x80,
    [0x0403] = 0x81,
    [0x0404] = 0xAA,
    [0x0405] = 0xBD,
    [0x0406] = 0xB2,
    [0x0407] = 0xAF,
    [0x0408] = 0xA3,
    [0x0409] = 0x8A,
    [0x040A] = 0x8C,
    [0x040B] = 0x8E,
    [0x040C] = 0x8D,
    [0x040E] = 0xA1,
    [0x040F] = 0x8F,
    [0x0410] = 0xC0,
    [0x0411] = 0xC1,
    [0x0412] = 0xC2,
    [0x0413] = 0xC3,
    [0x0414] = 0xC4,
    [0x0415] = 0xC5,
    [0x0416] = 0xC6,
    [0x0417] = 0xC7,
    [0x0418] = 0xC8,
    [0x0419] = 0xC9,
    [0x041A] = 0xCA,
    [0x041B] = 0xCB,
    [0x041C] = 0xCC,
    [0x041D] = 0xCD,
    [0x041E] = 0xCE,
    [0x041F] = 0xCF,
    [0x0420] = 0xD0,
    [0x0421] = 0xD1,
    [0x0422] = 0xD2,
    [0x0423] = 0xD3,
    [0x0424] = 0xD4,
    [0x0425] = 0xD5,
    [0x0426] = 0xD6,
    [0x0427] = 0xD7,
    [0x0428] = 0xD8,
    [0x0429] = 0xD9,
    [0x042A] = 0xDA,
    [0x042B] = 0xDB,
    [0x042C] = 0xDC,
    [0x042D] = 0xDD,
    [0x042E] = 0xDE,
    [0x042F] = 0xDF,
    [0x0430] = 0xE0,
    [0x0431] = 0xE1,
    [0x0432] = 0xE2,
    [0x0433] = 0xE3,
    [0x0434] = 0xE4,
    [0x0435] = 0xE5,
    [0x0436] = 0xE6,
    [0x0437] = 0xE7,
    [0x0438] = 0xE8,
    [0x0439] = 0xE9,
    [0x043A] = 0xEA,
    [0x043B] = 0xEB,
    [0x043C] = 0xEC,
    [0x043D] = 0xED,
    [0x043E] = 0xEE,
    [0x043F] = 0xEF,
    [0x0440] = 0xF0,
    [0x0441] = 0xF1,
    [0x0442] = 0xF2,
    [0x0443] = 0xF3,
    [0x0444] = 0xF4,
    [0x0445] = 0xF5,
    [0x0446] = 0xF6,
    [0x0447] = 0xF7,
    [0x0448] = 0xF8,
    [0x0449] = 0xF9,
    [0x044A] = 0xFA,
    [0x044B] = 0xFB,
    [0x044C] = 0xFC,
    [0x044D] = 0xFD,
    [0x044E] = 0xFE,
    [0x044F] = 0xFF,
    [0x0451] = 0xB8,
    [0x0452] = 0x90,
    [0x0453] = 0x83,
    [0x0454] = 0xBA,
    [0x0455] = 0xBE,
    [0x0456] = 0xB3,
    [0x0457] = 0xBF,
    [0x0458] = 0xBC,
    [0x0459] = 0x9A,
    [0x045A] = 0x9C,
    [0x045B] = 0x9E,
    [0x045C] = 0x9D,
    [0x045E] = 0xA2,
    [0x045F] = 0x9F,
    [0x0490] = 0xA5,
    [0x0491] = 0xB4,
    [0x2013] = 0x96,
    [0x2014] = 0x97,
    [0x2018] = 0x91,
    [0x2019] = 0x92,
    [0x201A] = 0x82,
    [0x201C] = 0x93,
    [0x201D] = 0x94,
    [0x201E] = 0x84,
    [0x2020] = 0x86,
    [0x2021] = 0x87,
    [0x2022] = 0x95,
    [0x2026] = 0x85,
    [0x2030] = 0x89,
    [0x2039] = 0x8B,
    [0x203A] = 0x9B,
    [0x20AC] = 0x88,
    [0x2116] = 0xB9,
    [0x2122] = 0x99,
}

local function readUtf8Codepoint(value, index)
    local first = string.byte(value, index)
    if not first then return nil end
    if first < 0x80 then return first, index + 1 end

    local second = string.byte(value, index + 1)
    if not second or second < 0x80 or second > 0xBF then return nil end

    if first >= 0xC2 and first <= 0xDF then
        return (first - 0xC0) * 0x40 + (second - 0x80), index + 2
    end

    local third = string.byte(value, index + 2)
    if not third or third < 0x80 or third > 0xBF then return nil end
    if first >= 0xE0 and first <= 0xEF then
        if first == 0xE0 and second < 0xA0 then return nil end
        if first == 0xED and second >= 0xA0 then return nil end
        local cp = (first - 0xE0) * 0x1000 + (second - 0x80) * 0x40 + (third - 0x80)
        return cp, index + 3
    end

    local fourth = string.byte(value, index + 3)
    if first < 0xF0 or first > 0xF4 or not fourth or fourth < 0x80 or fourth > 0xBF then
        return nil
    end
    if first == 0xF0 and second < 0x90 then return nil end
    if first == 0xF4 and second > 0x8F then return nil end
    local cp = (first - 0xF0) * 0x40000 + (second - 0x80) * 0x1000
        + (third - 0x80) * 0x40 + (fourth - 0x80)
    return cp, index + 4
end

local function isValidUtf8(value)
    local index = 1
    while index <= #value do
        local _, nextIndex = readUtf8Codepoint(value, index)
        if not nextIndex then return false end
        index = nextIndex
    end
    return true
end

local function repairMojibake(value)
    if type(value) ~= "string" or value == "" then return value end

    local markers = {
        "Рђ", "Р°", "Рѕ", "РЅ", "Рµ", "Р»", "Рё", "Рќ", "Р–",
        "СЃ", "СЂ", "Сѓ", "С‚", "С‹", "СЏ", "СЊ", "С‘", "С…", "СЌ"
    }
    local suspicious = false
    for _, marker in ipairs(markers) do
        if string.find(value, marker, 1, true) then
            suspicious = true
            break
        end
    end
    if not suspicious then return value end

    local bytes = {}
    local index = 1
    while index <= #value do
        local codepoint, nextIndex = readUtf8Codepoint(value, index)
        if not codepoint then return value end

        local byteValue = codepoint < 0x80 and codepoint or CP1251ByteByCodepoint[codepoint]
        if not byteValue then return value end
        bytes[#bytes + 1] = string.char(byteValue)
        index = nextIndex
    end

    local candidate = table.concat(bytes)
    if isValidUtf8(candidate) then
        return candidate
    end
    return value
end

local CyrillicLogTranslit = {
    [0x0401] = "Yo", [0x0410] = "A", [0x0411] = "B", [0x0412] = "V", [0x0413] = "G",
    [0x0414] = "D", [0x0415] = "E", [0x0416] = "Zh", [0x0417] = "Z", [0x0418] = "I",
    [0x0419] = "Y", [0x041A] = "K", [0x041B] = "L", [0x041C] = "M", [0x041D] = "N",
    [0x041E] = "O", [0x041F] = "P", [0x0420] = "R", [0x0421] = "S", [0x0422] = "T",
    [0x0423] = "U", [0x0424] = "F", [0x0425] = "Kh", [0x0426] = "Ts", [0x0427] = "Ch",
    [0x0428] = "Sh", [0x0429] = "Shch", [0x042A] = "", [0x042B] = "Y", [0x042C] = "",
    [0x042D] = "E", [0x042E] = "Yu", [0x042F] = "Ya",
    [0x0430] = "a", [0x0431] = "b", [0x0432] = "v", [0x0433] = "g", [0x0434] = "d",
    [0x0435] = "e", [0x0436] = "zh", [0x0437] = "z", [0x0438] = "i", [0x0439] = "y",
    [0x043A] = "k", [0x043B] = "l", [0x043C] = "m", [0x043D] = "n", [0x043E] = "o",
    [0x043F] = "p", [0x0440] = "r", [0x0441] = "s", [0x0442] = "t", [0x0443] = "u",
    [0x0444] = "f", [0x0445] = "kh", [0x0446] = "ts", [0x0447] = "ch", [0x0448] = "sh",
    [0x0449] = "shch", [0x044A] = "", [0x044B] = "y", [0x044C] = "", [0x044D] = "e",
    [0x044E] = "yu", [0x044F] = "ya", [0x0451] = "yo",
    [0x0404] = "Ye", [0x0406] = "I", [0x0407] = "Yi", [0x0490] = "G",
    [0x0454] = "ye", [0x0456] = "i", [0x0457] = "yi", [0x0491] = "g"
}

local function transliterateLogMessage(value)
    local pieces = {}
    local index = 1
    while index <= #value do
        local codepoint, nextIndex = readUtf8Codepoint(value, index)
        if not codepoint then
            pieces[#pieces + 1] = "?"
            index = index + 1
        else
            if codepoint < 0x80 then
                pieces[#pieces + 1] = string.char(codepoint)
            elseif CyrillicLogTranslit[codepoint] ~= nil then
                pieces[#pieces + 1] = CyrillicLogTranslit[codepoint]
            elseif codepoint == 0x00A0 then
                pieces[#pieces + 1] = " "
            elseif codepoint == 0x00B7 then
                pieces[#pieces + 1] = " | "
            elseif codepoint == 0x2013 or codepoint == 0x2014 then
                pieces[#pieces + 1] = "-"
            elseif codepoint == 0x2018 or codepoint == 0x2019 then
                pieces[#pieces + 1] = "'"
            elseif codepoint == 0x201C or codepoint == 0x201D then
                pieces[#pieces + 1] = '"'
            elseif codepoint == 0x2026 then
                pieces[#pieces + 1] = "..."
            elseif codepoint == 0x2116 then
                pieces[#pieces + 1] = "No."
            elseif codepoint == 0x00B0 then
                pieces[#pieces + 1] = " deg"
            else
                pieces[#pieces + 1] = "?"
            end
            index = nextIndex
        end
    end
    return table.concat(pieces)
end

RefreshActivityLog = function()
    if not ActivityList or not ActivityList.Parent then
        return
    end
    for _, child in ipairs(ActivityList:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    for index, entry in ipairs(ActivityEntries) do
        local row = create("Frame", ActivityList, {
            Size = UDim2.new(1, 0, 0, 42),
            BackgroundColor3 = THEME.SurfaceAlt,
            BorderSizePixel = 0,
            LayoutOrder = index
        })
        addCorner(row, 8)
        local tone = entry.kind == "error" and THEME.Danger or entry.kind == "success" and THEME.Success or entry.kind == "warning" and THEME.Warning or THEME.AccentLight
        create("Frame", row, {
            Size = UDim2.new(0, 3, 1, -12),
            Position = UDim2.new(0, 7, 0, 6),
            BackgroundColor3 = tone,
            BorderSizePixel = 0
        })
        create("TextLabel", row, {
            Size = UDim2.fromOffset(68, 42),
            Position = UDim2.new(0, 16, 0, 0),
            BackgroundTransparency = 1,
            Text = entry.time,
            TextColor3 = THEME.Muted,
            Font = Enum.Font.Code,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        create("TextLabel", row, {
            Size = UDim2.new(1, -98, 1, 0),
            Position = UDim2.new(0, 82, 0, 0),
            BackgroundTransparency = 1,
            Text = repairMojibake(entry.message),
            TextColor3 = THEME.Text,
            Font = Enum.Font.Gotham,
            TextSize = 14,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left
        })
    end
    ActivityList.Size = UDim2.new(1, 0, 0, math.max(ActivityListLayout.AbsoluteContentSize.Y, 8))
end

trackConnection(ActivityListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ActivityList.Size = UDim2.new(1, 0, 0, math.max(ActivityListLayout.AbsoluteContentSize.Y, 8))
end))
trackConnection(ClearActivityButton.MouseButton1Click:Connect(function()
    table.clear(ActivityEntries)
    RefreshActivityLog()
    notify("Activity log cleared", "info")
end))
trackConnection(CopyActivityButton.MouseButton1Click:Connect(function()
    if type(setclipboard) ~= "function" then
        notify("Clipboard API is unavailable", "warning")
        return
    end
    local lines = {}
    for index = #ActivityEntries, 1, -1 do
        local entry = ActivityEntries[index]
        local message = transliterateLogMessage(repairMojibake(entry.message))
        local status = entry.kind == "error" and "ERROR" or entry.kind == "warning" and "WARNING" or entry.kind == "success" and "SUCCESS" or "INFO"
        table.insert(lines, "[" .. entry.time .. "] " .. status .. "  " .. message)
    end
    local ok = pcall(setclipboard, table.concat(lines, "\n"))
    notify(ok and "Activity log copied" or "Clipboard access failed", ok and "success" or "error")
end))
RefreshActivityLog()
end

do
local AddonUI = {Rows = {}}
AddonUI.Header = makePageHeader(AddonsPage, "Addons", "")
AddonUI.Header.LayoutOrder = 1
AddonUI.RepositoryButton = create("TextButton", AddonsPage, {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "BROWSE ONLINE LIBRARY",
    TextColor3 = THEME.AccentLight,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    AutoButtonColor = false,
    BorderSizePixel = 0,
    LayoutOrder = 2
})
addCorner(AddonUI.RepositoryButton, 8)
addStroke(AddonUI.RepositoryButton, THEME.Accent, 0.42, 1)
AddonUI.RepositorySpacer = create("Frame", AddonsPage, {
    Size = UDim2.new(1, 0, 0, 5),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    LayoutOrder = 3
})

AddonUI.NameRow = create("Frame", AddonsPage, {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundTransparency = 1,
    LayoutOrder = 4
})
AddonUI.BackButton = create("TextButton", AddonUI.NameRow, {
    Size = UDim2.fromOffset(38, 38),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "←",
    TextColor3 = THEME.AccentLight,
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    AutoButtonColor = false,
    Visible = false
})
addCorner(AddonUI.BackButton, 6)
AddonUI.NameBox = create("TextBox", AddonUI.NameRow, {
    Size = UDim2.new(1, 0, 0, 38),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "",
    PlaceholderText = "Addon name",
    PlaceholderColor3 = THEME.Muted,
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamMedium,
    TextSize = 16,
    ClearTextOnFocus = false
})
addCorner(AddonUI.NameBox, 6)
addStroke(AddonUI.NameBox, THEME.Border, 0.5, 1)
addPadding(AddonUI.NameBox, 12, 12, 0, 0)
AddonUI.EditorToggleButton = create("TextButton", AddonsPage, {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "OPEN CODE EDITOR",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false,
    BorderSizePixel = 0,
    LayoutOrder = 5
})
addCorner(AddonUI.EditorToggleButton, 7)
addStroke(AddonUI.EditorToggleButton, THEME.Border, 0.48, 1)
AddonUI.EditorExpanded = false

AddonUI.Target = "__panel"
local function refreshAddonTargetLabel()
    AddonUI.Target = AddonUI.Target or "__panel"
end
AddonUI.BackButton.MouseButton1Click:Connect(function()
    EditingAddonName = nil
    animate(AddonUI.NameBox, 0.22, {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 38)
    }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    animate(AddonUI.BackButton, 0.16, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    task.delay(0.18, function()
        if not EditingAddonName then AddonUI.BackButton.Visible = false end
    end)
    AddonUI.NameBox.Text = ""
    AddonUI.SetCodeText("")
    AddonUI.SaveButton.Text = "SAVE"
    AddonUI.Target = "__panel"
    refreshAddonTargetLabel()
end)
refreshAddonTargetLabel()
AddonUI.StatusStripe = create("Frame", AddonsPage, {
    Size = UDim2.new(1, 0, 0, 3),
    BackgroundColor3 = THEME.Danger,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Visible = false,
    LayoutOrder = 6
})
AddonUI.Editor = create("ScrollingFrame", AddonsPage, {
    Size = UDim2.new(1, 0, 0, 250),
    BackgroundColor3 = Color3.fromRGB(12, 15, 23),
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    ScrollBarImageColor3 = THEME.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ClipsDescendants = true,
    Active = true,
    ScrollingDirection = Enum.ScrollingDirection.XY,
    AutomaticCanvasSize = Enum.AutomaticSize.None,
    Visible = false,
    LayoutOrder = 7
})
addCorner(AddonUI.Editor, 6)
addStroke(AddonUI.Editor, THEME.Border, 0.35, 1)
AddonUI.ErrorMarker = create("Frame", AddonUI.Editor, {
    Size = UDim2.new(1, 0, 0, 19),
    Position = UDim2.fromOffset(0, 10),
    BackgroundColor3 = Color3.fromRGB(130, 35, 48),
    BackgroundTransparency = 0.68,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 1
})
AddonUI.FontScale = 100
AddonUI.ErrorLine = nil
AddonUI.ErrorSource = nil
AddonUI.ShowLineNumbers = true
AddonUI.Pages = {}
AddonUI.PageLimit = 8500
AddonUI.BulkUpdating = false
AddonUI.ActiveCodeBox = nil

local scheduleEditorRefresh

local function createAddonEditorPage(initialText)
    local pageFrame = create("Frame", AddonUI.Editor, {
        Size = UDim2.new(1, 0, 0, 270),
        Position = UDim2.fromOffset(0, 10),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 2
    })
    local lineNumbers = create("TextLabel", pageFrame, {
        Size = UDim2.new(0, 36, 0, 270),
        Position = UDim2.fromOffset(4, 10),
        BackgroundTransparency = 1,
        Text = "1",
        TextColor3 = Color3.fromRGB(116, 126, 151),
        Font = Enum.Font.Code,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = false,
        Active = false,
        Selectable = false,
        AutoLocalize = false,
        SkipLocalization = true,
        ZIndex = 3
    })
    local codeBox = create("TextBox", pageFrame, {
        Size = UDim2.new(0, 820, 0, 270),
        Position = UDim2.fromOffset(54, 10),
        BackgroundTransparency = 1,
        Text = initialText or "",
        PlaceholderText = "Lua code",
        PlaceholderColor3 = Color3.fromRGB(116, 126, 151),
        TextColor3 = Color3.fromRGB(220, 226, 240),
        Font = Enum.Font.Code,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ClearTextOnFocus = false,
        MultiLine = true,
        TextWrapped = false,
        TextTransparency = 0,
        SkipLocalization = true,
        Active = true,
        Selectable = true,
        TextEditable = true,
        AutoLocalize = false,
        ZIndex = 6
    })
    pcall(function() codeBox.MaxVisibleGraphemes = -1 end)
    local page = {
        Frame = pageFrame,
        LineNumbers = lineNumbers,
        CodeBox = codeBox,
        StartLine = 1,
        LineCount = 1,
        Y = 10
    }
    page.FocusConnection = codeBox.Focused:Connect(function()
        AddonUI.ActiveCodeBox = codeBox
    end)
    page.FocusLostConnection = codeBox.FocusLost:Connect(function()
        if not AddonUI.BulkUpdating and #codeBox.Text > AddonUI.PageLimit then
            local combined = AddonUI.GetCodeText()
            AddonUI.SetCodeText(combined, false)
        end
    end)
    page.TextConnection = codeBox:GetPropertyChangedSignal("Text"):Connect(function()
        if not AddonUI.BulkUpdating and scheduleEditorRefresh then
            scheduleEditorRefresh()
        end
    end)
    table.insert(AddonUI.Pages, page)
    return page
end

AddonUI.Pages[1] = nil
AddonUI.CodeBox = nil
AddonUI.LineNumbers = nil

AddonUI.Utf8SequenceLengthAt = function(source, position)
    local first = string.byte(source, position)
    if not first or first < 128 then
        return 1
    elseif first >= 194 and first <= 223 then
        return 2
    elseif first >= 224 and first <= 239 then
        return 3
    elseif first >= 240 and first <= 244 then
        return 4
    end
    return 1
end

AddonUI.SafeUtf8ChunkEnd = function(source, position, stop, sourceLength)
    if stop >= sourceLength then
        return sourceLength
    end
    local nextByte = string.byte(source, stop + 1)
    if nextByte and nextByte >= 128 and nextByte <= 191 then
        while stop >= position do
            nextByte = string.byte(source, stop + 1)
            if not nextByte or nextByte < 128 or nextByte > 191 then
                break
            end
            stop = stop - 1
        end
        if stop < position then
            stop = math.min(sourceLength, position + AddonUI.Utf8SequenceLengthAt(source, position) - 1)
        end
    end
    return stop
end

local function splitAddonSource(source, limit)
    local chunks = {}
    local position = 1
    local sourceLength = #source
    limit = limit or AddonUI.PageLimit
    if sourceLength == 0 then
        return {""}
    end
    while position <= sourceLength do
        local stop = math.min(sourceLength, position + limit - 1)
        stop = AddonUI.SafeUtf8ChunkEnd(source, position, stop, sourceLength)
        if stop < sourceLength then
            local searchStart = math.max(position, stop - math.floor(limit * 0.28))
            local lastNewline = nil
            local lineCount = 0
            local lineLimitReached = false
            for index = position, stop do
                if string.byte(source, index) == 10 then
                    lineCount = lineCount + 1
                    lastNewline = index
                    if lineCount >= 1000 then
                        stop = index
                        lineLimitReached = true
                        break
                    end
                end
            end
            if not lineLimitReached and lastNewline and lastNewline >= searchStart then
                stop = lastNewline
            end
            stop = AddonUI.SafeUtf8ChunkEnd(source, position, stop, sourceLength)
        end
        if stop < position then
            stop = math.min(sourceLength, position + AddonUI.Utf8SequenceLengthAt(source, position) - 1)
        end
        chunks[#chunks + 1] = source:sub(position, stop)
        position = stop + 1
    end
    return chunks
end

function AddonUI.GetCodeText()
    local chunks = table.create(#AddonUI.Pages)
    for index = 1, #AddonUI.Pages do
        local page = AddonUI.Pages[index]
        chunks[index] = page and page.CodeBox and page.CodeBox.Text or ""
    end
    return table.concat(chunks)
end

function AddonUI.SetCodeText(source, focusEnd)
    source = tostring(source or "")
    if #source > 280000 then
        return false, "Addon source exceeds the 280 KB editor limit"
    end
    local chunks = splitAddonSource(source, AddonUI.PageLimit)
    AddonUI.BulkUpdating = true
    for index, chunk in ipairs(chunks) do
        local page = AddonUI.Pages[index]
        if not page then
            page = createAddonEditorPage("")
        end
        page.Frame.Visible = true
        page.CodeBox.Text = chunk
    end
    for index = #AddonUI.Pages, #chunks + 1, -1 do
        local page = AddonUI.Pages[index]
        if page then
            if page.FocusConnection then page.FocusConnection:Disconnect() end
            if page.FocusLostConnection then page.FocusLostConnection:Disconnect() end
            if page.TextConnection then page.TextConnection:Disconnect() end
            if page.Frame and page.Frame.Parent then page.Frame:Destroy() end
            table.remove(AddonUI.Pages, index)
        end
    end
    AddonUI.BulkUpdating = false
    AddonUI.CodeBox = AddonUI.Pages[1].CodeBox
    AddonUI.LineNumbers = AddonUI.Pages[1].LineNumbers
    AddonUI.ActiveCodeBox = AddonUI.Pages[#AddonUI.Pages].CodeBox
    AddonUI.RefreshEditor()
    if focusEnd then
        local active = AddonUI.Pages[#AddonUI.Pages].CodeBox
        active:CaptureFocus()
        active.CursorPosition = #active.Text + 1
    end
    return true, #chunks
end

createAddonEditorPage("")
AddonUI.CodeBox = AddonUI.Pages[1].CodeBox
AddonUI.LineNumbers = AddonUI.Pages[1].LineNumbers
AddonUI.ActiveCodeBox = AddonUI.CodeBox

function AddonUI.RefreshEditor()
    if not AddonUI.Pages or #AddonUI.Pages == 0 then return end
    local source = AddonUI.GetCodeText()
    if (AddonUI.ErrorSource and source ~= AddonUI.ErrorSource) or (AddonUI.StatusSource and source ~= AddonUI.StatusSource) then
        AddonUI.ErrorLine = nil
        AddonUI.ErrorSource = nil
        AddonUI.StatusSource = nil
        if AddonUI.StatusStripe then
            AddonUI.StatusStripe.Visible = false
        end
    end
    local fontSize = math.max(14, math.floor(14 * AddonUI.FontScale / 100 + 0.5))

    local lineHeight = fontSize
    local metricOk, oneLineBounds = pcall(function()
        return TextService:GetTextSize("Ag", fontSize, Enum.Font.Code, Vector2.new(1000000, 1000000))
    end)
    local twoLineOk, twoLineBounds = pcall(function()
        return TextService:GetTextSize("Ag\nAg", fontSize, Enum.Font.Code, Vector2.new(1000000, 1000000))
    end)
    if metricOk and twoLineOk and oneLineBounds and twoLineBounds then
        local measuredLineHeight = twoLineBounds.Y - oneLineBounds.Y
        if measuredLineHeight > 0 then
            lineHeight = measuredLineHeight
        elseif oneLineBounds.Y > 0 then
            lineHeight = oneLineBounds.Y
        end
    elseif metricOk and oneLineBounds and oneLineBounds.Y > 0 then
        lineHeight = oneLineBounds.Y
    end
    lineHeight = math.max(1, math.ceil(lineHeight))
    local left = AddonUI.ShowLineNumbers and 48 or 12
    local pageY = 10
    local globalLine = 1
    local totalWidth = math.max(AddonUI.Editor.AbsoluteSize.X, 600)
    local errorY = nil
    local errorWidth = totalWidth

    for pageIndex, page in ipairs(AddonUI.Pages) do
        local pageSource = page.CodeBox.Text or ""
        local newlineCount = select(2, pageSource:gsub("\n", ""))
        local endsWithNewline = pageSource:sub(-1) == "\n"
        local displayLines = newlineCount + ((pageIndex < #AddonUI.Pages and endsWithNewline) and 0 or 1)
        displayLines = math.max(displayLines, 1)
        local longestLine = 0
        for line in (pageSource .. "\n"):gmatch("(.-)\n") do
            longestLine = math.max(longestLine, #line)
        end
        local measuredWidth = 0
        if longestLine > 0 then
            local sample = string.rep("W", math.min(longestLine, 9000))
            local measuredOk, measured = pcall(function()
                return TextService:GetTextSize(sample, fontSize, Enum.Font.Code, Vector2.new(1000000, lineHeight))
            end)
            if measuredOk and measured then
                measuredWidth = measured.X
            else
                measuredWidth = longestLine * (fontSize * 0.62)
            end
        end
        local contentWidth = math.max(AddonUI.Editor.AbsoluteSize.X - left - 10, math.ceil((measuredWidth + 36) / 160) * 160)

        local contentHeight = math.max(1, displayLines * lineHeight)
        local lineNumbers = {}
        for lineIndex = 1, displayLines do
            lineNumbers[lineIndex] = tostring(globalLine + lineIndex - 1)
        end
        page.LineNumbers.Text = table.concat(lineNumbers, "\n")
        page.LineNumbers.Visible = AddonUI.ShowLineNumbers
        page.LineNumbers.TextSize = fontSize
        page.LineNumbers.Size = UDim2.fromOffset(36, contentHeight)
        page.LineNumbers.Position = UDim2.fromOffset(4, 10)
        page.CodeBox.Position = UDim2.fromOffset(left, 10)
        page.CodeBox.Size = UDim2.fromOffset(contentWidth, contentHeight)
        page.CodeBox.TextSize = fontSize
        page.CodeBox.TextColor3 = THEME.Text
        page.CodeBox.TextTransparency = 0
        page.CodeBox.ZIndex = 6
        pcall(function() page.CodeBox.MaxVisibleGraphemes = -1 end)
        page.Frame.Position = UDim2.fromOffset(0, pageY)
        page.Frame.Size = UDim2.fromOffset(contentWidth + left + 12, contentHeight + 10)
        page.StartLine = globalLine
        page.LineCount = displayLines
        page.Y = pageY
        totalWidth = math.max(totalWidth, contentWidth + left + 12)
        if AddonUI.ErrorLine and AddonUI.ErrorSource == source
            and AddonUI.ErrorLine >= globalLine and AddonUI.ErrorLine < globalLine + displayLines then
            errorY = pageY + 10 + (AddonUI.ErrorLine - globalLine) * lineHeight
            errorWidth = contentWidth + left + 10
        end
        globalLine = globalLine + newlineCount
        pageY = pageY + contentHeight
    end

    local trailingBlankLines = 2
    local totalHeight = math.max(
        AddonUI.Editor.AbsoluteSize.Y,
        pageY + 2 + trailingBlankLines * lineHeight
    )
    local canvasSize = UDim2.fromOffset(totalWidth, totalHeight)
    if AddonUI.Editor.CanvasSize ~= canvasSize then
        AddonUI.Editor.CanvasSize = canvasSize
    end
    if errorY then
        AddonUI.ErrorMarker.Visible = true
        AddonUI.ErrorMarker.Position = UDim2.fromOffset(0, errorY)
        AddonUI.ErrorMarker.Size = UDim2.fromOffset(errorWidth, lineHeight)
    else
        AddonUI.ErrorMarker.Visible = false
    end
    local maxX = math.max(0, AddonUI.Editor.CanvasSize.X.Offset - AddonUI.Editor.AbsoluteSize.X)
    local maxY = math.max(0, AddonUI.Editor.CanvasSize.Y.Offset - AddonUI.Editor.AbsoluteSize.Y)
    local canvasPosition = AddonUI.Editor.CanvasPosition
    if canvasPosition.X > maxX or canvasPosition.Y > maxY then
        AddonUI.Editor.CanvasPosition = Vector2.new(math.min(canvasPosition.X, maxX), math.min(canvasPosition.Y, maxY))
    end
end

AddonUI.Toolbar = create("Frame", AddonsPage, {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundTransparency = 1,
    Visible = false,
    LayoutOrder = 8
})
AddonUI.ClipboardButton = create("TextButton", AddonUI.Toolbar, {
    Size = UDim2.fromOffset(38, 38),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "",
    AutoButtonColor = false
})
AddonUI.CopyButton = AddonUI.ClipboardButton
pcall(function() AddonUI.ClipboardButton.ToolTip = "Copy the complete addon source as UTF-8" end)
addCorner(AddonUI.ClipboardButton, 6)
local ClipboardBack = create("Frame", AddonUI.ClipboardButton, {
    Size = UDim2.fromOffset(16, 18),
    Position = UDim2.fromOffset(11, 12),
    BackgroundColor3 = THEME.SurfaceAlt,
    BorderSizePixel = 0
})
addCorner(ClipboardBack, 3)
addStroke(ClipboardBack, THEME.AccentLight, 0.08, 1.5)
local ClipboardFront = create("Frame", AddonUI.ClipboardButton, {
    Size = UDim2.fromOffset(15, 17),
    Position = UDim2.fromOffset(14, 8),
    BackgroundColor3 = THEME.SurfaceAlt,
    BorderSizePixel = 0
})
addCorner(ClipboardFront, 3)
addStroke(ClipboardFront, THEME.AccentLight, 0.02, 1.5)
local ClipboardClip = create("Frame", ClipboardFront, {
    Size = UDim2.fromOffset(7, 3),
    Position = UDim2.new(0.5, -3.5, 0, -1),
    BackgroundColor3 = THEME.AccentLight,
    BorderSizePixel = 0
})
addCorner(ClipboardClip, 2)
AddonUI.PasteButton = create("TextButton", AddonUI.Toolbar, {
    Size = UDim2.fromOffset(62, 38),
    Position = UDim2.fromOffset(42, 0),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "PASTE",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    AutoButtonColor = false
})
addCorner(AddonUI.PasteButton, 6)
AddonUI.LineNumbersButton = create("TextButton", AddonUI.Toolbar, {
    Size = UDim2.fromOffset(40, 38),
    Position = UDim2.fromOffset(108, 0),
    BackgroundColor3 = THEME.Accent,
    Text = "LN",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false
})
addCorner(AddonUI.LineNumbersButton, 6)
AddonUI.ZoomLabel = create("TextLabel", AddonUI.Toolbar, {
    Size = UDim2.fromOffset(42, 38),
    Position = UDim2.fromOffset(152, 0),
    BackgroundTransparency = 1,
    Text = "100%",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Code,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Center
})
AddonUI.SaveButton = create("TextButton", AddonUI.Toolbar, {
    Size = UDim2.new(1, -200, 0, 38),
    Position = UDim2.new(0, 200, 0, 0),
    BackgroundColor3 = THEME.Accent,
    Text = "SAVE",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false
})
addCorner(AddonUI.SaveButton, 6)

function AddonUI.SetEditorExpanded(expanded)
    AddonUI.EditorExpanded = expanded == true
    AddonUI.Toolbar.Visible = AddonUI.EditorExpanded
    AddonUI.Editor.Visible = AddonUI.EditorExpanded
    AddonUI.EditorToggleButton.Text = AddonUI.EditorExpanded and "CLOSE CODE EDITOR" or "OPEN CODE EDITOR"
    animate(AddonUI.EditorToggleButton, 0.16, {
        BackgroundColor3 = AddonUI.EditorExpanded and THEME.SurfaceHover or THEME.SurfaceAlt
    })
end
trackConnection(AddonUI.EditorToggleButton.MouseButton1Click:Connect(function()
    AddonUI.SetEditorExpanded(not AddonUI.EditorExpanded)
end))
AddonUI.SetEditorExpanded(false)

function AddonUI.LoadSaved(name)
    if not SavedAddons[name] then
        return
    end
    AddonUI.SetEditorExpanded(true)

    local focusedBox = UserInputService:GetFocusedTextBox()
    if focusedBox then
        local belongsToEditor = false
        pcall(function()
            belongsToEditor = focusedBox:IsDescendantOf(AddonUI.Editor)
        end)
        if belongsToEditor then
            pcall(function() focusedBox:ReleaseFocus() end)
        end
    end

    EditingAddonName = name
    AddonUI.BackButton.Visible = true
    AddonUI.BackButton.BackgroundTransparency = 1
    animate(AddonUI.BackButton, 0.18, {BackgroundTransparency = 0}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    animate(AddonUI.NameBox, 0.22, {
        Size = UDim2.new(1, -46, 0, 38),
        Position = UDim2.fromOffset(46, 0)
    }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    AddonUI.NameBox.Text = name
    AddonUI.SetCodeText(SavedAddons[name])
    AddonUI.SaveButton.Text = "UPDATE"
    AddonUI.Target = SavedAddonTargets[name] or "__panel"
    refreshAddonTargetLabel()

    AddonUI.CodeBox = AddonUI.Pages[1].CodeBox
    AddonUI.LineNumbers = AddonUI.Pages[1].LineNumbers
    AddonUI.ActiveCodeBox = AddonUI.Pages[1].CodeBox
    AddonUI.RefreshEditor()
    AddonUI.Editor.CanvasPosition = Vector2.new(0, 0)
    AddonsPage.CanvasPosition = Vector2.new(0, 0)
    pcall(function()
        AddonUI.Pages[1].CodeBox.CursorPosition = 1
    end)
    task.defer(function()
        if EditingAddonName == name and AddonUI.Editor and AddonUI.Editor.Parent then
            AddonUI.RefreshEditor()
            AddonUI.Editor.CanvasPosition = Vector2.new(0, 0)
            AddonsPage.CanvasPosition = Vector2.new(0, 0)
        end
    end)
    notify("Editing " .. name, "success")
end

AddonUI.RefreshQueued = false
scheduleEditorRefresh = function()
    if AddonUI.RefreshQueued then return end
    AddonUI.RefreshQueued = true
    task.defer(function()
        AddonUI.RefreshQueued = false
        if AddonUI.CodeBox and AddonUI.CodeBox.Parent then
            AddonUI.RefreshEditor()
        end
    end)
end
local function readAddonClipboard()
    local readers = {}
    local function addReader(callback)
        if type(callback) == "function" then
            readers[#readers + 1] = callback
        end
    end
    addReader(getclipboard)
    addReader(readclipboard)
    addReader(get_clipboard)
    addReader(read_clipboard)
    if type(syn) == "table" then
        addReader(syn.read_clipboard)
        addReader(syn.getclipboard)
    end
    if type(clipboard) == "table" then
        addReader(clipboard.get)
        addReader(clipboard.read)
    end
    local function addEnvironmentReaders(environment)
        if type(environment) ~= "table" then return end
        addReader(environment.getclipboard)
        addReader(environment.readclipboard)
        addReader(environment.get_clipboard)
        addReader(environment.read_clipboard)
        if type(environment.syn) == "table" then
            addReader(environment.syn.read_clipboard)
            addReader(environment.syn.getclipboard)
        end
        if type(environment.clipboard) == "table" then
            addReader(environment.clipboard.get)
            addReader(environment.clipboard.read)
        end
    end
    pcall(function()
        if type(getgenv) == "function" then addEnvironmentReaders(getgenv()) end
    end)
    pcall(function()
        if type(getfenv) == "function" then addEnvironmentReaders(getfenv(0)) end
    end)
    for _, reader in ipairs(readers) do
        local ok, value = pcall(reader)
        if ok and type(value) == "string" then
            return value, "clipboard"
        end
    end
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, exists = pcall(isfile, "axahub_clipboard_fallback.lua")
        if ok and exists then
            local readOk, value = pcall(readfile, "axahub_clipboard_fallback.lua")
            if readOk and type(value) == "string" then
                return value, "file"
            end
        end
    end
    return nil, "unavailable"
end

AddonUI.WriteAddonSourceToClipboard = function(source)
    local writers = {}
    if type(setclipboard) == "function" then
        writers[#writers + 1] = function() return setclipboard(source) end
    end
    if type(toclipboard) == "function" then
        writers[#writers + 1] = function() return toclipboard(source) end
    end
    if type(writeclipboard) == "function" then
        writers[#writers + 1] = function() return writeclipboard(source) end
    end
    if type(set_clipboard) == "function" then
        writers[#writers + 1] = function() return set_clipboard(source) end
    end
    if type(syn) == "table" then
        writers[#writers + 1] = function()
            if type(syn.write_clipboard) == "function" then return syn.write_clipboard(source) end
            if type(syn.setclipboard) == "function" then return syn.setclipboard(source) end
            return false
        end
    end
    if type(clipboard) == "table" and type(clipboard.set) == "function" then
        writers[#writers + 1] = function() return clipboard.set(source) end
    end
    local function addEnvironmentWriters(environment)
        if type(environment) ~= "table" then return end
        local function addWriter(callback)
            if type(callback) == "function" then
                local callbackRef = callback
                writers[#writers + 1] = function() return callbackRef(source) end
            end
        end
        addWriter(environment.setclipboard)
        addWriter(environment.toclipboard)
        addWriter(environment.writeclipboard)
        addWriter(environment.set_clipboard)
        if type(environment.syn) == "table" then
            addWriter(environment.syn.write_clipboard)
            addWriter(environment.syn.setclipboard)
        end
        if type(environment.clipboard) == "table" then
            addWriter(environment.clipboard.set)
        end
    end
    pcall(function()
        if type(getgenv) == "function" then addEnvironmentWriters(getgenv()) end
    end)
    pcall(function()
        if type(getfenv) == "function" then addEnvironmentWriters(getfenv(0)) end
    end)
    for _, writer in ipairs(writers) do
        local ok, result = pcall(writer)
        if ok and result ~= false then
            local readBack = readAddonClipboard()
            if readBack == source or readBack == nil then
                return true, "clipboard"
            end
        end
    end
    if type(writefile) == "function" then
        local ok = pcall(writefile, "axahub_clipboard_fallback.lua", source)
        if ok then
            if type(readfile) == "function" then
                local verifyOk, saved = pcall(readfile, "axahub_clipboard_fallback.lua")
                if verifyOk and saved == source then return true, "file" end
            else
                return true, "file"
            end
        end
    end
    return false, "unavailable"
end

trackConnection(AddonUI.ClipboardButton.MouseButton1Click:Connect(function()
    local source = AddonUI.GetCodeText()
    if source == "" then
        notify(CurrentLanguage == "ru" and "Исходник аддона пуст" or "Addon source is empty", "warning")
        return
    end
    local utf8Ok, characterCount = pcall(function()
        return utf8.len(source)
    end)
    if not utf8Ok or not characterCount then
        notify(CurrentLanguage == "ru" and "Текст содержит повреждённую UTF-8 последовательность" or "Source contains invalid UTF-8 text", "error")
        return
    end
    local copied, destination = AddonUI.WriteAddonSourceToClipboard(source)
    if copied and destination == "file" then
        notify(CurrentLanguage == "ru" and "Буфер недоступен: исходник сохранён в axahub_clipboard_fallback.lua" or "Clipboard unavailable: source saved to axahub_clipboard_fallback.lua", "success")
    elseif copied then
        local message = CurrentLanguage == "ru"
            and ("Весь аддон скопирован · " .. tostring(characterCount) .. " символов · " .. tostring(#source) .. " байт")
            or ("Complete addon copied · " .. tostring(characterCount) .. " characters · " .. tostring(#source) .. " bytes")
        notify(message, "success")
    else
        notify(CurrentLanguage == "ru" and "Executor не предоставил рабочий API буфера обмена" or "No working clipboard API is available", "warning")
    end
end))

trackConnection(AddonUI.PasteButton.MouseButton1Click:Connect(function()
    local source, origin = readAddonClipboard()
    if type(source) ~= "string" then
        notify(CurrentLanguage == "ru" and "Буфер обмена недоступен или пуст" or "Clipboard is unavailable or empty", "warning")
        return
    end
    if #source > 280000 then
        notify(CurrentLanguage == "ru" and "Текст превышает лимит редактора 280 КБ" or "Clipboard text exceeds the 280 KB editor limit", "warning")
        return
    end
    local validUtf8, characterCount = pcall(function() return utf8.len(source) end)
    if not validUtf8 or not characterCount then
        notify(CurrentLanguage == "ru" and "В буфере повреждённый UTF-8 текст" or "Clipboard contains invalid UTF-8 text", "error")
        return
    end
    local ok, err = AddonUI.SetCodeText(source, false)
    if not ok then
        notify(tostring(err or "Could not paste source"), "error")
        return
    end
    AddonUI.SetEditorExpanded(true)
    notify(CurrentLanguage == "ru" and ("Вставлено · " .. tostring(characterCount) .. " символов") or ("Pasted · " .. tostring(characterCount) .. " characters"), "success")
end))

trackConnection(AddonUI.LineNumbersButton.MouseButton1Click:Connect(function()
    AddonUI.ShowLineNumbers = not AddonUI.ShowLineNumbers
    AddonUI.LineNumbersButton.Text = AddonUI.ShowLineNumbers and "LN" or "—"
    animate(AddonUI.LineNumbersButton, 0.16, {BackgroundColor3 = AddonUI.ShowLineNumbers and THEME.Accent or THEME.SurfaceAlt})
    AddonUI.RefreshEditor()
end))
AddonUI.Editor:GetPropertyChangedSignal("AbsoluteSize"):Connect(AddonUI.RefreshEditor)
local function isCtrlDown()
    return UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
end

local function isMouseOverEditor()
    local mouse = UserInputService:GetMouseLocation()
    local position = AddonUI.Editor.AbsolutePosition
    local size = AddonUI.Editor.AbsoluteSize
    return mouse.X >= position.X and mouse.X <= position.X + size.X
        and mouse.Y >= position.Y and mouse.Y <= position.Y + size.Y
end

local function updateEditorZoomCapture()
    local capture = isCtrlDown() and isMouseOverEditor()
    AddonUI.Editor.ScrollingEnabled = not capture
    AddonsPage.ScrollingEnabled = not capture
    return capture
end

trackConnection(UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
        task.defer(updateEditorZoomCapture)
    end
end))
trackConnection(UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
        task.defer(updateEditorZoomCapture)
    end
end))
trackConnection(UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        updateEditorZoomCapture()
        return
    end
    if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
    if not updateEditorZoomCapture() then return end
    local pagePosition = AddonsPage.CanvasPosition
    local step = input.Position.Z > 0 and 10 or -10
    AddonUI.FontScale = math.clamp(AddonUI.FontScale + step, 70, 180)
    AddonUI.ZoomLabel.Text = tostring(AddonUI.FontScale) .. "%"
    AddonUI.RefreshEditor()
    task.defer(function()
        AddonsPage.CanvasPosition = pagePosition
    end)
end))
AddonUI.RefreshEditor()

local function createAddonEnvironment(runtimeOwner)
    local allowedServices = {
        Players = true,
        Workspace = true,
        RunService = true,
        TweenService = true,
        UserInputService = true,
        Lighting = true,
        CollectionService = true,
        ReplicatedStorage = true,
        TextService = true,
        PathfindingService = true,
        ContextActionService = true,
        GuiService = true,
        SoundService = true,
        HttpService = true,
        TeleportService = true,
        AssetService = true,
    }
    local addonGame = setmetatable({}, {
        __index = function(_, key)
            if key == "GetService" then
                return function(_, serviceName)
                    if type(serviceName) ~= "string" or not allowedServices[serviceName] then
                        error("Service is not available in AXAHUB addons: " .. tostring(serviceName), 2)
                    end
                    return game:GetService(serviceName)
                end
            end
            return nil
        end
    })
    local function registerAddonThread(thread)
        if runtimeOwner then
            if runtimeOwner.Record then
                table.insert(runtimeOwner.Record.Threads, thread)
            else
                table.insert(runtimeOwner.PendingThreads, thread)
            end
        end
        return thread
    end

    local function guardAddonCallback(callback)
        if type(callback) ~= "function" then return callback end
        return function(...)
            local ownerRecord = runtimeOwner and runtimeOwner.Record
            if ownerRecord and (ownerRecord.Destroying or ActiveAddonObjects[runtimeOwner.Name] ~= ownerRecord) then
                return
            end
            return callback(...)
        end
    end

    local addonTask = {
        wait = task.wait,
        spawn = function(callback, ...)
            return registerAddonThread(task.spawn(guardAddonCallback(callback), ...))
        end,
        defer = function(callback, ...)
            return registerAddonThread(task.defer(guardAddonCallback(callback), ...))
        end,
        delay = function(seconds, callback, ...)
            return registerAddonThread(task.delay(seconds, guardAddonCallback(callback), ...))
        end,
        cancel = function(thread)
            return task.cancel(thread)
        end
    }
    local environment = {
        assert = assert,
        error = error,
        ipairs = ipairs,
        next = next,
        pairs = pairs,
        pcall = pcall,
        xpcall = xpcall,
        select = select,
        tonumber = tonumber,
        tostring = tostring,
        type = type,
        typeof = typeof,
        
        os = {clock = os.clock},
        unpack = table.unpack,
        math = table.clone(math),
        string = table.clone(string),
        table = table.clone(table),
        game = addonGame,
        workspace = workspace,
        Instance = Instance,
        Enum = Enum,
        Color3 = Color3,
        ColorSequence = ColorSequence,
        ColorSequenceKeypoint = ColorSequenceKeypoint,
        BrickColor = BrickColor,
        Vector2 = Vector2,
        Vector3 = Vector3,
        CFrame = CFrame,
        UDim = UDim,
        UDim2 = UDim2,
        TweenInfo = TweenInfo,
        DateTime = DateTime,
        RaycastParams = RaycastParams,
        OverlapParams = OverlapParams,
        Content = Content,
        task = addonTask,
        warn = function(...)
            local parts = {}
            for index = 1, select("#", ...) do
                parts[index] = tostring(select(index, ...))
            end
            notify("Addon warning: " .. table.concat(parts, " "), "warning")
        end
    }
    return setmetatable(environment, {
        __index = function(_, key)
            return nil
        end,
        __newindex = function(_, key)
            error("Global assignment is disabled in AXAHUB addons: " .. tostring(key), 2)
        end
    })
end

local function destroyAddon(name)
    local record = ActiveAddonObjects[name]
    if not record or record.Destroying then
        return
    end
    record.Destroying = true

    local dependents = {}
    for otherName, otherRecord in pairs(ActiveAddonObjects) do
        if otherName ~= name then
            for _, ownerName in pairs(otherRecord.Dependencies or {}) do
                if ownerName == name then
                    table.insert(dependents, otherName)
                    break
                end
            end
        end
    end
    for _, dependentName in ipairs(dependents) do
        destroyAddon(dependentName)
    end

    RuntimeActions.UnregisterOwnerActions(name)
    RuntimeActions.InputInterceptors[name] = nil

    for _, connection in ipairs(record.Connections or {}) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(record.Connections or {})

    for _, thread in ipairs(record.Threads or {}) do
        if type(task.cancel) == "function" then
            pcall(task.cancel, thread)
        end
    end
    table.clear(record.Threads or {})

    for _, control in ipairs(record.Toggles or {}) do
        if type(control) == "table" and control.Kind == "Toggle" and control.Handle then
            local stateOk, enabled = pcall(function()
                return control.Handle:Get()
            end)
            if stateOk and enabled == true then
                pcall(function()
                    control.Handle:Set(false, true)
                end)
            else
                pcall(function()
                    control.Handle:Set(false, false)
                end)
            end
            control.Enabled = false
        end
    end

    for _, control in pairs(record.ControlsById or {}) do
        if type(control) == "table" then
            control.Enabled = false
        end
    end

    if type(record.Module) == "table" and type(record.Module.Destroy) == "function" then
        safeCall(function()
            record.Module.Destroy(record.Module)
        end)
    end

    for index = #(record.Cleanups or {}), 1, -1 do
        local callback = record.Cleanups[index]
        if type(callback) == "function" then
            safeCall(callback)
        end
    end
    table.clear(record.Cleanups or {})

    for _, object in ipairs(record.UIObjects or {}) do
        if object and object.Parent then
            pcall(function()
                object:Destroy()
            end)
        end
    end
    table.clear(record.UIObjects or {})

    for tabName in pairs(record.OwnedTabs or {}) do
        removeTab(tabName, name)
    end

    if record.Panel and record.Panel.Parent then
        record.Panel:Destroy()
    end

    table.clear(record.ControlsById or {})
    table.clear(record.Toggles or {})
    ActiveAddonObjects[name] = nil
end

local function makeAddonApi(name, record)
    local uiParent = record.OutputParent or record.Panel
    local api = {
        Name = name,
        Version = "6.11",
        ApiVersion = 9,
        Controls = record.ControlsById,
        Colors = {
            Accent = THEME.Accent,
            AccentLight = THEME.AccentLight,
            Text = THEME.Text,
            Muted = THEME.Muted,
            Success = THEME.Success,
            Warning = THEME.Warning,
            Danger = THEME.Danger
        }
    }

    local function ownConnection(connection)
        if record.Destroying then
            pcall(function() connection:Disconnect() end)
            return connection
        end
        table.insert(record.Connections, connection)
        return connection
    end

    local function ownObject(object)
        if record.Destroying then
            pcall(function() object:Destroy() end)
            return object
        end
        table.insert(record.UIObjects, object)
        return object
    end

    local function ownToggle(control)
        if type(control) ~= "table" then return control end
        if not control.AXAHUBShutdownTracked then
            control.AXAHUBShutdownTracked = true
            table.insert(record.Toggles, control)
        end
        return control
    end

    local function switchParent(tabId)
        if tabId == nil or tabId == "__panel" then
            uiParent = record.OutputParent or record.Panel
            return true
        end
        local tab = Tabs[tabId]
        if not tab or not tab.Page or not tab.Page.Parent then
            notify("Addon " .. name .. ": tab not found: " .. tostring(tabId), "warning")
            return false
        end
        uiParent = tab.Page
        if tab.Owner and tab.Owner ~= name then
            record.Dependencies[tabId] = tab.Owner
        end
        return true
    end

    local function withTarget(options)
        local previous = uiParent
        if record.Destroying then
            return previous, false
        end
        if type(options) == "table" then
            if options.Tab and not switchParent(options.Tab) then
                return previous, false
            end
            if options.Parent ~= nil then
                local customParent = options.Parent
                if typeof(customParent) ~= "Instance" or not customParent:IsA("GuiObject")
                    or (customParent ~= uiParent and not customParent:IsDescendantOf(uiParent)) then
                    uiParent = previous
                    return previous, false
                end
                uiParent = customParent
            end
        end
        return previous, true
    end

    api.Notify = function(_, message, kind)
        notify("[" .. name .. "] " .. tostring(message), kind)
    end

    -- Fixed-purpose license-file action exposed to trusted AXAHUB addons.
    -- Addons cannot choose arbitrary file paths.
    api.ClearSavedLicenseKey = function()
        local clearFunction = _G.axaHubClearSavedLicenseKey
        if type(clearFunction) ~= "function" then
            return false, "This AXAHUB core build does not expose the saved-key action."
        end
        return clearFunction()
    end

    -- Restricted bridge for the private AXAHUB key-manager addon.
    -- Only the fixed license API endpoints below are reachable; arbitrary URLs are rejected.
    api.LicenseAdminRequest = function(_, adminToken, method, path, payload)
        if type(adminToken) ~= "string" or #adminToken < 16 or #adminToken > 512 then
            return nil, "Invalid AXAHUB admin token"
        end

        method = string.upper(tostring(method or "GET"))
        path = tostring(path or "")
        local allowed = {
            ["GET|/admin/list"] = true,
            ["POST|/admin/create"] = true,
            ["POST|/admin/update"] = true,
            ["POST|/admin/delete"] = true
        }
        if not allowed[method .. "|" .. path] then
            return nil, "License API route is not allowed"
        end

        local requestBody = nil
        if method == "POST" then
            local encodeOk, encoded = pcall(function()
                return HttpService:JSONEncode(payload or {})
            end)
            if not encodeOk then return nil, "Could not encode license API request" end
            requestBody = encoded
        end

        local headers = {
            ["Accept"] = "application/json",
            ["Content-Type"] = "application/json",
            ["Authorization"] = "Bearer " .. adminToken,
            ["Cache-Control"] = "no-store"
        }
        local apiUrl = "https://axahub-license-api.moseevskihnikita0.workers.dev" .. path
        local responseBody, requestError = Wallpaper.performHttp(apiUrl, method, headers, requestBody)
        if type(responseBody) ~= "string" then
            return nil, tostring(requestError or "License API request failed")
        end

        local decodeOk, decoded = pcall(function()
            return HttpService:JSONDecode(responseBody)
        end)
        if not decodeOk or type(decoded) ~= "table" then
            return nil, "License API returned invalid JSON"
        end
        if decoded.error then
            return nil, tostring(decoded.error)
        end
        return decoded
    end

    api.CopyToClipboard = function(_, content)
        if type(setclipboard) ~= "function" then
            return false, "Clipboard API is unavailable in this environment"
        end
        local ok, err = pcall(setclipboard, tostring(content or ""))
        if ok then
            return true
        end
        return false, tostring(err)
    end

    api.GetPlayerGui = function()
        return PlayerGui
    end

    api.GetCoreGuiEnabled = function(_, coreGuiTypeName)
        local key = tostring(coreGuiTypeName or "")
        local enumType = Enum.CoreGuiType[key]
        if not enumType then
            return nil, "Unsupported CoreGuiType: " .. key
        end
        local ok, enabled = pcall(function()
            return StarterGui:GetCoreGuiEnabled(enumType)
        end)
        if not ok then
            return nil, tostring(enabled)
        end
        return enabled == true
    end

    api.SetCoreGuiEnabled = function(_, coreGuiTypeName, enabled)
        local key = tostring(coreGuiTypeName or "")
        local enumType = Enum.CoreGuiType[key]
        if not enumType then
            return false, "Unsupported CoreGuiType: " .. key
        end
        local ok, err = pcall(function()
            StarterGui:SetCoreGuiEnabled(enumType, enabled == true)
        end)
        if not ok then
            return false, tostring(err)
        end
        return true
    end

    api.GetTopbarEnabled = function()
        local ok, enabled = pcall(function()
            return StarterGui:GetCore("TopbarEnabled")
        end)
        if ok and type(enabled) == "boolean" then
            return enabled
        end
        return nil
    end

    api.SetTopbarEnabled = function(_, enabled)
        local ok, err = pcall(function()
            StarterGui:SetCore("TopbarEnabled", enabled == true)
        end)
        if not ok then
            return false, tostring(err)
        end
        return true
    end

    api.SetMenuVisible = function(_, visible)
        if type(setMenuVisible) ~= "function" then return false end
        setMenuVisible(visible == true)
        return true
    end

    api.SetMenuVisibleInstant = function(_, visible)
        if type(setMenuVisible) ~= "function" then return false end
        setMenuVisible(visible == true, true)
        return true
    end

    api.SetInputInterceptor = function(_, callback)
        if callback == nil then
            RuntimeActions.InputInterceptors[name] = nil
            return true
        end
        if record.Destroying or type(callback) ~= "function" then return false end
        RuntimeActions.InputInterceptors[name] = callback
        return true
    end

    api.Connect = function(_, signal, callback)
        if record.Destroying or not signal or type(callback) ~= "function" then
            return nil
        end
        local ok, connection = pcall(function()
            return signal:Connect(callback)
        end)
        if not ok then
            notify("Addon " .. name .. " connection error: " .. tostring(connection), "error")
            return nil
        end
        return ownConnection(connection)
    end

    api.GetRegisteredActions = function()
        local result = {}
        for actionId, action in pairs(RuntimeActions.ActionBindings) do
            if type(action) == "table" and type(action.Callback) == "function"
                and not string.find(actionId, "^addon%-toggle:") then
                table.insert(result, {Id = actionId, Label = action.Label or actionId})
            end
        end
        table.sort(result, function(a, b)
            return string.lower(a.Label) < string.lower(b.Label)
        end)
        return result
    end

    api.InvokeAction = function(_, actionId)
        local action = RuntimeActions.ActionBindings[tostring(actionId)]
        if not action or type(action.Callback) ~= "function" then return false end
        local ok, err = pcall(action.Callback)
        if not ok then
            notify("Action error: " .. tostring(err), "error")
            return false, tostring(err)
        end
        return true
    end

    api.RegisterAction = function(_, actionId, label, callback)
        if record.Destroying or type(callback) ~= "function" then return nil end
        local fullId = "addon-action:" .. name .. ":" .. tostring(actionId)
        RuntimeActions.RegisterAction(fullId, tostring(label or actionId), callback, name)
        return fullId
    end

    api.SaveData = function(_, key, value)
        key = tostring(key or "")
        if key == "" or #key > 64 then return false end
        local ok, encoded = pcall(function()
            return HttpService:JSONEncode(value)
        end)
        if not ok or type(encoded) ~= "string" or #encoded > 350000 then return false end
        local decodeOk, copy = pcall(function()
            return HttpService:JSONDecode(encoded)
        end)
        if not decodeOk then return false end
        AddonPersistentData[name] = AddonPersistentData[name] or {}
        AddonPersistentData[name][key] = copy
        return saveData()
    end

    api.LoadData = function(_, key)
        local data = AddonPersistentData[name]
        local value = data and data[tostring(key or "")]
        if value == nil then return nil end
        local ok, copy = pcall(function()
            return HttpService:JSONDecode(HttpService:JSONEncode(value))
        end)
        return ok and copy or nil
    end

    api.SetAutoStart = function(_, enabled)
        SavedAddonAutoStart[name] = enabled == true
        return saveData()
    end

    api.GetAutoStart = function()
        return SavedAddonAutoStart[name] == true
    end

    api.GetPlaceId = function()
        return game.PlaceId
    end

    api.GetLanguage = function()
        return CurrentLanguage
    end

    api.GetTheme = function()
        return {
            Background = THEME.Background,
            Surface = THEME.Surface,
            SurfaceAlt = THEME.SurfaceAlt,
            SurfaceHover = THEME.SurfaceHover,
            Border = THEME.Border,
            Text = THEME.Text,
            Muted = THEME.Muted,
            Accent = THEME.Accent,
            AccentLight = THEME.AccentLight,
            Success = THEME.Success,
            Danger = THEME.Danger,
            Warning = THEME.Warning,
            Language = CurrentLanguage,
            Theme = Config.Theme,
            Revision = Wallpaper.ThemeRevision or 0
        }
    end

    api.SetTabTitle = function(_, tabId, title)
        local tab = Tabs[tostring(tabId)]
        if not tab or tab.Owner ~= name then
            return false
        end
        tab.DisplayName = tostring(title or tabId)
        if tab.Label and tab.Label.Parent then
            tab.Label.Text = tab.DisplayName
        end
        return true
    end

    api.CreateTab = function(_, tabId, title, description, glyph)
        tabId = tostring(tabId or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if tabId == "" or #tabId > 48 then
            notify("Addon " .. name .. ": tab ID must contain 1–48 characters", "warning")
            return nil
        end
        if record.Destroying then
            return nil
        end
        if Tabs[tabId] then
            if Tabs[tabId].Owner ~= name then
                notify("Addon " .. name .. ": tab ID is already in use: " .. tabId, "warning")
                return nil
            end
            switchParent(tabId)
            return {Id = tabId, Name = title or tabId}
        end
        local page = createTab(tabId, glyph or "ADD", description or "Addon workspace", name, title or tabId)
        record.OwnedTabs[tabId] = true
        uiParent = page
        return {Id = tabId, Name = title or tabId}
    end

    api.UseTab = function(_, tabId)
        return switchParent(tabId)
    end

    api.GetTabs = function()
        local result = {}
        for tabId, tab in pairs(Tabs) do
            table.insert(result, {Id = tabId, Name = tab.DisplayName, Owner = tab.Owner})
        end
        table.sort(result, function(a, b)
            return string.lower(a.Name) < string.lower(b.Name)
        end)
        return result
    end

    api.RemoveTab = function(_, tabId)
        tabId = tostring(tabId)
        if not record.OwnedTabs[tabId] then
            return false
        end
        local ownedPage = Tabs[tabId] and Tabs[tabId].Page
        local dependents = {}
        for otherName, otherRecord in pairs(ActiveAddonObjects) do
            if otherName ~= name and otherRecord.Dependencies and otherRecord.Dependencies[tabId] == name then
                table.insert(dependents, otherName)
            end
        end
        for _, dependentName in ipairs(dependents) do
            destroyAddon(dependentName)
        end
        local removed = removeTab(tabId, name)
        if removed then
            record.OwnedTabs[tabId] = nil
            if uiParent == ownedPage then
                uiParent = record.OutputParent or record.Panel
            end
        end
        return removed
    end

    api.CreateSection = function(_, title, note, options)
        options = type(options) == "table" and options or {}
        local previous, ok = withTarget(options)
        if not ok then
            return nil
        end
        local id = options.Id and tostring(options.Id) or nil
        local existing = id and record.ControlsById[id]
        if existing and existing.Kind == "Section" then
            existing.Instance.Parent = uiParent
            existing.TitleLabel.Text = string.upper(tostring(title))
            if note and existing.NoteLabel then existing.NoteLabel.Text = tostring(note) end
            uiParent = previous
            return existing.Instance
        end
        local heading = create("TextLabel", uiParent, {
            Size = UDim2.new(1, 0, 0, note and 42 or 30),
            BackgroundTransparency = 1,
            Text = string.upper(tostring(title)),
            TextColor3 = THEME.AccentLight,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        local noteLabel
        if note then
            noteLabel = create("TextLabel", heading, {
                Size = UDim2.new(1, 0, 0, 18),
                Position = UDim2.new(0, 0, 1, -18),
                BackgroundTransparency = 1,
                Text = tostring(note),
                TextColor3 = THEME.Muted,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left
            })
        end
        ownObject(heading)
        if id then record.ControlsById[id] = {Kind = "Section", Instance = heading, TitleLabel = heading, NoteLabel = noteLabel} end
        uiParent = previous
        return heading
    end

    api.CreateLabel = function(_, text, options)
        options = type(options) == "table" and options or {}
        local previous, ok = withTarget(options)
        if not ok then
            return nil
        end
        local id = options.Id and tostring(options.Id) or nil
        local existing = id and record.ControlsById[id]
        if existing and existing.Kind == "Label" then
            existing.Instance.Parent = uiParent
            existing.Instance.Text = tostring(text)
            uiParent = previous
            return existing.Instance
        end
        local label = create("TextLabel", uiParent, {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundTransparency = 1,
            Text = tostring(text),
            TextColor3 = THEME.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        ownObject(label)
        if id then record.ControlsById[id] = {Kind = "Label", Instance = label} end
        uiParent = previous
        return label
    end

    api.CreateButton = function(_, text, callback, options)
        options = type(options) == "table" and options or {}
        local previous, ok = withTarget(options)
        if not ok then
            return nil
        end
        local id = options.Id and tostring(options.Id) or nil
        local existing = id and record.ControlsById[id]
        if existing and existing.Kind == "Button" and existing.Instance and existing.Instance.Parent then
            existing.Callback = callback
            existing.Enabled = options.Enabled ~= false
            existing.Instance.Parent = uiParent
            existing.Instance.Text = tostring(text)
            existing.Instance.Visible = options.Visible ~= false
            if options.Size then existing.Instance.Size = options.Size end
            if options.Color then existing.Instance.BackgroundColor3 = options.Color end
            if options.TextColor then existing.Instance.TextColor3 = options.TextColor end
            if options.TextSize then existing.Instance.TextSize = options.TextSize end
            if options.TextWrapped ~= nil then existing.Instance.TextWrapped = options.TextWrapped == true end
            if options.LegacyFont then existing.Instance.Font = Enum.Font.GothamSemibold end
            if options.DisableTextTruncate then existing.Instance.TextTruncate = Enum.TextTruncate.None end
            uiParent = previous
            return existing.Instance
        end
        local button = create("TextButton", uiParent, {
            Name = id and ("AddonControl_" .. id) or "AddonButton",
            Size = options.Size or UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = options.Color or THEME.SurfaceAlt,
            Text = tostring(text),
            TextColor3 = options.TextColor or THEME.Text,
            Font = options.Font or Enum.Font.GothamSemibold,
            TextSize = options.TextSize or 14,
            TextWrapped = options.TextWrapped == true,
            AutoButtonColor = options.AutoButtonColor == true,
            BorderSizePixel = 0,
            Visible = options.Visible ~= false
        })
        addCorner(button, options.CornerRadius or 10)
        addStroke(button, options.StrokeColor or THEME.Border,
            options.StrokeTransparency == nil and 0.42 or options.StrokeTransparency,
            options.StrokeThickness or 1)
        if options.LegacyFont then button.Font = Enum.Font.GothamSemibold end
        if options.DisableTextTruncate then button.TextTruncate = Enum.TextTruncate.None end
        local control = {Kind = "Button", Instance = button, Callback = callback, Enabled = options.Enabled ~= false}
        if id then
            record.ControlsById[id] = control
        end
        ownObject(button)
        ownConnection(button.MouseButton1Click:Connect(function()
            if control.Enabled and type(control.Callback) == "function" then
                local callOk, err = pcall(control.Callback, button)
                if not callOk then
                    notify("Addon " .. name .. " button error: " .. tostring(err), "error")
                end
            end
        end))
        local actionId = "addon:" .. name .. ":" .. (id or tostring(text))
        RuntimeActions.RegisterAction(actionId, name .. " / " .. tostring(text), function()
            if button.Parent and control.Enabled and type(control.Callback) == "function" then
                local callOk, err = pcall(control.Callback, button)
                if not callOk then notify("Addon " .. name .. " button error: " .. tostring(err), "error") end
            end
        end, name)
        uiParent = previous
        return button
    end

    api.UpdateButton = function(_, id, properties)
        local control = record.ControlsById[tostring(id)]
        if not control or control.Kind ~= "Button" or not control.Instance then
            return false
        end
        properties = type(properties) == "table" and properties or {}
        local button = control.Instance
        if properties.Text ~= nil then button.Text = tostring(properties.Text) end
        if properties.Visible ~= nil then button.Visible = properties.Visible == true end
        if properties.Enabled ~= nil then control.Enabled = properties.Enabled == true end
        if properties.Color then button.BackgroundColor3 = properties.Color end
        if properties.Callback ~= nil then control.Callback = properties.Callback end
        return true
    end

    api.CreateOrUpdateButton = api.CreateButton

    local function updateControlIn(targetRecord, id, properties)
        id = tostring(id)
        properties = type(properties) == "table" and properties or {}
        local control = targetRecord and targetRecord.ControlsById and targetRecord.ControlsById[id]
        if not control or not control.Instance then
            return false
        end
        if properties.Visible ~= nil then
            control.Instance.Visible = properties.Visible == true
        end
        if properties.Title ~= nil and control.TitleLabel then
            control.TitleLabel.Text = tostring(properties.Title)
        end
        if control.Kind == "Section" then
            if properties.Text ~= nil then control.TitleLabel.Text = string.upper(tostring(properties.Text)) end
            if properties.Note ~= nil and control.NoteLabel then control.NoteLabel.Text = tostring(properties.Note) end
            return true
        end
        if control.Kind == "Label" then
            if properties.Text ~= nil then control.Instance.Text = tostring(properties.Text) end
            return true
        end
        if control.Kind == "Button" then
            local button = control.Instance
            if properties.Text ~= nil then button.Text = tostring(properties.Text) end
            if properties.Color then button.BackgroundColor3 = properties.Color end
            if properties.TextColor then button.TextColor3 = properties.TextColor end
            if properties.Enabled ~= nil then control.Enabled = properties.Enabled == true end
            if properties.Callback ~= nil then control.Callback = properties.Callback end
            return true
        end
        if control.Kind == "Toggle" and control.Handle then
            if properties.Value ~= nil then control.Handle:Set(properties.Value, properties.FireCallback == true) end
            if properties.Enabled ~= nil then
                control.Enabled = properties.Enabled == true
                if control.Switch then control.Switch.Active = control.Enabled end
            end
            return true
        end
        if control.Kind == "Slider" and control.Handle then
            if properties.Minimum ~= nil or properties.Maximum ~= nil then
                control.Handle:SetRange(properties.Minimum, properties.Maximum, properties.Value)
            elseif properties.Value ~= nil then
                control.Handle:Set(properties.Value)
            end
            return true
        end
        if control.Kind == "TextInput" and control.Handle then
            if properties.Value ~= nil then control.Handle.Text = tostring(properties.Value) end
            if properties.Placeholder ~= nil then control.Handle.PlaceholderText = tostring(properties.Placeholder) end
            return true
        end
        if control.Kind == "Dropdown" and control.Handle then
            if properties.Value ~= nil then control.Handle:Set(properties.Value, properties.FireCallback == true) end
            return true
        end
        if control.Kind == "ProgressBar" and control.Handle then
            if properties.Value ~= nil then control.Handle:Set(properties.Value) end
            if properties.Title ~= nil then control.SetTitle(properties.Title) end
            return true
        end
        return false
    end

    api.UpdateControl = function(_, id, properties)
        return updateControlIn(record, id, properties)
    end

    api.UpdateAddonControl = function(_, addonName, id, properties)
        addonName = tostring(addonName)
        local targetRecord = ActiveAddonObjects[addonName]
        if not targetRecord then
            notify("Addon " .. addonName .. " is not active", "warning")
            return false
        end
        if targetRecord ~= record then
            record.Dependencies["addon:" .. addonName] = addonName
        end
        return updateControlIn(targetRecord, id, properties)
    end

    api.RemoveAddonControl = function(_, addonName, id)
        addonName = tostring(addonName)
        local targetRecord = ActiveAddonObjects[addonName]
        local targetControl = targetRecord and targetRecord.ControlsById and targetRecord.ControlsById[tostring(id)]
        if not targetControl then return false end
        if targetControl.Instance and targetControl.Instance.Parent then
            targetControl.Instance:Destroy()
        end
        targetRecord.ControlsById[tostring(id)] = nil
        if targetRecord ~= record then
            record.Dependencies["addon:" .. addonName] = addonName
        end
        return true
    end

    api.RemoveControl = function(_, id)
        id = tostring(id)
        local control = record.ControlsById[id]
        if not control then
            return false
        end
        if control.Instance and control.Instance.Parent then
            control.Instance:Destroy()
        end
        record.ControlsById[id] = nil
        return true
    end

    api.CreateToggle = function(_, title, defaultValue, callback, options)
        options = type(options) == "table" and options or {}
        local previous, ok = withTarget(options)
        if not ok then
            return nil
        end
        local id = options.Id and tostring(options.Id) or nil
        local existing = id and record.ControlsById[id]
        if existing and existing.Kind == "Toggle" and existing.Handle then
            existing.Callback = callback
            ownToggle(existing)
            existing.Instance.Parent = uiParent
            if existing.TitleLabel then existing.TitleLabel.Text = tostring(title) end
            existing.Handle:Set(defaultValue == true, false)
            uiParent = previous
            return existing.Handle
        end
        local card = create("Frame", uiParent, {
            Name = id and ("AddonControl_" .. id) or "AddonToggle",
            Size = UDim2.new(1, 0, 0, 54),
            BackgroundColor3 = THEME.SurfaceAlt,
            BorderSizePixel = 0
        })
        addCorner(card, 10)
        local titleLabel = create("TextLabel", card, {
            Size = UDim2.new(1, -82, 1, 0),
            Position = UDim2.new(0, 14, 0, 0),
            BackgroundTransparency = 1,
            Text = tostring(title),
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        local button = create("TextButton", card, {
            Size = UDim2.fromOffset(42, 24),
            Position = UDim2.new(1, -56, 0.5, -12),
            BackgroundColor3 = defaultValue and THEME.Accent or Color3.fromRGB(57, 63, 80),
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0
        })
        addCorner(button, 12)
        local knob = create("Frame", button, {
            Size = UDim2.fromOffset(16, 16),
            Position = defaultValue and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0
        })
        addCorner(knob, 8)
        local control = {Kind = "Toggle", Instance = card, Callback = callback, TitleLabel = titleLabel, Switch = button, Enabled = true}
        local value = defaultValue == true
        local function set(nextValue, runCallback)
            value = nextValue == true
            animate(button, 0.2, {BackgroundColor3 = value and THEME.Accent or Color3.fromRGB(57, 63, 80)})
            animate(knob, 0.22, {Position = value and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)}, Enum.EasingStyle.Back)
            if runCallback and control.Enabled ~= false and type(control.Callback) == "function" then
                local callOk, err = pcall(control.Callback, value)
                if not callOk then notify("Addon " .. name .. " toggle error: " .. tostring(err), "error") end
            end
        end
        local handle = {
            Get = function() return value end,
            Set = function(_, nextValue, runCallback) set(nextValue, runCallback ~= false) end,
            Instance = card
        }
        control.Handle = handle
        ownToggle(control)
        if id then record.ControlsById[id] = control end
        ownObject(card)
        ownConnection(button.MouseButton1Click:Connect(function() set(not value, true) end))
        local actionId = "addon:" .. name .. ":" .. (id or tostring(title))
        RuntimeActions.RegisterAction(actionId, name .. " / " .. tostring(title), function() set(not value, true) end, name)
        uiParent = previous
        return handle
    end

    api.CreateSlider = function(_, title, minimum, maximum, defaultValue, callback, options)
        options = type(options) == "table" and options or {}
        local previous, ok = withTarget(options)
        if not ok then return nil end
        minimum = tonumber(minimum) or 0
        maximum = tonumber(maximum) or 100
        if maximum <= minimum then maximum = minimum + 1 end
        defaultValue = math.clamp(tonumber(defaultValue) or minimum, minimum, maximum)
        local id = options.Id and tostring(options.Id) or nil
        local existing = id and record.ControlsById[id]
        if existing and existing.Kind == "Slider" and existing.Handle then
            existing.Callback = callback
            existing.Instance.Parent = uiParent
            if existing.TitleLabel then existing.TitleLabel.Text = tostring(title) end
            existing.Handle:SetRange(minimum, maximum, defaultValue)
            uiParent = previous
            return existing.Handle
        end
        local control = {Kind = "Slider", Callback = callback}
        local controller = createSlider(uiParent, tostring(title), minimum, maximum, defaultValue, function(value)
            if type(control.Callback) == "function" then
                local callOk, err = pcall(control.Callback, value)
                if not callOk then notify("Addon " .. name .. " slider error: " .. tostring(err), "error") end
            end
        end, "", record.Connections)
        ownObject(controller.Instance)
        local handle = {
            Instance = controller.Instance,
            Get = function() return controller.Get() end,
            Set = function(_, value) controller.Set(value) end,
            SetRange = function(_, newMinimum, newMaximum, value) controller.SetRange(newMinimum, newMaximum, value) end
        }
        control.Instance = controller.Instance
        control.TitleLabel = controller.TitleLabel
        control.Handle = handle
        if id then record.ControlsById[id] = control end
        uiParent = previous
        return handle
    end

    api.CreateTextInput = function(_, title, placeholder, defaultValue, callback, options)
        options = type(options) == "table" and options or {}
        local previous, ok = withTarget(options)
        if not ok then return nil end
        local id = options.Id and tostring(options.Id) or nil
        local existing = id and record.ControlsById[id]
        if existing and existing.Kind == "TextInput" and existing.Handle then
            existing.Callback = callback
            existing.Instance.Parent = uiParent
            if existing.TitleLabel then existing.TitleLabel.Text = tostring(title) end
            existing.Handle.PlaceholderText = tostring(placeholder or "Enter a value…")
            existing.Handle.Text = tostring(defaultValue or "")
            uiParent = previous
            return existing.Handle
        end
        local control = {Kind = "TextInput", Callback = callback}
        local card = create("Frame", uiParent, {
            Size = UDim2.new(1, 0, 0, 72),
            BackgroundColor3 = THEME.SurfaceAlt,
            BorderSizePixel = 0
        })
        addCorner(card, 10)
        local titleLabel = create("TextLabel", card, {
            Size = UDim2.new(1, -20, 0, 22),
            Position = UDim2.new(0, 12, 0, 4),
            BackgroundTransparency = 1,
            Text = tostring(title),
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        local input = create("TextBox", card, {
            Size = UDim2.new(1, -20, 0, 32),
            Position = UDim2.new(0, 10, 0, 32),
            BackgroundColor3 = Color3.fromRGB(15, 18, 25),
            Text = tostring(defaultValue or ""),
            PlaceholderText = tostring(placeholder or "Enter a value…"),
            PlaceholderColor3 = THEME.Muted,
            TextColor3 = THEME.Text,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            ClearTextOnFocus = false
        })
        addCorner(input, 7)
        control.TitleLabel = titleLabel
        control.Instance = card
        control.Handle = input
        ownConnection(input.FocusLost:Connect(function(enterPressed)
            if type(control.Callback) == "function" then
                local callOk, err = pcall(control.Callback, input.Text, enterPressed)
                if not callOk then notify("Addon " .. name .. " input error: " .. tostring(err), "error") end
            end
        end))
        ownObject(card)
        if id then record.ControlsById[id] = control end
        uiParent = previous
        return input
    end

    api.CreateDropdown = function(_, title, optionsList, defaultIndex, callback, options)
        options = type(options) == "table" and options or {}
        local previous, ok = withTarget(options)
        if not ok then return nil end
        if type(optionsList) ~= "table" or #optionsList == 0 then
            notify("Addon " .. name .. " dropdown needs at least one option", "warning")
            uiParent = previous
            return nil
        end
        local choices = {}
        for index, option in ipairs(optionsList) do choices[index] = tostring(option) end
        local id = options.Id and tostring(options.Id) or nil
        local existing = id and record.ControlsById[id]
        if existing and existing.Kind == "Dropdown" and existing.Handle then
            table.clear(existing.Choices)
            for index, option in ipairs(choices) do existing.Choices[index] = option end
            existing.Callback = callback
            existing.Instance.Parent = uiParent
            if existing.TitleLabel then existing.TitleLabel.Text = tostring(title) end
            existing.Handle:Set(defaultIndex or 1, false)
            uiParent = previous
            return existing.Handle
        end
        local control = {Kind = "Dropdown", Callback = callback, Choices = choices}
        local card = create("Frame", uiParent, {
            Size = UDim2.new(1, 0, 0, 54),
            BackgroundColor3 = THEME.SurfaceAlt,
            BorderSizePixel = 0
        })
        addCorner(card, 9)
        local titleLabel = create("TextLabel", card, {
            Size = UDim2.new(0.48, -8, 1, 0),
            Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1,
            Text = tostring(title),
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        local index = math.clamp(math.floor(tonumber(defaultIndex) or 1), 1, #choices)
        local button = create("TextButton", card, {
            Size = UDim2.new(0.52, -14, 0, 34),
            Position = UDim2.new(0.48, 2, 0.5, -17),
            BackgroundColor3 = Color3.fromRGB(48, 42, 84),
            Text = choices[index],
            TextColor3 = THEME.AccentLight,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            AutoButtonColor = false
        })
        addCorner(button, 7)
        local function setIndex(nextIndex, runCallback)
            index = math.clamp(math.floor(tonumber(nextIndex) or 1), 1, #choices)
            button.Text = choices[index]
            if runCallback and type(control.Callback) == "function" then
                local callOk, err = pcall(control.Callback, choices[index], index)
                if not callOk then notify("Addon " .. name .. " dropdown error: " .. tostring(err), "error") end
            end
        end
        ownConnection(button.MouseButton1Click:Connect(function() setIndex(index % #choices + 1, true) end))
        ownObject(card)
        local handle = {
            Get = function() return choices[index], index end,
            Set = function(_, nextIndex, runCallback) setIndex(nextIndex, runCallback ~= false) end,
            Instance = card
        }
        control.Instance = card
        control.TitleLabel = titleLabel
        control.Handle = handle
        if id then record.ControlsById[id] = control end
        uiParent = previous
        return handle
    end

    api.CreateProgressBar = function(_, title, initialValue, options)
        options = type(options) == "table" and options or {}
        local previous, ok = withTarget(options)
        if not ok then return nil end
        local id = options.Id and tostring(options.Id) or nil
        local existing = id and record.ControlsById[id]
        if existing and existing.Kind == "ProgressBar" and existing.Handle then
            existing.Instance.Parent = uiParent
            if existing.SetTitle then existing.SetTitle(title) end
            existing.Handle:Set(initialValue)
            uiParent = previous
            return existing.Handle
        end
        local control = {Kind = "ProgressBar", Title = tostring(title)}
        local card = create("Frame", uiParent, {
            Size = UDim2.new(1, 0, 0, 60),
            BackgroundColor3 = THEME.SurfaceAlt,
            BorderSizePixel = 0
        })
        addCorner(card, 9)
        local current = math.clamp(tonumber(initialValue) or 0, 0, 100)
        local label = create("TextLabel", card, {
            Size = UDim2.new(1, -24, 0, 22),
            Position = UDim2.new(0, 12, 0, 5),
            BackgroundTransparency = 1,
            Text = tostring(title) .. "  ·  " .. tostring(math.floor(current + 0.5)) .. "%",
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        local track = create("Frame", card, {
            Size = UDim2.new(1, -24, 0, 8),
            Position = UDim2.new(0, 12, 0, 38),
            BackgroundColor3 = Color3.fromRGB(55, 61, 78),
            BorderSizePixel = 0
        })
        addCorner(track, 4)
        local fill = create("Frame", track, {
            Size = UDim2.new(current / 100, 0, 1, 0),
            BackgroundColor3 = THEME.Accent,
            BorderSizePixel = 0
        })
        addCorner(fill, 4)
        local handle = {
            Get = function() return current end,
            Set = function(_, nextValue)
                current = math.clamp(tonumber(nextValue) or 0, 0, 100)
                label.Text = control.Title .. "  ·  " .. tostring(math.floor(current + 0.5)) .. "%"
                animate(fill, 0.24, {Size = UDim2.new(current / 100, 0, 1, 0)}, Enum.EasingStyle.Quint)
            end,
            Instance = card
        }
        control.Instance = card
        control.Handle = handle
        control.SetTitle = function(nextTitle)
            control.Title = tostring(nextTitle)
            label.Text = control.Title .. "  ·  " .. tostring(math.floor(current + 0.5)) .. "%"
        end
        ownObject(card)
        if id then record.ControlsById[id] = control end
        uiParent = previous
        return handle
    end

    api.GetLocalSnapshot = function()
        local character, humanoid, root = getCharacterParts(LocalPlayer)
        return {
            Name = LocalPlayer.Name,
            UserId = LocalPlayer.UserId,
            Health = humanoid and humanoid.Health or 0,
            MaxHealth = humanoid and humanoid.MaxHealth or 0,
            WalkSpeed = humanoid and humanoid.WalkSpeed or 0,
            JumpPower = humanoid and humanoid.JumpPower or 0,
            Position = root and root.Position or Vector3.zero,
            CFrame = root and root.CFrame or CFrame.identity,
            CharacterReady = character ~= nil and root ~= nil
        }
    end

    api.OnCharacterAdded = function(_, callback)
        return ownConnection(LocalPlayer.CharacterAdded:Connect(function()
            local callOk, err = pcall(callback, api:GetLocalSnapshot())
            if not callOk then notify("Addon " .. name .. " character callback error: " .. tostring(err), "error") end
        end))
    end

    api.OnHeartbeat = function(_, callback)
        local connection
        connection = RunService.Heartbeat:Connect(function(deltaTime)
            local callOk, err = pcall(callback, deltaTime)
            if not callOk then
                connection:Disconnect()
                notify("Addon " .. name .. " heartbeat stopped after error: " .. tostring(err), "error")
            end
        end)
        return ownConnection(connection)
    end

    api.Spawn = function(_, callback)
        if record.Destroying or type(callback) ~= "function" then return nil end
        local thread = task.spawn(function()
            local callOk, err = pcall(callback)
            if not callOk and ActiveAddonObjects[name] == record then
                notify("Addon " .. name .. " task error: " .. tostring(err), "error")
            end
        end)
        table.insert(record.Threads, thread)
        return thread
    end

    api.Delay = function(_, seconds, callback)
        if record.Destroying or type(callback) ~= "function" then return nil end
        local thread = task.delay(math.clamp(tonumber(seconds) or 0, 0, 3600), function()
            if ActiveAddonObjects[name] ~= record then return end
            local callOk, err = pcall(callback)
            if not callOk then notify("Addon " .. name .. " delayed task error: " .. tostring(err), "error") end
        end)
        table.insert(record.Threads, thread)
        return thread
    end

    api.AddCleanup = function(_, callback)
        if record.Destroying or type(callback) ~= "function" then
            return false
        end
        table.insert(record.Cleanups, callback)
        return true
    end

    local function resolveWorkspaceObject(target)
        if typeof(target) == "Instance" then
            return target
        end
        if type(target) ~= "string" or target == "" or #target > 256 then
            return nil
        end
        local parts = {}
        for part in string.gmatch(target, "[^%.]+") do
            if part == ".." or part == "." then return nil end
            table.insert(parts, part)
        end
        if #parts > 0 and (parts[1] == "Workspace" or parts[1] == "workspace") then
            table.remove(parts, 1)
        end
        local current = workspace
        for _, part in ipairs(parts) do
            current = current:FindFirstChild(part)
            if not current then return nil end
        end
        return current
    end

    api.Read = {}
    api.Read.Find = function(_, parentOrPath, childName, recursive)
        local parent = resolveWorkspaceObject(parentOrPath)
        if not parent or type(childName) ~= "string" then return nil end
        local ok, result = pcall(function()
            return parent:FindFirstChild(childName, recursive == true)
        end)
        return ok and result or nil
    end
    api.Read.Children = function(_, target)
        local object = resolveWorkspaceObject(target)
        if not object then return {} end
        local ok, result = pcall(function() return object:GetChildren() end)
        return ok and result or {}
    end
    api.Read.Descendants = function(_, target)
        local object = resolveWorkspaceObject(target)
        if not object then return {} end
        local ok, result = pcall(function() return object:GetDescendants() end)
        return ok and result or {}
    end
    api.Read.Property = function(_, target, propertyName)
        local object = resolveWorkspaceObject(target)
        if not object or type(propertyName) ~= "string" or #propertyName > 64 then
            return nil, "Invalid object or property"
        end
        local ok, value = pcall(function() return object[propertyName] end)
        if not ok then return nil, tostring(value) end
        return value
    end
    api.Read.Character = function()
        return api:GetLocalSnapshot()
    end

    api.Modify = {}
    api.Modify.Property = function(_, target, propertyName, value)
        local object = resolveWorkspaceObject(target)
        if not object or type(propertyName) ~= "string" then
            return false, "Invalid object or property"
        end
        local partProperties = {
            Anchored = true, CanCollide = true, CanTouch = true, CanQuery = true,
            Transparency = true, LocalTransparencyModifier = true, CFrame = true,
            Position = true, Size = true, Color = true, Material = true,
            AssemblyLinearVelocity = true, AssemblyAngularVelocity = true
        }
        local humanoidProperties = {
            WalkSpeed = true, JumpPower = true, JumpHeight = true,
            AutoRotate = true, PlatformStand = true
        }
        local allowed = (object:IsA("BasePart") and partProperties[propertyName])
            or (object:IsA("Humanoid") and humanoidProperties[propertyName])
        if not allowed then
            return false, "This property is not writable through API v9"
        end
        local ok, err = pcall(function() object[propertyName] = value end)
        if not ok then return false, tostring(err) end
        return true
    end
    api.Modify.TeleportCharacter = function(_, destination)
        local character, humanoid, root = getCharacterParts(LocalPlayer)
        if not character or not humanoid or humanoid.Health <= 0 or not root then
            return false, "Character is not ready"
        end
        local targetCFrame
        if typeof(destination) == "CFrame" then
            targetCFrame = destination
        elseif typeof(destination) == "Vector3" then
            targetCFrame = CFrame.new(destination)
        else
            return false, "Destination must be a Vector3 or CFrame"
        end
        local ok, err = pcall(function()
            root.CFrame = targetCFrame
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
        if not ok then return false, tostring(err) end
        return true
    end
    api.Modify.Pivot = function(_, target, pivot)
        local object = resolveWorkspaceObject(target)
        if not object or typeof(pivot) ~= "CFrame" then
            return false, "Target must be a Workspace object and pivot must be a CFrame"
        end
        if not (object:IsA("Model") or object:IsA("BasePart")) then
            return false, "Only Models and BaseParts can be pivoted"
        end
        local ok, err = pcall(function()
            if object:IsA("Model") then object:PivotTo(pivot) else object.CFrame = pivot end
        end)
        if not ok then return false, tostring(err) end
        return true
    end

    api.Watch = {}
    api.Watch.Children = function(_, target, onAdded, onRemoved)
        local object = resolveWorkspaceObject(target)
        if not object then return nil, "Object was not found" end
        local result = {}
        if type(onAdded) == "function" then
            result.Added = api:Connect(object.ChildAdded, onAdded)
        end
        if type(onRemoved) == "function" then
            result.Removed = api:Connect(object.ChildRemoved, onRemoved)
        end
        if not result.Added and not result.Removed then
            return nil, "At least one callback is required"
        end
        return result
    end

    api.Assets = {}
    -- TCK MODEL CACHE / 1.0. No user-supplied paths, URLs or file contents.
    if name == "TCK Van GLB" then
        local path = "axahub_TCK_Models_38375510.glb"
        local url = "https://raw.githubusercontent.com/dantess2/AXAHUB/main/addons/busikTSK/TCK_Models.glb"
        local size = 835760
        -- Layout compiled for Git blob 3837551058b5898614f194c9416fe342002f2112.
        -- The checksum detects damaged writes and mismatched model revisions.
        local function valid(blob)
            if type(blob) ~= "string" or #blob ~= size or blob:sub(1,8) ~= "glTF\002\000\000\000"
                or blob:sub(17,20) ~= "JSON" or blob:sub(51893,51896) ~= "BIN\000" then
                return false
            end
            local a, b = 1, 0
            for first = 1, size, 2048 do
                for pos = first, math.min(size, first+2047) do
                    a = a + string.byte(blob, pos)
                    b = b + a
                end
                a, b = a%65521, b%65521
            end
            return b*65536 + a == 1928579811
        end
        local function readCache()
            if type(readfile) ~= "function" then return nil end
            local ok, bytes = pcall(readfile, path)
            if ok and type(bytes) == "string" then return bytes end
        end
        local function fetch(range)
            local headers = {["Accept"]="application/octet-stream",["Accept-Encoding"]="identity"}
            if range then headers.Range = range end
            local ok,bytes = pcall(Wallpaper.performHttp,url,"GET",headers)
            if ok and type(bytes) == "string" and #bytes>0 then return bytes end
        end
        api.Assets.LoadTCKModel = function(_, callback)
            local function report(stage, n)
                if record.Destroying then return false end
                if type(callback) == "function" and callback(stage,n or 0,size) == false then return false end
                return not record.Destroying
            end
            if not report("check") then return nil,"cancel" end
            local cached = readCache()
            if valid(cached) then
                report("disk",size)
                return cached,"disk"
            end
            if cached and not report("repair") then return nil,"cancel" end
            cached=nil
            -- A server may ignore Range and send one complete 200 response.
            -- Only confirmed bytes are counted. A mismatched sequence is retried once as a full GET.
            local pieces, received, bytes = {}, 0, nil
            while received < size do
                if not report("fetch",received) then return nil,"cancel" end
                local last = math.min(size,received+131072)-1
                local block = fetch("bytes="..received.."-"..last)
                if record.Destroying then return nil,"cancel" end
                if block and #block==size then bytes=block break end
                if not block or #block~=last+1-received then break end
                if received>0 and block:sub(1,4)=="glTF" then break end
                pieces[#pieces+1]=block
                received=received+#block
                if received<size then task.wait() end
            end
            if not bytes and received==size then bytes=table.concat(pieces) end
            if not bytes or (received==size and not valid(bytes)) then
                if not report("single") then return nil,"cancel" end
                bytes=fetch(nil)
            end
            if not bytes then return nil,"network" end
            if not report("verify",#bytes) then return nil,"cancel" end
            if not valid(bytes) then return nil,"invalid" end
            if type(writefile)~="function" or type(readfile)~="function" then
                return bytes,"memory"
            end
            if not report("write",size) then return nil,"cancel" end
            local ok, result = pcall(writefile,path,bytes)
            if ok and result~=false and readCache()==bytes then return bytes,"saved" end
            return bytes,"write_error"
        end
    end
    -- END TCK MODEL CACHE
    local function normalizeAssetId(value)
        local raw = tostring(value or "")
        local digits = string.match(raw, "^(%d+)$") or string.match(raw, "^rbxassetid://(%d+)$")
        if not digits or #digits > 20 then return nil end
        return digits
    end

    api.Assets.ImportModel = function(_, assetId, parent)
        if record.Destroying then return nil, "Addon is stopping" end
        local id = normalizeAssetId(assetId)
        if not id then return nil, "Enter a numeric Roblox asset ID" end
        local destination = parent and resolveWorkspaceObject(parent) or workspace
        if not destination or not destination:IsDescendantOf(workspace) and destination ~= workspace then
            return nil, "Import destination must be inside Workspace"
        end
        if type(game.GetObjects) ~= "function" then
            return nil, "This runtime does not expose the Roblox asset import API"
        end
        local ok, objects = pcall(function()
            return game:GetObjects("rbxassetid://" .. id)
        end)
        if not ok or type(objects) ~= "table" or #objects == 0 then
            return nil, "Roblox could not load this asset: " .. tostring(objects or "empty result")
        end
        local root = nil
        for _, candidate in ipairs(objects) do
            if candidate and (candidate:IsA("Model") or candidate:IsA("BasePart") or candidate:IsA("Folder")) then
                root = candidate
                break
            end
        end
        if not root then
            for _, candidate in ipairs(objects) do
                if candidate then pcall(function() candidate:Destroy() end) end
            end
            return nil, "The selected asset does not contain importable geometry"
        end
        
        for _, candidate in ipairs(objects) do
            if candidate and candidate ~= root then pcall(function() candidate:Destroy() end) end
        end
        if not root:IsA("Model") then
            local wrapper = Instance.new("Model")
            wrapper.Name = root.Name ~= "" and root.Name or ("Imported_" .. id)
            root.Parent = wrapper
            root = wrapper
        end
        local descendants = root:GetDescendants()
        if #descendants > 12000 then
            root:Destroy()
            return nil, "Asset exceeds the 12,000-instance safety limit"
        end
        local removedScripts = 0
        for _, item in ipairs(descendants) do
            if item:IsA("Script") or item:IsA("LocalScript") or item:IsA("ModuleScript") then
                pcall(function() item:Destroy() end)
                removedScripts = removedScripts + 1
            end
        end
        root:SetAttribute("AXAHUB_AssetId", id)
        root:SetAttribute("AXAHUB_ScriptsStripped", removedScripts)
        root.Parent = destination
        local partCount = 0
        for _, item in ipairs(root:GetDescendants()) do
            if item:IsA("BasePart") then
                partCount = partCount + 1
                pcall(function() item.Anchored = true end)
            end
        end
        if root:IsA("BasePart") then partCount = 1 end
        return root, {AssetId = id, PartCount = partCount, ScriptsStripped = removedScripts}
    end

    api.Assets.ApplyTexture = function(_, target, assetId, textureKind, faceName)
        if record.Destroying then return nil, "Addon is stopping" end
        local object = resolveWorkspaceObject(target)
        local id = normalizeAssetId(assetId)
        if not object or not id then return nil, "Select an object and enter a numeric texture asset ID" end
        if not (object:IsA("Model") or object:IsA("BasePart")) then
            return nil, "Textures can only be applied to a Model or BasePart"
        end
        local className = tostring(textureKind or "Decal")
        if className ~= "Decal" and className ~= "Texture" then
            return nil, "Texture type must be Decal or Texture"
        end
        local faces = {}
        local requestedFace = tostring(faceName or "Front")
        if requestedFace == "All" then
            faces = {Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Top, Enum.NormalId.Bottom, Enum.NormalId.Left, Enum.NormalId.Right}
        else
            local face = Enum.NormalId[requestedFace]
            if not face then return nil, "Unsupported face: " .. requestedFace end
            faces = {face}
        end
        local parts = {}
        if object:IsA("BasePart") then
            parts[1] = object
        else
            for _, item in ipairs(object:GetDescendants()) do
                if item:IsA("BasePart") then
                    table.insert(parts, item)
                    if #parts >= 800 then break end
                end
            end
        end
        if #parts == 0 then return nil, "The selected model has no BaseParts" end
        local created = {}
        local textureUri = "rbxassetid://" .. id
        local ok, err = pcall(function()
            for _, part in ipairs(parts) do
                for _, face in ipairs(faces) do
                    local visual = Instance.new(className)
                    visual.Name = "AXAHUB_" .. className .. "_" .. id
                    visual.Texture = textureUri
                    visual.Face = face
                    if className == "Texture" then
                        visual.StudsPerTileU = 4
                        visual.StudsPerTileV = 4
                    end
                    visual.Parent = part
                    table.insert(created, visual)
                end
            end
        end)
        if not ok then
            for _, visual in ipairs(created) do pcall(function() visual:Destroy() end) end
            return nil, "Texture operation rolled back: " .. tostring(err)
        end
        return created, {PartCount = #parts, FaceCount = #faces, InstanceCount = #created, AssetId = id}
    end

    api.Assets.CopyTexture = function(_, source, target, faceName)
        if record.Destroying then return nil, "Addon is stopping" end
        local sourceVisual = resolveWorkspaceObject(source)
        local object = resolveWorkspaceObject(target)
        if not sourceVisual or not (sourceVisual:IsA("Decal") or sourceVisual:IsA("Texture")) then
            return nil, "Choose an existing Decal or Texture in Workspace"
        end
        if not sourceVisual.Parent or not sourceVisual.Parent:IsA("BasePart") then
            return nil, "The source texture must be attached to a BasePart"
        end
        if not object or not (object:IsA("Model") or object:IsA("BasePart")) then
            return nil, "Textures can only be copied to a Model or BasePart"
        end
        local sourceId = normalizeAssetId(sourceVisual.Texture)
        if not sourceId then
            return nil, "This source uses a non-standard texture URI and cannot be stored as a compact asset override"
        end
        local requestedFace = tostring(faceName or "Original")
        local faces = {}
        if requestedFace == "All" then
            faces = {Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Top, Enum.NormalId.Bottom, Enum.NormalId.Left, Enum.NormalId.Right}
        elseif requestedFace == "Original" or requestedFace == "Keep" then
            faces = {sourceVisual.Face}
        else
            local face = Enum.NormalId[requestedFace]
            if not face then return nil, "Unsupported face: " .. requestedFace end
            faces = {face}
        end
        local parts = {}
        if object:IsA("BasePart") then
            parts[1] = object
        else
            for _, item in ipairs(object:GetDescendants()) do
                if item:IsA("BasePart") then
                    table.insert(parts, item)
                    if #parts >= 800 then break end
                end
            end
        end
        if #parts == 0 then return nil, "The selected model has no BaseParts" end
        local created = {}
        local ok, err = pcall(function()
            for _, part in ipairs(parts) do
                for _, face in ipairs(faces) do
                    local visual = sourceVisual:Clone()
                    visual.Name = "AXAHUB_" .. sourceVisual.ClassName .. "_" .. sourceId
                    visual.Face = face
                    visual.Parent = part
                    table.insert(created, visual)
                end
            end
        end)
        if not ok then
            for _, visual in ipairs(created) do pcall(function() visual:Destroy() end) end
            return nil, "Existing texture copy rolled back: " .. tostring(err)
        end
        return created, {
            PartCount = #parts,
            FaceCount = #faces,
            InstanceCount = #created,
            AssetId = sourceId,
            SourceName = sourceVisual.Name,
            SourceClass = sourceVisual.ClassName
        }
    end

    api.RunBuiltin = function(_, actionId, arguments, value, controlId)
        if record.Destroying then return false, "Addon is stopping" end
        if type(record.BuiltinHandler) ~= "function" then
            return false, "This addon has no host feature provider"
        end
        local ok, result, detail = pcall(record.BuiltinHandler,
            tostring(actionId or ""), type(arguments) == "table" and arguments or {}, value, controlId)
        if not ok then
            notify("Addon " .. name .. " feature error: " .. tostring(result), "error")
            return false, tostring(result)
        end
        if result == false then return false, tostring(detail or "Feature action failed") end
        return true, result
    end

    api.InstallManifest = function(_, manifest)
        if record.Destroying or type(manifest) ~= "table" then
            return false, "Invalid addon manifest"
        end
        local requiredApi = tonumber(manifest.ApiVersion) or 8
        if requiredApi > api.ApiVersion then
            return false, "Manifest requires a newer addon API"
        end
        if tonumber(manifest.ManifestVersion) ~= 2 then
            return false, "Unsupported manifest version"
        end
        local tab = type(manifest.Tab) == "table" and manifest.Tab or {}
        local tabId = tostring(tab.Id or manifest.Id or "")
        if tabId == "" then return false, "Manifest tab ID is missing" end

        local function localize(value)
            if type(value) == "table" then
                local translated = value[CurrentLanguage] or value.en or value.ru
                return tostring(translated or "")
            end
            return tostring(value or "")
        end
        local function resolveColor(value)
            if typeof(value) == "Color3" then return value end
            if type(value) == "table" and tonumber(value[1]) and tonumber(value[2]) and tonumber(value[3]) then
                return Color3.fromRGB(
                    math.clamp(tonumber(value[1]), 0, 255),
                    math.clamp(tonumber(value[2]), 0, 255),
                    math.clamp(tonumber(value[3]), 0, 255)
                )
            end
            return nil
        end

        local tabTitle = localize(tab.Title or manifest.Name or tabId)
        local tabDescription = localize(tab.Description or manifest.Description or "")
        local created = api:CreateTab(tabId, tabTitle, tabDescription, tab.Glyph or "ADD")
        if not created then return false, "Could not create manifest tab" end

        local bindings = {}
        local rows = {}
        local toggleStates = {}
        local toggleDefinitions = {}
        local items = manifest.Items
        if type(items) ~= "table" then return false, "Manifest Items must be an array" end

        local function setToggleState(itemId, enabled)
            local definition = toggleDefinitions[itemId]
            if not definition then return false end
            toggleStates[itemId] = enabled == true
            local suffix = toggleStates[itemId] and "ON" or "OFF"
            local background = resolveColor(definition.Style and definition.Style.ActiveColor)
                if not toggleStates[itemId] then
                    background = resolveColor(definition.Style and definition.Style.Color)
                end
            api:UpdateControl(itemId, {
                Text = localize(definition.Text) .. ": " .. suffix,
                Color = background or (toggleStates[itemId] and Color3.fromRGB(42, 112, 78) or Color3.fromRGB(39, 45, 64))
            })
            return true
        end
        api.SetManifestToggle = function(_, itemId, enabled)
            return setToggleState(tostring(itemId), enabled)
        end
        record.SetManifestToggle = setToggleState

        for index, item in ipairs(items) do
            if type(item) ~= "table" then
                return false, "Manifest item " .. tostring(index) .. " is invalid"
            end
            local kind = tostring(item.Type or "")
            local itemId = tostring(item.Id or ("item_" .. tostring(index)))
            local options = {Id = itemId, Tab = tabId}

            local rowSpec = type(item.Row) == "table" and item.Row or nil
            if rowSpec then
                local rowId = tostring(rowSpec.Id or ("row_" .. tostring(index)))
                local row = rows[rowId]
                if not row then
                    row = Instance.new("Frame")
                    row.Name = "AddonManifestRow_" .. rowId
                    row.Size = UDim2.new(1, 0, 0, math.max(24, tonumber(rowSpec.Height) or 44))
                    row.BackgroundTransparency = 1
                    row.BorderSizePixel = 0
                    row.LayoutOrder = tonumber(rowSpec.Order) or tonumber(item.Order) or index
                    row.Parent = Tabs[tabId].Page
                    local layout = Instance.new("UIListLayout")
                    layout.FillDirection = Enum.FillDirection.Horizontal
                    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                    layout.VerticalAlignment = Enum.VerticalAlignment.Center
                    layout.SortOrder = Enum.SortOrder.LayoutOrder
                    layout.Padding = UDim.new(0, math.max(0, tonumber(rowSpec.Gap) or 6))
                    layout.Parent = row
                    ownObject(row)
                    rows[rowId] = row
                end
                local count = math.max(1, math.floor(tonumber(rowSpec.Count) or 1))
                local gap = math.max(0, tonumber(rowSpec.Gap) or 6)
                options.Parent = row
                options.Size = UDim2.new(1 / count, -((count - 1) * gap / count), 1, 0)
            end

            local style = type(item.Style) == "table" and item.Style or {}
            options.Color = resolveColor(style.Color)
            options.TextColor = resolveColor(style.TextColor)
            options.StrokeColor = resolveColor(style.StrokeColor)
            options.StrokeTransparency = tonumber(style.StrokeTransparency)
            options.StrokeThickness = tonumber(style.StrokeThickness)
            options.TextSize = tonumber(style.TextSize)
            options.TextWrapped = style.TextWrapped == true
            options.AutoButtonColor = style.AutoButtonColor == true
            options.CornerRadius = tonumber(style.CornerRadius)
            options.LegacyFont = style.LegacyFont == true
            options.DisableTextTruncate = style.DisableTextTruncate == true

            local controlInstance
            if kind == "Section" then
                controlInstance = api:CreateSection(localize(item.Text), item.Note and localize(item.Note) or nil, options)
                table.insert(bindings, {Id = itemId, Kind = kind, Text = item.Text})
            elseif kind == "Label" then
                controlInstance = api:CreateLabel(localize(item.Text), options)
                if item.Dynamic ~= true then
                    table.insert(bindings, {Id = itemId, Kind = kind, Text = item.Text})
                end
            elseif kind == "Button" and item.Toggle == true then
                local definition = item
                toggleDefinitions[itemId] = definition
                toggleStates[itemId] = definition.Default == true
                local controlText = localize(item.Text) .. ": " .. (toggleStates[itemId] and "ON" or "OFF")
                local baseColor = resolveColor(style.Color) or Color3.fromRGB(39, 45, 64)
                if toggleStates[itemId] then
                    baseColor = resolveColor(style.ActiveColor) or Color3.fromRGB(42, 112, 78)
                end
                options.Color = baseColor
                controlInstance = api:CreateButton(controlText, function()
                    if record.Destroying then return end
                    local previousState = toggleStates[itemId] == true
                    local nextState = not previousState
                    local ok, err = api:RunBuiltin(definition.Action, definition.Args, nextState, itemId)
                    if ok then
                        setToggleState(itemId, nextState)
                    else
                        setToggleState(itemId, previousState)
                        api:Notify(tostring(err), "error")
                    end
                end, options)
                table.insert(bindings, {Id = itemId, Kind = "ToggleButton", Text = item.Text})
            elseif kind == "Button" then
                local definition = item
                controlInstance = api:CreateButton(localize(item.Text), function()
                    if record.Destroying then return end
                    local ok, err = api:RunBuiltin(definition.Action, definition.Args, nil, itemId)
                    if not ok then api:Notify(tostring(err), "error") end
                end, options)
                table.insert(bindings, {Id = itemId, Kind = kind, Text = item.Text})
            elseif kind == "Toggle" then
                
                local definition = item
                controlInstance = api:CreateToggle(localize(item.Text), item.Default == true, function(enabled)
                    if record.Destroying then return end
                    local ok, err = api:RunBuiltin(definition.Action, definition.Args, enabled, itemId)
                    if not ok then
                        api:UpdateControl(itemId, {Value = not enabled, FireCallback = false})
                        api:Notify(tostring(err), "error")
                    end
                end, options)
                table.insert(bindings, {Id = itemId, Kind = kind, Text = item.Text})
            else
                return false, "Unsupported manifest item type: " .. kind
            end

            local control = record.ControlsById[itemId]
            local controlOrder = rowSpec and (tonumber(item.RowIndex) or index) or (tonumber(item.Order) or index)
            if control and control.Instance then
                control.Instance.LayoutOrder = controlOrder
            elseif controlInstance then
                pcall(function() controlInstance.LayoutOrder = controlOrder end)
            end
        end

        local lastLanguage = CurrentLanguage
        api:OnHeartbeat(function()
            if lastLanguage == CurrentLanguage or record.Destroying then return end
            lastLanguage = CurrentLanguage
            api:SetTabTitle(tabId, localize(tab.Title or manifest.Name or tabId))
            for _, binding in ipairs(bindings) do
                local translated = localize(binding.Text)
                if binding.Kind == "Section" then
                    api:UpdateControl(binding.Id, {Text = translated})
                elseif binding.Kind == "ToggleButton" then
                    setToggleState(binding.Id, toggleStates[binding.Id] == true)
                elseif binding.Kind == "Toggle" then
                    api:UpdateControl(binding.Id, {Title = translated})
                else
                    api:UpdateControl(binding.Id, {Text = translated})
                end
            end
        end)
        return true
    end

    return api
end

local AddonErrorPopup = create("Frame", ScreenGui, {
    Size = UDim2.fromOffset(520, 330),
    Position = UDim2.new(0.5, -260, 0.5, -165),
    BackgroundColor3 = THEME.Surface,
    BorderSizePixel = 0,
    Visible = false,
    Active = true,
    ZIndex = 80
})
addCorner(AddonErrorPopup, 8)
local AddonErrorStroke = addStroke(AddonErrorPopup, THEME.Danger, 0.16, 1.4)
local AddonErrorTitle = create("TextLabel", AddonErrorPopup, {
    Size = UDim2.new(1, -28, 0, 28),
    Position = UDim2.fromOffset(14, 10),
    BackgroundTransparency = 1,
    Text = "ERROR",
    TextColor3 = THEME.Danger,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 81
})
local AddonErrorText = create("TextBox", AddonErrorPopup, {
    Size = UDim2.new(1, -28, 1, -94),
    Position = UDim2.fromOffset(14, 44),
    BackgroundColor3 = THEME.Background,
    Text = "",
    TextColor3 = THEME.Text,
    Font = Enum.Font.Code,
    TextSize = 13,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    MultiLine = true,
    ClearTextOnFocus = false,
    TextEditable = true,
    ZIndex = 81
})
addCorner(AddonErrorText, 6)
local AddonErrorCopy = create("TextButton", AddonErrorPopup, {
    Size = UDim2.new(0.5, -20, 0, 34),
    Position = UDim2.new(0, 14, 1, -44),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "COPY",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
    ZIndex = 81
})
addCorner(AddonErrorCopy, 6)
local AddonErrorClose = create("TextButton", AddonErrorPopup, {
    Size = UDim2.new(0.5, -20, 0, 34),
    Position = UDim2.new(0.5, 6, 1, -44),
    BackgroundColor3 = THEME.Danger,
    Text = "CLOSE",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = false,
    ZIndex = 81
})
addCorner(AddonErrorClose, 6)
local LastAddonError = ""
showAddonError = function(message, severity, source, addonName)
    severity = severity == "warning" and "warning" or "error"
    LastAddonError = tostring(message)
    AddonErrorText.Text = LastAddonError
    local editorMatches = type(source) == "string"
        and AddonUI.GetCodeText() == source
        and (addonName == nil or EditingAddonName == addonName)
    local isWarning = severity == "warning"
    local accent = isWarning and THEME.Warning or THEME.Danger
    AddonErrorTitle.Text = isWarning and "WARNING" or "ERROR"
    AddonErrorTitle.TextColor3 = accent
    AddonErrorStroke.Color = accent
    AddonErrorCopy.BackgroundColor3 = THEME.SurfaceAlt
    AddonErrorPopup.Visible = true
    AddonUI.StatusStripe.BackgroundColor3 = accent
    AddonUI.StatusStripe.Visible = editorMatches
    local line = tonumber(string.match(LastAddonError, ":(%d+):")) or tonumber(string.match(LastAddonError, "line%s+(%d+)"))
    if editorMatches and line and not isWarning then
        AddonUI.StatusSource = source
        AddonUI.ErrorLine = math.max(1, line)
        AddonUI.ErrorSource = source
        AddonUI.RefreshEditor()
        task.defer(function()
            if AddonUI.Editor and AddonUI.Editor.Parent then
                local fontSize = math.max(14, math.floor(14 * AddonUI.FontScale / 100 + 0.5))
                local oneLine = TextService:GetTextSize("Ag", fontSize, Enum.Font.Code, Vector2.new(1000000, 1000000))
                local twoLines = TextService:GetTextSize("Ag\nAg", fontSize, Enum.Font.Code, Vector2.new(1000000, 1000000))
                local lineHeight = math.max(1, math.ceil(twoLines.Y - oneLine.Y))
                local targetY = math.max(0, 10 + (AddonUI.ErrorLine - 1) * lineHeight - AddonUI.Editor.AbsoluteSize.Y * 0.35)
                AddonUI.Editor.CanvasPosition = Vector2.new(AddonUI.Editor.CanvasPosition.X, targetY)
            end
        end)
    else
        AddonUI.ErrorLine = nil
        AddonUI.ErrorSource = nil
        AddonUI.StatusSource = nil
        AddonUI.RefreshEditor()
    end
    notify(LastAddonError, severity)
end
trackConnection(AddonErrorCopy.MouseButton1Click:Connect(function()
    if type(setclipboard) == "function" then
        pcall(setclipboard, LastAddonError)
    else
        AddonErrorText:CaptureFocus()
        AddonErrorText.CursorPosition = 1
    end
end))
trackConnection(AddonErrorClose.MouseButton1Click:Connect(function()
    AddonErrorPopup.Visible = false
end))
RuntimeActions.HideAddonErrorPopup = function()
    AddonErrorPopup.Visible = false
end

local function createChaosJengaHost(api, record)
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local state = {
        Flying = false,
        Chaos = false,
        AutoWin = false,
        Cycles = 0,
        Generation = 0,
        Destroyed = false
    }
    local targets = {Bus = true, Car = true, Noob = true, Dumpster = true}
    local destinations = {
        Victory = Vector3.new(138, 117, -2),
        Parkour = Vector3.new(-40, 319, -258),
        Attacker = Vector3.new(-189, 188, -42)
    }
    local flyVelocity, flyGyro, flyConnection = nil, nil, nil
    local flyHumanoid, flyCharacter = nil, nil
    local originalPlatformStand, originalAutoRotate = false, true
    local autoThread, autoAdded, autoRemoved = nil, nil, nil
    local statusKey, statusArg = "off", nil

    local CHAOS_RADIUS = 18
    local CHAOS_INTERVAL = 0.08
    local CHAOS_MAX_PARTS = 80
    local CHAOS_LAUNCH_SPEED = 240
    local CHAOS_UPWARD_SPEED = 65
    local CHAOS_SPIN_SPEED = 18
    local chaosOverlapParams = OverlapParams.new()
    chaosOverlapParams.FilterType = Enum.RaycastFilterType.Exclude
    chaosOverlapParams.MaxParts = CHAOS_MAX_PARTS
    local chaosFailureCount = 0
    local chaosNoCharacterTime = 0

    local function tr(en, ru)
        return api:GetLanguage() == "ru" and ru or en
    end
    local function tell(message, kind)
        api:Notify(message, kind or "info")
    end
    local function updateControl(id, properties)
        pcall(function() api:UpdateControl(id, properties) end)
    end
    local function updateCycles()
        updateControl("cycles", {Text = tr("Cycles completed: ", "Выполнено циклов: ") .. tostring(state.Cycles)})
    end
    local function setStatus(key, arg)
        statusKey, statusArg = key, arg
        local messages = {
            off = tr("Status: OFF", "Статус: выключен"),
            waiting = tr("Status: waiting for target object", "Статус: ожидание целевого объекта"),
            detected = tr("Status: detected ", "Статус: обнаружен ") .. tostring(arg or ""),
            victory = tr("Status: moved to victory", "Статус: переход к победе"),
            parkour = tr("Status: moved to parkour · waiting for next object", "Статус: переход на паркур · ожидание следующего объекта"),
            notReady = tr("Status: character is not ready", "Статус: персонаж не готов")
        }
        updateControl("status", {Text = messages[key] or messages.off})
    end
    local function refreshLocalizedStatus()
        setStatus(statusKey, statusArg)
        updateCycles()
        updateControl("targets", {Text = tr(
            "Targets: Bus · Car · Noob · Dumpster",
            "Цели: Bus · Car · Noob · Dumpster"
        )})
    end
    local function getCharacter()
        return getCharacterParts(LocalPlayer)
    end
    local function safeDisconnect(connection)
        if connection then pcall(function() connection:Disconnect() end) end
    end
    local function teleportTo(destinationName, notifyUser, retryCount)
        local position = destinations[destinationName]
        if not position then return false end
        local attempts = math.clamp(math.floor(tonumber(retryCount) or 1), 1, 5)
        local moved = false
        for attempt = 1, attempts do
            local character, humanoid, root = getCharacter()
            if character and root and humanoid and humanoid.Health > 0 then
                local ok = pcall(function()
                    root.CFrame = CFrame.new(position)
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end)
                if ok then
                    if attempts == 1 then
                        moved = true
                        break
                    end
                    task.wait(0.08)
                    local _, currentHumanoid, currentRoot = getCharacter()
                    if currentRoot and currentHumanoid and currentHumanoid.Health > 0
                        and (currentRoot.Position - position).Magnitude <= 10 then
                        moved = true
                        break
                    end
                end
            end
            if attempt < attempts then task.wait(0.12) end
        end
        if not moved then
            setStatus("notReady")
            if notifyUser then tell(tr("Teleport could not be confirmed; retrying may help", "Перемещение не подтверждено; попробуй ещё раз"), "warning") end
            return false
        end
        if notifyUser then
            local names = {
                Victory = tr("Teleported to Victory", "Перемещение: Победа"),
                Parkour = tr("Teleported to Parkour", "Перемещение: Паркур"),
                Attacker = tr("Teleported to Attacker", "Перемещение: Атакующий")
            }
            tell(names[destinationName] or tr("Teleported", "Перемещение выполнено"), "success")
        end
        return true
    end

    local function stopFly()
        state.Flying = false
        safeDisconnect(flyConnection)
        flyConnection = nil
        if flyVelocity then pcall(function() flyVelocity:Destroy() end); flyVelocity = nil end
        if flyGyro then pcall(function() flyGyro:Destroy() end); flyGyro = nil end
        if flyHumanoid and flyHumanoid.Parent then
            pcall(function()
                flyHumanoid.PlatformStand = originalPlatformStand
                flyHumanoid.AutoRotate = originalAutoRotate
                flyHumanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
        flyHumanoid, flyCharacter = nil, nil
    end

    local function syncManifestToggle(itemId, enabled)
        pcall(function()
            api:SetManifestToggle(itemId, enabled == true)
        end)
    end

    local function stopChaos(reason)
        local wasActive = state.Chaos
        state.Chaos = false
        chaosFailureCount = 0
        chaosNoCharacterTime = 0
        if state.Flying then
            stopFly()
            syncManifestToggle("fly_toggle", false)
            tell(tr("Fly was stopped because Chaos is no longer active", "Полёт выключен, поскольку Хаос больше не работает"), "warning")
        end
        syncManifestToggle("chaos_toggle", false)
        if reason and wasActive then
            tell(reason, "error")
        end
    end
    local function startFly()
        if not state.Chaos then
            tell(tr("Enable Chaos before enabling Fly", "Сначала включи Хаос, затем Полёт"), "warning")
            return false
        end
        local character, humanoid, root = getCharacter()
        if not character or not humanoid or not root or humanoid.Health <= 0 then
            tell(tr("Character is not ready to fly", "Персонаж не готов к полёту"), "warning")
            return false
        end
        stopFly()
        state.Flying = true
        flyCharacter, flyHumanoid = character, humanoid
        originalPlatformStand, originalAutoRotate = humanoid.PlatformStand, humanoid.AutoRotate
        humanoid.PlatformStand = true
        humanoid.AutoRotate = false
        humanoid:ChangeState(Enum.HumanoidStateType.Physics)

        flyVelocity = Instance.new("BodyVelocity")
        flyVelocity.Name = "AXAHUB_FlyVelocity"
        flyVelocity.MaxForce = Vector3.new(400000, 400000, 400000)
        flyVelocity.P = 15000
        flyVelocity.Velocity = Vector3.zero
        flyVelocity.Parent = root

        flyGyro = Instance.new("BodyGyro")
        flyGyro.Name = "AXAHUB_FlyGyro"
        flyGyro.MaxTorque = Vector3.new(400000, 400000, 400000)
        flyGyro.P = 15000
        flyGyro.CFrame = root.CFrame
        flyGyro.Parent = root

        flyConnection = RunService.RenderStepped:Connect(function()
            if not state.Flying or LocalPlayer.Character ~= flyCharacter or not root.Parent or not flyVelocity or not flyGyro then
                stopFly()
                return
            end
            local camera = workspace.CurrentCamera
            if not camera then return end
            local forward, sideways, vertical = 0, 0, 0
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then forward = forward + 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then forward = forward - 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then sideways = sideways + 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then sideways = sideways - 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertical = vertical + 1 end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vertical = vertical - 1 end
            local direction = camera.CFrame.LookVector * forward
                + camera.CFrame.RightVector * sideways + Vector3.new(0, vertical, 0)
            flyVelocity.Velocity = direction.Magnitude > 0 and direction.Unit * 50 or Vector3.new(0, 0.1, 0)
            flyGyro.CFrame = camera.CFrame
        end)
        table.insert(record.Connections, flyConnection)
        tell(tr("Fly enabled · WASD / Space / Ctrl", "Полёт включён · WASD / Space / Ctrl"), "success")
        return true
    end

    local function disconnectAutoWatchers()
        safeDisconnect(autoAdded)
        safeDisconnect(autoRemoved)
        autoAdded, autoRemoved = nil, nil
    end
    local function stopAutoWin()
        state.AutoWin = false
        state.Generation = state.Generation + 1
        if autoThread then
            pcall(function() task.cancel(autoThread) end)
            autoThread = nil
        end
        disconnectAutoWatchers()
        setStatus("off")
        return true
    end
    local function startAutoWin()
        stopAutoWin()
        state.AutoWin = true
        state.Cycles = 0
        state.Generation = state.Generation + 1
        local generation = state.Generation
        updateCycles()
        setStatus("waiting")
        autoThread = api:Spawn(function()
            local objectsFolder = workspace:FindFirstChild("Objects") or workspace:WaitForChild("Objects", 10)
            if not objectsFolder then
                if state.AutoWin and state.Generation == generation then
                    state.AutoWin = false
                    api:SetManifestToggle("autowin_toggle", false)
                    setStatus("off")
                    tell(tr("Workspace.Objects was not found", "Не найдена папка Workspace.Objects"), "error")
                end
                return
            end
            local queue, queued, handled = {}, {}, {}
            local function isTarget(object)
                return object ~= nil and object.Parent == objectsFolder and targets[object.Name] == true
            end
            local function enqueue(object)
                if isTarget(object) and not queued[object] and not handled[object] then
                    queued[object] = true
                    table.insert(queue, object)
                end
            end
            autoAdded = objectsFolder.ChildAdded:Connect(function(object)
                handled[object] = nil
                enqueue(object)
            end)
            autoRemoved = objectsFolder.ChildRemoved:Connect(function(object)
                queued[object] = nil
                handled[object] = nil
            end)
            table.insert(record.Connections, autoAdded)
            table.insert(record.Connections, autoRemoved)

            local function scanTargets()
                for _, object in ipairs(objectsFolder:GetChildren()) do
                    enqueue(object)
                end
            end
            scanTargets()
            while state.AutoWin and state.Generation == generation do
                if #queue == 0 then
                    
                    task.wait(0.15)
                    if not state.AutoWin or state.Generation ~= generation then break end
                    scanTargets()
                end
                local detected = #queue > 0 and table.remove(queue, 1) or nil
                if detected then
                    queued[detected] = nil
                    if isTarget(detected) and not handled[detected] then
                        handled[detected] = true
                        setStatus("detected", detected.Name)
                        task.wait(0.5)
                        if not state.AutoWin or state.Generation ~= generation then break end
                        if isTarget(detected) and teleportTo("Victory", false, 4) then
                            setStatus("victory")
                            task.wait(2)
                            if not state.AutoWin or state.Generation ~= generation then break end
                            if teleportTo("Parkour", false, 4) then
                                state.Cycles = state.Cycles + 1
                                updateCycles()
                                setStatus("parkour")
                            else
                                handled[detected] = nil
                                setStatus("notReady")
                                if isTarget(detected) then enqueue(detected) end
                            end
                        elseif isTarget(detected) then
                            handled[detected] = nil
                            setStatus("notReady")
                            enqueue(detected)
                            task.wait(0.3)
                        else
                            handled[detected] = nil
                            setStatus("waiting")
                        end
                    end
                end
            end
        end)
        tell(tr("AutoWin enabled · Bus / Car / Noob / Dumpster", "Автопобеда включена · Bus / Car / Noob / Dumpster"), "success")
        return true
    end

    local heartbeatAccumulator = 0
    local heartbeat = RunService.Heartbeat:Connect(function(deltaTime)
        if record.Destroying or not state.Chaos then return end
        heartbeatAccumulator = heartbeatAccumulator + deltaTime
        if heartbeatAccumulator < CHAOS_INTERVAL then return end
        heartbeatAccumulator = 0

        local character, humanoid, root = getCharacter()
        if not character or not humanoid or not root or humanoid.Health <= 0 then
            chaosNoCharacterTime = chaosNoCharacterTime + deltaTime
            if chaosNoCharacterTime >= 1.5 then
                stopChaos(tr("Chaos stopped: character is unavailable", "Хаос остановлен: персонаж недоступен"))
            end
            return
        end
        chaosNoCharacterTime = 0

        local queryOk, nearbyParts = pcall(function()
            chaosOverlapParams.FilterDescendantsInstances = {character}
            return workspace:GetPartBoundsInRadius(root.Position, CHAOS_RADIUS, chaosOverlapParams)
        end)
        if not queryOk or type(nearbyParts) ~= "table" then
            chaosFailureCount = chaosFailureCount + 1
            if chaosFailureCount >= 3 then
                stopChaos(tr("Chaos stopped after repeated physics-query errors", "Хаос остановлен из-за повторных ошибок физического поиска"))
            end
            return
        end
        chaosFailureCount = 0

        local pushVector = humanoid.MoveDirection
        if state.Flying and flyVelocity and flyVelocity.Parent then
            local velocity = flyVelocity.Velocity
            if velocity.Magnitude > 0.1 then
                pushVector = velocity.Unit
            end
        end

        local processed = 0
        for _, part in ipairs(nearbyParts) do
            if processed >= CHAOS_MAX_PARTS then break end
            if part:IsA("BasePart") and part.Parent and not part.Anchored
                and (root.Position - part.Position).Magnitude <= CHAOS_RADIUS then
                processed = processed + 1
                pcall(function()
                    if pushVector.Magnitude > 0.1 then
                        part.AssemblyLinearVelocity = Vector3.new(
                            pushVector.X * CHAOS_LAUNCH_SPEED,
                            pushVector.Y * 45 + CHAOS_UPWARD_SPEED,
                            pushVector.Z * CHAOS_LAUNCH_SPEED
                        )
                        part.AssemblyAngularVelocity = Vector3.new(
                            pushVector.Z * CHAOS_SPIN_SPEED,
                            0,
                            -pushVector.X * CHAOS_SPIN_SPEED
                        )
                    else
                        part.AssemblyLinearVelocity = Vector3.new(
                            math.random(-170, 170),
                            math.random(100, 170),
                            math.random(-170, 170)
                        )
                        part.AssemblyAngularVelocity = Vector3.new(
                            math.random(-18, 18),
                            math.random(-18, 18),
                            math.random(-18, 18)
                        )
                    end
                end)
            end
        end
        if chaosFailureCount >= 3 then
            stopChaos(tr("Chaos stopped after repeated part-physics errors", "Хаос остановлен из-за повторных ошибок физики объектов"))
        end
    end)
    table.insert(record.Connections, heartbeat)

    local characterConnection = LocalPlayer.CharacterAdded:Connect(function()
        if state.Flying then stopFly() end
    end)
    table.insert(record.Connections, characterConnection)
    api:AddCleanup(function()
        state.Destroyed = true
        state.Chaos = false
        stopAutoWin()
        stopFly()
    end)

    local lastLanguage = api:GetLanguage()
    api:OnHeartbeat(function()
        local nextLanguage = api:GetLanguage()
        if nextLanguage ~= lastLanguage then
            lastLanguage = nextLanguage
            refreshLocalizedStatus()
        end
    end)
    refreshLocalizedStatus()

    return function(actionId, arguments, value)
        if record.Destroying then return false, "Addon is stopping" end
        if actionId == "teleport" then
            local destination = tostring(arguments.Destination or "")
            if not destinations[destination] then return false, "Unknown destination" end
            return teleportTo(destination, true)
        elseif actionId == "fly.toggle" then
            local enabled = value == true
            if enabled then
                local ok = startFly()
                if not ok then return false, "Character is not ready to fly" end
            else
                stopFly()
                tell(tr("Fly disabled", "Полёт выключен"), "info")
            end
            return true
        elseif actionId == "chaos.toggle" then
            state.Chaos = value == true
            if state.Chaos then
                chaosFailureCount = 0
                chaosNoCharacterTime = 0
                tell(tr("Chaos enabled", "Хаос включён"), "success")
            else
                stopChaos(nil)
                tell(tr("Chaos disabled", "Хаос выключен"), "info")
            end
            return true
        elseif actionId == "autowin.toggle" then
            if value == true then
                return startAutoWin()
            end
            stopAutoWin()
            tell(tr("AutoWin disabled", "Автопобеда выключена"), "info")
            return true
        end
        return false, "Unknown host feature: " .. tostring(actionId)
    end
end

local BuiltinAddonProviders = {
    ["chaos-jenga"] = createChaosJengaHost
}

local function compileAddon(code, name, runtimeOwner)
    if type(loadstring) ~= "function" then
        return nil, "This executor does not support loadstring"
    end
    if type(setfenv) ~= "function" then
        return nil, "A restricted addon environment is not available"
    end
    local loader, compileError = loadstring(code, "AXAHUB_ADDON_" .. tostring(name))
    if not loader then
        return nil, compileError
    end
    local environment = createAddonEnvironment(runtimeOwner)
    local envOk, envError = pcall(setfenv, loader, environment)
    if not envOk then
        return nil, envError
    end
    return loader
end

local function enableAddon(name)
    if ActiveAddonObjects[name] then
        return true
    end
    local code = SavedAddons[name]
    if type(code) ~= "string" or code == "" then
        notify("Addon source is empty", "warning")
        return false
    end
    local runtimeOwner = {
        Name = name,
        Record = nil,
        PendingThreads = {}
    }
    local function cancelPendingAddonThreads()
        for _, thread in ipairs(runtimeOwner.PendingThreads) do
            if type(task.cancel) == "function" then
                pcall(task.cancel, thread)
            end
        end
        table.clear(runtimeOwner.PendingThreads)
    end

    local loader, compileError = compileAddon(code, name, runtimeOwner)
    if not loader then
        cancelPendingAddonThreads()
        showAddonError("Addon: " .. tostring(name) .. "\nStage: compile\n" .. tostring(compileError), "error", code, name)
        return false
    end
    local ok, module = xpcall(loader, function(err)
        if debug and type(debug.traceback) == "function" then
            return debug.traceback(tostring(err), 2)
        end
        return tostring(err)
    end)
    if not ok then
        cancelPendingAddonThreads()
        showAddonError("Addon: " .. tostring(name) .. "\nStage: load\n" .. tostring(module), "error", code, name)
        return false
    end
    if type(module) == "function" then
        module = {Init = module}
    end
    local hasManifest = type(module) == "table" and type(module.Manifest) == "table"
    if type(module) ~= "table" or (type(module.Init) ~= "function" and not hasManifest) then
        cancelPendingAddonThreads()
        showAddonError("Addon: " .. tostring(name) .. "\nStage: module format\nAddon must return a table with Init(api) or Manifest.", "error", code, name)
        return false
    end
    local panel = create("Frame", AddonUI.List, {
        Name = "ActiveAddonPanel",
        Size = UDim2.new(1, 0, 0, 10),
        BackgroundColor3 = THEME.Surface,
        BorderSizePixel = 0,
        LayoutOrder = 1000 + #AddonUI.List:GetChildren()
    })
    addCorner(panel, 10)
    addStroke(panel, THEME.Accent, 0.5, 1)
    addPadding(panel, 10, 10, 8, 8)
    local panelLayout = create("UIListLayout", panel, {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder
    })
    local record = {
        Module = module,
        Panel = panel,
        PanelLayout = panelLayout,
        Connections = {},
        Threads = {},
        Cleanups = {},
        UIObjects = {},
        ControlsById = {},
        Toggles = {},
        OwnedTabs = {},
        Dependencies = {}
    }
    runtimeOwner.Record = record
    for _, thread in ipairs(runtimeOwner.PendingThreads) do
        table.insert(record.Threads, thread)
    end
    table.clear(runtimeOwner.PendingThreads)

    local outputTarget = SavedAddonTargets[name] or "__panel"
    if outputTarget == "__newtab" then
        local safeId = string.lower(name):gsub("[^%w_%-]", "_")
        local tabId = "addon:" .. safeId
        if Tabs[tabId] then
            notify("Addon tab already exists: " .. tabId, "warning")
            record.OutputParent = panel
        else
            record.OutputParent = createTab(tabId, "ADD", "", name, name)
            record.OwnedTabs[tabId] = true
        end
    elseif Tabs[outputTarget] then
        record.OutputParent = Tabs[outputTarget].Page
        if Tabs[outputTarget].Owner and Tabs[outputTarget].Owner ~= name then
            record.Dependencies[outputTarget] = Tabs[outputTarget].Owner
        end
    else
        record.OutputParent = panel
    end
    ActiveAddonObjects[name] = record
    create("TextLabel", panel, {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = "ACTIVE ADDON  /  " .. string.upper(name),
        TextColor3 = THEME.AccentLight,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    table.insert(record.Connections, panelLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if panel.Parent then
            panel.Size = UDim2.new(1, 0, 0, panelLayout.AbsoluteContentSize.Y + 16)
        end
    end))
    local api = makeAddonApi(name, record)
    local initOk, initError = xpcall(function()
        if hasManifest then
            local manifest = module.Manifest
            local manifestId = tostring(manifest.Id or "")
            local providerFactory = BuiltinAddonProviders[manifestId]
            if providerFactory then
                record.BuiltinHandler = providerFactory(api, record, manifest)
            end
            local installed, installError = api:InstallManifest(manifest)
            if not installed then error(installError or "Manifest installation failed") end
        else
            local legacyMethod = string.find(code, "function%s+[%w_%.]+%s*:%s*Init%s*%(") ~= nil
                or string.find(code, "Init%s*=%s*function%s*%(%s*self[%s,)]") ~= nil
            if legacyMethod then
                local addonRow = AddonUI.Rows[name]
                local addonToggle = addonRow and addonRow:FindFirstChild("AddonToggleButton") or nil
                module:Init(record.OutputParent or panel, addonToggle, api)
            else
                module.Init(api)
            end
        end
    end, function(err)
        if debug and type(debug.traceback) == "function" then
            return debug.traceback(tostring(err), 2)
        end
        return tostring(err)
    end)
    if not initOk then
        destroyAddon(name)
        showAddonError("Addon: " .. tostring(name) .. "\nStage: Init(api)\n" .. tostring(initError), "error", code, name)
        return false
    end
    panel.Size = UDim2.new(1, 0, 0, panelLayout.AbsoluteContentSize.Y + 16)
    notify(name .. " enabled", "success")
    return true
end

function AddonUI.RefreshList()
    if not AddonUI.List then
        return
    end
    for _, child in ipairs(AddonUI.List:GetChildren()) do
        if child:IsA("Frame") and child.Name ~= "ActiveAddonPanel" then
            child:Destroy()
        end
    end
    table.clear(AddonUI.Rows)
    local orderedNames = {}
    local seen = {}
    for _, name in ipairs(SavedAddonOrder) do
        if SavedAddons[name] and not seen[name] then
            table.insert(orderedNames, name)
            seen[name] = true
        end
    end
    for name in pairs(SavedAddons) do
        if not seen[name] then
            table.insert(orderedNames, name)
            table.insert(SavedAddonOrder, name)
            seen[name] = true
        end
    end
    for index, name in ipairs(orderedNames) do
        local active = ActiveAddonObjects[name] ~= nil
        local row = create("Frame", AddonUI.List, {
            Size = UDim2.new(1, 0, 0, 50),
            BackgroundColor3 = THEME.SurfaceAlt,
            BorderSizePixel = 0,
            LayoutOrder = index
        })
        addCorner(row, 6)
        addStroke(row, THEME.Border, 0.68, 1)
        local rowScale = create("UIScale", row, {Scale = 1})
        local nameButton = create("TextButton", row, {
            Size = UDim2.new(1, -116, 1, 0),
            Position = UDim2.fromOffset(10, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false
        })
        local runButton = create("TextButton", row, {
            Name = "AddonToggleButton",
            Size = UDim2.fromOffset(48, 26),
            Position = UDim2.new(1, -102, 0.5, -13),
            BackgroundColor3 = active and THEME.Accent or Color3.fromRGB(48, 57, 75),
            Text = "",
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            AutoButtonColor = false
        })
        addCorner(runButton, 13)
        local runKnob = create("Frame", runButton, {
            Size = UDim2.fromOffset(18, 18),
            Position = active and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0
        })
        addCorner(runKnob, 9)
        local deleteButton = create("TextButton", row, {
            Size = UDim2.fromOffset(32, 32),
            Position = UDim2.new(1, -44, 0.5, -16),
            BackgroundColor3 = Color3.fromRGB(67, 35, 44),
            Text = "X",
            TextColor3 = THEME.Danger,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            AutoButtonColor = false
        })
        addCorner(deleteButton, 6)
        AddonUI.Rows[name] = row
        nameButton.MouseButton1Click:Connect(function()
            if reorderedDuringDrag then
                reorderedDuringDrag = false
                return
            end
            AddonUI.LoadSaved(name)
        end)
        local addonToggleActionId = "addon-toggle:" .. name
        local function toggleSavedAddon()
            if ActiveAddonObjects[name] then
                destroyAddon(name)
                notify(name .. " stopped", "info")
            else
                enableAddon(name)
            end
            AddonUI.RefreshList()
        end
        RuntimeActions.ActionBindings[addonToggleActionId] = nil
        Config.ActionKeybinds[addonToggleActionId] = nil
        runButton.MouseButton1Click:Connect(toggleSavedAddon)
        deleteButton.MouseButton1Click:Connect(function()
            destroyAddon(name)
            RuntimeActions.ActionBindings[addonToggleActionId] = nil
            Config.ActionKeybinds[addonToggleActionId] = nil
            if RuntimeActions.RefreshActionBindingUI then task.defer(RuntimeActions.RefreshActionBindingUI) end
            if EditingAddonName == name then
                EditingAddonName = nil
                animate(AddonUI.NameBox, 0.22, {
                    Position = UDim2.fromOffset(0, 0),
                    Size = UDim2.new(1, 0, 0, 38)
                }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                animate(AddonUI.BackButton, 0.16, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                task.delay(0.18, function()
                    if not EditingAddonName then AddonUI.BackButton.Visible = false end
                end)
                AddonUI.NameBox.Text = ""
                AddonUI.SetCodeText("")
                AddonUI.SaveButton.Text = "SAVE"
                AddonUI.Target = "__panel"
                refreshAddonTargetLabel()
            end
            SavedAddons[name] = nil
            SavedAddonTargets[name] = nil
            for orderIndex = #SavedAddonOrder, 1, -1 do
                if SavedAddonOrder[orderIndex] == name then
                    table.remove(SavedAddonOrder, orderIndex)
                end
            end
            saveData()
            AddonUI.RefreshList()
            notify("Addon removed", "success")
        end)
        local holdActive = false
        local dragging = false
        local reorderedDuringDrag = false
        local inputChangedConnection
        nameButton.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end
            holdActive = true
            dragging = false
            task.delay(0.28, function()
                if holdActive and row.Parent then
                    dragging = true
                    animate(rowScale, 0.16, {Scale = 1.035}, Enum.EasingStyle.Back)
                    animate(row, 0.16, {BackgroundColor3 = Color3.fromRGB(47, 39, 78)})
                end
            end)
            if inputChangedConnection then
                inputChangedConnection:Disconnect()
            end
            inputChangedConnection = UserInputService.InputChanged:Connect(function(moveInput)
                if not holdActive or not dragging or moveInput.UserInputType ~= Enum.UserInputType.MouseMovement then
                    return
                end
                local relativeY = moveInput.Position.Y - AddonUI.List.AbsolutePosition.Y
                local stride = 56
                local targetIndex = math.clamp(math.floor(relativeY / stride) + 1, 1, #orderedNames)
                local currentIndex = table.find(SavedAddonOrder, name)
                if currentIndex and targetIndex ~= currentIndex then
                    reorderedDuringDrag = true
                    table.remove(SavedAddonOrder, currentIndex)
                    table.insert(SavedAddonOrder, targetIndex, name)
                    for layoutIndex, orderedName in ipairs(SavedAddonOrder) do
                        local sibling = AddonUI.Rows[orderedName]
                        if sibling and sibling.Parent then
                            sibling.LayoutOrder = layoutIndex
                            if sibling ~= row then
                                local siblingScale = sibling:FindFirstChildOfClass("UIScale")
                                if siblingScale then
                                    animate(siblingScale, 0.12, {Scale = 0.985})
                                    task.delay(0.12, function()
                                        if siblingScale.Parent then
                                            animate(siblingScale, 0.14, {Scale = 1})
                                        end
                                    end)
                                end
                            end
                        end
                    end
                end
            end)
        end)
        nameButton.InputEnded:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end
            local wasDragging = dragging
            if not wasDragging then
                reorderedDuringDrag = false
            end
            holdActive = false
            dragging = false
            if inputChangedConnection then
                inputChangedConnection:Disconnect()
                inputChangedConnection = nil
            end
            animate(rowScale, 0.2, {Scale = 1}, Enum.EasingStyle.Back)
            animate(row, 0.2, {BackgroundColor3 = THEME.SurfaceAlt})
            if wasDragging then
                saveData()
            end
        end)
    end
    AddonUI.List.Size = UDim2.new(1, 0, 0, math.max(AddonUI.ListLayout.AbsoluteContentSize.Y, 8))
end

AddonUI.List = create("Frame", AddonsPage, {
    Size = UDim2.new(1, 0, 0, 8),
    BackgroundTransparency = 1,
    LayoutOrder = 9
})
AddonUI.ListLayout = create("UIListLayout", AddonUI.List, {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
})
trackConnection(AddonUI.ListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    AddonUI.List.Size = UDim2.new(1, 0, 0, math.max(AddonUI.ListLayout.AbsoluteContentSize.Y, 8))
end))


local function initAddonBrowser()
-- Remote addon browser. Downloaded sources are stored locally but are never auto-executed.
AddonUI.BrowserRoot = create("Frame", AddonsPage, {
    Name = "AddonRepositoryBrowser",
    Size = UDim2.new(1, 0, 0, 520),
    LayoutOrder = -100,
    BackgroundTransparency = 1,
    Visible = false
})
AddonUI.BrowserBack = create("TextButton", AddonUI.BrowserRoot, {
    Size = UDim2.fromOffset(38, 34),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "←",
    TextColor3 = THEME.AccentLight,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    AutoButtonColor = false
})
addCorner(AddonUI.BrowserBack, 8)
AddonUI.BrowserTitle = create("TextLabel", AddonUI.BrowserRoot, {
    Size = UDim2.new(1, -50, 0, 34),
    Position = UDim2.fromOffset(48, 0),
    BackgroundTransparency = 1,
    Text = "ADDON LIBRARY",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left
})
AddonUI.BrowserStatus = create("TextLabel", AddonUI.BrowserRoot, {
    Size = UDim2.new(1, 0, 0, 22),
    Position = UDim2.fromOffset(0, 40),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left
})
AddonUI.GamesScroll = create("ScrollingFrame", AddonUI.BrowserRoot, {
    Size = UDim2.new(1, 0, 1, -68),
    Position = UDim2.fromOffset(0, 66),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = THEME.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    Visible = true
})
AddonUI.GamesLayout = create("UIListLayout", AddonUI.GamesScroll, {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
})
AddonUI.GridScroll = create("ScrollingFrame", AddonUI.BrowserRoot, {
    Size = UDim2.new(1, 0, 1, -68),
    Position = UDim2.fromOffset(0, 66),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = THEME.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    Visible = false
})
AddonUI.ModGridLayout = create("UIGridLayout", AddonUI.GridScroll, {
    CellSize = UDim2.fromOffset(108, 144),
    CellPadding = UDim2.fromOffset(8, 10),
    FillDirection = Enum.FillDirection.Horizontal,
    FillDirectionMaxCells = 4,
    HorizontalAlignment = Enum.HorizontalAlignment.Left,
    VerticalAlignment = Enum.VerticalAlignment.Top,
    SortOrder = Enum.SortOrder.LayoutOrder
})
AddonUI.DetailScroll = create("ScrollingFrame", AddonUI.BrowserRoot, {
    Size = UDim2.new(1, 0, 1, -68),
    Position = UDim2.fromOffset(0, 66),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = THEME.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    Visible = false
})
AddonUI.DetailContent = create("Frame", AddonUI.DetailScroll, {
    Size = UDim2.new(1, -8, 0, 420),
    BackgroundTransparency = 1
})
AddonUI.RepoState = "closed"
local buildRepoModGrid, showRepoModDetail
AddonUI.RepoCache = {}
AddonUI.RepoPending = {}
AddonUI.RepoErrors = {}
AddonUI.RepoImageCache = {}
AddonUI.RepoImagePending = {}
AddonUI.RepoImageErrors = {}
AddonUI.RepoPreloadStarted = false
AddonUI.RepoGridConnections = AddonUI.RepoGridConnections or {}
AddonUI.RepoGames = {}
AddonUI.RepoMods = {}
AddonUI.SelectedRepoMod = nil
AddonUI.RepoPathRoot = "addons"

local function clearRepoContainer(container, keepLayout)
    for _, child in ipairs(container:GetChildren()) do
        if not (keepLayout and (child:IsA("UIListLayout") or child:IsA("UIGridLayout"))) then
            child:Destroy()
        end
    end
end

local function updateRepoScroll(scroll, layout)
    task.defer(function()
        if scroll and scroll.Parent and layout and layout.Parent then
            scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
        end
    end)
end

local function encodeRepoPath(path)
    local out = {}
    for part in string.gmatch(path or "", "[^/]+") do
        out[#out + 1] = HttpService:UrlEncode(part):gsub("%+", "%%20")
    end
    return table.concat(out, "/")
end

local function isSafeRepoName(name)
    return type(name) == "string" and name ~= "" and name ~= "." and name ~= ".."
        and #name <= 120 and not name:find("/", 1, true)
        and not name:find("\\", 1, true) and not name:find("%c")
end

local function formatRussianModCount(count)
    count = math.max(0, math.floor(tonumber(count) or 0))
    local lastTwo = count % 100
    local last = count % 10
    local word = "модов"
    if lastTwo < 11 or lastTwo > 14 then
        if last == 1 then word = "мод"
        elseif last >= 2 and last <= 4 then word = "мода" end
    end
    return tostring(count) .. " " .. word
end

local function requestRepoContents(path)
    path = tostring(path or "")
    if #path > 220 or path:find("%c") or path:find("\\", 1, true)
        or (path ~= AddonUI.RepoPathRoot and path:sub(1, #AddonUI.RepoPathRoot + 1) ~= AddonUI.RepoPathRoot .. "/") then
        return nil, "Invalid repository path"
    end
    for segment in path:gmatch("[^/]+") do
        if segment == "." or segment == ".." or not isSafeRepoName(segment) then
            return nil, "Invalid repository path"
        end
    end
    if AddonUI.RepoCache[path] then return AddonUI.RepoCache[path] end
    local previousError = AddonUI.RepoErrors[path]
    if previousError and os.clock() - previousError.At < 4 then
        return nil, previousError.Message
    end
    if AddonUI.RepoPending[path] then
        local deadline = os.clock() + 35
        while AddonUI.RepoPending[path] and os.clock() < deadline do
            task.wait(0.05)
        end
        if AddonUI.RepoCache[path] then return AddonUI.RepoCache[path] end
        local waitedError = AddonUI.RepoErrors[path]
        return nil, waitedError and waitedError.Message or "Repository request timed out"
    end

    AddonUI.RepoPending[path] = true
    local apiUrl = "https://api.github.com/repos/dantess2/AXAHUB/contents/" .. encodeRepoPath(path) .. "?ref=main"
    local requestOk, body, requestError = pcall(Wallpaper.performHttp, apiUrl, "GET", {
        ["Accept"] = "application/vnd.github+json",
        ["User-Agent"] = "AXAHUB-Addon-Browser/1.1"
    })
    local decoded = nil
    local failure = nil
    if not requestOk then
        failure = tostring(body)
    elseif type(body) ~= "string" or body == "" then
        failure = tostring(requestError or "Empty repository response")
    elseif #body > 2 * 1024 * 1024 then
        failure = "Repository response is larger than 2 MB"
    else
        local decodeOk, value = pcall(function() return HttpService:JSONDecode(body) end)
        if not decodeOk or type(value) ~= "table" or value.message then
            failure = type(value) == "table" and tostring(value.message or "Invalid repository response") or "Invalid repository response"
        elseif value.type ~= nil then
            failure = "Expected a repository directory listing"
        elseif #value > 300 then
            failure = "Repository directory contains too many entries"
        else
            decoded = value
        end
    end
    AddonUI.RepoPending[path] = nil
    if decoded then
        AddonUI.RepoErrors[path] = nil
        AddonUI.RepoCache[path] = decoded
        return decoded
    end
    AddonUI.RepoErrors[path] = {At = os.clock(), Message = failure or "Repository request failed"}
    return nil, AddonUI.RepoErrors[path].Message
end

local function isRepoLua(item)
    return type(item) == "table" and item.type == "file" and type(item.name) == "string"
        and string.lower(item.name):match("%.lua$") ~= nil
end

local function findRepoFile(items, fileName)
    if type(items) ~= "table" then return nil end
    for _, item in ipairs(items) do
        if type(item) == "table" and type(item.name) == "string"
            and string.lower(item.name) == string.lower(fileName) and item.type == "file" then
            return item
        end
    end
    return nil
end

local function getRepoScript(items)
    if type(items) ~= "table" then return nil end
    local candidates = {}
    for _, item in ipairs(items) do
        if isRepoLua(item) then candidates[#candidates + 1] = item end
    end
    table.sort(candidates, function(a, b)
        local al = string.lower(a.name)
        local bl = string.lower(b.name)
        if al == "main.lua" then return true end
        if bl == "main.lua" then return false end
        return al < bl
    end)
    return candidates[1]
end

local function repoRawUrl(item, fallbackPath)
    local candidate = type(item) == "table" and item.download_url or nil
    local trustedPrefix = "https://raw.githubusercontent.com/dantess2/AXAHUB/main/"
    if type(candidate) == "string" and candidate:sub(1, #trustedPrefix) == trustedPrefix
        and not candidate:find("%c") and not candidate:find("..", 1, true) then
        return candidate
    end
    return trustedPrefix .. encodeRepoPath(fallbackPath or "")
end

local function downloadRepoText(item, fallbackPath, limit)
    if not item then return nil, "File not found" end
    local size = tonumber(item.size)
    if size and size > (limit or 280000) then return nil, "File is larger than the allowed download limit" end
    local requestOk, body, requestError = pcall(Wallpaper.performHttp, repoRawUrl(item, fallbackPath), "GET", {
        ["Accept"] = "application/vnd.github.raw",
        ["User-Agent"] = "AXAHUB-Addon-Browser/1.0"
    })
    if not requestOk then return nil, tostring(body) end
    if type(body) ~= "string" then return nil, requestError or "Download failed" end
    if body == "" then return nil, "Downloaded file is empty" end
    if #body > (limit or 280000) then return nil, "File is larger than the allowed download limit" end
    return body
end

local function formatRepoSize(bytes)
    bytes = tonumber(bytes) or 0
    if bytes < 1024 then return tostring(bytes) .. " B" end
    if bytes < 1024 * 1024 then return string.format("%.1f KB", bytes / 1024) end
    return string.format("%.2f MB", bytes / (1024 * 1024))
end

local function chooseReadmeLanguage(markdown)
    markdown = tostring(markdown or "")
    local sections = {ru = {}, en = {}}
    local allLines = {}
    local mode = nil
    local hasMarkers = false

    local function detectLanguageMarker(rawLine)
        local line = tostring(rawLine or ""):gsub("\r$", "")
        local trimmed = line:gsub("^%s+", ""):gsub("%s+$", "")
        local lower = string.lower(trimmed)
        local heading = lower:gsub("^#+%s*", ""):gsub("%s*#+$", "")
        local markerToken = lower:match("^!!%s*(.-)%s*$")
        local ruTokens = {
            russian = true, ru = true, russianlanguage = true,
            ["русский"] = true, ["рус"] = true, ["россия"] = true, ["руссия"] = true,
            ["российский"] = true
        }
        local enTokens = {
            english = true, en = true, englishlanguage = true,
            ["английский"] = true, ["англ"] = true, ["анг"] = true
        }
        if (markerToken and ruTokens[markerToken])
            or heading == "russian" or heading == "ru" or heading == "русский"
            or heading == "русский язык" or heading == "рус" or heading == "россия"
            or heading == "руссия" or heading == "российский" then
            return "ru"
        end
        if (markerToken and enTokens[markerToken])
            or heading == "english" or heading == "en" or heading == "английский"
            or heading == "английский язык" or heading == "англ" or heading == "анг" then
            return "en"
        end
        return nil
    end

    for rawLine in (markdown .. "\n"):gmatch("(.-)\n") do
        local line = rawLine:gsub("\r$", "")
        local markerLanguage = detectLanguageMarker(line)
        if markerLanguage then
            mode = markerLanguage
            hasMarkers = true
        else
            table.insert(allLines, line)
            if mode then table.insert(sections[mode], line) end
        end
    end

    local selected
    if hasMarkers then
        selected = CurrentLanguage == "ru" and sections.ru or sections.en
        if #selected == 0 then
            selected = CurrentLanguage == "ru" and sections.en or sections.ru
        end
    else
        selected = allLines
    end

    local output = {}
    for _, line in ipairs(selected) do
        line = line:gsub("^%s*#+%s*", "")
        line = line:gsub("^%s*[-*+]%s+", "• ")
        line = line:gsub("%*%*(.-)%*%*", "%1"):gsub("%*(.-)%*", "%1")
        line = line:gsub("`([^`]+)`", "%1")
        line = line:gsub("%[([^%]]+)%]%([^%)]+%)", "%1")
        output[#output + 1] = line
    end
    local result = table.concat(output, "\n"):gsub("^%s+", ""):gsub("%s+$", "")
    if result == "" then result = translateText("No description has been added yet.") end
    if #result > 18000 then result = result:sub(1, 18000) .. "\n…" end
    return result
end

local function getRepoImageFile(items)
    if type(items) ~= "table" then return nil end
    local preferred = findRepoFile(items, "i.png") or findRepoFile(items, "i.jpg")
        or findRepoFile(items, "i.jpeg") or findRepoFile(items, "i.webp")
    if preferred then return preferred end
    for _, entry in ipairs(items) do
        if type(entry) == "table" and entry.type == "file" and type(entry.name) == "string"
            and Wallpaper.isSupportedImagePath(entry.name) then
            return entry
        end
    end
    return nil
end

local function readRepoImageDimensions(bytes)
    if type(bytes) ~= "string" or #bytes < 24 then return nil, nil end
    local function be32(position)
        local a, b, c, d = bytes:byte(position, position + 3)
        if not d then return nil end
        return ((a * 256 + b) * 256 + c) * 256 + d
    end
    local function le24(position)
        local a, b, c = bytes:byte(position, position + 2)
        if not c then return nil end
        return a + b * 256 + c * 65536
    end

    if bytes:sub(1, 8) == "\137PNG\r\n\26\n" then
        local width, height = be32(17), be32(21)
        if width and height and width > 0 and height > 0 and width <= 12000 and height <= 12000 then
            return width, height
        end
    elseif bytes:sub(1, 2) == "\255\216" then
        local position = 3
        while position + 8 <= #bytes do
            if bytes:byte(position) ~= 0xFF then
                position = position + 1
            else
                while bytes:byte(position) == 0xFF do position = position + 1 end
                local marker = bytes:byte(position)
                position = position + 1
                if not marker then break end
                if marker == 0xD8 or marker == 0xD9 or marker == 0x01 or (marker >= 0xD0 and marker <= 0xD7) then
                    -- Standalone JPEG marker.
                else
                    local lengthHi, lengthLo = bytes:byte(position, position + 1)
                    if not lengthLo then break end
                    local segmentLength = lengthHi * 256 + lengthLo
                    if segmentLength < 2 or position + segmentLength - 1 > #bytes then break end
                    local isFrame = marker == 0xC0 or marker == 0xC1 or marker == 0xC2 or marker == 0xC3
                        or marker == 0xC5 or marker == 0xC6 or marker == 0xC7 or marker == 0xC9
                        or marker == 0xCA or marker == 0xCB or marker == 0xCD or marker == 0xCE or marker == 0xCF
                    if isFrame then
                        local heightHi, heightLo, widthHi, widthLo = bytes:byte(position + 3, position + 6)
                        if widthLo and heightLo then
                            local width = widthHi * 256 + widthLo
                            local height = heightHi * 256 + heightLo
                            if width > 0 and height > 0 and width <= 12000 and height <= 12000 then
                                return width, height
                            end
                        end
                        break
                    end
                    position = position + segmentLength
                end
            end
        end
    elseif bytes:sub(1, 4) == "RIFF" and bytes:sub(9, 12) == "WEBP" then
        local chunk = bytes:sub(13, 16)
        if chunk == "VP8X" and #bytes >= 30 then
            local width = 1 + (le24(25) or 0)
            local height = 1 + (le24(28) or 0)
            if width > 0 and height > 0 then return width, height end
        elseif chunk == "VP8L" and #bytes >= 25 and bytes:byte(21) == 0x2F then
            local b1, b2, b3, b4 = bytes:byte(22, 25)
            local width = 1 + b1 + (b2 % 64) * 256
            local height = 1 + math.floor(b2 / 64) + b3 * 4 + (b4 % 16) * 1024
            if width > 0 and height > 0 then return width, height end
        end
    end
    return nil, nil
end

local function loadRepoImageAsset(mod, imageFile)
    if type(mod) ~= "table" or type(mod.Path) ~= "string" or not imageFile then
        return nil, "Image file not found"
    end
    local cacheKey = mod.Path
    local cached = AddonUI.RepoImageCache[cacheKey]
    if cached then return cached end
    local previousError = AddonUI.RepoImageErrors[cacheKey]
    if previousError and os.clock() - previousError.At < 12 then
        return nil, previousError.Message
    end
    if AddonUI.RepoImagePending[cacheKey] then
        local deadline = os.clock() + 45
        while AddonUI.RepoImagePending[cacheKey] and os.clock() < deadline do
            task.wait(0.08)
        end
        if AddonUI.RepoImageCache[cacheKey] then return AddonUI.RepoImageCache[cacheKey] end
        local waitedError = AddonUI.RepoImageErrors[cacheKey]
        return nil, waitedError and waitedError.Message or "Image loading timed out"
    end

    AddonUI.RepoImagePending[cacheKey] = true
    local declaredSize = tonumber(imageFile.size)
    local result, failure
    if declaredSize and (declaredSize <= 0 or declaredSize > 4 * 1024 * 1024) then
        failure = "Image exceeds the 4 MB thumbnail limit"
    else
        local imageUrl = repoRawUrl(imageFile, mod.Path .. "/" .. tostring(imageFile.name or "i.png"))
        local ok, assetUri, bytes = pcall(Wallpaper.getAsset, imageUrl, false)
        if ok and type(assetUri) == "string" and assetUri ~= "" then
            local width, height = readRepoImageDimensions(bytes)
            result = {Asset = assetUri, Width = width, Height = height}
            AddonUI.RepoImageCache[cacheKey] = result
        else
            failure = tostring(ok and (bytes or "Image could not be loaded") or assetUri)
        end
    end
    AddonUI.RepoImagePending[cacheKey] = nil
    if not result then
        AddonUI.RepoImageErrors[cacheKey] = {At = os.clock(), Message = failure or "Image could not be loaded"}
        return nil, AddonUI.RepoImageErrors[cacheKey].Message
    end
    AddonUI.RepoImageErrors[cacheKey] = nil
    return result
end

local function fitRepoImageRightAligned(imageHolder, imageLabel, imageData)
    if not imageHolder or not imageHolder.Parent or not imageLabel or not imageLabel.Parent then return end
    local width = tonumber(imageData and imageData.Width)
    local height = tonumber(imageData and imageData.Height)
    if not width or not height or width <= 0 or height <= 0 then
        imageLabel.Size = UDim2.fromScale(1, 1)
        imageLabel.Position = UDim2.fromScale(0, 0)
        imageLabel.ScaleType = Enum.ScaleType.Fit
        return
    end

    local ratio = width / height
    local function resize()
        if not imageHolder.Parent or not imageLabel.Parent then return end
        local uiScale = MainScale and math.max(MainScale.Scale, 0.01) or 1
        local boxWidth = imageHolder.AbsoluteSize.X / uiScale
        local boxHeight = imageHolder.AbsoluteSize.Y / uiScale
        if boxWidth <= 0 or boxHeight <= 0 then return end
        local boxRatio = boxWidth / boxHeight
        local displayWidth, displayHeight, x, y
        if ratio >= boxRatio then
            -- Wide images are fitted to height and anchored to the right edge.
            -- Any horizontal overflow is clipped from the left, preserving the right side.
            displayHeight = boxHeight
            displayWidth = boxHeight * ratio
            x = boxWidth - displayWidth
            y = 0
        else
            -- Portrait images fill the width; only their top/bottom overflow is clipped.
            displayWidth = boxWidth
            displayHeight = boxWidth / ratio
            x = 0
            y = (boxHeight - displayHeight) * 0.5
        end
        imageLabel.Size = UDim2.fromOffset(displayWidth, displayHeight)
        imageLabel.Position = UDim2.fromOffset(x, y)
        imageLabel.ScaleType = Enum.ScaleType.Fit
    end
    resize()
    local connection = imageHolder:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
    table.insert(AddonUI.RepoGridConnections, connection)
    trackConnection(connection)
end

local function setRepoStatus(value)
    AddonUI.BrowserStatus.Text = translateText(tostring(value or ""))
end

local function setRepoView(state)
    AddonUI.RepoState = state
    AddonUI.GamesScroll.Visible = state == "games"
    AddonUI.GridScroll.Visible = state == "mods"
    AddonUI.DetailScroll.Visible = state == "detail"
    AddonUI.BrowserBack.Visible = true
    if state == "games" then
        AddonUI.BrowserTitle.Text = translateText("ADDON LIBRARY")
    elseif state == "mods" and AddonUI.SelectedGame then
        AddonUI.BrowserTitle.Text = AddonUI.SelectedGame.Name
    elseif state == "detail" and AddonUI.SelectedRepoMod then
        AddonUI.BrowserTitle.Text = AddonUI.SelectedRepoMod.Name
    end
end

local function setAddonMainView(visible)
    AddonUI.BrowserRoot.Visible = not visible
    AddonUI.Header.Visible = visible
    AddonUI.RepositoryButton.Visible = visible
    AddonUI.NameRow.Visible = visible
    AddonUI.EditorToggleButton.Visible = visible
    AddonUI.StatusStripe.Visible = visible and AddonUI.StatusStripe.Visible
    AddonUI.Editor.Visible = visible and AddonUI.EditorExpanded
    AddonUI.Toolbar.Visible = visible and AddonUI.EditorExpanded
    AddonUI.List.Visible = visible
    if visible then AddonsPage.ScrollingEnabled = true else AddonsPage.ScrollingEnabled = false end
end

local function addRepoEmptyLabel(parent, message)
    local label = create("TextLabel", parent, {
        Size = UDim2.new(1, -12, 0, 54),
        BackgroundTransparency = 1,
        Text = translateText(message),
        TextColor3 = THEME.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center
    })
    return label
end

local function buildRepoGameList()
    clearRepoContainer(AddonUI.GamesScroll, true)
    setRepoStatus(CurrentLanguage == "ru" and "Загрузка списка игр…" or "Loading games…")
    local rootItems, err = requestRepoContents(AddonUI.RepoPathRoot)
    if not rootItems then
        setRepoStatus(translateText("Could not load the repository catalog") .. ": " .. tostring(err or "HTTP error"))
        addRepoEmptyLabel(AddonUI.GamesScroll, "Could not load the repository catalog")
        return
    end
    local dirs = {}
    for _, item in ipairs(rootItems) do
        if type(item) == "table" and item.type == "dir" and isSafeRepoName(item.name) then
            dirs[#dirs + 1] = item
        end
    end
    table.sort(dirs, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
    while #dirs > 80 do table.remove(dirs) end
    AddonUI.RepoGames = {}
    if #dirs == 0 then
        setRepoStatus(translateText("No games were found in the addon repository."))
        addRepoEmptyLabel(AddonUI.GamesScroll, "No games were found in the addon repository.")
        return
    end
    setRepoStatus(CurrentLanguage == "ru" and (tostring(#dirs) .. " игр") or (tostring(#dirs) .. " games"))
    for index, folder in ipairs(dirs) do
        local record = {Name = folder.name, Path = AddonUI.RepoPathRoot .. "/" .. folder.name, Count = 0}
        AddonUI.RepoGames[#AddonUI.RepoGames + 1] = record
        local row = create("TextButton", AddonUI.GamesScroll, {
            Size = UDim2.new(1, -8, 0, 40),
            BackgroundColor3 = THEME.SurfaceAlt,
            Text = folder.name .. "  ·  …",
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamSemibold,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = index
        })
        addCorner(row, 8)
        local stroke = addStroke(row, THEME.Border, 0.48, 1)
        addPadding(row, 12, 8, 0, 0)
        row.MouseEnter:Connect(function() animate(stroke, 0.14, {Transparency = 0.05, Color = THEME.Accent}) end)
        row.MouseLeave:Connect(function() animate(stroke, 0.16, {Transparency = 0.48, Color = THEME.Border}) end)
        row.MouseButton1Click:Connect(function()
            AddonUI.SelectedGame = record
            buildRepoModGrid(record)
        end)
        task.spawn(function()
            local items = requestRepoContents(record.Path)
            if not items or not row.Parent then return end
            local count = 0
            local directLua = getRepoScript(items)
            for _, entry in ipairs(items) do
                if type(entry) == "table" and entry.type == "dir" then count = count + 1 end
            end
            if count == 0 and directLua then count = 1 end
            record.Count = count
            row.Text = folder.name .. "  ·  " .. (CurrentLanguage == "ru" and formatRussianModCount(count) or (tostring(count) .. (count == 1 and " mod" or " mods")))
        end)
    end
    updateRepoScroll(AddonUI.GamesScroll, AddonUI.GamesLayout)
end

buildRepoModGrid = function(gameRecord)
    for _, connection in ipairs(AddonUI.RepoGridConnections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(AddonUI.RepoGridConnections)
    clearRepoContainer(AddonUI.GridScroll, true)
    setRepoView("mods")
    setRepoStatus(CurrentLanguage == "ru" and "Загрузка модов…" or "Loading addons…")
    local items, err = requestRepoContents(gameRecord.Path)
    if not items then
        setRepoStatus(translateText("Could not load the repository catalog") .. ": " .. tostring(err or "HTTP error"))
        addRepoEmptyLabel(AddonUI.GridScroll, "Could not load the repository catalog")
        return
    end
    local folders, mods = {}, {}
    for _, item in ipairs(items) do
        if type(item) == "table" and item.type == "dir" and isSafeRepoName(item.name) then
            folders[#folders + 1] = item
        end
    end
    table.sort(folders, function(a, b) return string.lower(a.name) < string.lower(b.name) end)
    while #folders > 0 and #folders > 100 do table.remove(folders) end
    if #folders > 0 then
        for _, folder in ipairs(folders) do
            mods[#mods + 1] = {Name = folder.name, Path = gameRecord.Path .. "/" .. folder.name}
        end
        if getRepoScript(items) then
            mods[#mods + 1] = {Name = gameRecord.Name, Path = gameRecord.Path, Direct = true}
        end
    elseif getRepoScript(items) then
        mods[1] = {Name = gameRecord.Name, Path = gameRecord.Path, Direct = true}
    end
    AddonUI.RepoMods = mods
    if #mods == 0 then
        setRepoStatus(translateText("No addons were found in this game."))
        addRepoEmptyLabel(AddonUI.GridScroll, "No addons were found in this game.")
        return
    end
    setRepoStatus(CurrentLanguage == "ru" and (formatRussianModCount(#mods) .. " · 4 в ряд") or (tostring(#mods) .. (#mods == 1 and " addon · 4 per row" or " addons · 4 per row")))
    for index, mod in ipairs(mods) do
        local card = create("TextButton", AddonUI.GridScroll, {
            BackgroundColor3 = THEME.SurfaceAlt,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = index
        })
        addCorner(card, 10)
        local stroke = addStroke(card, THEME.Border, 0.35, 1)
        local imageHolder = create("Frame", card, {
            Size = UDim2.new(1, -10, 0, 94),
            Position = UDim2.fromOffset(5, 5),
            BackgroundColor3 = Color3.fromRGB(85, 89, 100),
            BorderSizePixel = 0,
            ClipsDescendants = true
        })
        addCorner(imageHolder, 7)
        local placeholder = create("TextLabel", imageHolder, {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = translateText("LOADING…"),
            TextColor3 = Color3.fromRGB(225, 227, 233),
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center
        })
        local imageLabel = create("ImageLabel", imageHolder, {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = "",
            ScaleType = Enum.ScaleType.Fit,
            Visible = false
        })
        addCorner(imageLabel, 7)
        create("TextLabel", card, {
            Size = UDim2.new(1, -16, 0, 38),
            Position = UDim2.new(0, 8, 1, -40),
            BackgroundTransparency = 1,
            Text = mod.Name,
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamSemibold,
            TextSize = 12,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center
        })
        card.MouseEnter:Connect(function() animate(stroke, 0.14, {Color = THEME.Accent, Transparency = 0.02, Thickness = 1.5}) end)
        card.MouseLeave:Connect(function() animate(stroke, 0.16, {Color = THEME.Border, Transparency = 0.35, Thickness = 1}) end)
        card.MouseButton1Click:Connect(function() showRepoModDetail(mod) end)
        task.spawn(function()
            local folderItems = mod.Items or requestRepoContents(mod.Path)
            if not folderItems then
                if placeholder.Parent then placeholder.Text = translateText("NO IMAGE") end
                return
            end
            mod.Items = folderItems
            mod.ScriptFile = mod.ScriptFile or getRepoScript(folderItems)
            mod.ReadmeFile = mod.ReadmeFile or findRepoFile(folderItems, "README.md")
            local imageFile = mod.ImageFile or getRepoImageFile(folderItems)
            mod.ImageFile = imageFile
            if imageFile then
                local imageData = loadRepoImageAsset(mod, imageFile)
                if imageData and imageLabel.Parent and card.Parent then
                    imageLabel.Image = imageData.Asset
                    task.wait()
                    fitRepoImageRightAligned(imageHolder, imageLabel, imageData)
                    imageLabel.Visible = true
                    placeholder.Visible = false
                elseif placeholder.Parent then
                    placeholder.Text = translateText("NO IMAGE")
                end
            else
                placeholder.Text = translateText("NO IMAGE")
            end
        end)
    end
    local function resizeRepoGrid()
        if not AddonUI.GridScroll.Parent then return end
        local width = AddonUI.GridScroll.AbsoluteSize.X
        local usableWidth = math.max(0, width - 12 - 16 - 24)
        local cellWidth = math.max(64, math.floor(usableWidth / 4))
        AddonUI.ModGridLayout.CellSize = UDim2.fromOffset(cellWidth, 144)
        AddonUI.ModGridLayout.CellPadding = UDim2.fromOffset(8, 10)
        AddonUI.ModGridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
        updateRepoScroll(AddonUI.GridScroll, AddonUI.ModGridLayout)
    end
    resizeRepoGrid()
    AddonUI.ResizeRepoGrid = resizeRepoGrid
    if not AddonUI.GridResizeConnection then
        AddonUI.GridResizeConnection = AddonUI.GridScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeRepoGrid)
        trackConnection(AddonUI.GridResizeConnection)
    end
    updateRepoScroll(AddonUI.GridScroll, AddonUI.ModGridLayout)
end

local function preloadRepoLibrary()
    if AddonUI.RepoPreloadStarted or IsDestroyed then return end
    AddonUI.RepoPreloadStarted = true
    task.spawn(function()
        local rootItems = requestRepoContents(AddonUI.RepoPathRoot)
        if not rootItems then
            AddonUI.RepoPreloadStarted = false
            return
        end
        local games = {}
        for _, item in ipairs(rootItems) do
            if type(item) == "table" and item.type == "dir" and isSafeRepoName(item.name) then
                games[#games + 1] = {Name = item.name, Path = AddonUI.RepoPathRoot .. "/" .. item.name}
            end
        end
        table.sort(games, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)

        local imageJobs = {}
        for _, gameRecord in ipairs(games) do
            if IsDestroyed then return end
            local gameItems = requestRepoContents(gameRecord.Path)
            if gameItems then
                local nested = {}
                for _, entry in ipairs(gameItems) do
                    if type(entry) == "table" and entry.type == "dir" and isSafeRepoName(entry.name) then
                        nested[#nested + 1] = {Name = entry.name, Path = gameRecord.Path .. "/" .. entry.name}
                    end
                end
                if #nested > 0 then
                    for _, modRecord in ipairs(nested) do
                        imageJobs[#imageJobs + 1] = modRecord
                    end
                elseif getRepoScript(gameItems) then
                    imageJobs[#imageJobs + 1] = {Name = gameRecord.Name, Path = gameRecord.Path, Items = gameItems}
                end
            end
        end

        local nextJob = 1
        local workerCount = math.min(3, #imageJobs)
        for worker = 1, workerCount do
            task.spawn(function()
                while not IsDestroyed do
                    local index = nextJob
                    nextJob = nextJob + 1
                    local modRecord = imageJobs[index]
                    if not modRecord then break end
                    local folderItems = modRecord.Items or requestRepoContents(modRecord.Path)
                    if folderItems then
                        modRecord.Items = folderItems
                        modRecord.ScriptFile = getRepoScript(folderItems)
                        modRecord.ReadmeFile = findRepoFile(folderItems, "README.md")
                        modRecord.ImageFile = getRepoImageFile(folderItems)
                        if modRecord.ImageFile then
                            loadRepoImageAsset(modRecord, modRecord.ImageFile)
                        end
                    end
                    task.wait(0.05)
                end
            end)
        end
    end)
end
AddonUI.PreloadRepoLibrary = preloadRepoLibrary

showRepoModDetail = function(mod)
    AddonUI.DetailRequestToken = (AddonUI.DetailRequestToken or 0) + 1
    local detailToken = AddonUI.DetailRequestToken
    AddonUI.SelectedRepoMod = mod
    clearRepoContainer(AddonUI.DetailContent, false)
    setRepoView("detail")
    setRepoStatus(CurrentLanguage == "ru" and "Загрузка описания…" or "Loading description…")
    local title = create("TextLabel", AddonUI.DetailContent, {
        Size = UDim2.new(1, -8, 0, 42),
        BackgroundTransparency = 1,
        Text = mod.Name,
        TextColor3 = THEME.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 22,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true
    })
    local meta = create("TextLabel", AddonUI.DetailContent, {
        Size = UDim2.new(1, -8, 0, 20),
        Position = UDim2.fromOffset(0, 44),
        BackgroundTransparency = 1,
        Text = "…",
        TextColor3 = THEME.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    meta.TextSize = 11
    local description = create("TextLabel", AddonUI.DetailContent, {
        Size = UDim2.new(1, -8, 0, 230),
        Position = UDim2.fromOffset(0, 70),
        BackgroundColor3 = THEME.SurfaceAlt,
        BackgroundTransparency = 0.15,
        Text = translateText("LOADING…"),
        TextColor3 = THEME.Text,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        AutomaticSize = Enum.AutomaticSize.Y
    })
    addCorner(description, 9)
    addPadding(description, 12, 12, 10, 10)
    local action = create("TextButton", AddonUI.DetailContent, {
        Size = UDim2.new(1, -8, 0, 40),
        Position = UDim2.fromOffset(0, 310),
        BackgroundColor3 = THEME.Accent,
        Text = "DOWNLOAD",
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false
    })
    addCorner(action, 8)
    local repoCode = nil
    local safeName = mod.Name:gsub("[^%w _%-]", "_"):sub(1, 48):gsub("^%s+", ""):gsub("%s+$", "")
    if safeName == "" then safeName = "RepositoryAddon" end
    action.Active = false
    action.Text = "LOADING…"
    local function findInstalledAddon()
        for installedName, installedCode in pairs(SavedAddons) do
            if repoCode and installedCode == repoCode then
                return installedName, true
            end
        end
        return safeName, SavedAddons[safeName] ~= nil
    end
    local function refreshInstallButton()
        local installedName, exists = findInstalledAddon()
        local identical = exists and SavedAddons[installedName] == repoCode
        if identical then
            action.Text = "DELETE"
            action.BackgroundColor3 = THEME.Danger
        elseif exists then
            action.Text = "UPDATE MOD"
            action.BackgroundColor3 = THEME.Warning
        else
            action.Text = "DOWNLOAD"
            action.BackgroundColor3 = THEME.Accent
        end
    end
    local installActionBusy = false
    action.MouseButton1Click:Connect(function()
        if installActionBusy or not repoCode then return end
        installActionBusy = true
        action.Active = false
        local ok, actionError = pcall(function()
            local installedName, exists = findInstalledAddon()
            if exists and SavedAddons[installedName] == repoCode then
                destroyAddon(installedName)
                SavedAddons[installedName] = nil
                SavedAddonTargets[installedName] = nil
                SavedAddonAutoStart[installedName] = nil
                for orderIndex = #SavedAddonOrder, 1, -1 do
                    if SavedAddonOrder[orderIndex] == installedName then table.remove(SavedAddonOrder, orderIndex) end
                end
                _G.PremActiveAddons = SavedAddons
                saveData()
                AddonUI.RefreshList()
                notify("Installed addon removed", "success")
                return
            end
            if exists then destroyAddon(installedName) end
            SavedAddons[safeName] = repoCode
            SavedAddonTargets[safeName] = "__panel"
            SavedAddonAutoStart[safeName] = false
            if not table.find(SavedAddonOrder, safeName) then table.insert(SavedAddonOrder, safeName) end
            _G.PremActiveAddons = SavedAddons
            saveData()
            AddonUI.RefreshList()
            notify("Addon installed locally. Use Run in the addon manager when ready.", "success")
        end)
        installActionBusy = false
        if action.Parent then
            action.Active = true
            refreshInstallButton()
        end
        if not ok then
            notify((CurrentLanguage == "ru" and "Не удалось изменить установленный мод: " or "Could not update installed addon: ") .. tostring(actionError), "error")
        end
    end)
    task.spawn(function()
        local folderItems = mod.Items or requestRepoContents(mod.Path)
        if not folderItems then
            description.Text = translateText("The addon file could not be downloaded")
            setRepoStatus(translateText("Could not load the repository catalog"))
            return
        end
        mod.Items = folderItems
        local scriptFile = mod.ScriptFile or getRepoScript(folderItems)
        if not scriptFile then
            description.Text = translateText("The addon file could not be downloaded")
            setRepoStatus(translateText("The addon file could not be downloaded"))
            return
        end
        local scriptPath = mod.Path .. "/" .. scriptFile.name
        local code, codeError = downloadRepoText(scriptFile, scriptPath, 280000)
        if not code then
            description.Text = tostring(codeError or translateText("The addon file could not be downloaded"))
            setRepoStatus(translateText("The addon file could not be downloaded"))
            return
        end
        repoCode = code
        action.Active = true
        if AddonUI.DetailRequestToken ~= detailToken or not description.Parent then return end
        local readmeFile = mod.ReadmeFile or findRepoFile(folderItems, "README.md")
        local readme = nil
        if readmeFile then
            readme = downloadRepoText(readmeFile, mod.Path .. "/" .. readmeFile.name, 60000)
        end
        if AddonUI.DetailRequestToken ~= detailToken or not description.Parent then return end
        description.Text = chooseReadmeLanguage(readme or "")
        local lineCount = select(2, code:gsub("\n", ""))
        if code ~= "" and code:sub(-1) ~= "\n" then lineCount = lineCount + 1 end
        meta.Text = formatRepoSize(#code) .. "  ·  " .. tostring(lineCount) .. (CurrentLanguage == "ru" and " строк" or " lines")
        refreshInstallButton()
        setRepoStatus(CurrentLanguage == "ru" and "Мод готов к установке" or "Addon is ready to install")
        task.defer(function()
            if not description.Parent or not action.Parent then return end
            local descriptionHeight = math.max(150, description.TextBounds.Y + 22)
            description.Size = UDim2.new(1, -8, 0, descriptionHeight)
            action.Position = UDim2.fromOffset(0, 82 + descriptionHeight)
            AddonUI.DetailContent.Size = UDim2.new(1, -8, 0, 136 + descriptionHeight)
            AddonUI.DetailScroll.CanvasSize = UDim2.new(0, 0, 0, AddonUI.DetailContent.Size.Y.Offset + 12)
        end)
    end)
end

AddonUI.RepositoryButton.MouseButton1Click:Connect(function()
    setAddonMainView(false)
    setRepoView("games")
    clearRepoContainer(AddonUI.GamesScroll, true)
    buildRepoGameList()
end)
AddonUI.BrowserBack.MouseButton1Click:Connect(function()
    if AddonUI.RepoState == "detail" then
        setRepoView("mods")
    elseif AddonUI.RepoState == "mods" then
        setRepoView("games")
    else
        setAddonMainView(true)
    end
end)
trackConnection(AddonUI.ModGridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    updateRepoScroll(AddonUI.GridScroll, AddonUI.ModGridLayout)
end))
end
initAddonBrowser()
trackConnection(AddonsPage:GetPropertyChangedSignal("Visible"):Connect(function()
    if AddonsPage.Visible and AddonUI.PreloadRepoLibrary then AddonUI.PreloadRepoLibrary() end
end))
task.defer(function()
    if AddonsPage.Visible and AddonUI.PreloadRepoLibrary then AddonUI.PreloadRepoLibrary() end
end)

trackConnection(AddonUI.SaveButton.MouseButton1Click:Connect(function()
    local name = AddonUI.NameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    local code = AddonUI.GetCodeText()
    if #code > 280000 then
        notify("Addon source exceeds the 280 KB save limit", "warning")
        return
    end
    if name == "" or code:gsub("%s", "") == "" then
        notify("Enter a name and Lua code", "warning")
        return
    end
    if #name > 48 or not string.match(name, "^[%w _%-]+$") then
        notify("Invalid addon name", "warning")
        return
    end
    local previousName = EditingAddonName
    if previousName then
        destroyAddon(previousName)
        if previousName ~= name then
            SavedAddons[previousName] = nil
            SavedAddonTargets[previousName] = nil
            local oldActionId = "addon-toggle:" .. previousName
            RuntimeActions.ActionBindings[oldActionId] = nil
            Config.ActionKeybinds[oldActionId] = nil
            for orderIndex = #SavedAddonOrder, 1, -1 do
                if SavedAddonOrder[orderIndex] == previousName then
                    table.remove(SavedAddonOrder, orderIndex)
                end
            end
        end
    end
    SavedAddons[name] = code
    SavedAddonTargets[name] = AddonUI.Target
    if not table.find(SavedAddonOrder, name) then
        table.insert(SavedAddonOrder, name)
    end
    EditingAddonName = name
    AddonUI.BackButton.Visible = true
    AddonUI.BackButton.BackgroundTransparency = 1
    animate(AddonUI.BackButton, 0.18, {BackgroundTransparency = 0}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    animate(AddonUI.NameBox, 0.22, {
        Size = UDim2.new(1, -46, 0, 38),
        Position = UDim2.fromOffset(46, 0)
    }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    _G.PremActiveAddons = SavedAddons
    saveData()
    AddonUI.RefreshList()
    if RuntimeActions.RefreshActionBindingUI then task.defer(RuntimeActions.RefreshActionBindingUI) end
    AddonUI.NameBox.Text = name
    AddonUI.SaveButton.Text = "UPDATE"
    refreshAddonTargetLabel()
    notify("Addon saved", "success")
end))

AddonUI.RefreshList()
for addonName, autoStart in pairs(SavedAddonAutoStart) do
    if autoStart == true and SavedAddons[addonName] then
        task.defer(function()
            if not IsDestroyed and SavedAddonAutoStart[addonName] == true and SavedAddons[addonName] then
                enableAddon(addonName)
                AddonUI.RefreshList()
            end
        end)
    end
end

_G.PremiumAPI = {
    Version = "6.8",
    CreateTab = function(_, tabName, glyph, description)
        if Tabs[tabName] then
            return Tabs[tabName].Page
        end
        return createTab(tabName, glyph or "ADD", description or "Custom extension page", "PremiumAPI", tabName)
    end,
    UseTab = function(_, tabName)
        return Tabs[tabName] and Tabs[tabName].Page or nil
    end,
    CreateButton = function(_, targetTabName, text, callback)
        local target = Tabs[targetTabName] and Tabs[targetTabName].Page or MainPage
        return createButton(target, text, callback, {Height = 46, TextSize = 14})
    end,
    Notify = function(_, message, kind)
        notify(message, kind)
    end
}

RuntimeActions.DestroyAllAddons = function()
    local names = {}
    for name in pairs(ActiveAddonObjects) do
        table.insert(names, name)
    end
    for _, name in ipairs(names) do
        destroyAddon(name)
    end
end
end

do
SearchOverlay = create("Frame", ScreenGui, {
    Name = "QuickSearchOverlay",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(4, 5, 9),
    BackgroundTransparency = 1,
    Active = false,
    Visible = false,
    ZIndex = 40
})
local SearchPanel = create("Frame", SearchOverlay, {
    Size = UDim2.fromOffset(500, 390),
    Position = UDim2.new(0.5, -250, 0.5, -195),
    BackgroundColor3 = THEME.Surface,
    BorderSizePixel = 0,
    Active = true,
    ZIndex = 41
})
addCorner(SearchPanel, 6)
addStroke(SearchPanel, THEME.Accent, 0.22, 1.2)
create("TextLabel", SearchPanel, {
    Size = UDim2.new(1, -52, 0, 32),
    Position = UDim2.new(0, 18, 0, 12),
    BackgroundTransparency = 1,
    Text = "SEARCH",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 42
})
local SearchCloseButton = create("TextButton", SearchPanel, {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -40, 0, 12),
    BackgroundColor3 = Color3.fromRGB(65, 34, 43),
    Text = "X",
    TextColor3 = THEME.Danger,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    AutoButtonColor = false,
    ZIndex = 42
})
addCorner(SearchCloseButton, 6)
local SearchInput = create("TextBox", SearchPanel, {
    Size = UDim2.new(1, -36, 0, 40),
    Position = UDim2.new(0, 18, 0, 54),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "",
    PlaceholderText = "Search…",
    PlaceholderColor3 = THEME.Muted,
    TextColor3 = THEME.Text,
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false,
    ZIndex = 42
})
addCorner(SearchInput, 9)
addStroke(SearchInput, THEME.Border, 0.5, 1)
addPadding(SearchInput, 12, 12, 0, 0)
local SearchList = create("ScrollingFrame", SearchPanel, {
    Size = UDim2.new(1, -36, 1, -112),
    Position = UDim2.new(0, 18, 0, 104),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = THEME.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ZIndex = 42
})
local SearchListLayout = create("UIListLayout", SearchList, {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
})
trackConnection(SearchListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    SearchList.CanvasSize = UDim2.new(0, 0, 0, SearchListLayout.AbsoluteContentSize.Y + 8)
end))

local function openSearch()
    SearchOverlay.Visible = true
    SearchPanel.Position = UDim2.new(0.5, -250, 0.5, -184)
    SearchPanel.BackgroundTransparency = 0.12
    SearchInput.Text = ""
    animate(SearchPanel, 0.28, {Position = UDim2.new(0.5, -250, 0.5, -195), BackgroundTransparency = 0}, Enum.EasingStyle.Back)
    SearchInput:CaptureFocus()
end

local function closeSearch()
    SearchInput:ReleaseFocus()
    if Config.AnimationsEnabled then
        local tween = animate(SearchPanel, 0.16, {Position = UDim2.new(0.5, -250, 0.5, -184), BackgroundTransparency = 0.16}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        if tween then
            tween.Completed:Connect(function()
                if SearchOverlay and SearchOverlay.Parent then
                    SearchOverlay.Visible = false
                end
            end)
        else
            SearchOverlay.Visible = false
        end
    else
        SearchOverlay.Visible = false
    end
end

RuntimeActions.OpenSearch = openSearch
RuntimeActions.CloseSearch = closeSearch
RuntimeActions.RegisterAction("core:search", "Quick Search", openSearch)
RuntimeActions.RegisterAction("core:menu-toggle", "Toggle menu", function()
    if type(setMenuVisible) == "function" then
        setMenuVisible(not IsMenuVisible)
    end
end)
RuntimeActions.IsSearchOpen = function()
    return SearchOverlay.Visible
end

local SearchIndex = {
    {Name = "Fly", Description = "Toggle character flight", Tab = "Main", Action = function() FeatureToggles.Fly.Set(not FeatureToggles.Fly.Get(), true) end},
    {Name = "Noclip", Description = "Toggle character collision mode", Tab = "Main", Action = function() FeatureToggles.Noclip.Set(not FeatureToggles.Noclip.Get(), true) end},
    {Name = "ESP", Description = "Toggle player highlight visuals", Tab = "ESP", Action = function() FeatureToggles.ESP.Set(not FeatureToggles.ESP.Get(), true) end},
    {Name = "Tracers", Description = "Toggle screen tracer lines", Tab = "ESP", Action = function() FeatureToggles.Tracers.Set(not FeatureToggles.Tracers.Get(), true) end},
    {Name = "No FX", Description = "Disable particles, lights and post effects", Tab = "Performance", Action = function() FeatureToggles.DisableEffects.Set(not FeatureToggles.DisableEffects.Get(), true) end},
    {Name = "Saved locations", Description = "Manage saved CFrame locations", Tab = "Teleports"},
    {Name = "Player destination", Description = "Select a player destination", Tab = "Teleports"},
    {Name = "Addon manager", Description = "Create and manage extensions", Tab = "Addons"},
    {Name = "Activity log", Description = "Review recent actions and errors", Tab = "Activity"},
    {Name = "Keybind manager", Description = "Assign keyboard shortcuts", Tab = "Settings"},
    {Name = "Appearance settings", Description = "Customize transparency and animations", Tab = "Settings"}
}

local function refreshSearchResults()
    for _, child in ipairs(SearchList:GetChildren()) do
        if not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
    local query = string.lower(SearchInput.Text or "")
    local count = 0
    for _, item in ipairs(SearchIndex) do
        local searchable = string.lower(item.Name .. " " .. translateText(item.Name) .. " " .. item.Description .. " " .. translateText(item.Tab))
        if query == "" or string.find(searchable, query, 1, true) then
            count = count + 1
            local resultButton = create("TextButton", SearchList, {
                Size = UDim2.new(1, -4, 0, 52),
                BackgroundColor3 = THEME.SurfaceAlt,
                Text = "",
                AutoButtonColor = false,
                BorderSizePixel = 0,
                LayoutOrder = count,
                ZIndex = 43
            })
            addCorner(resultButton, 8)
            create("TextLabel", resultButton, {
                Size = UDim2.new(1, -24, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                BackgroundTransparency = 1,
                Text = translateText(item.Name),
                TextColor3 = THEME.Text,
                Font = Enum.Font.GothamMedium,
                TextSize = 16,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 44
            })
            resultButton.MouseButton1Click:Connect(function()
                closeSearch()
                selectTab(item.Tab)
                if item.Action then
                    item.Action()
                end
            end)
        end
    end
    SearchList.CanvasSize = UDim2.new(0, 0, 0, SearchListLayout.AbsoluteContentSize.Y + 8)
    if count == 0 then
        local empty = create("TextLabel", SearchList, {
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundTransparency = 1,
            Text = "No results",
            TextColor3 = THEME.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 15,
            ZIndex = 43
        })
    end
end

trackConnection(SearchCloseButton.MouseButton1Click:Connect(closeSearch))
trackConnection(SearchInput:GetPropertyChangedSignal("Text"):Connect(refreshSearchResults))
refreshSearchResults()
end

makePageHeader(SettingsPage, "Preferences", "Customize the interface and manage workspace navigation")

local function createSettingsDivider(parent)
    local dividerHolder = create("Frame", parent, {
        Size = UDim2.new(1, 0, 0, 12),
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    })
    create("Frame", dividerHolder, {
        Size = UDim2.new(0.92, 0, 0, 2),
        Position = UDim2.new(0.04, 0, 0.5, -1),
        BackgroundColor3 = THEME.Border,
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0
    })
    return dividerHolder
end

createSection(SettingsPage, "WALLPAPER", "Paste an image URL, a Google Images link, or a webpage containing wallpapers, then press Load")
Wallpaper.InputRow = create("Frame", SettingsPage, {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundTransparency = 1,
    BorderSizePixel = 0
})
Wallpaper.UrlInput = create("TextBox", Wallpaper.InputRow, {
    Size = UDim2.new(1, -112, 1, 0),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = THEME.SurfaceAlt,
    BackgroundTransparency = Config.GlassEnabled and 0.12 or 0,
    BorderSizePixel = 0,
    ClearTextOnFocus = false,
    Text = Config.WallpaperUrl,
    PlaceholderText = "Image, Google link, or wallpaper page (HTTPS)",
    PlaceholderColor3 = THEME.Muted,
    TextColor3 = THEME.Text,
    Font = Enum.Font.Gotham,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left
})
addCorner(Wallpaper.UrlInput, 8)
addStroke(Wallpaper.UrlInput, THEME.Border, 0.45, 1)
addPadding(Wallpaper.UrlInput, 10, 8, 0, 0)
Wallpaper.LoadButton = create("TextButton", Wallpaper.InputRow, {
    Size = UDim2.fromOffset(104, 42),
    Position = UDim2.new(1, -104, 0, 0),
    BackgroundColor3 = THEME.Accent,
    Text = "LOAD IMAGE / PAGE",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false,
    BorderSizePixel = 0
})
addCorner(Wallpaper.LoadButton, 8)
addStroke(Wallpaper.LoadButton, THEME.AccentLight, 0.35, 1)

Wallpaper.GalleryRow = create("Frame", SettingsPage, {
    Size = UDim2.new(1, 0, 0, 32),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false
})
Wallpaper.PrevButton = create("TextButton", Wallpaper.GalleryRow, {
    Size = UDim2.fromOffset(34, 30),
    Position = UDim2.fromOffset(0, 1),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "‹",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 23,
    AutoButtonColor = false,
    BorderSizePixel = 0
})
addCorner(Wallpaper.PrevButton, 7)
Wallpaper.NextButton = create("TextButton", Wallpaper.GalleryRow, {
    Size = UDim2.fromOffset(34, 30),
    Position = UDim2.new(1, -34, 0, 1),
    BackgroundColor3 = THEME.SurfaceAlt,
    Text = "›",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 23,
    AutoButtonColor = false,
    BorderSizePixel = 0
})
addCorner(Wallpaper.NextButton, 7)
Wallpaper.GalleryLabel = create("TextLabel", Wallpaper.GalleryRow, {
    Size = UDim2.new(1, -84, 1, 0),
    Position = UDim2.new(0, 42, 0, 0),
    BackgroundTransparency = 1,
    Text = "GALLERY WALLPAPERS",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Center
})

Wallpaper.refreshGalleryControls = function()
    local inputText = Wallpaper.UrlInput and type(Wallpaper.UrlInput.Text) == "string"
        and Wallpaper.UrlInput.Text or ""
    local normalized = Wallpaper.normalizeUrl(inputText)
    local showGallery = #Wallpaper.Library > 0
    Wallpaper.GalleryRow.Visible = showGallery
    if showGallery then
        local imageName = type(normalized) == "string"
            and string.match(normalized, "([^/]+)$") or "IMAGE"
        Wallpaper.GalleryLabel.Text = "AXAHUB BACKGROUND  /  " .. imageName
    end
end
trackConnection(Wallpaper.UrlInput:GetPropertyChangedSignal("Text"):Connect(Wallpaper.refreshGalleryControls))

Wallpaper.SourceRow = create("Frame", SettingsPage, {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundTransparency = 1,
    BorderSizePixel = 0
})
Wallpaper.AxahubButton = create("TextButton", Wallpaper.SourceRow, {
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.fromOffset(0, 0),
    BackgroundColor3 = THEME.Accent,
    Text = "AXAHUB",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false,
    BorderSizePixel = 0
})
addCorner(Wallpaper.AxahubButton, 8)
addStroke(Wallpaper.AxahubButton, THEME.AccentLight, 0.35, 1)
Wallpaper.SourceInfoLabel = create("TextLabel", SettingsPage, {
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "AXAHUB WALLPAPER LIBRARY",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left
})
Wallpaper.Toggle = createToggle(SettingsPage, "SHOW EXTERNAL WALLPAPER", Config.WallpaperEnabled, function(enabled)
    Config.WallpaperEnabled = enabled
    Wallpaper.refreshBackdrop(true)
    saveConfig()
    notify(enabled and "Wallpaper shown" or "Wallpaper hidden", "success")
end, "Show or hide the downloaded wallpaper without deleting its saved link")

Wallpaper.AutoThemeToggle = createToggle(SettingsPage, "AUTO MATCH THEME TO WALLPAPER", Config.WallpaperAutoTheme, function(enabled)
    Config.WallpaperAutoTheme = enabled == true
    if enabled then
        if Wallpaper.Loaded and Wallpaper.LoadedUrl then
            local saved = Config.WallpaperPalettes[Wallpaper.LoadedUrl]
            local accent = saved and Wallpaper.readRgbEntry(saved.Accent) or nil
            local background = saved and Wallpaper.readRgbEntry(saved.Background) or accent
            if accent then
                Wallpaper.applyThemeToExistingUi(accent, false, background)
                Wallpaper.refreshBackdrop(true)
                notify("Saved wallpaper theme restored", "success")
            else
                Wallpaper.applyPalette()
            end
        end
    else
        Wallpaper.ThemeRevision = (Wallpaper.ThemeRevision or 0) + 1
        Wallpaper.applyThemeToExistingUi(nil, true)
        Wallpaper.refreshBackdrop(true)
        notify("Standard violet theme restored", "success")
    end
    saveConfig()
end, "When enabled, restores a palette saved on this device or analyzes a new wallpaper once. First-time analysis sends the image to the palette service.")

Wallpaper.PaletteButton = create("TextButton", SettingsPage, {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = THEME.SurfaceAlt,
    BackgroundTransparency = Config.GlassEnabled and 0.10 or 0,
    Text = "MATCH COLORS TO WALLPAPER",
    TextColor3 = THEME.AccentLight,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    AutoButtonColor = false,
    BorderSizePixel = 0
})
addCorner(Wallpaper.PaletteButton, 8)
addStroke(Wallpaper.PaletteButton, THEME.Accent, 0.35, 1)
Wallpaper.PrivacyNote = create("TextLabel", SettingsPage, {
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundTransparency = 1,
    Text = "Palette analysis uploads this wallpaper to aisenseapi.com; the result link is kept for up to 24 hours.",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center
})

Wallpaper.ResetPalettesButton = create("TextButton", SettingsPage, {
    Size = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = THEME.SurfaceAlt,
    BackgroundTransparency = Config.GlassEnabled and 0.10 or 0,
    Text = "RESET ALL SAVED WALLPAPER THEMES",
    TextColor3 = THEME.Danger,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false,
    BorderSizePixel = 0
})
addCorner(Wallpaper.ResetPalettesButton, 8)
addStroke(Wallpaper.ResetPalettesButton, THEME.Danger, 0.55, 1)

Wallpaper.saveAccent = function(url, accent, backgroundColor)
    Config.WallpaperPalettes = type(Config.WallpaperPalettes) == "table" and Config.WallpaperPalettes or {}
    local entry = {
        Accent = {
            math.floor(accent.R * 255 + 0.5),
            math.floor(accent.G * 255 + 0.5),
            math.floor(accent.B * 255 + 0.5)
        }
    }
    if typeof(backgroundColor) == "Color3" then
        entry.Background = {
            math.floor(backgroundColor.R * 255 + 0.5),
            math.floor(backgroundColor.G * 255 + 0.5),
            math.floor(backgroundColor.B * 255 + 0.5)
        }
    end
    Config.WallpaperPalettes[url] = entry

    local entries = {}
    for savedUrl in pairs(Config.WallpaperPalettes) do table.insert(entries, savedUrl) end
    if #entries > 40 then
        table.sort(entries)
        for index = 1, #entries - 40 do
            if entries[index] ~= url then Config.WallpaperPalettes[entries[index]] = nil end
        end
    end
    Config.Theme = "Wallpaper"
end

Wallpaper.applyThemeToExistingUi = function(accent, resetToBase, backgroundColor)
    Wallpaper.ThemeRevision = (Wallpaper.ThemeRevision or 0) + 1
    local previousTheme = table.clone(THEME)
    if resetToBase then
        for key, value in pairs(Wallpaper.BaseTheme) do THEME[key] = value end
        Wallpaper.PaletteMode = "BASE"
        Wallpaper.SavedAccent = nil
        Wallpaper.SavedBackground = nil
        Config.Theme = "Violet"
    elseif not Wallpaper.applyPaletteToTheme(accent, backgroundColor) then
        return false
    else
        Wallpaper.SavedAccent = accent
        Wallpaper.SavedBackground = typeof(backgroundColor) == "Color3" and backgroundColor or accent
    end
    local newTheme = table.clone(THEME)
    local oldHue = select(1, previousTheme.Accent:ToHSV())
    local baseHue = select(1, Wallpaper.BaseTheme.Accent:ToHSV())
    local newHue = select(1, newTheme.Accent:ToHSV())

    local function recolor(color)
        if typeof(color) ~= "Color3" then return color end

        for _, sourcePalette in ipairs({previousTheme, Wallpaper.BaseTheme}) do
            for key, sourceColor in pairs(sourcePalette) do
                if typeof(sourceColor) == "Color3" then
                    local dr = color.R - sourceColor.R
                    local dg = color.G - sourceColor.G
                    local db = color.B - sourceColor.B
                    if dr * dr + dg * dg + db * db < 0.000064 then
                        return newTheme[key] or color
                    end
                end
            end
        end
        if Wallpaper.PaletteMode == "LIGHT_NEUTRAL" or Wallpaper.PaletteMode == "DARK_NEUTRAL" then
            local light = 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
            local gray = math.clamp(light, 0.08, 0.98)
            if Wallpaper.PaletteMode == "LIGHT_NEUTRAL" then
                gray = math.clamp(0.84 + gray * 0.14, 0.84, 0.98)
            else
                gray = math.clamp(0.12 + gray * 0.28, 0.12, 0.40)
            end
            return Color3.new(gray, gray, gray)
        end
        local hue, saturation, value = color:ToHSV()
        local hueDistance = math.abs(((hue - oldHue + 0.5) % 1) - 0.5)
        local baseHueDistance = math.abs(((hue - baseHue + 0.5) % 1) - 0.5)
        local sourceHue = baseHueDistance < hueDistance and baseHue or oldHue

        if saturation > 0.20 then
            local shiftedHue = (newHue + (hue - sourceHue)) % 1
            if math.min(hueDistance, baseHueDistance) >= 0.18 then shiftedHue = newHue end
            local reducedSaturation = math.min(saturation, Wallpaper.PaletteSaturationLimit or 0.34)
            return Color3.fromHSV(shiftedHue, reducedSaturation, value)
        end
        return color
    end

    if ScreenGui then
        for _, object in ipairs(ScreenGui:GetDescendants()) do
            pcall(function()
                if object:IsA("GuiObject") then
                    object.BackgroundColor3 = recolor(object.BackgroundColor3)
                end
                if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                    if Wallpaper.PaletteMode == "LIGHT_NEUTRAL" or Wallpaper.PaletteMode == "DARK_NEUTRAL" then
                        object.TextColor3 = THEME.Text
                    else
                        object.TextColor3 = recolor(object.TextColor3)
                    end
                end
                if object:IsA("TextBox") then
                    if Wallpaper.PaletteMode == "LIGHT_NEUTRAL" or Wallpaper.PaletteMode == "DARK_NEUTRAL" then
                        object.PlaceholderColor3 = THEME.Muted
                    else
                        object.PlaceholderColor3 = recolor(object.PlaceholderColor3)
                    end
                end
                if (object:IsA("ImageLabel") or object:IsA("ImageButton")) and object ~= Wallpaper.BrandImage then
                    object.ImageColor3 = recolor(object.ImageColor3)
                end
                if object:IsA("ScrollingFrame") then
                    object.ScrollBarImageColor3 = recolor(object.ScrollBarImageColor3)
                end
                if object:IsA("UIStroke") then
                    object.Color = recolor(object.Color)
                elseif object:IsA("UIGradient") then
                    local points = {}
                    for _, point in ipairs(object.Color.Keypoints) do
                        table.insert(points, ColorSequenceKeypoint.new(point.Time, recolor(point.Value)))
                    end
                    object.Color = ColorSequence.new(points)
                end
            end)
        end
    end
    Wallpaper.Shade.BackgroundColor3 = THEME.Background
    if Wallpaper.updateBrandAppearance then Wallpaper.updateBrandAppearance() end

    if Wallpaper.BrandImage and Wallpaper.BrandImage.Parent then
        Wallpaper.BrandImage.ImageColor3 = Color3.new(1, 1, 1)
    end
    return true
end

Wallpaper.getGalleryList = function()
    local items = {}
    local seen = {}
    for _, item in ipairs(Wallpaper.Library) do
        if Wallpaper.isGalleryUrl(item) and not seen[item] then
            seen[item] = true
            items[#items + 1] = item
        end
    end
    table.sort(items)
    return items
end

Wallpaper.GalleryFetched = false
Wallpaper.refreshRemoteGallery = function()
    if Wallpaper.GalleryFetched then return true end
    local apiUrl = "https://api.github.com/repos/dantess2/AXAHUB/contents/background?ref=main"
    local body = Wallpaper.performHttp(apiUrl, "GET", {
        ["Accept"] = "application/vnd.github+json",
        ["User-Agent"] = "AXAHUB-Wallpaper-Gallery/1.0"
    })
    if not body then return false end
    local decodeOk, items = pcall(function() return HttpService:JSONDecode(body) end)
    if not decodeOk or type(items) ~= "table" or items.message then return false end
    table.clear(Wallpaper.Library)
    Wallpaper.GalleryFetched = true
    for _, item in ipairs(items) do
        if type(item) == "table" and item.type == "file"
            and type(item.name) == "string" and type(item.html_url) == "string"
            and Wallpaper.isSupportedImagePath(item.name)
            and (tonumber(item.size) == nil or tonumber(item.size) <= 10 * 1024 * 1024) then
            local normalized = Wallpaper.normalizeUrl(item.html_url)
            if normalized and Wallpaper.isGalleryUrl(normalized) and not table.find(Wallpaper.Library, normalized) then
                table.insert(Wallpaper.Library, normalized)
            end
        end
    end
    table.sort(Wallpaper.Library)
    if Wallpaper.refreshGalleryControls then pcall(Wallpaper.refreshGalleryControls) end
    return true
end

Wallpaper.chooseRandomAxahubWallpaper = function()
    if Wallpaper.AxahubLoading or Wallpaper.Loading or IsDestroyed then return end
    Wallpaper.AxahubLoading = true
    if Wallpaper.AxahubButton then
        Wallpaper.AxahubButton.Text = "LOADING AXAHUB..."
        Wallpaper.AxahubButton.Active = false
    end
    task.spawn(function()
        local refreshOk = pcall(Wallpaper.refreshRemoteGallery)
        local candidates = table.clone(Wallpaper.Library)
        Wallpaper.AxahubLoading = false
        if Wallpaper.AxahubButton and Wallpaper.AxahubButton.Parent then
            Wallpaper.AxahubButton.Text = "AXAHUB"
            Wallpaper.AxahubButton.Active = true
        end
        if IsDestroyed then return end
        if #candidates == 0 then
            notify("AXAHUB wallpaper gallery is empty", "warning")
            return
        end
        local selected = candidates[math.random(1, #candidates)]
        if #candidates > 1 and selected == Wallpaper.LastAxahubUrl then
            for _ = 1, 6 do
                local alternative = candidates[math.random(1, #candidates)]
                if alternative ~= Wallpaper.LastAxahubUrl then selected = alternative break end
            end
        end
        Wallpaper.LastAxahubUrl = selected
        Wallpaper.SourceInfoLabel.Text = "AXAHUB  /  " .. (string.match(selected, "([^/]+)$") or "WALLPAPER")
        Wallpaper.UrlInput.Text = selected
        Wallpaper.refreshGalleryControls()
        Wallpaper.load(selected, false, true)
    end)
end
Wallpaper.load = function(url, silent, forceReload)
    if IsDestroyed or Wallpaper.Loading then return false end
    local normalized = Wallpaper.normalizeUrl(url)
    if not normalized then
        local typed = type(url) == "string" and url or ""
        if typed:find("https://", 9, true) or typed:find("http://", 9, true) then
            notify("The input contains more than one URL. Clear the field and paste a single link.", "warning")
        else
            notify("Enter an HTTPS image link, Google image link, or webpage containing images", "warning")
        end
        return false
    end
    if Wallpaper.LoadedUrl == normalized and Wallpaper.Loaded and not forceReload then
        Config.WallpaperUrl = normalized
        Wallpaper.refreshBackdrop(true)
        local saved = Config.WallpaperPalettes[normalized]
        local savedAccent = saved and Wallpaper.readRgbEntry(saved.Accent) or nil
        local savedBackground = saved and Wallpaper.readRgbEntry(saved.Background) or savedAccent
        if Config.WallpaperAutoTheme and savedAccent then
            Wallpaper.applyThemeToExistingUi(savedAccent, false, savedBackground)
        elseif not Config.WallpaperAutoTheme then
            Wallpaper.applyThemeToExistingUi(nil, true)
        end
        saveConfig()
        return true
    end

    Wallpaper.RequestToken = Wallpaper.RequestToken + 1
    Wallpaper.ThemeRevision = (Wallpaper.ThemeRevision or 0) + 1
    local token = Wallpaper.RequestToken
    Wallpaper.Loading = true
    Wallpaper.LoadButton.Text = "LOADING..."
    Wallpaper.LoadButton.Active = false
    Wallpaper.LoadButton.AutoButtonColor = false
    task.spawn(function()
        local downloadOk, assetUri, imageBytes, mime, cachePath, loadError = pcall(Wallpaper.getAsset, normalized, forceReload)
        if not downloadOk then
            loadError = tostring(assetUri)
            assetUri = nil
        end
        if token ~= Wallpaper.RequestToken or IsDestroyed then return end
        Wallpaper.LoadButton.Text = "LOAD IMAGE / PAGE"
        Wallpaper.LoadButton.Active = true
        Wallpaper.Loading = false
        if not assetUri then
            if not silent then
                notify(loadError or "Could not load wallpaper", "error")
            else
                pushActivity("Wallpaper auto-load failed: " .. tostring(loadError or "unknown error"), "warning")
            end
            return
        end
        Wallpaper.Image.Image = assetUri
        Wallpaper.Loaded = true
        Wallpaper.LoadedUrl = normalized
        Wallpaper.Bytes = imageBytes
        Wallpaper.Mime = mime
        Config.WallpaperUrl = normalized
        Wallpaper.UrlInput.Text = normalized
        Wallpaper.refreshBackdrop(true)

        local saved = Config.WallpaperPalettes[normalized]
        local savedAccent = saved and Wallpaper.readRgbEntry(saved.Accent) or nil
        local savedBackground = saved and Wallpaper.readRgbEntry(saved.Background) or savedAccent
        if Config.WallpaperAutoTheme and savedAccent then
            Wallpaper.applyThemeToExistingUi(savedAccent, false, savedBackground)
        elseif Config.WallpaperAutoTheme and not savedAccent then
            task.defer(function()
                if not IsDestroyed and Wallpaper.LoadedUrl == normalized and Wallpaper.AutoThemeToggle then
                    Wallpaper.applyPalette()
                end
            end)
        elseif not Config.WallpaperAutoTheme then
            Wallpaper.applyThemeToExistingUi(nil, true)
        end
        saveConfig()
        Wallpaper.refreshGalleryControls()
        if not silent then notify("Wallpaper loaded", "success") end
    end)
    return true
end

Wallpaper.extractAccentFromImage = function(imageBytes, mime, url)
    if type(imageBytes) ~= "string" or #imageBytes == 0 then
        return nil, nil, "The downloaded image is not available in the local cache"
    end
    if #imageBytes > 10 * 1024 * 1024 then
        return nil, nil, "The image is larger than the palette service limit (10 MB)"
    end
    local requestFunction = Wallpaper.getHttpRequestFunction()
    if not requestFunction then
        return nil, nil, "HTTP request is unavailable; palette analysis cannot be started"
    end

    local boundary = "----AXAHUBPalette" .. Wallpaper.simpleHash(url .. tostring(os.clock()))
    local extension = mime == "image/jpeg" and "jpg" or mime == "image/webp" and "webp" or "png"
    local filename = "wallpaper." .. extension
    local body = table.concat({
        "--" .. boundary .. "\r\n",
        "Content-Disposition: form-data; name=\"file\"; filename=\"" .. filename .. "\"\r\n",
        "Content-Type: " .. mime .. "\r\n\r\n",
        imageBytes,
        "\r\n--" .. boundary .. "\r\n",
        "Content-Disposition: form-data; name=\"count\"\r\n\r\n",
        "12\r\n--" .. boundary .. "--\r\n"
    })
    local responseBody, postError = Wallpaper.performHttp("https://aisenseapi.com/services/v1/image_colors", "POST", {
        ["Content-Type"] = "multipart/form-data; boundary=" .. boundary,
        ["Accept"] = "application/json"
    }, body)
    if not responseBody then return nil, nil, postError or "Palette service request failed" end

    local decodeOk, responseData = pcall(function() return HttpService:JSONDecode(responseBody) end)
    if not decodeOk or type(responseData) ~= "table" then
        return nil, nil, "Palette service returned invalid JSON"
    end
    local paletteData = responseData
    if type(paletteData.colors) ~= "table" and type(paletteData.storage_url) == "string" then
        local paletteBody, paletteError = Wallpaper.performHttp(paletteData.storage_url, "GET")
        if not paletteBody then return nil, nil, paletteError or "Could not retrieve the generated palette" end
        local paletteOk, parsed = pcall(function() return HttpService:JSONDecode(paletteBody) end)
        if not paletteOk or type(parsed) ~= "table" then return nil, nil, "Generated palette could not be decoded" end
        paletteData = parsed
    end

    local bestColor, bestScore = nil, -math.huge
    local dominantColor = Wallpaper.colorFromHex(paletteData.dominant)
    
    local dominantShare = dominantColor and 0 or -math.huge
    if type(paletteData.colors) == "table" then
        for _, entry in ipairs(paletteData.colors) do
            if type(entry) == "table" then
                local candidate = Wallpaper.readRgbEntry(entry.rgb)
                if not candidate then candidate = Wallpaper.colorFromHex(entry.hex) end
                if candidate then
                    local explicitShare = tonumber(entry.share)
                    local share = explicitShare or 0.05
                    if explicitShare and share > dominantShare then
                        dominantColor, dominantShare = candidate, share
                    elseif not dominantColor and not explicitShare then
                        dominantColor = candidate
                    end
                    local _, saturation, value = candidate:ToHSV()
                    local visibility = math.min(value, 1 - value)
                    local score = share * 1.8 + saturation * 1.05 + visibility * 0.28
                    if saturation >= 0.16 and value >= 0.16 and value <= 0.94 and score > bestScore then
                        bestColor, bestScore = candidate, score
                    end
                end
            end
        end
    end
    if not dominantColor and type(paletteData.average) == "table" then
        dominantColor = Wallpaper.readRgbEntry(paletteData.average.rgb) or Wallpaper.colorFromHex(paletteData.average.hex)
    end
    if not bestColor then bestColor = dominantColor end
    if not bestColor then return nil, nil, "The image did not yield a usable color palette" end
    return bestColor, dominantColor or bestColor
end

Wallpaper.applyPalette = function()
    if Wallpaper.PaletteRunning then return end
    if not Wallpaper.Loaded or not Wallpaper.LoadedUrl then
        notify("Load a wallpaper before matching the color scheme", "warning")
        return
    end
    Wallpaper.PaletteRunning = true
    Wallpaper.ThemeRevision = (Wallpaper.ThemeRevision or 0) + 1
    local requestRevision = Wallpaper.ThemeRevision
    local targetUrl = Wallpaper.LoadedUrl
    local bytesSnapshot = Wallpaper.Bytes
    local mimeSnapshot = Wallpaper.Mime
    Wallpaper.PaletteButton.Text = "ANALYZING IMAGE..."
    Wallpaper.PaletteButton.Active = false
    task.spawn(function()
        local bytes = bytesSnapshot
        local mime = mimeSnapshot
        if not bytes and type(readfile) == "function" and type(isfile) == "function" then
            local _, _, extension = Wallpaper.normalizeUrl(targetUrl)
            local base = "axahub_wallpaper_v3_" .. Wallpaper.simpleHash(targetUrl)
            local path = base .. "." .. ((extension and extension ~= "") and extension or "img")
            local extensions = {path, base .. ".png", base .. ".jpg", base .. ".jpeg", base .. ".webp"}
            for _, candidatePath in ipairs(extensions) do
                local isOk, exists = pcall(isfile, candidatePath)
                if isOk and exists then
                    local readOk, result = pcall(readfile, candidatePath)
                    if readOk and type(result) == "string" then
                        bytes = result
                        break
                    end
                end
            end
            mime = bytes and Wallpaper.getImageMime(bytes) or mime
        end
        local paletteOk, accent, backgroundColor, paletteError = pcall(Wallpaper.extractAccentFromImage, bytes, mime or "image/png", targetUrl)
        if not paletteOk then
            paletteError = tostring(accent)
            accent = nil
            backgroundColor = nil
        end
        if IsDestroyed then return end
        Wallpaper.PaletteButton.Text = "MATCH COLORS TO WALLPAPER"
        Wallpaper.PaletteButton.Active = true
        Wallpaper.PaletteRunning = false
        if not accent then
            notify(paletteError or "Wallpaper palette service unavailable", "error")
            return
        end

        Wallpaper.saveAccent(targetUrl, accent, backgroundColor)
        if Wallpaper.LoadedUrl == targetUrl and Wallpaper.ThemeRevision == requestRevision then
            Wallpaper.applyThemeToExistingUi(accent, false, backgroundColor)
            Wallpaper.refreshBackdrop()
            notify("Wallpaper palette applied and saved", "success")
        else
            notify("Wallpaper palette saved for the analyzed image; current theme was left unchanged", "success")
        end
        saveConfig()
    end)
end

trackConnection(Wallpaper.LoadButton.MouseButton1Click:Connect(function()
    Wallpaper.load(Wallpaper.UrlInput.Text, false, true)
end))
trackConnection(Wallpaper.AxahubButton.MouseButton1Click:Connect(Wallpaper.chooseRandomAxahubWallpaper))
trackConnection(Wallpaper.PaletteButton.MouseButton1Click:Connect(Wallpaper.applyPalette))
trackConnection(Wallpaper.ResetPalettesButton.MouseButton1Click:Connect(function()
    Wallpaper.ThemeRevision = (Wallpaper.ThemeRevision or 0) + 1
    Config.WallpaperPalettes = {}
    Wallpaper.CleanPalettes = {}
    Config.WallpaperAutoTheme = false
    if Wallpaper.AutoThemeToggle then Wallpaper.AutoThemeToggle.Set(false, false) end
    Wallpaper.applyThemeToExistingUi(nil, true)
    Wallpaper.refreshBackdrop(true)
    saveConfig()
    notify("All saved wallpaper themes were cleared", "success")
end))
local function moveRepositoryWallpaper(direction)
    if Wallpaper.GalleryMoving then return end
    Wallpaper.GalleryMoving = true
    task.spawn(function()
        local refreshCallOk, ok = pcall(Wallpaper.refreshRemoteGallery)
        local list = Wallpaper.getGalleryList()
        if not refreshCallOk or not ok or #list == 0 then
            Wallpaper.GalleryMoving = false
            notify("AXAHUB wallpaper gallery is empty or unavailable", "warning")
            return
        end
        local currentUrl = Wallpaper.normalizeUrl(Wallpaper.UrlInput.Text) or Config.WallpaperUrl
        local index = table.find(list, currentUrl)
        if not index then
            index = direction > 0 and 0 or 1
        end
        local nextIndex = ((index - 1 + direction) % #list) + 1
        local target = list[nextIndex]
        Wallpaper.UrlInput.Text = target
        Wallpaper.load(target, false, true)
        Wallpaper.GalleryMoving = false
    end)
end
trackConnection(Wallpaper.PrevButton.MouseButton1Click:Connect(function()
    moveRepositoryWallpaper(-1)
end))
trackConnection(Wallpaper.NextButton.MouseButton1Click:Connect(function()
    moveRepositoryWallpaper(1)
end))
Wallpaper.refreshGalleryControls()

createSettingsDivider(SettingsPage)
createSection(SettingsPage, "LANGUAGE", "Choose the interface language")
local LanguageSelector = create("Frame", SettingsPage, {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundColor3 = THEME.SurfaceAlt,
    BackgroundTransparency = Config.GlassEnabled and 0.12 or 0,
    BorderSizePixel = 0
})
addCorner(LanguageSelector, 10)
addStroke(LanguageSelector, THEME.Border, 0.5, 1)
local EnglishLanguageButton = create("TextButton", LanguageSelector, {
    Size = UDim2.new(0.5, -5, 1, -8),
    Position = UDim2.new(0, 4, 0, 4),
    BackgroundColor3 = THEME.Surface,
    Text = "ENGLISH",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    AutoButtonColor = false,
    BorderSizePixel = 0
})
addCorner(EnglishLanguageButton, 8)
local RussianLanguageButton = create("TextButton", LanguageSelector, {
    Size = UDim2.new(0.5, -5, 1, -8),
    Position = UDim2.new(0.5, 1, 0, 4),
    BackgroundColor3 = THEME.Surface,
    Text = "РУССКИЙ",
    TextColor3 = THEME.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    AutoButtonColor = false,
    BorderSizePixel = 0
})
addCorner(RussianLanguageButton, 8)
local function selectLanguage(language, silent)
    applyLanguage(language)
    if RefreshActivityLog then pcall(RefreshActivityLog) end
    local isEnglish = language == "en"
    animate(EnglishLanguageButton, 0.2, {BackgroundColor3 = isEnglish and THEME.Accent or THEME.Surface})
    animate(RussianLanguageButton, 0.2, {BackgroundColor3 = isEnglish and THEME.Surface or THEME.Accent})
    animate(EnglishLanguageButton, 0.2, {TextColor3 = isEnglish and Color3.new(1, 1, 1) or THEME.Muted})
    animate(RussianLanguageButton, 0.2, {TextColor3 = isEnglish and THEME.Muted or Color3.new(1, 1, 1)})
    saveConfig()
    if not silent then
        notify(language == "ru" and "Language saved · Russian" or "Language saved · English", "success")
    end
end
trackConnection(EnglishLanguageButton.MouseButton1Click:Connect(function() selectLanguage("en") end))
trackConnection(RussianLanguageButton.MouseButton1Click:Connect(function() selectLanguage("ru") end))
selectLanguage(Config.Language, true)

createSettingsDivider(SettingsPage)
createSection(SettingsPage, "APPEARANCE", "Visual preferences are saved automatically")

local GlassToggle = createToggle(SettingsPage, "Glass / interface transparency", Config.GlassEnabled, function(enabled)
    Config.GlassEnabled = enabled
    Wallpaper.refreshBackdrop(true)
    Wallpaper.applyGlassToUi(true)
    saveConfig()
end, "Smoothly fades panels between transparent glass and fully opaque surfaces")

local AnimationToggle = createToggle(SettingsPage, "Animations", Config.AnimationsEnabled, function(enabled)
    Config.AnimationsEnabled = enabled
    saveConfig()
end, "Enable smooth transitions and button feedback")

createSettingsDivider(SettingsPage)
createSection(SettingsPage, "WINDOW SIZE", "")
do
    local sizeOptions = {
        {Index = 2, Width = 640, Height = 420, Label = "640"},
        {Index = 3, Width = 800, Height = 560, Label = "800"}
    }
    local sizePanel = create("Frame", SettingsPage, {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = THEME.SurfaceAlt,
        BackgroundTransparency = Config.GlassEnabled and 0.12 or 0,
        BorderSizePixel = 0
    })
    addCorner(sizePanel, 9)
    addStroke(sizePanel, THEME.Border, 0.55, 1)
    local sizeLayout = create("UIListLayout", sizePanel, {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center
    })
    addPadding(sizePanel, 6, 6, 5, 5)
    local sizeButtons = {}
    local function applyWindowSize(index)
        index = math.clamp(math.floor(index), 2, 3)
        local option = sizeOptions[index - 1]
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
        local width = math.min(option.Width, math.max(320, viewport.X - 24))
        local height = math.min(option.Height, math.max(240, viewport.Y - 24))
        Config.WindowSize = index
        MainFrame.Size = UDim2.fromOffset(width, height)
        LastPosition = UDim2.new(0.5, -width / 2, 0.5, -height / 2)
        MainFrame.Position = LastPosition
        for buttonIndex, sizeButton in ipairs(sizeButtons) do
            local selected = sizeOptions[buttonIndex].Index == index
            animate(sizeButton, 0.18, {
                BackgroundColor3 = selected and THEME.Accent or THEME.Surface,
                TextColor3 = selected and Color3.new(1, 1, 1) or THEME.Muted
            })
        end
        saveConfig()
    end
    for index, option in ipairs(sizeOptions) do
        local sizeButton = create("TextButton", sizePanel, {
            Size = UDim2.new(0.5, -9, 1, 0),
            BackgroundColor3 = option.Index == Config.WindowSize and THEME.Accent or THEME.Surface,
            Text = option.Label,
            TextColor3 = option.Index == Config.WindowSize and Color3.new(1, 1, 1) or THEME.Muted,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            AutoButtonColor = false,
            BorderSizePixel = 0
        })
        addCorner(sizeButton, 7)
        sizeButtons[index] = sizeButton
        sizeButton.MouseButton1Click:Connect(function()
            applyWindowSize(option.Index)
        end)
    end
end

createSettingsDivider(SettingsPage)
createSection(SettingsPage, "NAVIGATION", "Choose which workspace tabs appear in the sidebar")
for _, tabName in ipairs({"Main", "Teleports", "ESP", "Performance", "Addons", "Activity"}) do
    createToggle(SettingsPage, "Show " .. tabName, not Config.HiddenTabs[tabName], function(enabled)
        Config.HiddenTabs[tabName] = not enabled
        if TabButtons[tabName] then
            TabButtons[tabName].Visible = enabled
        end
        saveConfig()
        if ActiveTabName == tabName and not enabled then
            ActiveTabName = nil
            selectTab("Settings")
        elseif enabled and not ActiveTabName then
            selectTab(tabName)
        end
    end)
end

createSettingsDivider(SettingsPage)
do
createSection(SettingsPage, "KEYBINDS", "")
local BindingList = create("Frame", SettingsPage, {
    Size = UDim2.new(1, 0, 0, 8),
    BackgroundTransparency = 1
})
local BindingLayout = create("UIGridLayout", BindingList, {
    CellSize = UDim2.new(0.5, -4, 0, 40),
    CellPadding = UDim2.fromOffset(8, 6),
    FillDirection = Enum.FillDirection.Horizontal,
    FillDirectionMaxCells = 2,
    SortOrder = Enum.SortOrder.LayoutOrder
})
local function refreshActionBindingUI()
    for _, child in ipairs(BindingList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    table.clear(KeybindButtons)
    local actionIds = {}
    for id in pairs(RuntimeActions.ActionBindings) do table.insert(actionIds, id) end
    table.sort(actionIds, function(a, b)
        local la = RuntimeActions.ActionBindings[a] and RuntimeActions.ActionBindings[a].Label or a
        local lb = RuntimeActions.ActionBindings[b] and RuntimeActions.ActionBindings[b].Label or b
        return string.lower(la) < string.lower(lb)
    end)
    for index, id in ipairs(actionIds) do
        local action = RuntimeActions.ActionBindings[id]
        local row = create("Frame", BindingList, {
            Size = UDim2.new(0.5, -4, 0, 40),
            BackgroundColor3 = THEME.SurfaceAlt,
            BackgroundTransparency = Config.GlassEnabled and 0.12 or 0,
            BorderSizePixel = 0,
            LayoutOrder = index
        })
        addCorner(row, 7)
        addStroke(row, THEME.Border, 0.66, 1)
        create("TextLabel", row, {
            Size = UDim2.new(1, -76, 1, 0),
            Position = UDim2.fromOffset(9, 0),
            BackgroundTransparency = 1,
            Text = action.Label,
            TextColor3 = THEME.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd
        })
        local keyButton = create("TextButton", row, {
            Size = UDim2.fromOffset(58, 26),
            Position = UDim2.new(1, -65, 0.5, -13),
            BackgroundColor3 = Color3.fromRGB(48, 42, 84),
            Text = (Config.ActionKeybinds[id] and Config.ActionKeybinds[id] ~= "") and string.upper(Config.ActionKeybinds[id]) or "—",
            TextColor3 = THEME.AccentLight,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            AutoButtonColor = false
        })
        addCorner(keyButton, 6)
        KeybindButtons[id] = keyButton
        keyButton.MouseButton1Click:Connect(function()
            CapturingBindName = id
            keyButton.Text = "…"
        end)
    end
    BindingList.Size = UDim2.new(1, 0, 0, math.max(BindingLayout.AbsoluteContentSize.Y, 8))
end
RuntimeActions.RefreshActionBindingUI = refreshActionBindingUI
trackConnection(BindingLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    BindingList.Size = UDim2.new(1, 0, 0, math.max(BindingLayout.AbsoluteContentSize.Y, 8))
end))
createButton(SettingsPage, "RESET KEYS", function()
    for id in pairs(RuntimeActions.ActionBindings) do
        Config.ActionKeybinds[id] = id == "core:menu-toggle" and "H" or ""
    end
    CapturingBindName = nil
    refreshActionBindingUI()
    saveConfig()
    notify("Keybinds reset", "success")
end, {Height = 36, Keybind = false})
refreshActionBindingUI()
end

task.spawn(function()
    local callOk, galleryOk = pcall(Wallpaper.refreshRemoteGallery)
    if not callOk or not galleryOk or IsDestroyed then return end
    local gallery = Wallpaper.getGalleryList()
    local savedUrl = Wallpaper.normalizeUrl(Config.WallpaperUrl)
    local legacyUrl = savedUrl and savedUrl:find("AXAHUB_Addons", 1, true) ~= nil
    local staleCanonical = savedUrl and string.sub(savedUrl, 1, #Wallpaper.CanonicalPrefix) == Wallpaper.CanonicalPrefix
        and not table.find(gallery, savedUrl)
    if (legacyUrl or staleCanonical) and #gallery > 0 then
        Config.WallpaperUrl = gallery[1]
        Wallpaper.UrlInput.Text = gallery[1]
        Wallpaper.load(gallery[1], true, true)
    else
        Wallpaper.refreshGalleryControls()
    end
end)
Wallpaper.load(Config.WallpaperUrl, true)

local InitialMouseBehavior = UserInputService.MouseBehavior
local InitialMouseIconEnabled = UserInputService.MouseIconEnabled
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
UserInputService.MouseIconEnabled = true

local BlurEffect = Instance.new("BlurEffect")
BlurEffect.Name = "axaHubMenuBlur"
BlurEffect.Size = 0
BlurEffect.Enabled = true
BlurEffect.Parent = Lighting
TweenService:Create(BlurEffect, TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Size = 7}):Play()

local function enableMouseDragging(frame, handle)
    local dragging = false
    local dragStart = nil
    local startPosition = nil
    trackConnection(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPosition = frame.Position
            local endedConnection
            endedConnection = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if endedConnection then endedConnection:Disconnect() end
                end
            end)
        end
    end))
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            local camera = workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
            local absoluteX = startPosition.X.Scale * viewport.X + startPosition.X.Offset + delta.X
            local absoluteY = startPosition.Y.Scale * viewport.Y + startPosition.Y.Offset + delta.Y
            absoluteX = math.clamp(absoluteX, 0, math.max(0, viewport.X - frame.AbsoluteSize.X))
            absoluteY = math.clamp(absoluteY, 0, math.max(0, viewport.Y - frame.AbsoluteSize.Y))
            frame.Position = UDim2.fromOffset(absoluteX, absoluteY)
            if frame == MainFrame then LastPosition = frame.Position end
        end
    end))
end

enableMouseDragging(MainFrame, TopBar)

RuntimeActions.MenuTransitionToken = 0
setMenuVisible = function(visible, immediate)
    visible = visible == true
    if IsMenuVisible == visible and MainFrame.Visible == visible then
        return
    end
    IsMenuVisible = visible
    RuntimeActions.MenuTransitionToken = RuntimeActions.MenuTransitionToken + 1
    local transitionToken = RuntimeActions.MenuTransitionToken
    local targetBlur = BlurEffect and BlurEffect.Parent and BlurEffect or nil

    if immediate == true then

        if visible then
            MainFrame.Visible = true
            ToastLayer.Visible = true
            MainFrame.Position = LastPosition
            MainScale.Scale = 1
            Wallpaper.refreshBackdrop()
            UserInputService.MouseIconEnabled = true
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            if targetBlur then targetBlur.Size = 7 end
        else
            if SearchOverlay then SearchOverlay.Visible = false end
            if SetupModal then SetupModal.Visible = false end
            if RuntimeActions.HideAddonErrorPopup then RuntimeActions.HideAddonErrorPopup() end
            UserInputService.MouseBehavior = InitialMouseBehavior
            UserInputService.MouseIconEnabled = InitialMouseIconEnabled
            if targetBlur then targetBlur.Size = 0 end
            MainFrame.Visible = false
            ToastLayer.Visible = false
            MainFrame.Position = LastPosition
            MainScale.Scale = 1
            Wallpaper.refreshBackdrop()
        end
        return
    end

    if visible then
        MainFrame.Visible = true
        ToastLayer.Visible = true
        MainFrame.Position = UDim2.new(LastPosition.X.Scale, LastPosition.X.Offset, LastPosition.Y.Scale, LastPosition.Y.Offset + 14)
        MainScale.Scale = 0.88
        MainFrame.BackgroundTransparency = 0.24
        TopBar.BackgroundTransparency = 0.28
        UserInputService.MouseIconEnabled = true
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        if targetBlur then animate(targetBlur, 0.48, {Size = 7}, Enum.EasingStyle.Quint) end
        if Config.AnimationsEnabled then
            animate(MainFrame, 0.42, {
                Position = LastPosition,
                BackgroundTransparency = Wallpaper.getMainFrameTransparency()
            }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            animate(TopBar, 0.36, {
                BackgroundTransparency = Wallpaper.getTopBarTransparency()
            }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            animate(MainScale, 0.46, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            MainFrame.Position = LastPosition
            Wallpaper.refreshBackdrop()
            MainScale.Scale = 1
        end
    else
        if SearchOverlay then SearchOverlay.Visible = false end
        if SetupModal then SetupModal.Visible = false end
        if RuntimeActions.HideAddonErrorPopup then RuntimeActions.HideAddonErrorPopup() end
        UserInputService.MouseBehavior = InitialMouseBehavior
        UserInputService.MouseIconEnabled = InitialMouseIconEnabled
        if targetBlur then animate(targetBlur, 0.12, {Size = 0}, Enum.EasingStyle.Sine) end
        if Config.AnimationsEnabled then
            local closeTween = animate(MainScale, 0.11, {Scale = 0.90}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            animate(MainFrame, 0.11, {
                Position = UDim2.new(LastPosition.X.Scale, LastPosition.X.Offset, LastPosition.Y.Scale, LastPosition.Y.Offset + 8),
                BackgroundTransparency = 0.3
            }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            animate(TopBar, 0.10, {BackgroundTransparency = 0.3}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            if closeTween then
                closeTween.Completed:Connect(function()
                    if RuntimeActions.MenuTransitionToken == transitionToken and not IsMenuVisible then
                        MainFrame.Visible = false
                        ToastLayer.Visible = false
                        MainFrame.Position = LastPosition
                        MainScale.Scale = 1
                        Wallpaper.refreshBackdrop()
                    end
                end)
            end
        else
            MainFrame.Visible = false
            ToastLayer.Visible = false
        end
    end
end

trackConnection(RunService.RenderStepped:Connect(function()
    if IsDestroyed then return end
    if IsMenuVisible then
        if not MainFrame.Visible then MainFrame.Visible = true end
        if not ToastLayer.Visible then ToastLayer.Visible = true end
    end
end))

trackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if IsDestroyed then
        return
    end
    for owner, interceptor in pairs(RuntimeActions.InputInterceptors) do
        if type(interceptor) == "function" then
            local interceptorOk, consumed = pcall(interceptor, input, gameProcessed)
            if interceptorOk and consumed == true then
                return
            end
        end
    end
    if UserInputService:GetFocusedTextBox() then
        return
    end
    if CapturingBindName then
        if input.KeyCode == Enum.KeyCode.Escape then
            CapturingBindName = nil
            if RuntimeActions.RefreshActionBindingUI then RuntimeActions.RefreshActionBindingUI() end
            notify("Key assignment cancelled", "info")
            return
        end
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            local newKey = input.KeyCode.Name
            if newKey == "K" then
                notify("This key is reserved for Quick Search", "warning")
                return
            end
            for actionId, keyName in pairs(Config.ActionKeybinds) do
                if actionId ~= CapturingBindName and keyName == newKey then
                    notify("Key already assigned", "warning")
                    return
                end
            end
            Config.ActionKeybinds[CapturingBindName] = newKey
            CapturingBindName = nil
            if RuntimeActions.RefreshActionBindingUI then RuntimeActions.RefreshActionBindingUI() end
            saveConfig()
            notify("Keyboard shortcut saved: " .. newKey, "success")
            return
        end
    end
    if RuntimeActions.IsSearchOpen() and input.KeyCode == Enum.KeyCode.Escape then
        RuntimeActions.CloseSearch()
        return
    end
    local menuToggleKey = Config.ActionKeybinds["core:menu-toggle"] or "H"
    if input.KeyCode.Name == menuToggleKey then
        local menuAction = RuntimeActions.ActionBindings["core:menu-toggle"]
        if menuAction and type(menuAction.Callback) == "function" then
            local ok, err = pcall(menuAction.Callback)
            if not ok then notify("Menu toggle error: " .. tostring(err), "error") end
        end
        return
    end
    if gameProcessed then
        return
    end
    if input.KeyCode == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
        RuntimeActions.OpenSearch()
        return
    end
    local keyName = input.KeyCode.Name
    for actionId, boundKey in pairs(Config.ActionKeybinds) do
        local action = RuntimeActions.ActionBindings[actionId]
        if action and boundKey ~= "" and boundKey == keyName and type(action.Callback) == "function" then
            local ok, err = pcall(action.Callback)
            if not ok then notify("Action error: " .. tostring(err), "error") end
            break
        end
    end
end))

local CleanupFinished = false
local function cleanup(synchronous)
    if IsDestroyed then

        if synchronous == true then
            while not CleanupFinished do task.wait() end
        end
        return
    end
    IsDestroyed = true
    if type(_G.axaHubReleaseSession) == "function" then
        pcall(_G.axaHubReleaseSession)
    end
    Wallpaper.RequestToken = (Wallpaper.RequestToken or 0) + 1
    Wallpaper.ThemeRevision = (Wallpaper.ThemeRevision or 0) + 1

    UserInputService.MouseBehavior = InitialMouseBehavior
    UserInputService.MouseIconEnabled = InitialMouseIconEnabled
    if _G.PremiumAPI then _G.PremiumAPI = nil end
    if ScreenGui and ScreenGui.Parent then
        pcall(function() ScreenGui:Destroy() end)
    end
    if BlurEffect and BlurEffect.Parent then
        pcall(function() BlurEffect:Destroy() end)
    end
    local leftoverBlur = Lighting:FindFirstChild("axaHubMenuBlur")
    if leftoverBlur then pcall(function() leftoverBlur:Destroy() end) end

    local function finishCleanup()
        local cleanupOk, cleanupError = pcall(function()
            pcall(stopFly)
            pcall(function() setNoclip(false) end)
            pcall(function() setEsp(false) end)
            pcall(function() setTracers(false) end)
            pcall(RuntimeActions.RestoreVisuals)
            pcall(clearWireframe)
            pcall(RuntimeActions.DestroyAllAddons)

            for humanoid, original in pairs(MovementOriginals) do
                if humanoid and humanoid.Parent then
                    pcall(function()
                        humanoid.WalkSpeed = original.WalkSpeed
                        humanoid.UseJumpPower = original.UseJumpPower
                        humanoid.JumpPower = original.JumpPower
                        humanoid.JumpHeight = original.JumpHeight
                    end)
                end
            end
            table.clear(MovementOriginals)

            if LightingEffectsConnection then
                pcall(function() LightingEffectsConnection:Disconnect() end)
                LightingEffectsConnection = nil
            end
            for _, connection in ipairs(Connections) do
                pcall(function() connection:Disconnect() end)
            end
            table.clear(Connections)
            for _, connection in pairs(PlayerConnections) do
                pcall(function() connection:Disconnect() end)
            end
            table.clear(PlayerConnections)
            pcall(stopTracers)
            if TracerRenderConnection then
                pcall(function() TracerRenderConnection:Disconnect() end)
                TracerRenderConnection = nil
            end
            pcall(saveConfig)
            pcall(saveData)
        end)

        CleanupFinished = true
        if _G.axaHubCleanup == cleanup then _G.axaHubCleanup = nil end
        if not cleanupOk then warn("[axaHub] cleanup warning: " .. tostring(cleanupError)) end
    end

    if synchronous == true then
        finishCleanup()
    else
        task.spawn(finishCleanup)
    end
end

_G.axaHubCleanup = cleanup
trackConnection(CloseButton.MouseButton1Click:Connect(function()
    cleanup(false)
end))

selectTab("Main")
applyLanguage(Config.Language)
MainScale.Scale = Config.AnimationsEnabled and 0.91 or 1
Wallpaper.refreshBackdrop()
Wallpaper.applyGlassToUi(false)
if Config.AnimationsEnabled then
    animate(MainScale, 0.62, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end
notify("AXAHUB ready", "success")
print("[axaHub] AXAHUB ULTRA 6.8 initialized")
