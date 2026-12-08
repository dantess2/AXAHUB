local TurkeyEventAddon = {}

function TurkeyEventAddon.Init(api)
    if type(api) ~= "table" or type(api.CreateTab) ~= "function" or type(api.CreateToggle) ~= "function" or type(api.CreateLabel) ~= "function" then
        error("AXAHUB Addon API is unavailable")
    end

    local Players = game:GetService("Players")
    local PathfindingService = game:GetService("PathfindingService")
    local RunService = game:GetService("RunService")
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Players.LocalPlayer

    local TAB_ID = "TurkeyEvent"
    local BOSS_MESH_ID = "14568823781"
    local BOSS_PART_NAME = "UpperTorso"
    local BOSS_PARENT_NAME = "TurkeyRig"
    local SNOW_NAME = "Snowflake"
    local SNOW_FOLDER_NAME = "EventPickups"
    local PICKUP_DISTANCE = 7
    local ARRIVAL_DISTANCE = 3
    local BOSS_CLOSE_DISTANCE = 4.2
    local BOSS_RESUME_DISTANCE = 6.2
    local BOSS_STANDOFF_DISTANCE = 3.4
    local BOSS_REPLAN_INTERVAL = 1.05
    local BOSS_REPLAN_DRIFT = 2.25
    local BOSS_MAX_PATH_FAILURES = 8
    local ATTACK_INTERVAL = 0.28
    local COUNTER_KEY = "turkey_event_total_spawns"

    local autoSnowEnabled = false
    local autoKillEnabled = false
    local destroyed = false
    local sessionSpawns = 0
    local totalSpawns = math.max(0, math.floor(tonumber(api:LoadData(COUNTER_KEY)) or 0))
    local totalCollected = math.max(0, math.floor(tonumber(api:LoadData("total_collected")) or 0))
    local runCollected = 0
    local snowToggle = nil
    local bossToggle = nil
    local statsLabel = nil
    local snowTotalLabel = nil
    local snowRunLabel = nil
    local toggleRow = nil
    local autoRotateHumanoid = nil
    local autoRotateOriginal = nil
    local folders = {}
    local watchedFolders = {}
    local candidates = {}
    local retryAfter = {}
    local currentTarget = nil
    local targetLost = false
    local bossCandidates = {}
    local bossAliveStates = {}

    local function getCharacter()
        local character = LocalPlayer and LocalPlayer.Character
        if not character then
            return nil, nil, nil
        end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then
            return character, nil, nil
        end
        return character, humanoid, root
    end

    local function horizontalDistance(a, b)
        return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
    end

    local function safeIsDescendantOf(instance, ancestor)
        local ok, result = pcall(function()
            return instance ~= nil and instance:IsDescendantOf(ancestor)
        end)
        return ok and result == true
    end

    local function setAutoRotate(humanoid, value)
        if not humanoid or not humanoid.Parent then
            return
        end
        if autoRotateHumanoid ~= humanoid then
            autoRotateHumanoid = humanoid
            autoRotateOriginal = humanoid.AutoRotate
        end
        pcall(function()
            humanoid.AutoRotate = value == true
        end)
    end

    local function restoreAutoRotate(humanoid)
        if not humanoid or not humanoid.Parent then
            return
        end
        if autoRotateHumanoid == humanoid and autoRotateOriginal ~= nil then
            pcall(function()
                humanoid.AutoRotate = autoRotateOriginal
            end)
            autoRotateHumanoid = nil
            autoRotateOriginal = nil
        end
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

    local function updateSnowUi()
        if destroyed then
            return
        end
        if snowTotalLabel then
            api:UpdateControl("snowflake_total", {Text = "Total: " .. tostring(totalCollected)})
        end
        if snowRunLabel then
            api:UpdateControl("snowflake_run", {Text = "Run: " .. tostring(runCollected)})
        end
    end

    local function updateBossUi()
        if destroyed or not statsLabel then
            return
        end
        api:UpdateControl("boss_spawn_stats", {
            Text = "Boss: Session " .. tostring(sessionSpawns) .. " | All-time " .. tostring(totalSpawns)
        })
    end

    local function findBossModel(part)
        local cursor = part and part.Parent
        while cursor and cursor ~= Workspace do
            if cursor:IsA("Model") then
                local humanoid = cursor:FindFirstChildOfClass("Humanoid")
                if not humanoid then
                    humanoid = cursor:FindFirstChildWhichIsA("Humanoid", true)
                end
                if humanoid then
                    return cursor, humanoid
                end
            end
            cursor = cursor.Parent
        end
        return nil, nil
    end

    local function readBoss(part)
        if not part or not part.Parent then
            return nil
        end
        local ok, result = pcall(function()
            if not part:IsA("MeshPart") or part.Name ~= BOSS_PART_NAME then
                return nil
            end
            if part.Parent.Name ~= BOSS_PARENT_NAME then
                return nil
            end
            if tostring(part.MeshId):match("(%d+)") ~= BOSS_MESH_ID then
                return nil
            end
            if not part:IsDescendantOf(Workspace) then
                return nil
            end
            local model, humanoid = findBossModel(part)
            if not model or not humanoid then
                return nil
            end
            local root = model:FindFirstChild("HumanoidRootPart")
            if not root or not root:IsA("BasePart") then
                root = model.PrimaryPart
            end
            if not root or not root:IsA("BasePart") then
                root = part
            end
            return {
                Part = part,
                Model = model,
                Humanoid = humanoid,
                Root = root
            }
        end)
        return ok and result or nil
    end

    local function isBossAlive(boss)
        if not boss or not boss.Part or not boss.Model or not boss.Humanoid then
            return false
        end
        local ok, alive = pcall(function()
            return boss.Part.Parent ~= nil
                and boss.Model.Parent ~= nil
                and boss.Part:IsDescendantOf(Workspace)
                and boss.Model:IsDescendantOf(Workspace)
                and boss.Humanoid.Parent ~= nil
                and boss.Humanoid.Health > 0
        end)
        return ok and alive == true
    end

    local function bossWasDefeated(boss)
        if not boss then
            return false
        end
        local ok, defeated = pcall(function()
            return (boss.Humanoid and boss.Humanoid.Parent and boss.Humanoid.Health <= 0)
                or not boss.Model
                or not boss.Model:IsDescendantOf(Workspace)
                or not boss.Part
                or not boss.Part:IsDescendantOf(Workspace)
        end)
        return ok and defeated == true
    end

    local function addBossCandidate(instance)
        if instance and instance:IsA("MeshPart") and instance.Name == BOSS_PART_NAME then
            bossCandidates[instance] = true
        end
    end

    local function updateBossSpawnCounters()
        for part in pairs(bossCandidates) do
            local partExists = part and part.Parent and safeIsDescendantOf(part, Workspace)
            if not partExists then
                local model = findBossModel(part)
                if model and (not model.Parent or not safeIsDescendantOf(model, Workspace)) then
                    bossAliveStates[model] = nil
                end
                bossCandidates[part] = nil
            else
                local boss = readBoss(part)
                if boss then
                    local alive = boss.Humanoid.Health > 0
                    if alive then
                        if bossAliveStates[boss.Model] ~= true then
                            bossAliveStates[boss.Model] = true
                            sessionSpawns = sessionSpawns + 1
                            totalSpawns = totalSpawns + 1
                            pcall(function()
                                api:SaveData(COUNTER_KEY, totalSpawns)
                            end)
                            updateBossUi()
                        end
                    else
                        bossAliveStates[boss.Model] = false
                    end
                end
            end
        end
    end

    local function findNearestBoss(root)
        if not root then
            return nil
        end
        local nearest = nil
        local nearestDistance = math.huge
        for part in pairs(bossCandidates) do
            local boss = readBoss(part)
            if boss and boss.Humanoid.Health > 0 then
                local distance = horizontalDistance(root.Position, boss.Root.Position)
                if distance < nearestDistance then
                    nearest = boss
                    nearestDistance = distance
                end
            elseif not part or not part.Parent then
                bossCandidates[part] = nil
            end
        end
        return nearest
    end

    local function hasLivingBoss()
        for part in pairs(bossCandidates) do
            local boss = readBoss(part)
            if boss and boss.Humanoid.Health > 0 then
                return true
            end
        end
        return false
    end

    local function isSnowflake(instance)
        if not instance or not instance:IsA("MeshPart") or instance.Name ~= SNOW_NAME then
            return false
        end
        return instance.Parent ~= nil and instance.Parent.Name == SNOW_FOLDER_NAME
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
        elseif instance.Name == BOSS_PART_NAME and instance:IsA("MeshPart") then
            addBossCandidate(instance)
        elseif instance.Parent and instance.Parent.Name == "EventPickups" then
            addCandidate(instance)
        end
    end

    api:Connect(Workspace.DescendantAdded, function(instance)
        if instance.Name == "EventPickups" then
            registerFolder(instance)
        elseif instance.Name == BOSS_PART_NAME and instance:IsA("MeshPart") then
            addBossCandidate(instance)
        elseif instance.Parent and instance.Parent.Name == "EventPickups" then
            addCandidate(instance)
        end
    end)

    api:Connect(Workspace.DescendantRemoving, function(instance)
        if currentTarget and (instance == currentTarget or safeIsDescendantOf(currentTarget, instance)) then
            targetLost = true
        end
        if bossCandidates[instance] then
            local model = findBossModel(instance)
            if model and (not model.Parent or not safeIsDescendantOf(model, Workspace)) then
                bossAliveStates[model] = nil
            end
            bossCandidates[instance] = nil
        end
        if instance.Name == "EventPickups" then
            folders[instance] = nil
            watchedFolders[instance] = nil
            for child in pairs(candidates) do
                if child.Parent == instance then
                    removeCandidate(child)
                end
            end
        elseif candidates[instance] then
            removeCandidate(instance)
        end
        for child in pairs(candidates) do
            if safeIsDescendantOf(child, instance) then
                removeCandidate(child)
            end
        end
        for part in pairs(bossCandidates) do
            if safeIsDescendantOf(part, instance) then
                local model = findBossModel(part)
                if model and (not model.Parent or not safeIsDescendantOf(model, Workspace)) then
                    bossAliveStates[model] = nil
                end
                bossCandidates[part] = nil
            end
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
        return wasNear and ok and distance <= PICKUP_DISTANCE
    end

    local function getBossPosition(boss)
        if boss.Root and boss.Root.Parent then
            return boss.Root.Position
        end
        return boss.Part.Position
    end

    local function getBossPathGoal(boss, rootPosition)
        local targetPosition = getBossPosition(boss)
        local offset = Vector3.new(rootPosition.X - targetPosition.X, 0, rootPosition.Z - targetPosition.Z)
        if offset.Magnitude < 0.1 then
            offset = Vector3.new(0, 0, 1)
        end
        return targetPosition + offset.Unit * BOSS_STANDOFF_DISTANCE
    end

    local function faceBoss(boss, humanoid, root)
        if not isBossAlive(boss) or not humanoid or not root then
            return
        end
        setAutoRotate(humanoid, false)
        stopMovement(humanoid, root)
        local targetPosition = boss.Part.Position
        local lookPosition = Vector3.new(targetPosition.X, root.Position.Y, targetPosition.Z)
        if (lookPosition - root.Position).Magnitude > 0.05 then
            pcall(function()
                root.CFrame = CFrame.lookAt(root.Position, lookPosition)
            end)
        end
    end

    local function getEquippedTool(character)
        if not character then
            return nil
        end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") and child.Enabled then
                return child
            end
        end
        return nil
    end

    local function startAttackLoop(boss)
        local active = true
        task.spawn(function()
            while active and not destroyed and autoKillEnabled and isBossAlive(boss) do
                local character = LocalPlayer and LocalPlayer.Character
                local tool = getEquippedTool(character)
                if tool then
                    pcall(function()
                        tool:Activate()
                    end)
                    task.wait(0.06)
                    if tool.Parent == character then
                        pcall(function()
                            tool:Deactivate()
                        end)
                    end
                end
                task.wait(ATTACK_INTERVAL)
            end
        end)
        return function()
            active = false
        end
    end

    local function navigateBoss(boss)
        local failures = 0
        while not destroyed and autoKillEnabled and isBossAlive(boss) do
            local character, humanoid, root = getCharacter()
            if not character or not humanoid or not root then
                task.wait(0.2)
            else
                local targetPosition = getBossPosition(boss)
                local distance = horizontalDistance(root.Position, targetPosition)
                if distance <= BOSS_CLOSE_DISTANCE then
                    stopMovement(humanoid, root)
                    return "arrived"
                end

                setAutoRotate(humanoid, true)
                local plannedGoal = getBossPathGoal(boss, root.Position)
                local plannedTargetPosition = targetPosition
                local planStarted = os.clock()
                local path = PathfindingService:CreatePath({
                    AgentRadius = 2,
                    AgentHeight = 5,
                    AgentCanJump = true,
                    AgentCanClimb = true,
                    WaypointSpacing = 5
                })
                local computeOk = pcall(function()
                    path:ComputeAsync(root.Position, plannedGoal)
                end)

                if not autoKillEnabled or destroyed or not isBossAlive(boss) then
                    stopMovement(humanoid, root)
                    return "cancelled"
                end

                if not computeOk or path.Status ~= Enum.PathStatus.Success then
                    failures = failures + 1
                    if failures >= BOSS_MAX_PATH_FAILURES then
                        stopMovement(humanoid, root)
                        return "unreachable"
                    end
                    task.wait(0.18)
                else
                    failures = 0
                    local waypoints = path:GetWaypoints()
                    local activeWaypointIndex = 1
                    local pathBlocked = false
                    local blockedConnection = path.Blocked:Connect(function(blockedIndex)
                        if blockedIndex >= activeWaypointIndex then
                            pathBlocked = true
                        end
                    end)
                    local needsReplan = false
                    local exitState = nil

                    for waypointIndex = 2, #waypoints do
                        activeWaypointIndex = waypointIndex
                        if destroyed or not autoKillEnabled then
                            exitState = "cancelled"
                            break
                        end
                        if not isBossAlive(boss) then
                            exitState = "lost"
                            break
                        end

                        local currentCharacter, currentHumanoid, currentRoot = getCharacter()
                        if currentCharacter ~= character or not currentHumanoid or not currentRoot then
                            exitState = "retry"
                            break
                        end

                        targetPosition = getBossPosition(boss)
                        distance = horizontalDistance(currentRoot.Position, targetPosition)
                        if distance <= BOSS_CLOSE_DISTANCE then
                            exitState = "arrived"
                            break
                        end

                        local currentGoal = getBossPathGoal(boss, currentRoot.Position)
                        if horizontalDistance(currentGoal, plannedGoal) > BOSS_REPLAN_DRIFT
                            or horizontalDistance(targetPosition, plannedTargetPosition) > BOSS_REPLAN_DRIFT
                            or os.clock() - planStarted >= BOSS_REPLAN_INTERVAL
                            or pathBlocked then
                            needsReplan = true
                            break
                        end

                        local waypoint = waypoints[waypointIndex]
                        local waypointDistance = horizontalDistance(currentRoot.Position, waypoint.Position)
                        if waypointDistance > 2.75 then
                            if waypoint.Action == Enum.PathWaypointAction.Jump then
                                currentHumanoid.Jump = true
                            end
                            currentHumanoid:MoveTo(waypoint.Position)
                            local walkSpeed = math.max(tonumber(currentHumanoid.WalkSpeed) or 16, 8)
                            local deadline = os.clock() + math.clamp(waypointDistance / walkSpeed * 2.4 + 3, 5, 18)
                            local lastProgressAt = os.clock()
                            local lastProgressPosition = currentRoot.Position

                            while os.clock() < deadline do
                                RunService.Heartbeat:Wait()
                                if destroyed or not autoKillEnabled then
                                    exitState = "cancelled"
                                    break
                                end
                                if not isBossAlive(boss) then
                                    exitState = "lost"
                                    break
                                end

                                local updatedCharacter, updatedHumanoid, updatedRoot = getCharacter()
                                if updatedCharacter ~= character or not updatedHumanoid or not updatedRoot then
                                    exitState = "retry"
                                    break
                                end

                                targetPosition = getBossPosition(boss)
                                distance = horizontalDistance(updatedRoot.Position, targetPosition)
                                if distance <= BOSS_CLOSE_DISTANCE then
                                    exitState = "arrived"
                                    break
                                end

                                currentGoal = getBossPathGoal(boss, updatedRoot.Position)
                                if horizontalDistance(currentGoal, plannedGoal) > BOSS_REPLAN_DRIFT
                                    or horizontalDistance(targetPosition, plannedTargetPosition) > BOSS_REPLAN_DRIFT
                                    or os.clock() - planStarted >= BOSS_REPLAN_INTERVAL
                                    or pathBlocked then
                                    needsReplan = true
                                    break
                                end

                                if horizontalDistance(updatedRoot.Position, waypoint.Position) <= 2.75 then
                                    break
                                end

                                local progress = (updatedRoot.Position - lastProgressPosition).Magnitude
                                if progress >= 0.45 then
                                    lastProgressPosition = updatedRoot.Position
                                    lastProgressAt = os.clock()
                                elseif os.clock() - lastProgressAt >= 2.8 then
                                    needsReplan = true
                                    break
                                end
                            end

                            if exitState or needsReplan then
                                break
                            end
                            if os.clock() >= deadline and horizontalDistance(currentRoot.Position, waypoint.Position) > 3.5 then
                                needsReplan = true
                                break
                            end
                        end
                    end

                    blockedConnection:Disconnect()

                    if exitState == "arrived" then
                        stopMovement(humanoid, root)
                        return "arrived"
                    elseif exitState == "lost" then
                        stopMovement(humanoid, root)
                        return "lost"
                    elseif exitState == "cancelled" then
                        stopMovement(humanoid, root)
                        return "cancelled"
                    elseif exitState == "retry" then
                        task.wait(0.2)
                    elseif needsReplan then
                        task.wait(0.04)
                    else
                        local _, updatedHumanoid, updatedRoot = getCharacter()
                        if not updatedHumanoid or not updatedRoot then
                            task.wait(0.2)
                        elseif horizontalDistance(updatedRoot.Position, getBossPosition(boss)) <= BOSS_CLOSE_DISTANCE then
                            stopMovement(updatedHumanoid, updatedRoot)
                            return "arrived"
                        else
                            task.wait(0.04)
                        end
                    end
                end
            end
        end
        stopMovement()
        return "cancelled"
    end

    local function fightBoss(boss)
        local stopAttacking = startAttackLoop(boss)
        local holding = false
        local result = "lost"

        while not destroyed and autoKillEnabled and isBossAlive(boss) do
            local character, humanoid, root = getCharacter()
            if not character or not humanoid or not root then
                task.wait(0.2)
            else
                local distance = horizontalDistance(root.Position, getBossPosition(boss))
                if (holding and distance <= BOSS_RESUME_DISTANCE) or distance <= BOSS_CLOSE_DISTANCE then
                    holding = true
                    faceBoss(boss, humanoid, root)
                    task.wait(0.06)
                else
                    holding = false
                    setAutoRotate(humanoid, true)
                    local navResult = navigateBoss(boss)
                    if navResult == "lost" then
                        result = bossWasDefeated(boss) and "defeated" or "lost"
                        break
                    elseif navResult == "cancelled" then
                        result = "cancelled"
                        break
                    elseif navResult == "unreachable" or navResult == "retry" then
                        task.wait(0.3)
                    end
                end
            end
        end

        if bossWasDefeated(boss) then
            if boss.Model then
                bossAliveStates[boss.Model] = false
            end
            result = "defeated"
        elseif not autoKillEnabled or destroyed then
            result = "cancelled"
        end

        stopAttacking()
        local _, humanoid, root = getCharacter()
        stopMovement(humanoid, root)
        restoreAutoRotate(humanoid)
        return result
    end

    local function computeSnowPath(root, character, target)
        local targetPosition = target.Position
        local function attempt(goal, radius)
            local path = PathfindingService:CreatePath({
                AgentRadius = radius,
                AgentHeight = 5,
                AgentCanJump = true,
                AgentCanClimb = true,
                WaypointSpacing = 3
            })
            local ok = pcall(function()
                path:ComputeAsync(root.Position, goal)
            end)
            if not ok or path.Status ~= Enum.PathStatus.Success then
                return nil, nil
            end
            local waypoints = path:GetWaypoints()
            if type(waypoints) ~= "table" or #waypoints == 0 then
                return nil, nil
            end
            return path, waypoints
        end

        local path, waypoints = attempt(targetPosition, 1.5)
        if path then
            return path, waypoints
        end

        for _, radius in ipairs({1.8, 2.5, 3.2}) do
            for index = 0, 7 do
                local angle = math.pi * 2 * index / 8
                local goal = targetPosition + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
                path, waypoints = attempt(goal, 1.35)
                if path then
                    return path, waypoints
                end
            end
        end

        return nil, nil
    end

    local function recoverSnowRoute(character, humanoid, root, target, lastPosition, wasNear)
        if not character or not humanoid or not root or not target or not isAvailable(target) then
            return "lost"
        end

        local targetOffset = Vector3.new(target.Position.X - root.Position.X, 0, target.Position.Z - root.Position.Z)
        local forward = targetOffset.Magnitude > 0.1 and targetOffset.Unit or Vector3.new(0, 0, -1)
        local side = Vector3.new(-forward.Z, 0, forward.X)
        local offsets = {
            side * 5,
            -side * 5,
            (forward + side).Unit * 6,
            (forward - side).Unit * 6,
            -forward * 4,
            side * 8,
            -side * 8
        }

        local bestPath = nil
        local bestWaypoints = nil
        local bestScore = math.huge

        for _, offset in ipairs(offsets) do
            if destroyed or not autoSnowEnabled then
                return "stopped"
            end
            if autoKillEnabled and hasLivingBoss() then
                return "boss"
            end
            local goal = root.Position + offset
            local path = PathfindingService:CreatePath({
                AgentRadius = 1.25,
                AgentHeight = 5,
                AgentCanJump = true,
                AgentCanClimb = true,
                WaypointSpacing = 2.5
            })
            local ok = pcall(function()
                path:ComputeAsync(root.Position, goal)
            end)
            if ok and path.Status == Enum.PathStatus.Success then
                local waypoints = path:GetWaypoints()
                if #waypoints > 1 then
                    local length = 0
                    for index = 2, #waypoints do
                        length = length + (waypoints[index].Position - waypoints[index - 1].Position).Magnitude
                    end
                    local remaining = horizontalDistance(waypoints[#waypoints].Position, target.Position)
                    local direction = Vector3.new(offset.X, 0, offset.Z)
                    local backwardPenalty = direction:Dot(forward) < -0.35 and 7 or 0
                    local score = length + remaining * 0.25 + backwardPenalty
                    if score < bestScore then
                        bestScore = score
                        bestPath = path
                        bestWaypoints = waypoints
                    end
                end
            end
        end

        if not bestPath or not bestWaypoints then
            return "stuck"
        end

        local startPosition = root.Position
        local pathBlocked = false
        local activeWaypointIndex = 1
        local blockedConnection = bestPath.Blocked:Connect(function(blockedIndex)
            if blockedIndex >= activeWaypointIndex then
                pathBlocked = true
            end
        end)
        local result = "moved"

        for waypointIndex = 2, #bestWaypoints do
            activeWaypointIndex = waypointIndex
            if destroyed or not autoSnowEnabled then
                result = "stopped"
                break
            end
            if autoKillEnabled and hasLivingBoss() then
                result = "boss"
                break
            end
            if not isAvailable(target) or targetLost then
                result = targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
                break
            end

            local currentCharacter, currentHumanoid, currentRoot = getCharacter()
            if currentCharacter ~= character or currentHumanoid ~= humanoid or not currentRoot then
                result = "retry"
                break
            end

            local waypoint = bestWaypoints[waypointIndex]
            local distance = horizontalDistance(currentRoot.Position, waypoint.Position)
            if distance > 2.2 then
                if waypoint.Action == Enum.PathWaypointAction.Jump then
                    currentHumanoid.Jump = true
                end
                currentHumanoid:MoveTo(waypoint.Position)
                local speed = math.max(tonumber(currentHumanoid.WalkSpeed) or 16, 8)
                local deadline = os.clock() + math.clamp(distance / speed * 2.2 + 2.5, 4, 10)
                local progressPosition = currentRoot.Position
                local progressAt = os.clock()

                while os.clock() < deadline do
                    RunService.Heartbeat:Wait()
                    if destroyed or not autoSnowEnabled then
                        result = "stopped"
                        break
                    end
                    if autoKillEnabled and hasLivingBoss() then
                        result = "boss"
                        break
                    end
                    if not isAvailable(target) or targetLost then
                        result = targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
                        break
                    end

                    local updatedCharacter, updatedHumanoid, updatedRoot = getCharacter()
                    if updatedCharacter ~= character or updatedHumanoid ~= humanoid or not updatedRoot then
                        result = "retry"
                        break
                    end
                    if pathBlocked then
                        result = "stuck"
                        break
                    end
                    if horizontalDistance(updatedRoot.Position, waypoint.Position) <= 2.2 then
                        break
                    end
                    local progress = (updatedRoot.Position - progressPosition).Magnitude
                    if progress >= 0.4 then
                        progressPosition = updatedRoot.Position
                        progressAt = os.clock()
                    elseif os.clock() - progressAt >= 2 then
                        result = "stuck"
                        break
                    end
                end

                if result ~= "moved" then
                    break
                end
                if os.clock() >= deadline
                    and horizontalDistance(currentRoot.Position, waypoint.Position) > 3 then
                    result = "stuck"
                    break
                end
            end
        end

        blockedConnection:Disconnect()
        local _, _, currentRoot = getCharacter()
        if result == "moved" and currentRoot and (currentRoot.Position - startPosition).Magnitude < 1.5 then
            return "stuck"
        end
        return result
    end

    local function moveToTarget(target)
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
        local wasNear = (root.Position - lastPosition).Magnitude <= PICKUP_DISTANCE
        local replanFailures = 0
        local recoveryAttempts = 0
        local maxReplanFailures = 8

        while autoSnowEnabled and not destroyed do
            if autoKillEnabled and hasLivingBoss() then
                stopMovement(humanoid, root)
                return "boss"
            end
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
            if targetDistance <= PICKUP_DISTANCE then
                wasNear = true
            end

            local path, waypoints = computeSnowPath(root, character, target)
            if not path then
                replanFailures = replanFailures + 1
                stopMovement(humanoid, root)
                if replanFailures >= 2 and recoveryAttempts < 4 then
                    recoveryAttempts = recoveryAttempts + 1
                    local recoveryResult = recoverSnowRoute(character, humanoid, root, target, lastPosition, wasNear)
                    if recoveryResult == "boss" or recoveryResult == "stopped" or recoveryResult == "retry"
                        or recoveryResult == "lost" or recoveryResult == "collected" then
                        return recoveryResult
                    elseif recoveryResult == "moved" then
                        replanFailures = 0
                    end
                end
                if replanFailures >= maxReplanFailures then
                    return "stuck"
                end
                task.wait(math.min(0.2 + replanFailures * 0.12, 0.9))
            else
                local activeWaypointIndex = 1
                local pathBlocked = false
                local blockedConnection = path.Blocked:Connect(function(blockedIndex)
                    if blockedIndex >= activeWaypointIndex then
                        pathBlocked = true
                    end
                end)
                local needsReplan = false
                local reachedTarget = false
                local terminalResult = nil

                for waypointIndex = 2, #waypoints do
                    activeWaypointIndex = waypointIndex
                    if destroyed or not autoSnowEnabled then
                        terminalResult = "stopped"
                        break
                    end
                    if autoKillEnabled and hasLivingBoss() then
                        terminalResult = "boss"
                        break
                    end
                    if not isAvailable(target) or targetLost then
                        terminalResult = targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
                        break
                    end

                    local currentCharacter, currentHumanoid, currentRoot = getCharacter()
                    if currentCharacter ~= character or not currentHumanoid or not currentRoot then
                        terminalResult = "retry"
                        break
                    end

                    lastPosition = target.Position
                    targetDistance = horizontalDistance(currentRoot.Position, lastPosition)
                    if targetDistance <= ARRIVAL_DISTANCE then
                        reachedTarget = true
                        break
                    end

                    if pathBlocked then
                        needsReplan = true
                        break
                    end

                    local waypoint = waypoints[waypointIndex]
                    local waypointDistance = horizontalDistance(currentRoot.Position, waypoint.Position)
                    if waypointDistance > 2.1 then
                        if waypoint.Action == Enum.PathWaypointAction.Jump then
                            currentHumanoid.Jump = true
                        end

                        currentHumanoid:MoveTo(waypoint.Position)
                        local walkSpeed = math.max(tonumber(currentHumanoid.WalkSpeed) or 16, 8)
                        local deadline = os.clock() + math.clamp(waypointDistance / walkSpeed * 2.4 + 4, 6, 24)
                        local lastProgressAt = os.clock()
                        local lastProgressPosition = currentRoot.Position

                        while os.clock() < deadline do
                            RunService.Heartbeat:Wait()
                            if destroyed or not autoSnowEnabled then
                                terminalResult = "stopped"
                                break
                            end
                            if autoKillEnabled and hasLivingBoss() then
                                terminalResult = "boss"
                                break
                            end
                            if not isAvailable(target) or targetLost then
                                terminalResult = targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
                                break
                            end

                            local updatedCharacter, updatedHumanoid, updatedRoot = getCharacter()
                            if updatedCharacter ~= character or not updatedHumanoid or not updatedRoot then
                                terminalResult = "retry"
                                break
                            end

                            lastPosition = target.Position
                            targetDistance = horizontalDistance(updatedRoot.Position, lastPosition)
                            if targetDistance <= PICKUP_DISTANCE then
                                wasNear = true
                            end
                            if targetDistance <= ARRIVAL_DISTANCE then
                                reachedTarget = true
                                break
                            end
                            if pathBlocked then
                                needsReplan = true
                                break
                            end
                            if horizontalDistance(updatedRoot.Position, waypoint.Position) <= 2.1 then
                                break
                            end

                            local progress = (updatedRoot.Position - lastProgressPosition).Magnitude
                            if progress >= 0.35 then
                                lastProgressPosition = updatedRoot.Position
                                lastProgressAt = os.clock()
                            elseif os.clock() - lastProgressAt >= 2.4 then
                                needsReplan = true
                                break
                            end
                        end

                        if terminalResult or needsReplan or reachedTarget then
                            break
                        end
                        if os.clock() >= deadline
                            and horizontalDistance(currentRoot.Position, waypoint.Position) > 3 then
                            needsReplan = true
                            break
                        end
                    end
                end

                blockedConnection:Disconnect()

                if terminalResult then
                    stopMovement(humanoid, root)
                    return terminalResult
                end

                local _, currentHumanoid, currentRoot = getCharacter()
                if not currentHumanoid or not currentRoot then
                    stopMovement(humanoid, root)
                    return "retry"
                end

                if reachedTarget or horizontalDistance(currentRoot.Position, target.Position) <= ARRIVAL_DISTANCE then
                    local pickupDeadline = os.clock() + 2.2
                    while autoSnowEnabled and not destroyed and os.clock() < pickupDeadline do
                        RunService.Heartbeat:Wait()
                        if autoKillEnabled and hasLivingBoss() then
                            stopMovement(currentHumanoid, currentRoot)
                            return "boss"
                        end
                        if not isAvailable(target) or targetLost then
                            stopMovement(currentHumanoid, currentRoot)
                            return targetWasCollected(target, lastPosition, wasNear) and "collected" or "lost"
                        end
                        if character ~= LocalPlayer.Character or not currentHumanoid.Parent or currentHumanoid.Health <= 0 then
                            stopMovement(currentHumanoid, currentRoot)
                            return "retry"
                        end
                        lastPosition = target.Position
                        if horizontalDistance(currentRoot.Position, lastPosition) > PICKUP_DISTANCE then
                            break
                        end
                    end
                    stopMovement(currentHumanoid, currentRoot)
                    return autoSnowEnabled and not destroyed and "reached" or "stopped"
                end

                if needsReplan or not reachedTarget then
                    replanFailures = replanFailures + 1
                    if replanFailures >= 2 and recoveryAttempts < 4 then
                        recoveryAttempts = recoveryAttempts + 1
                        local recoveryResult = recoverSnowRoute(character, currentHumanoid, currentRoot, target, lastPosition, wasNear)
                        if recoveryResult == "boss" or recoveryResult == "stopped" or recoveryResult == "retry"
                            or recoveryResult == "lost" or recoveryResult == "collected" then
                            stopMovement(currentHumanoid, currentRoot)
                            return recoveryResult
                        elseif recoveryResult == "moved" then
                            replanFailures = 0
                        end
                    end
                    if replanFailures >= maxReplanFailures then
                        stopMovement(currentHumanoid, currentRoot)
                        return "stuck"
                    end
                    task.wait(math.min(0.1 + replanFailures * 0.08, 0.7))
                end
            end
        end

        stopMovement(humanoid, root)
        return "stopped"
    end

    local function recordCollection()
        totalCollected = totalCollected + 1
        runCollected = runCollected + 1
        pcall(function()
            api:SaveData("total_collected", totalCollected)
        end)
        updateSnowUi()
    end

    local function collectSnowflake(target)
        if not autoSnowEnabled or not isAvailable(target) then
            return "lost"
        end
        local result = moveToTarget(target)
        currentTarget = nil
        targetLost = false
        if result == "collected" then
            removeCandidate(target)
            return "collected"
        end
        if result == "boss" or result == "stopped" then
            return result
        end
        if result == "lost" then
            removeCandidate(target)
            return "lost"
        end
        if result ~= "reached" then
            retryAfter[target] = os.clock() + (result == "stuck" and 9 or 2.2)
            return "retry"
        end
        retryAfter[target] = os.clock() + 2.2
        return "retry"
    end

    local function worker()
        while not destroyed do
            local ok = pcall(function()
                updateBossSpawnCounters()
                local _, humanoid, root = getCharacter()
                if not humanoid or not root then
                    task.wait(0.25)
                    return
                end

                if autoKillEnabled then
                    local boss = findNearestBoss(root)
                    if boss then
                        fightBoss(boss)
                        return
                    end
                end

                if autoSnowEnabled then
                    local target = findNearest(root)
                    if target then
                        local result = collectSnowflake(target)
                        if result == "collected" then
                            recordCollection()
                        elseif result == "lost" or result == "retry" then
                            task.wait(0.1)
                        elseif result == "boss" then
                            task.wait(0.04)
                        end
                    else
                        task.wait(0.25)
                    end
                else
                    task.wait(0.25)
                end
            end)
            if not ok then
                local _, humanoid, root = getCharacter()
                stopMovement(humanoid, root)
                restoreAutoRotate(humanoid)
                task.wait(0.35)
            end
        end
        local _, humanoid, root = getCharacter()
        stopMovement(humanoid, root)
        restoreAutoRotate(humanoid)
    end

    api:CreateTab(TAB_ID, "Turkey Event", "", "BLOCK")

    snowToggle = api:CreateToggle("Auto Snow", false, function(value)
        local nextValue = value == true
        if nextValue and not autoSnowEnabled then
            runCollected = 0
            updateSnowUi()
        end
        autoSnowEnabled = nextValue
        if not nextValue then
            local _, humanoid, root = getCharacter()
            if not autoKillEnabled then
                stopMovement(humanoid, root)
                restoreAutoRotate(humanoid)
            end
        end
    end, {
        Id = "turkey_auto_snow",
        Tab = TAB_ID
    })

    if not snowToggle or not snowToggle.Instance then
        error("Could not create Auto Snow toggle")
    end

    local page = snowToggle.Instance.Parent
    toggleRow = Instance.new("Frame")
    toggleRow.Name = "TurkeyEventToggleRow"
    toggleRow.Size = UDim2.new(1, 0, 0, 54)
    toggleRow.BackgroundTransparency = 1
    toggleRow.BorderSizePixel = 0
    toggleRow.LayoutOrder = 1
    toggleRow.Parent = page

    local rowLayout = Instance.new("UIListLayout")
    rowLayout.FillDirection = Enum.FillDirection.Horizontal
    rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rowLayout.Padding = UDim.new(0, 6)
    rowLayout.Parent = toggleRow

    snowToggle.Instance.Parent = toggleRow
    snowToggle.Instance.Size = UDim2.new(0.5, -3, 1, 0)
    snowToggle.Instance.LayoutOrder = 1

    bossToggle = api:CreateToggle("Auto Boss", false, function(value)
        autoKillEnabled = value == true
        if not autoKillEnabled and not autoSnowEnabled then
            local _, humanoid, root = getCharacter()
            stopMovement(humanoid, root)
            restoreAutoRotate(humanoid)
        end
    end, {
        Id = "turkey_auto_boss",
        Parent = toggleRow
    })

    if not bossToggle or not bossToggle.Instance then
        toggleRow:Destroy()
        error("Could not create Auto Boss toggle")
    end

    bossToggle.Instance.Size = UDim2.new(0.5, -3, 1, 0)
    bossToggle.Instance.LayoutOrder = 2

    snowTotalLabel = api:CreateLabel("Total: " .. tostring(totalCollected), {
        Id = "snowflake_total",
        Tab = TAB_ID
    })
    snowRunLabel = api:CreateLabel("Run: " .. tostring(runCollected), {
        Id = "snowflake_run",
        Tab = TAB_ID
    })
    statsLabel = api:CreateLabel("Boss: Session " .. tostring(sessionSpawns) .. " | All-time " .. tostring(totalSpawns), {
        Id = "boss_spawn_stats",
        Tab = TAB_ID
    })

    if snowTotalLabel then snowTotalLabel.LayoutOrder = 2 end
    if snowRunLabel then snowRunLabel.LayoutOrder = 3 end
    if statsLabel then statsLabel.LayoutOrder = 4 end

    api:OnCharacterAdded(function()
        autoRotateHumanoid = nil
        autoRotateOriginal = nil
    end)

    api:AddCleanup(function()
        if destroyed then
            return
        end
        destroyed = true
        autoSnowEnabled = false
        autoKillEnabled = false
        local _, humanoid, root = getCharacter()
        stopMovement(humanoid, root)
        restoreAutoRotate(humanoid)
        if toggleRow and toggleRow.Parent then
            toggleRow:Destroy()
        end
    end)

    updateSnowUi()
    updateBossUi()
    api:Spawn(worker)

    return {
        Destroy = function()
            if destroyed then
                return
            end
            destroyed = true
            autoSnowEnabled = false
            autoKillEnabled = false
            local _, humanoid, root = getCharacter()
            stopMovement(humanoid, root)
            restoreAutoRotate(humanoid)
            if toggleRow and toggleRow.Parent then
                toggleRow:Destroy()
            end
        end
    }
end

return TurkeyEventAddon
