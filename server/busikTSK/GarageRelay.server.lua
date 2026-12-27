-- Optional bridge for an experience you own. Install in ServerScriptService and
-- enable HTTP requests. All participants share one outbound poll per server tick.
local Http=game:GetService("HttpService")
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local url="https://axahub-garage-v4.moseevskihnikita0.workers.dev/v4/batch"
if not Http.HttpEnabled or not game.JobId:find("[1-9a-fA-F]") or Storage:FindFirstChild("AXAHUB_Garage4") then return end
local room=tostring(game.PlaceId)..":"..game.JobId
local bridge=Instance.new("RemoteFunction")
bridge.Name="AXAHUB_Garage4"
local clients={}
local reply,lastOK=nil,-100
local function joined(player)
    local c={uid=tostring(player.UserId),sid=Http:GenerateGUID(false),seq=0,at=-10}
    clients[player]=c
    return c
end
-- Health changes are exclusive to this experience's server. Never dispatch
-- damage from Cloudflare responses. Both players must have a live garage session.
local function vec(t)
    if type(t)~="table" then return end
    for i=1,3 do
        if type(t[i])~="number" or not (math.abs(t[i])<1000000) then return end
    end
    return Vector3.new(t[1],t[2],t[3])
end
local function actor(player)
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health>0 and root then return char,root,hum end
end
local function combat(player,c,state,now)
    local kit=state.kit
    if type(kit)~="table" or type(kit.life)~="number" or type(kit.seq)~="number"
        or kit.life%1~=0 or kit.life<1 or kit.life>2147483647 or kit.seq%1~=0 or kit.seq<0 then return end
    if not c.serial or c.life~=kit.life then
        c.life,c.serial=kit.life,kit.seq
        return
    end
    if type(kit.shots)~="table" or #kit.shots>6 then return end
    local char,root=actor(player)
    if not char then return end
    for _,s in ipairs(kit.shots) do
        if type(s)=="table" and type(s.n)=="number" and s.n>c.serial and s.n<=kit.seq then
            c.serial=s.n
            local a,z=vec(s.a),vec(s.z)
            if a and z and s.k==4 then
                -- Only the actual transition from a recent flight to the spent
                -- launcher can create splash. Read its type from the old state.
                local last=c.state and c.state.d
                local d=state.d
                local elapsed=now-(c.seen or 0)
                if type(last)=="table" and type(d)=="table" and last.i==d.i and last.m==1 and d.m==2
                    and (last.k==3 or last.k==4) and last.k==d.k and elapsed<1.3 then
                    local origin=vec(last.fly)
                    if origin and (origin-z).Magnitude<10+170*elapsed then
                        local radius=last.k==3 and 16 or 6
                        for victim,dest in pairs(clients) do
                            if not dest.leave and dest.life and now-dest.at<3 then
                                local target,tr,hum=actor(victim)
                                if target then
                                    local delta=tr.Position-z
                                    delta=delta-Vector3.new(0,math.clamp(delta.Y,-2,2),0)
                                    if delta.Magnitude<=radius then
                                        if player==victim then hum.Health=0
                                        else hum:TakeDamage(hum.MaxHealth) end
                                    end
                                end
                            end
                        end
                    end
                end
            elseif a and z and s.s=="user" and type(s.u)=="string" and s.u:match("^%d+$") and #s.u<17 then
                local victim=Players:GetPlayerByUserId(tonumber(s.u))
                local dest=clients[victim]
                local target,tr,hum
                if dest and not dest.leave and now-dest.at<3 and dest.life and dest.life==s.j then
                    target,tr,hum=actor(victim)
                end
                if tr and (tr.Position-z).Magnitude<=5 then
                    local origin,allowed
                    if (s.k==1 or s.k==2 or s.k==3) and player~=victim then
                        local old=c.state and c.state.kit
                        local equipped=kit.w==s.k or (type(old)=="table" and old.w==s.k)
                        origin=root.Position+Vector3.new(0,1.2,0)
                        allowed=equipped and (a-origin).Magnitude<(s.k==3 and 10 or 5)
                            and (z-origin).Magnitude<(s.k==2 and 672 or 895)
                            and now>=(c.nextHit or 0)
                    end
                    if allowed and origin then
                        local ray=RaycastParams.new()
                        ray.FilterType=Enum.RaycastFilterType.Exclude
                        ray.FilterDescendantsInstances=player==victim and {} or {char}
                        local obstruction=workspace:Raycast(origin,z-origin,ray)
                        if not obstruction or obstruction.Instance:IsDescendantOf(target) then
                            c.nextHit=now+(s.k==2 and 2.26 or .095)
                            local function resolve()
                                if clients[victim]==dest and not dest.leave and victim.Character==target
                                    and dest.life==s.j and hum.Parent and (tr.Position-z).Magnitude<6 then
                                    hum:TakeDamage(hum.MaxHealth)
                                end
                            end
                            if s.k==2 then task.delay(math.clamp((z-a).Magnitude/195,.09,3.8),resolve)
                            else resolve() end
                        end
                    end
                end
            end
        end
    end
end

bridge.OnServerInvoke=function(player,body)
    if type(body)~="string" or #body>16384 then return end
    local c=clients[player] or joined(player)
    local now=os.clock()
    if now-c.at<.12 then return end
    c.at=now
    local ok,m=pcall(Http.JSONDecode,Http,body)
    if not ok or type(m)~="table" or (m.leave~=true and type(m.state)~="table") then return end
    -- Never accept a player ID, server, destination or URL from a client.
    c.leave=m.leave==true
    if not c.leave then combat(player,c,m.state,now) end
    c.seen=now
    c.state=m.state
    c.dirty=true
    if reply and now-lastOK<3 then return reply end
    return '{"v":4,"full":false,"peers":[]}'
end
Players.PlayerRemoving:Connect(function(player)
    local c=clients[player]
    if c then c.leave=true c.dirty=true end
end)
bridge.Parent=Storage
local delay=.19
while bridge.Parent do
    task.wait(delay)
    local batch={}
    for player,c in pairs(clients) do
        if os.clock()-c.at>5 then c.leave=true c.dirty=true end
        if c.dirty and #batch<32 then
            c.dirty=false
            c.seq=c.seq+1
            batch[#batch+1]={uid=c.uid,sid=c.sid,seq=c.seq,state=c.state,leave=c.leave}
            if c.leave then clients[player]=nil end
        end
    end
    if #batch>0 then
        local ok,result=pcall(function()
            return Http:PostAsync(url,Http:JSONEncode({room=room,rows=batch}),Enum.HttpContentType.ApplicationJson)
        end)
        if ok and type(result)=="string" and #result<600000 then
            reply,lastOK,delay=result,os.clock(),.19
        else
            delay=math.min(4,delay*2)
        end
    end
end
