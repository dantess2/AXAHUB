-- AXAHUB host integration. Install only for the bundled busikTSK source.
-- The addon gets one fixed endpoint and the current room, never a generic
-- request function or the host's game object.
return function(game, player, performHttp, record, openSocket)
    local http=game:GetService("HttpService")
    local room=string.format("%.0f",game.PlaceId)..":"..game.JobId
    local uid=tostring(player.UserId)
    local domain="axahub-garage-v4.moseevskihnikita0.workers.dev/v4/sync/"
    local garage={Room=room}
    local function checked(body)
        if type(body)~="string" or #body>40960 then return end
        local ok,m=pcall(http.JSONDecode,http,body)
        if not ok or type(m)~="table" or m.sync~=true or m.uid~=uid then return end
        if #body>16384 and not (type(m.state)=="table" and type(m.state.kit)=="table"
            and m.state.kit.v==73 and m.state.kit.build==76) then return end
        if type(m.seq)~="number" or m.seq<1 or m.seq%1~=0 then return end
        return m
    end
    local function send(body)
        return performHttp("https://"..domain.."state","POST",
            {["Accept"]="application/json",["Content-Type"]="application/json",["Cache-Control"]="no-store"},body)
    end
    function garage:Exchange(body)
        if record.Destroying then return end
        local m=checked(body)
        if not m or m.room~=room or m.leave or type(m.state)~="table" then return end
        return send(body)
    end
    -- Cleanup cancels addon threads before calling its cleanup callbacks.
    -- Only a fixed leave message can finish in a host-owned task.
    function garage:Leave(body,relay)
        local m=checked(body)
        if not m or m.leave~=true or m.state~=nil then return end
        if relay then
            local rf=game:GetService("ReplicatedStorage"):FindFirstChild("AXAHUB_Garage71")
            if rf and rf:IsA("RemoteFunction") then
                task.spawn(function() pcall(function() rf:InvokeServer(body) end) end)
            end
        elseif m.room==room then
            task.spawn(function() pcall(send,body) end)
        end
    end
    if type(openSocket)=="function" then
        function garage:Open()
            if record.Destroying then return end
            return openSocket("wss://"..domain.."live?room="..room)
        end
    end
    return garage
end
