-- Two independent AXAHUB environments. Only wire values cross the test pipe.
local function exchange(m)
    io.write("POST ",m,"\n")
    io.flush()
    -- The in-memory test Worker returns a pre-order stream of typed scalars.
    -- No remote source or JSON is evaluated as Lua.
    local nextToken=assert(io.read()):gmatch("[^|]+")
    local function read(token)
        local k=token:sub(1,1)
        if k=="s" then return token:sub(2) end
        if k=="n" then return assert(tonumber(token:sub(2))) end
        if k=="b" then return token=="btrue" end
        assert(k=="{")
        local result={}
        while true do
            local field=nextToken()
            if field=="}" then return result end
            result[read(field)]=read(nextToken())
        end
    end
    return read(nextToken())
end
local sockets=arg[2]=="ws" and {} or nil
local function client(id)
    local env=setmetatable({arg={"builtin","pair"},pairId=id,pairExchange=exchange,pairSockets=sockets},{__index=_G})
    env._G=env
    return assert(loadfile(arg[1],"t",env))()
end
local a,b=client(1),client(2)
local function advance(n)
    for i=1,n do
        io.write("TICK\n")
        a.step(1)
        b.step(1)
    end
end
a.toggle()
a.house()
advance(24)
assert(a.houseModel() and not b.houseModel())
b.toggle()
advance(30)
assert(a.online() and b.online() and b.houseModel())
b.shoot("rpg",5,6)
advance(arg[2]=="normal" and 65 or 150)
local mask=a.state().kit.items[1].c
assert(mask and mask:find("[1-9a-f]"),"remote impact did not reach house owner")
assert(b.received().kit.items[1].c==mask,"owner damage did not return to shooter")
local replica=b.houseModel()
b.toggle()
advance(20)
assert(not replica.Parent and a.houseModel() and not b.houseModel())
b.toggle()
advance(30)
assert(b.houseModel() and b.received().kit.items[1].c==mask)
b.gear("off")
a.gear("remove")
advance(24)
assert(not b.houseModel())
a.van()
advance(25)
assert(b.vanModel() and b.received().a==1)
a.key("E")
a.clear()
advance(22)
assert(not b.vanModel())
a.move(0,3,-20)
b.peer(0,3,-20)
b.shoot("ak",0,4)
advance(38)
assert(a.state().kit.dead and b.received().kit.dead,"shared elimination")
a.toggle()
advance(25)
assert(not b.online())
b.toggle()
print("PAIR OK")
