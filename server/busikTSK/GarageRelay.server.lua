-- Optional bridge for an experience you own. Install in ServerScriptService and
-- enable HTTP requests. All participants share one outbound poll per server tick.
local Http=game:GetService("HttpService")
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local url="https://axahub-garage-v4.moseevskihnikita0.workers.dev/v4/batch"
if not Http.HttpEnabled or game.JobId=="" or Storage:FindFirstChild("AXAHUB_Garage4") then return end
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
bridge.OnServerInvoke=function(player,body)
    if type(body)~="string" or #body>2000 then return end
    local c=clients[player] or joined(player)
    local now=os.clock()
    if now-c.at<.12 then return end
    c.at=now
    local ok,m=pcall(Http.JSONDecode,Http,body)
    if not ok or type(m)~="table" or (m.leave~=true and type(m.state)~="table") then return end
    -- Never accept a player ID, server, destination or URL from a client.
    c.leave=m.leave==true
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
        if ok and type(result)=="string" and #result<100000 then
            reply,lastOK,delay=result,os.clock(),.19
        else
            delay=math.min(4,delay*2)
        end
    end
end
