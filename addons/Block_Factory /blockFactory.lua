
    
  
local BlockFactory = {}

function BlockFactory.Init(api)
    if type(api) ~= "table" or type(api.CreateTab) ~= "function" or type(api.CreateButton) ~= "function" then
        error("AXAHUB Addon API is unavailable")
    end

    local Players = game:GetService("Players")
    local PathfindingService = game:GetService("PathfindingService")
    local RunService = game:GetService("RunService")
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Players.LocalPlayer
    local TabId = "BlockFactory"
    local PickupDistance = 7
    local ArrivalDistance = 3
    local folders = {}
    local watchedFolders = {}
    local candidates = {}
    local retryAfter = {}
    local enabled = false
    local generation = 0
    local currentTarget = nil
    local targetLost = false
    local totalCollected = tonumber(api:LoadData("total_collected")) or 0
    local runCollected = 0
    local button = nil
    local destroyed = false

    local function isRussian()
        return api:GetLanguage() == "ru"
    end

    local function text(ru, en)
        return isRussian() and ru or en
    end

    local function updateUi()
        if destroyed then return end
        if button then
            api:UpdateButton("snowflake_toggle", {
                Text = enabled and text("Остановить", "Stop") or text("Включить", "Start"),
                Color = enabled and (api:GetTheme().Danger or Color3.fromRGB(190, 65, 75)) or (api:GetTheme().Accent or Color3.fromRGB(110, 80, 230))
            })
        end
        api:UpdateControl("snowflake_total", {Text = text("Всего: ", "Total: ") .. tostring(totalCollected)})
        api:UpdateControl("snowflake_run", {Text = text("Сеанс: ", "Run: ") .. tostring(runCollected)})
    end

    local function getCharacter()
        local character = LocalPlayer and LocalPlayer.Character
        if not character then return nil, nil, nil end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then
            return character, nil, nil
        end
        return character, humanoid, root
    end

    local function isSnowflake(instance)
        if not instance or not instance:IsA("MeshPart") or instance.Name ~= "Snowflake" then
            return false
        end
        return instance.Parent ~= nil and instance.Parent.Name == "EventPickups"
    end

    local function isAvailable(instance)
        if not instance or not instance.Parent then return false end
        local ok, result = pcall(function()
            return instance:IsA("MeshPart")
                and instance.Name == "Snowflake"
                and instance.Parent.Name == "EventPickups"
                and instance:IsDescendantOf(Workspace)
                and instance.Transparency < 0.99
                and instance.LocalTransparencyModifier < 0.99
        end)
        return ok and result == true
    end

    local function addCandidate(instance)
        if isSnowflake(instance) then
            candidates[instance] = true
        end
    end

    local function removeCandidate(instance)
        candidates[instance] = nil
        retryAfter[instance] = nil
    end

    local function registerFolder(folder)
        if not folder or folder.Name ~= "EventPickups" or not folder:IsDescendantOf(Workspace) then
            return
        end
        folders[folder] = true
        for _, child in ipairs(folder:GetChildren()) do

