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
            addCandidate(child)
        end
        if not watchedFolders[folder] then
            watchedFolders[folder] = true
            api:Connect(folder.ChildAdded, function(child)
                addCandidate(child)
            end)
            api:Connect(folder.ChildRemoved, function(child)
                removeCandidate(child)
                if currentTarget == child then
                    targetLost = true
                end
            end)
        end
    end

    for _, instance in ipairs(Workspace:GetDescendants()) do
        if instance.Name == "EventPickups" then
            registerFolder(instance)
        end
    end

    api:Connect(Workspace.DescendantAdded, function(instance)
        if instance.Name == "EventPickups" then
            registerFolder(instance)
        elseif instance.Parent and instance.Parent.Name == "EventPickups" then
            addCandidate(instance)
        end
    end)

    api:Connect(Workspace.DescendantRemoving, function(instance)
        if currentTarget and (instance == currentTarget or currentTarget:IsDescendantOf(instance)) then
            targetLost = true
        end
        if instance.Name == "EventPickups" then
            folders[instance] = nil
            for child in pairs(candidates) do
                if child.Parent == instance then
                    removeCandidate(child)
                end
            end
        elseif candidates[instance] then
            removeCandidate(instance)
        end
    end)

    local function findNearest(root)
        local nearest = nil
        local nearestDistance = math.huge
        local now = os.clock()
        for instance in pairs(candidates) do
            if isAvailable(instance) and (not retryAfter[instance] or retryAfter[instance] <= now) then
                local ok, distance = pcall(function()
                    return (instance.Position - root.Position).Magnitude
                end)
                if ok and distance < nearestDistance then
                    nearest = instance
                    nearestDistance = distance
                end
            elseif instance and not instance.Parent then
                removeCandidate(instance)
            end
        end
        return nearest
    end

    local function stopMovement(humanoid, root)
        if humanoid and humanoid.Parent then
            pcall(function()
                if root and root.Parent then
                    humanoid:MoveTo(root.Position)
                end
                humanoid:Move(Vector3.zero, false)
            end)
        end
    end

    local function targetWasCollected(target, lastPosition, wasNear)
        local _, _, root = getCharacter()
        if not root then return false end
        local position = lastPosition
        if target then
            pcall(function()
                position = target.Position
            end)
        end
        if not position then return false end
        local ok, distance = pcall(function()
            return (root.Position - position).Magnitude
        end)
        return wasNear and ok and distance <= PickupDistance
    end

    local function horizontalDistance(a, b)
        return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
    end

    local function moveToTarget(target, workerGeneration)
        local character, humanoid, root = getCharacter()
        if not character or not humanoid or not root then
            task.wait(0.25)
            return "retry"
        end
        if not isAvailable(target) then
            return "lost"
        end

        currentTarget = target
        targetLost = false
        humanoid.AutoRotate = true

        local lastPosition = target.Position
        local wasNear = (root.Position - lastPosition).Magnitude <= PickupDistance
        local replanCount = 0
        local maxReplans = 4

        while enabled and generation == workerGeneration do
            if not isAvailable(target) or targetLost then
                stopMovement(humanoid, root)
                return targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
            end
            if character ~= LocalPlayer.Character or not humanoid.Parent or humanoid.Health <= 0 then
                stopMovement(humanoid, root)
                return "retry"
            end

            lastPosition = target.Position
            local targetDistance = horizontalDistance(root.Position, lastPosition)
            if targetDistance <= PickupDistance then
                wasNear = true
            end
            local path = PathfindingService:CreatePath({
                AgentRadius = 2,
                AgentHeight = 5,
                AgentCanJump = true,
                AgentCanClimb = true,
                WaypointSpacing = 7
            })
            local pathOk = pcall(function()
                path:ComputeAsync(root.Position, lastPosition)
            end)
            if not enabled or generation ~= workerGeneration then
                stopMovement(humanoid, root)
                return "stopped"
            end
            if not isAvailable(target) or targetLost then
                stopMovement(humanoid, root)
                return targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
            end

            local waypoints
            if pathOk and path.Status == Enum.PathStatus.Success then
                waypoints = path:GetWaypoints()
            else
                waypoints = {{Position = lastPosition, Action = Enum.PathWaypointAction.Walk}}
            end

            local activeWaypointIndex = 1
            local pathBlocked = false
            local blockedConnection = path.Blocked:Connect(function(blockedIndex)
                if blockedIndex >= activeWaypointIndex then
                    pathBlocked = true
                end
            end)
            local needsReplan = false

            for waypointIndex, waypoint in ipairs(waypoints) do
                activeWaypointIndex = waypointIndex
                if not enabled or generation ~= workerGeneration then
                    blockedConnection:Disconnect()
                    stopMovement(humanoid, root)
                    return "stopped"
                end
                if not isAvailable(target) or targetLost then
                    blockedConnection:Disconnect()
                    stopMovement(humanoid, root)
                    return targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
                end
                if character ~= LocalPlayer.Character or not humanoid.Parent or humanoid.Health <= 0 then
                    blockedConnection:Disconnect()
                    stopMovement(humanoid, root)
                    return "retry"
                end

                local waypointDistance = horizontalDistance(root.Position, waypoint.Position)
                if waypointDistance > 2.75 then
                    if waypoint.Action == Enum.PathWaypointAction.Jump then
                        humanoid.Jump = true
                    end

                    local reachedWaypoint = false
                    local moveConnection = humanoid.MoveToFinished:Connect(function(reached)
                        if reached then
                            reachedWaypoint = true
                        end
                    end)
                    humanoid:MoveTo(waypoint.Position)

                    local walkSpeed = math.max(tonumber(humanoid.WalkSpeed) or 16, 8)
                    local deadline = os.clock() + math.clamp(waypointDistance / walkSpeed * 2.5 + 5, 9, 35)
                    local lastProgressAt = os.clock()
                    local lastProgressPosition = root.Position

                    while os.clock() < deadline do
                        RunService.Heartbeat:Wait()
                        if not enabled or generation ~= workerGeneration then
                            moveConnection:Disconnect()
                            blockedConnection:Disconnect()
                            stopMovement(humanoid, root)
                            return "stopped"
                        end
                        if not isAvailable(target) or targetLost then
                            moveConnection:Disconnect()
                            blockedConnection:Disconnect()
                            stopMovement(humanoid, root)
                            return targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
                        end
                        if character ~= LocalPlayer.Character or not humanoid.Parent or humanoid.Health <= 0 then
                            moveConnection:Disconnect()
                            blockedConnection:Disconnect()
                            stopMovement(humanoid, root)
                            return "retry"
                        end

                        lastPosition = target.Position
                        targetDistance = horizontalDistance(root.Position, lastPosition)
                        if targetDistance <= PickupDistance then
                            wasNear = true
                        end
                        if targetDistance <= ArrivalDistance then
                            break
                        end
                        if reachedWaypoint or horizontalDistance(root.Position, waypoint.Position) <= 2.75 then
                            break
                        end
                        if pathBlocked then
                            needsReplan = true
                            break
                        end

                        local progressDistance = (root.Position - lastProgressPosition).Magnitude
                        if progressDistance >= 0.4 then
                            lastProgressPosition = root.Position
                            lastProgressAt = os.clock()
                        elseif os.clock() - lastProgressAt >= 3.5 then
                            needsReplan = true
                            break
                        end
                    end

                    moveConnection:Disconnect()
                    if needsReplan then
                        break
                    end

                    if os.clock() >= deadline
                        and horizontalDistance(root.Position, waypoint.Position) > 3.5
                        and horizontalDistance(root.Position, lastPosition) > ArrivalDistance then
                        needsReplan = true
                        break
                    end
                end

                if horizontalDistance(root.Position, lastPosition) <= ArrivalDistance then
                    break
                end
            end

            blockedConnection:Disconnect()

            if needsReplan then
                replanCount = replanCount + 1
                if replanCount > maxReplans then
                    stopMovement(humanoid, root)
                    return "stuck"
                end
                task.wait(0.1)
            else
                local _, currentHumanoid, currentRoot = getCharacter()
                if not currentHumanoid or not currentRoot then
                    stopMovement(humanoid, root)
                    return "retry"
                end
                local distance = horizontalDistance(currentRoot.Position, target.Position)
                if distance <= ArrivalDistance then
                    local pickupDeadline = os.clock() + 1.8
                    while enabled and generation == workerGeneration and os.clock() < pickupDeadline do
                        RunService.Heartbeat:Wait()
                        if not isAvailable(target) or targetLost then
                            stopMovement(humanoid, root)
                            return targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
                        end
                        if character ~= LocalPlayer.Character or not humanoid.Parent or humanoid.Health <= 0 then
                            stopMovement(humanoid, root)
                            return "retry"
                        end
                        lastPosition = target.Position
                        if horizontalDistance(root.Position, lastPosition) > PickupDistance then
                            break
                        end
                    end
                    stopMovement(humanoid, root)
                    return "reached"
                end

                replanCount = replanCount + 1
                if replanCount > maxReplans then
                    stopMovement(humanoid, root)
                    return "stuck"
                end
            end
        end

        stopMovement(humanoid, root)
        return "stopped"
    end

    local function recordCollection()
        totalCollected = totalCollected + 1
        runCollected = runCollected + 1
        api:SaveData("total_collected", totalCollected)
        updateUi()
    end

    local function worker(workerGeneration)
        while enabled and generation == workerGeneration do
            local _, humanoid, root = getCharacter()
            if not humanoid or not root then
                task.wait(0.3)
            else
                local target = findNearest(root)
                if not target then
                    task.wait(0.25)
                else
                    local result = moveToTarget(target, workerGeneration)
                    currentTarget = nil
                    targetLost = false
                    if result == "collected" then
                        removeCandidate(target)
                        recordCollection()
                    elseif result == "reached" or result == "stuck" or result == "retry" then
                        retryAfter[target] = os.clock() + (result == "stuck" and 1.5 or 2.2)
                    elseif result == "lost" then
                        removeCandidate(target)
                    elseif result == "stopped" then
                        break
                    end
                end
            end
        end
        currentTarget = nil
    end

    local function setEnabled(value)
        if destroyed then return end
        if value == enabled then return end
        generation = generation + 1
        enabled = value == true
        if enabled then
            runCollected = 0
            updateUi()
            local workerGeneration = generation
            api:Spawn(function()
                worker(workerGeneration)
            end)
        else
            local _, humanoid, root = getCharacter()
            stopMovement(humanoid, root)
            updateUi()
        end
    end

    api:CreateTab(
        TabId,
        "Block Factory",
        "",
        "BLOCK"
    )

    local theme = api:GetTheme()
    button = api:CreateButton(
        text("Включить", "Start"),
        function()
            setEnabled(not enabled)
        end,
        {
            Id = "snowflake_toggle",
            Tab = TabId,
            Color = theme.Accent,
            TextSize = 14,
            Size = UDim2.new(1, 0, 0, 42)
        }
    )

    api:CreateLabel(text("Всего: ", "Total: ") .. tostring(totalCollected), {
        Id = "snowflake_total",
        Tab = TabId
    })
    api:CreateLabel(text("Сеанс: 0", "Run: 0"), {
        Id = "snowflake_run",
        Tab = TabId
    })

    api:OnCharacterAdded(function()
        if enabled then
            generation = generation + 1
            local workerGeneration = generation
            api:Spawn(function()
                worker(workerGeneration)
            end)
        end
    end)

    api:AddCleanup(function()
        if destroyed then return end
        destroyed = true
        enabled = false
        generation = generation + 1
        local _, humanoid, root = getCharacter()
        stopMovement(humanoid, root)
        currentTarget = nil
    end)

    updateUi()

    return {
        Destroy = function()
            if destroyed then return end
            destroyed = true
            enabled = false
            generation = generation + 1
            local _, humanoid, root = getCharacter()
            stopMovement(humanoid, root)
        end
    }
end

return BlockFactory
