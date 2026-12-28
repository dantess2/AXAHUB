-- Client smoke tests with stand-ins for the engine, GUI and transports.
-- Does not model actual rendering, game permissions, latency or avatar physics.
local sin,cos,abs=math.sin,math.cos,math.abs
math.atan2=math.atan
math.clamp=function(x,l,h)return math.min(h,math.max(l,x))end
local vmt={}
local function v(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},vmt) end
function vmt.__add(a,b) return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function vmt.__sub(a,b) return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function vmt.__unm(a)return a*-1 end
function vmt.__mul(a,b) if type(a)=='number' then a,b=b,a end return v(a.X*b,a.Y*b,a.Z*b) end
function vmt.__div(a,b) return a*(1/b) end
function vmt:Dot(b)return self.X*b.X+self.Y*b.Y+self.Z*b.Z end
function vmt:Cross(b)return v(self.Y*b.Z-self.Z*b.Y,self.Z*b.X-self.X*b.Z,self.X*b.Y-self.Y*b.X)end
function vmt:Lerp(b,t)return self+(b-self)*t end
function vmt:__index(k)
 if k=='Magnitude' then return math.sqrt(self:Dot(self)) elseif k=='Unit' then return self/self.Magnitude else return vmt[k] end
end
local cmt={}
local function mat(p,x,y,z)return setmetatable({Position=p,RightVector=x,UpVector=y,LookVector=-z},cmt) end
local function cf(x,y,z)return mat(type(x)=='table' and x or v(x,y,z),v(1),v(0,1),v(0,0,1))end
function cmt:__index(k) if k=='Rotation' then return mat(v(),self.RightVector,self.UpVector,-self.LookVector) end return cmt[k] end
function cmt:VectorToWorldSpace(p)return self.RightVector*p.X+self.UpVector*p.Y-self.LookVector*p.Z end
function cmt:PointToObjectSpace(p)
 local d=p-self.Position
 return v(d:Dot(self.RightVector),d:Dot(self.UpVector),-d:Dot(self.LookVector))
end
function cmt.__mul(a,b)
 if getmetatable(b)==vmt then return a.Position+a:VectorToWorldSpace(b) end
 return mat(a*b.Position,a:VectorToWorldSpace(b.RightVector),a:VectorToWorldSpace(b.UpVector),-a:VectorToWorldSpace(b.LookVector))
end
function cmt.__add(a,b)return mat(a.Position+b,a.RightVector,a.UpVector,-a.LookVector)end
function cmt:Inverse()
 local x,y,z=self.RightVector,self.UpVector,-self.LookVector
 return mat(self:PointToObjectSpace(v()),v(x.X,y.X,z.X),v(x.Y,y.Y,z.Y),v(x.Z,y.Z,z.Z))
end
function cmt:ToObjectSpace(b)return self:Inverse()*b end
function cmt:ToOrientation()return 0,math.atan(-self.LookVector.X,-self.LookVector.Z),0 end
function cmt:Lerp(b,t)return mat(self.Position:Lerp(b.Position,t),b.RightVector,b.UpVector,-b.LookVector)end
local function angles(a,b,c)
 return mat(v(),v(1),v(0,cos(a),sin(a)),v(0,-sin(a),cos(a)))*
 mat(v(),v(cos(b),0,-sin(b)),v(0,1),v(sin(b),0,cos(b)))*
 mat(v(),v(cos(c),sin(c)),v(-sin(c),cos(c)),v(0,0,1))
end
local function look(p,q,u)
 local f=(q-p).Unit
 local r=f:Cross(u or v(0,1))
 if r.Magnitude<.001 then r=v(1) end
 return mat(p,r.Unit,r.Unit:Cross(f),-f)
end
Vector3={new=v}
CFrame={new=cf,identity=cf(),Angles=angles,fromMatrix=mat,fromOrientation=angles,lookAt=look}
Color3={fromRGB=v,new=v}
Vector2={new=v}
UDim2={new=function(a,b,c,d)return v(a+b,c+d)end,fromScale=v,fromOffset=v}
UDim={new=v}
ColorSequence={new=function(a)return a end}
RaycastParams={new=function()return {}end}
OverlapParams=RaycastParams
Enum=setmetatable({},{__index=function(t,k) local u=setmetatable({},{__index=function(_,s)return k..s end}) t[k]=u return u end})
local function signal()
 local t={}
 function t:Connect(fn)self[#self+1]=fn;return {Disconnect=function()end} end
 function t:fire(...)for _,cb in ipairs(self)do cb(...) end end
 return t
end
local methods={}
local mt={}
local function obj(k,name,parent)
 local o=setmetatable({ClassName=k,Name=name or k,children={},CFrame=cf(),Size=v(1,1,1),Transparency=0,LocalTransparencyModifier=0,AbsoluteSize=v(290,200),Visible=true},mt)
 o.Parent=parent
 return o
end
function mt:__index(k)
 if k=="Parent" then return rawget(self,"_p") end
 if k=="Position" then return self.CFrame.Position end
 if k=="Unequipped" or k=="Equipped" or k=="Activated" or k=="InputBegan" or k=="InputEnded" or k=="DescendantAdded" or k=="DescendantRemoving" or k=="CharacterRemoving" or k=="RenderStepped" or k=="MenuOpened" or k=="MenuClosed" then self[k]=signal() return self[k] end
 return methods[k]
end
function mt:__newindex(k,a)
 if k=='Parent' then
 if self._p then self._p.children[self]=nil end
 rawset(self,'_p',a)
 if a then a.children[self]=true end
 else rawset(self,k,a)end
end
function methods:GetChildren()local t={}for c in pairs(self.children) do t[#t+1]=c end return t end
function methods:GetDescendants()
 local t=self:GetChildren()
 local n=#t
 for i=1,n do for _,c in ipairs(t[i]:GetDescendants())do t[#t+1]=c end end
 return t
end
function methods:FindFirstChild(n)for c in pairs(self.children)do if c.Name==n then return c end end end
function methods:FindFirstChildOfClass(k)for c in pairs(self.children)do if c.ClassName==k then return c end end end
function methods:IsA(k)return self.ClassName==k or k=='BasePart' and (self.ClassName=='Part' or self.ClassName=='WedgePart') end
function methods:ScaleTo(scale)
 local frame=self.WorldPivot
 local factor=scale/(self.ModelScale or 1)
 self.ModelScale=scale
 local function resized(at)
    return cf(frame.Position+(at.Position-frame.Position)*factor)*at.Rotation
 end
 for _,p in ipairs(self:GetDescendants()) do
    if p:IsA('BasePart') then p.Size=p.Size*factor p.CFrame=resized(p.CFrame)
    elseif p.WorldPivot then p.WorldPivot=resized(p.WorldPivot) end
 end
end
function methods:PivotTo(frame)
 local change=frame*(self.WorldPivot or cf()):Inverse()
 for _,p in ipairs(self:GetDescendants()) do
    if p:IsA('BasePart') then p.CFrame=change*p.CFrame
    elseif p.WorldPivot then p.WorldPivot=change*p.WorldPivot end
 end
 self.WorldPivot=frame
end
function methods:Destroy()self.Parent=nil self.dead=true for _,p in ipairs(self:GetChildren())do p:Destroy()end end
function methods:GetPropertyChangedSignal()return signal()end
function methods:Play()self.IsPlaying=true end
function methods:Stop()self.IsPlaying=false end
function methods:Move(v) self.command=v end
Instance={new=obj}
task={wait=function()end,spawn=function(fn)fn()end}
workspace=obj("Workspace")
workspace.FallenPartsDestroyHeight=-500
local cam=obj("Camera","Camera",workspace)
workspace.CurrentCamera=cam
cam.ViewportSize=v(1920,1080)
cam.CameraType="Custom"
cam.Focus=cf()
cam.FieldOfView=70
cam.CFrame=cf(0,6,9)
function cam:ViewportPointToRay(x,y)
 local d=self.CFrame.LookVector+self.CFrame.RightVector*((x-960)/770)+self.CFrame.UpVector*((540-y)/770)
 return {Origin=self.CFrame.Position,Direction=d.Unit}
end
local surface=obj("Part")
surface.CanCollide=true
local function cast(p,d,h)
 local y=p.Y-h
 if d.Y<0 and y>=0 and y+d.Y<=0 then
    local q=p+d*(-y/d.Y)
    return setmetatable({Normal=v(0,1),Position=v(q.X,0,q.Z),Distance=d.Magnitude*(-y/d.Y),Instance=surface},
        {__index=function(_,k)error("Unknown RaycastResult field "..k)end})
 end
end
function workspace:Raycast(p,d)return cast(p,d,0)end
function workspace:Blockcast(frame,size,d)return cast(frame.Position,d,size.Y/2)end
function workspace:GetPartBoundsInBox()return {}end
local run,input,players,http=obj("RunService"),obj("Input"),obj("Players"),obj("HTTP")
local keys={}
function input:IsKeyDown(k)return keys[k] end
function input:GetFocusedTextBox()return nil end
function input:GetMouseLocation()return self.mouse or v(960,540)end
function input:GetMouseDelta()return v()end
function input:IsMouseButtonPressed()return false end
input.MouseEnabled=true input.KeyboardEnabled=true
input.TouchEnabled=true input.InputChanged=signal()
function http:GenerateGUID()return string.rep("a",32)end
local data={}
-- A real JSON stream lets the Worker validate the packets produced by the
-- simulation (the mock transport below passes Lua tables by reference).
local capture=arg[3] and assert(io.open(arg[3],"w"))
local function json(x)
    if type(x)=="string" then return string.format("%q",x) end
    if type(x)~="table" then return tostring(x) end
    local out={}
    if #x>0 then
        for _,value in ipairs(x) do out[#out+1]=json(value) end
        return "["..table.concat(out,",").."]"
    end
    for key,value in pairs(x) do out[#out+1]=json(key)..":"..json(value) end
    return "{"..table.concat(out,",").."}"
end
function http:JSONDecode(body)
    if data[body] then return data[body] end
    if #body>1000 then return dofile("glb.lua") end
    error("unrecognized packet")
end
function http:JSONEncode(t)
    local kit=t.state and t.state.kit
    local large=kit and (kit.compact or (kit.items and #kit.items>120))
    local k=large and json(t) or tostring(t)
    data[k]=t
    return k
end
game={RunService=run,Players=players,UserInputService=input,HttpService=http,PlaceId=123,JobId=string.rep("a",36)}
function game:GetService(k)return self[k]end
function players:GetPlayerByUserId(id)return self[id]end
function players:GetPlayers()return self:GetChildren()end
input.InputChanged=signal()
local function player(id)
 local p=obj("Player","User",players)
 p.UserId=id players[id]=p
 p.CameraMinZoomDistance=1 p.CameraMaxZoomDistance=40
 local char=obj("Model","Avatar",workspace)
 p.Character=char
 local root=obj("Part","HumanoidRootPart",char)
 root.Size=v(2,2,1) root.CFrame=cf(0,3,0) root.Anchored=false
 local hum=obj("Humanoid","Humanoid",char)
 hum.HipHeight=2 hum.CameraOffset=v() hum.WalkSpeed=16 hum.FloorMaterial="Ground" hum.MoveDirection=v() hum.Health=100 hum.AutoRotate=true hum.RigType="R15"
 for _,n in ipairs({"Head","UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftHand","RightHand","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot"})do obj("Part",n,char).CFrame=cf(0,3,0) end
 return p,root,hum
end
local user,root,hum=player(pairId or 1)
local other=player(pairId==2 and 1 or 2)
local bag=obj("Backpack","Backpack",user)
players.LocalPlayer=user
local api={Colors={Accent=v(),Muted=v()},ui={},cleanup={},Garage={}}
local peerState,leaves=nil,0
local own
local lastImpact,forceHit
function api.Garage:Exchange(body)
 local m=http:JSONDecode(body)
 assert(m.sync==true and m.room=="123:"..string.rep("a",36))
 if m.leave then leaves=leaves+1 end
 own=m.state
 if capture and own then capture:write(json(m),"\n") end
 if own and own.e and own.e.to and peerState then
    lastImpact=own.e
    peerState.v.h=own.e.h
 end
 if own and own.v and forceHit then
    own.v.h={0,2,0,0,1,0}
    forceHit=false
 end
 local peers={{uid="1",state=own}}
 if peerState then peers[2]={uid="2",state=peerState} end
 return http:JSONEncode({v=4,full=true,peers=peers})
end
function api:GetLanguage()return 'ru'end
function api:LoadData()return {soundLevel=1}end
function api:SaveData()end
function api:GetPlayerGui()return workspace end
function api:Spawn(fn)fn()end
function api:CreateLabel(s,opts)local o=obj('TextLabel')self.ui[opts.Id]=o return o end
function api:CreateButton(s,cb,opts)local o=self:CreateLabel(s,opts)o.cb=cb return o end
function api:CreateDropdown(s,n,d,cb,opts)local o=self:CreateButton(s,cb,opts)o.Set=function()end return o end
function api:AddCleanup(fn)table.insert(self.cleanup,fn)end
function api:Connect(e,f)e:Connect(f)end
function api:Notify(s,l)print("NOTICE",s,l)if l=="error" or l=="warning" then self.err=s end end
function api:SetInputInterceptor(f)self.key=function(k)return f({KeyCode=Enum.KeyCode[k]},false)end end
if arg[1]=="glb" then api.Assets={LoadTCKModel=function()return io.open('TCK_Models.glb','rb'):read('*a'),'disk'end}end
-- Simulate the restricted host, including the production garage adapter.
local exchange=api.Garage.Exchange
local function trackPeer(snap,uid)
    for _,row in ipairs(snap.peers or {}) do
        if row.uid~=uid and not row.same then
            local k=row.state.kit
            if k and k.partial then k.items=peerState.kit.items end
            peerState=row.state
        end
    end
end
local function open(url)
    assert(url=="wss://axahub-garage-v4.moseevskihnikita0.workers.dev/v4/sync/live?room=123:"..game.JobId)
    local s={OnMessage=signal(),OnClose=signal()}
    if pairSockets then
        local uid=tostring(pairId)
        pairSockets[uid]=function(packet)
            trackPeer(packet,uid)
            s.OnMessage:fire(http:JSONEncode(packet))
        end
    end
    function s:Send(data)
        if not pairSockets then self.OnMessage:fire(exchange(nil,data)) return end
        local m=http:JSONDecode(data)
        local outgoing=pairExchange(json(m))
        if m.reuse then m.state.kit.items=own.kit.items end
        own=m.state
        for _,dest in ipairs(outgoing) do pairSockets[dest.id](dest.packet) end
    end
    function s:Close()self.OnClose:fire()end
    return s
end
local function post(url,method,headers,body)
    assert(url=="https://axahub-garage-v4.moseevskihnikita0.workers.dev/v4/sync/state")
    assert(method=="POST" and headers["Content-Type"]=="application/json")
    if pairExchange then
        local m=http:JSONDecode(body)
        local snap=pairExchange(json(m))
        if m.reuse then m.state.kit.items=own.kit.items end
        own=m.state
        trackPeer(snap,m.uid)
        return http:JSONEncode(snap)
    end
    return exchange(nil,body)
end
api.Garage=nil
if arg[2]~="offline" then
    api.Garage=assert(loadfile("bridge.lua","t",_G))()(game,user,post,{},(arg[2]=="ws" or pairSockets) and open or nil)
    assert(not api.Garage:Exchange(http:JSONEncode({sync=true,room="other",uid="1",state={},seq=1})))
end
local env={game={GetService=function(_,k)return game:GetService(k)end},workspace=workspace,os={clock=os.clock}}
for key in ("assert error ipairs next pairs pcall xpcall select tonumber tostring type typeof unpack math string table Instance Enum Color3 ColorSequence ColorSequenceKeypoint BrickColor Vector2 Vector3 CFrame UDim UDim2 TweenInfo DateTime RaycastParams OverlapParams Content task warn"):gmatch("%S+") do env[key]=_G[key] end
-- Exercise the exported client code in the same restricted mock. Test-only
-- references make it possible to measure the support graph and wire encoder.
if arg[4]=="field" then
    local source=assert(io.open("AXAHUB_TCK.lua","r")):read("*a")
    source=source:gsub("return {Init=init}","return {structure=structure,collapse=collapse}")
    local lib=assert(load(source,"geometry","t",env))()
    local scene={battle={fx={},fall=function()end,settle=function()end,shatter=function()end}}
    for _,k in ipairs({"house","cottage","flats","block","slab","net","canopy"}) do
        local h=lib.structure(k=="cottage" and "house" or k=="canopy" and "net" or k,cf(),1,k=="cottage" or k=="canopy")
        print("Structure",k,#h.parts)
        lib.collapse(h,string.rep("0",#h.parts),scene)
        if h.door then
            local removed={}
            for i,part in ipairs(h.parts) do
                removed[i]=(part.Name=="Brick" or part.Name=="Post" or part.Name=="Gable") and "1" or "0"
            end
            lib.collapse(h,table.concat(removed),scene)
            for i,part in ipairs(h.parts) do
                if part.Name=="Roof" or part.Name=="Slab" then assert(h.lost[i],k.." hanging deck") end
                if part.Name=="Floor" then assert(not h.lost[i],"unrelated floor loss") end
            end
        end
        local cuts={}
        for i,box in ipairs(h.boxes) do cuts[i]=box[1].Y-box[2].Y<.3 and "1" or "0" end
        lib.collapse(h,table.concat(cuts),scene)
        assert(not h.cut:find("0"),"floating part in "..k)
        h.root:Destroy()
    end
    local encoder=assert(source:match("(function b:compact.-)    function b:state"))
    local b=assert(load("local b={} "..encoder.." return b","compact","t",env))()
    local items={}
    local function fill(k,n,c,alt)
        for i=1,n do
            items[#items+1]={i=#items+1,k=k,c=c,alt=alt,f={-123.25,4,99.304,0,-1.571,0}}
        end
    end
    fill("house",8,("abfe"):rep(295).."abc")
    fill("flats",2,("e7"):rep(528).."0")
    fill("block",5,"4d") fill("slab",5,"a1")
    fill("net",25,("f0"):rep(35)) fill("net",25,("ff"):rep(35).."0",true)
    fill("sack",25) fill("auto",10) fill("bike",10)
    fill("scout",2) fill("crate",1) fill("bird",1) fill("deck",1)
    items[119].ammo=7
    fill("house",8,("abfe"):rep(295).."abc")
    fill("flats",2,("e7"):rep(528).."0")
    fill("net",25,("f0"):rep(35)) fill("net",25,("ff"):rep(35).."0",true)
    fill("sack",25) fill("block",35,"e8")
    local encoded=b:compact(items)
    assert(#items==240 and #encoded>16384 and #encoded<33000)
    if capture then capture:write(json({seq=0,state={a=0,z=1,kit={v=73,build=76,w=0,life=8,seq=0,compact=encoded}}}),"\n") end
end

local addon=assert(loadfile("AXAHUB_TCK.lua","t",env))()
addon.Init(api)
local ui=api.ui
local function step(n)
 for i=1,n do run.RenderStepped:fire(1/40) assert(not api.err,api.err) end
end
local function selectKind(n)ui.vehicle.cb(nil,n)end
local function action()ui.van.cb() assert(not api.err,api.err)end
local function launch(n)
 selectKind(n) action()
 assert(api.key("F"))
 assert(api.key("R"))
 assert(root.Anchored and cam.CameraType==Enum.CameraType.Scriptable)
end
local click={UserInputType=Enum.UserInputType.MouseButton1}
local function gear(name)
    local button=assert(ui.kit_panel:FindFirstChild(name),name)
    button.Activated:fire()
    if name=="gun" or name=="auto" or name=="crate" then
        local before=cam.CFrame
        local x,z=root.Position.X,root.Position.Z
        cam.CFrame=look(v(x,6,z+8),v(x,0,z-5.7))
        input.InputBegan:fire(click,false)
        input.InputEnded:fire(click)
        cam.CFrame=before
    end
end
local function item(kind,n,kit)
    n=n or 1
    for _,r in ipairs((kit or own.kit).items or {}) do
        if r.k==kind then
            n=n-1
            if n==0 then return r end
        end
    end
end
local function placeHouse(name)
    local before=cam.CFrame
    local x,z=root.Position.X,root.Position.Z
    cam.CFrame=look(v(x,6,z+8),v(x,0,z-23))
    gear(name or "house")
    input.InputBegan:fire(click,false)
    input.InputEnded:fire(click)
    cam.CFrame=before
end
local function hold(n)
    input.InputBegan:fire(click,false)
    step(n)
    input.InputEnded:fire(click)
end
if pairId then
    ui.garage_audio.cb(nil,4)
    other.Character:FindFirstChild("HumanoidRootPart").CFrame=cf(60,3,50)
    return {
        step=step,toggle=ui.garage_toggle.cb,gear=gear,house=placeHouse,
        online=function() return ui.garage_sync.Text:match("2 в сети") end,
        houseModel=function() return workspace:FindFirstChild("TCK_Blockhouse") end,
        vanModel=function() return workspace:FindFirstChild("TCK_LocalVan") end,
        model=function(k)return workspace:FindFirstChild("TCK_"..k)end,
        build=function(kind,x,z)
            cam.CFrame=look(v(x,7,z+12),v(x,0,z))
            gear(kind)
            input.InputBegan:fire(click,false)
            input.InputEnded:fire(click)
        end,
        throttle=function(on)keys[Enum.KeyCode.W]=on end,
        lift=function(on)keys[Enum.KeyCode.Space]=on end,
        land=function(on)keys[Enum.KeyCode.LeftControl]=on end,
        fire=function(on)
            if on then input.InputBegan:fire(click,false) else input.InputEnded:fire(click) end
        end,
        shoot=function(kind,x,y)
            gear(kind) step(2)
            cam.CFrame=cf(x,y,8)
            hold(1)
        end,
        state=function() return own end,received=function() return peerState end,
        van=action,key=api.key,clear=ui.garage_clear.cb,
        move=function(...) root.CFrame=cf(...) end,
        peer=function(...) other.Character:FindFirstChild("HumanoidRootPart").CFrame=cf(...) end
    }
end
step(20)
assert(not own and ui.garage_toggle.Text:match("ВЫКЛ"))
ui.garage_toggle.cb()
step(14)
if arg[2]~="offline" then
 assert(own and own.z==1,ui.garage_sync.Text)
 assert(ui.garage_sync.Text:match(arg[2]=="ws" and "WS" or "HTTP"),ui.garage_sync.Text)
end
if arg[4]=="field" then
    local function named(name)
        for _,p in ipairs(workspace:GetDescendants())do if p.Name==name then return p end end
    end
    local function place(kind,x,z)
        cam.CFrame=look(v(x,7,z+12),v(x,0,z))
        gear(kind)
        hold(1)
        if named("Build").Visible then api.key("X") end
        step(12)
    end
    local function reset()
        peerState=nil keys={} gear("remove") step(14)
        root.CFrame=cf(0,3,0) cam.CFrame=cf(0,6,9)
    end
    local function link()
        peerState={a=0,z=1,kit={v=73,w=1,life=381,seq=0}}
        step(14)
        return peerState.kit
    end
    local function hit(target,kind,z,a)
        local k=peerState.kit
        k.seq=k.seq+1
        k.shots={{n=k.seq,k=kind,s=target.k,u="1",j=target.i,a=a or {0,2,-30},z=z}}
        step(6)
    end
    local otherRoot=other.Character:FindFirstChild("HumanoidRootPart")
    otherRoot.CFrame=cf(0,3,-80)
    for _,k in ipairs({"flats","slab","tower","barricade","lamp"}) do
        place(k,0,-12) assert(item(k),k) reset()
    end
    cam.CFrame=cf(0,4,8)
    gear("ak") step(14)
    local rifle=workspace:FindFirstChild("TCK_AK")
    cam.Focus=cf(0,4,7.5) step(6)
    assert(rifle.Parent.Name=="Hands" and hum.CameraOffset.X==0)
    local receiver=rifle:FindFirstChild("Receiver")
    assert(receiver:FindFirstChild("Eyecup") and receiver:FindFirstChild("Selector"))
    api.key("Z") step(23)
    local function aligned()
        local eye=cam.CFrame:PointToObjectSpace(receiver.WorldPivot*v(0,.402,.34))
        assert(math.abs(eye.X)<.001 and math.abs(eye.Y)<.001 and eye.Z<-.54,"scope axis missed")
        assert(named("Optic").Visible and receiver:FindFirstChild("2x scope").LocalTransparencyModifier==1)
    end
    aligned()
    hold(1) step(2) aligned()
    api.key("Z") step(18)
    assert(not named("Optic").Visible and receiver:FindFirstChild("2x scope").LocalTransparencyModifier==0)
    cam.CFrame=cf(0,4,9)*angles(.1,1.3,0)
    cam.Focus=cam.CFrame*cf(0,0,-.5)
    hold(1)
    local nozzle=rifle:FindFirstChild("Receiver").WorldPivot*v(0,.015,-1.687)
    assert(named("Bullet") and named("Glow") and named("Point of impact"))
    assert(named("Smoke wisp") and named("Flash petal") and named("Case"))
    step(14)
    local start=own.kit.shots[#own.kit.shots].a
    assert((nozzle-v(start[1],start[2],start[3])).Magnitude<.015)
    cam.Focus=cf() step(12)
    assert(rifle.Parent==workspace)
    gear("off") reset()
    gear("gun")step(15)
    assert(item("gun"))
    reset()
    gear("crate") step(12)
    assert(item("crate") and named("Owner"))
    root.CFrame=cf(12,3,0)
    gear("crate") step(15)
    assert(not item("crate",2))
    api.key("X")
    root.CFrame=cf(0,3,0)
    cam.CFrame=cf(12,5,8)
    gear("rpg") step(14)
    assert(user.Character:FindFirstChild("РПГ"))
    local launcher=workspace:FindFirstChild("TCK_RPG")
    assert(launcher:FindFirstChild("Receiver"):FindFirstChild("Varnished slat"))
    assert(launcher:FindFirstChild("Magazine"):FindFirstChild("Fuse cap"))
    local n=own.kit.seq
    for i=1,5 do hold(1) step(184) end
    hold(1) step(12)
    assert(own.kit.seq==n+5)
    api.key("E") hold(1) step(12)
    assert(own.kit.seq==n+6)
    gear("off")
    assert(bag:FindFirstChild("РПГ"))
    reset()
    for _,kind in ipairs({"net","canopy"}) do
        gear(kind)
        api.key("T")
        for i=0,50 do
            local x,z=i%8*18-63,math.floor(i/8)*18-54
            cam.CFrame=look(v(x,7,z+12),v(x,0,z))
            hold(1)
        end
        api.key("X")
    end
    step(16)
    assert(#own.kit.items==100 and item("net",50).alt==nil and item("net",51).alt and item("net",100).alt)
    reset()
    place("net",0,-10)
    place("net",0,-11)
    assert(item("net",2) and item("net",2).f[5]==item("net").f[5])
    local actor=link()
    hit(item("net"),4,{0,4,-10},{0,4,-10}) step(12)
    assert(item("net").c and item("net",2).c and named("Torn mesh") and named("Loose wire"))
    assert(item("net").c:find("0") and item("net",2).c:find("0"),"small contact erased the entire mesh")
    reset()
    for _,k in ipairs({"wall","bridge","ramp"}) do assert(not ui.kit_panel:FindFirstChild(k)) end
    place("block",0,-9)
    local brick=named("Brick")
    local originalRay=workspace.Raycast
    local face=v(0,0,-1)
    function workspace:Raycast(p,d,params)
        if d.Magnitude>100 and d.Z< -1 then
            return {Position=v(.2,1,-9.59),Normal=face,Instance=brick}
        end
        return originalRay(self,p,d,params)
    end
    place("block",0,-9)
    assert(math.abs(item("block",2).f[3]+10.18)<.01,"second layer did not snap")
    face=v(0,1,0)
    place("block",0,-9)
    assert(item("block",3).f[2]==3,"vertical stack")
    workspace.Raycast=originalRay
    link() hit(item("block"),1,{.3,2,-8.41})
    step(14)
    local cut=item("block").c
    assert(cut and cut~="ff" and cut~="00" and not item("block",2).c,"punched through both layers")
    hit(item("block"),2,{0,1,-9})
    step(48)
    assert(item("block",3).f[2]==0 or item("block",3).c=="ff","unsupported block stayed in the air")
    reset()
    -- Build 240 adjacent panels through the same input path as the UI.
    -- The 241st placement must leave the first and last panels untouched.
    gear("block") api.key("T")
    for j=0,240 do
        local x,z=j%20*3-30,math.floor(j/20)*3-42
        cam.CFrame=look(v(x,7,z+12),v(x,0,z))
        input.InputBegan:fire(click,false)
        input.InputEnded:fire(click)
    end
    api.key("X") step(18)
    local count,first,last=0,false,false
    for _,obj in ipairs(workspace:GetChildren()) do
        if obj.Name=="TCK_block" then
            local at=obj.WorldPivot.Position
            if (at-v(-30,0,-42)).Magnitude<.01 then first=true end
            if (at-v(27,0,-9)).Magnitude<.01 then last=true end
            count=count+1
        end
    end
    assert(count==240 and first and last,"wrong panel cap "..count)
    assert(own.kit.compact and #own.kit.compact==240*36 or own.kit.items and #own.kit.items==240)
    print("240 panels through the placement UI, 241st refused, layout delivered")
    reset()
    placeHouse() step(12)
    local hatch=named("Hatch")
    root.CFrame=hatch.CFrame*cf(0,-5,0)
    api.key("E") step(14)
    assert(item("house").lid)
    api.key("E") step(14)
    assert(not item("house").lid)
    reset()
    place("sack",0,-5)
    local lower=named("Stack")
    local cast=workspace.Raycast
    function workspace:Raycast(p,d,params)
        if lower.CanCollide and p.Y>3.57 and d.Y<0 then return {Position=v(0,1/.28,-5),Normal=v(0,1),Instance=lower} end
        return cast(self,p,d,params)
    end
    place("sack",0,-5)
    assert(item("sack",2).f[2]>3)
    link() hit(item("sack"),2,{0,1,-5})
    step(45)
    assert(item("sack").x and item("sack",2).f[2]==0)
    workspace.Raycast=cast
    reset()
    place("battery",0,-6)
    local truck=named("TCK_battery")
    assert(truck:FindFirstChild("Cab").Size.X>8 and truck:FindFirstChild("Cab").Size.Y<.5)
    assert(truck:FindFirstChild("Cushion") and truck:FindFirstChild("Steering wheel"))
    assert(api.key("E")) step(8)
    assert(cam.CameraType==Enum.CameraType.Scriptable and named("Magazine"))
    local seated=truck.WorldPivot:PointToObjectSpace(root.Position)
    assert((seated-v(-1.03,3.08,-2.16)*1.65).Magnitude<.01)
    local rack=truck:FindFirstChild("Rails")
    assert((rack.WorldPivot.Position-truck.WorldPivot*(v(0,4.76,2.13)*1.65)).Magnitude<.01)
    input.mouse=v(1170,540) hold(1) input.mouse=nil
    api.key("R") step(14)
    assert(item("battery").ammo==15 and own.kit.shots[1].arc>0)
    local shot=own.kit.shots[1].a
    local departure=rack.WorldPivot:PointToObjectSpace(v(shot[1],shot[2],shot[3]))
    assert((departure-v(3.5*.57,-.29,-4.33)*1.65).Magnitude<.02,"rocket did not leave the rail")
    step(22) assert(item("battery").ammo==15)
    assert(named("Tread") and named("Wiper") and named("Mirror"))
    api.key("Z") step(14) assert(cam.CFrame.Position.Y>400)
    input.InputChanged:fire({UserInputType=Enum.UserInputType.MouseWheel,Position=v(0,0,-2)},false)
    step(14) assert(cam.CFrame.Position.Y>550)
    api.key("C") keys[Enum.KeyCode.W]=true keys[Enum.KeyCode.A]=true step(32)
    assert(item("battery").f[3]<-8 and math.abs(item("battery").f[5])>.01)
    assert(cam.CFrame.Position.Y<30 and root.Position.Z< -8)
    assert((rack.WorldPivot.Position-truck.WorldPivot*(v(0,4.76,2.13)*1.65)).Magnitude<.01)
    local wheel=truck.WorldPivot:PointToObjectSpace(truck:FindFirstChild("Wheel").WorldPivot.Position)
    assert(math.abs(math.abs(wheel.X)-2.39*1.65)<.01 and math.abs(wheel.Y-1.17*1.65)<.01)
    api.key("R") step(12) assert(item("battery").ammo==15)
    keys={} api.key("C") step(16) assert(cam.CFrame.Position.Y>550)
    api.key("X") assert(not root.Anchored)
    reset()
    place("scout",0,-4) place("scout",4,-4) place("scout",-4,-4)
    assert(not item("scout",3))
    link()
    ui.garage_audio.cb(nil,4)
    assert(not named("Scout rotors"))
    api.key("B") step(12)
    local motor=assert(named("Scout rotors"))
    assert(motor.Looped and motor.IsPlaying and motor.Volume>0 and motor.Parent.Name=="Observer")
    local pitch=motor.PlaybackSpeed
    keys[Enum.KeyCode.W]=true step(16) keys={}
    assert(motor.PlaybackSpeed>pitch and named("wind").IsPlaying)
    ui.garage_audio.cb(nil,1) step(1)
    assert(motor.dead and not motor.IsPlaying and not named("Scout rotors"))
    ui.garage_audio.cb(nil,4) step(3)
    motor=assert(named("Scout rotors"))
    api.key("T") api.key("Z") step(8)
    assert(named("click").IsPlaying and named("relay").IsPlaying)
    step(7)
    assert(named("White hot") and cam.FieldOfView<50)
    assert(named("Scout rotor") and named("Heat sink") and named("Downlink") and named("Scout signal"))
    assert(named("White hot").TintColor.X<90 and named("IR silhouettes") and named("White hot body"))
    otherRoot.CFrame=cf(1,3,-80) step(6)
    assert(named("Heat trail"))
    otherRoot.CFrame=cf(0,3,-80) step(6)
    api.key("M") step(12)
    assert(named("Contact") and named("chime").IsPlaying)
    api.key("X") step(12)
    assert(not named("IR silhouettes") and not named("Heat trail") and not named("Scout signal") and not named("Downlink"))
    assert(motor.IsPlaying and not named("wind").IsPlaying)
    api.key("B") step(4) api.key("X") step(6)
    assert(named("Scout rotors")==motor)
    assert(not named("White hot") and named("Contact") and not root.Anchored)
    api.key("N") step(12) api.key("X")
    function workspace:Raycast(p,d,params)
        if p.X<2 and d.Z< -40 then return {Position=p+d*.5,Instance=surface,Normal=v(0,0,1)} end
        return cast(self,p,d,params)
    end
    step(12) assert(named("Contact"),"second line of sight")
    local otherMotor
    for _,p in ipairs(workspace:GetDescendants()) do
        if p.Name=="Scout rotors" and p~=motor then otherMotor=p end
    end
    assert(otherMotor and otherMotor.IsPlaying)
    hit(item("scout",2),1,{4,1,-4}) step(14)
    assert(otherMotor.dead and not otherMotor.IsPlaying and motor.IsPlaying)
    assert(not named("Contact") and item("scout",2).x)
    workspace.Raycast=cast
    reset()
    -- A Roblox player without a room entry is still visible to a local scout.
    local visitor,point=player(27)
    point.CFrame=cf(0,3,-70)
    otherRoot.CFrame=cf(50,3,-75)
    place("scout",0,-4) api.key("B") step(8) api.key("M") step(8)
    assert(named("Contact") and named("Contact").Adornee==point)
    visitor.Parent=nil step(10)
    assert(not named("Contact"))
    api.key("X")
    reset()
    otherRoot.CFrame=cf(0,3,-80)
    selectKind(2) action() step(12)
    root.CFrame=cf(0,35,0) step(12)
    link()
    local plane={i=own.p.i,k="p"}
    local function strike(x,kind)
        local f=own.p.f
        hit(plane,kind,{f[1]+x,f[2]+1.6,f[3]})
    end
    strike(-3,3) strike(-3,3) step(12)
    assert(own.p.wear==8 and not own.p.h and named("Wing debris"),"left wing failure")
    strike(0,3) step(12)
    assert(own.p.wear==1032 and not own.p.h)
    strike(3,3) strike(3,3) step(16)
    assert(own.p.h and own.a==0 and named("TCK_BiplaneWreck"))
    root.CFrame=cf(0,3,0) step(65)
    assert(named("Biplane").WorldPivot.Position.Y<2,"wreck suspended")
    ui.garage_clear.cb() step(12)
    reset()
    place("scope",0,-5)
    api.key("E") step(12)
    assert(named("PPI").Visible)
    link()
    peerState.d={k=4,i=90,m=1,f={0,0,0,0,0,0},fly={0,24,-65,0,0,0}}
    root.CFrame=cf(6,3,0)
    gear("gun") step(14) api.key("E") step(185)
    assert(named("Echo") and named("Air contact"))
    function workspace:Raycast(p,d,params)
        if d.Z< -30 then return {Position=p+d*.5,Instance=surface,Normal=v(0,0,1)} end
        return cast(self,p,d,params)
    end
    step(12) assert(not named("Air contact"))
    workspace.Raycast=cast
    api.key("E") reset()
    place("bird",0,-5) assert(not item("bird"))
    place("deck",0,-5) place("bird",0,-5)
    assert(item("bird").ammo==7 and item("deck") and own.kit.build==76)
    local craft=named("TCK_bird")
    local function caps()
        local full,total=0,0
        for _,p in ipairs(craft:GetDescendants()) do
            if p.Name=="Rocket cap" then
                total=total+1
                if p.Transparency==0 then full=full+1 end
            end
        end
        assert(total==7)
        return full
    end
    local pieces=#craft:GetDescendants()
    print("Little Bird descendants",pieces)
    assert(pieces>300 and craft.ModelScale==1.4 and caps()==7 and named("Landing").Size.X==32)
    assert(named("Flight display") and named("Optics mount"))
    api.key("E") step(13)
    local function rel(p)return craft.WorldPivot:PointToObjectSpace(p.Position)end
    assert((rel(cam.CFrame)-v(0,3.28,-.94)*1.4).Magnitude<.001)
    assert((rel(root)-v(0,2.52,-.96)*1.4).Magnitude<.001)
    api.key("C") step(3) assert(rel(cam.CFrame).Magnitude>20)
    api.key("C") step(3)
    assert(own.kit.pilot==item("bird").i)
    keys[Enum.KeyCode.Space]=true step(23) keys={}
    assert(item("bird").f[2]>6)
    assert((rel(craft:FindFirstChild("Rotor").WorldPivot)-v(0,5.86,.16)*1.4).Magnitude<.001)
    assert((rel(craft:FindFirstChild("Tail").WorldPivot)-v(.51,4.03,10.22)*1.4).Magnitude<.001)
    api.key("One") hold(1) step(12) assert(item("bird").ammo==6 and caps()==6)
    hold(95) step(12) assert(item("bird").ammo==0 and caps()==0)
    hold(15) step(12) assert(item("bird").ammo==0 and caps()==0)
    keys[Enum.KeyCode.LeftControl]=true step(63) keys={}
    api.key("E") step(14)
    assert(not root.Anchored and not own.kit.pilot)
    local count=item("bird").ammo
    root.CFrame=cf(13,3,8)
    api.key("E") step(580) assert(item("bird").ammo==count)
    step(42) assert(item("bird").ammo==count+1 and caps()==1)
    step(6*600+24)
    assert(item("bird").ammo==7 and caps()==7)
    api.key("E") step(615)
    assert(item("bird").ammo==7 and caps()==7)
    local k=link()
    local bird=item("bird")
    for j=1,12 do hit(bird,3,{0,2,-5}) end
    step(15) assert(not item("bird").x)
    hit(bird,3,{0,2,-5}) step(15)
    assert(item("bird").x)
    gear("skip")
    place("bird",0,-5) assert(item("bird").x)
    k.skip=true step(15)
    place("bird",0,-5)
    assert(not item("bird").x and item("bird").i~=bird.i)
    bird=item("bird")
    for j=1,39 do hit(bird,1,{0,2,-5}) end
    step(14) assert(not item("bird").x)
    hit(bird,1,{0,2,-5}) step(15) assert(item("bird").x)
    place("bird",0,-5)
    root.CFrame=cf(0,3,0) api.key("E") step(15)
    hit(item("bird"),1,{0,4.8,-10.04},{0,4.8,-40}) step(18)
    assert(own.kit.dead and not root.Anchored)
    print("Field equipment, resupply, structures, sensors, tracking, flights, armor and cooldown OK")
    for _,fn in ipairs(api.cleanup) do fn() end
    return
end

if arg[1]=="glb" then assert(ui.tck_download.Text:match("диска"),ui.tck_download.Text) end
launch(3)
step(22)
keys[Enum.KeyCode.LeftControl]=true
step(44)
assert(workspace:FindFirstChild("TCK_LocalFX"):FindFirstChild("Flash"))
assert(cam.CameraType==Enum.CameraType.Scriptable)
step(100)
assert(cam.CameraType=="Custom" and not root.Anchored and not workspace:FindFirstChild("TCK_LocalFX"))
print("Geran terrain replay + camera OK")
if arg[2]=="offline" then
 assert(not own and ui.garage_sync.Text:match("Локально"))
 for _,fn in ipairs(api.cleanup)do fn() end
 print("Offline mode OK")
 return
end
keys={}
ui.geran_remove.cb()
launch(4)
step(50)
assert(own.d.k==4 and own.d.m==1 and own.d.fly[2]>2)
keys[Enum.KeyCode.LeftControl]=true
step(24)
assert(own.kit.dead and hum.Health==0 and own.d.m==2)
keys={}
hum.Health=100 step(210)
ui.geran_remove.cb()
print("FPV hover + nearby ground impact OK")
input.MouseEnabled=false
launch(4)
step(22)
local pad
for _,o in ipairs(workspace:GetDescendants())do if o.Name=="Look" then pad=o end end
local finger={UserInputType=Enum.UserInputType.Touch,Position=v(100,100)}
pad.InputBegan:fire(finger)
finger.Position=v(200,100)
input.InputChanged:fire(finger)
input.InputEnded:fire(finger)
step(18)
assert(math.abs(own.d.fly[5])>.2)
api.key("Q")
api.key("X")
ui.geran_remove.cb()
assert(not root.Anchored and cam.CameraType=="Custom")
input.MouseEnabled=true
print("FPV touch turn + abort OK")
selectKind(1)
action()step(12)
assert(hum.WalkSpeed==48 and own.a==1)
keys[Enum.KeyCode.W]=true
keys[Enum.KeyCode.A]=true
keys[Enum.KeyCode.LeftControl]=true
for i=1,16 do root.CFrame=cf(0,3,-i*.63) step(1) end
assert(hum.command and math.abs(math.atan(-hum.command.X,-hum.command.Z)-own.v.f[5])>.10)
keys={}
root.CFrame=cf(0,3,0)
step(9)
print("Van handbrake drift OK")
api.key("E")step(12)
assert(hum.WalkSpeed==16 and own.a==0)
root.CFrame=cf(-5.5,3,24)
launch(4)
step(24)
keys[Enum.KeyCode.W]=true
step(50)
assert(own.v.h and workspace:FindFirstChild("TCK_Wreck"))
step(140)
assert(workspace:FindFirstChild("TCK_Wreck") and not workspace:FindFirstChild("TCK_LocalFX"))
local wreck=workspace:FindFirstChild("TCK_Wreck")
assert(wreck:FindFirstChild("Embers") and wreck:FindFirstChild("Glass"))
step(230)
assert(wreck:FindFirstChild("Embers"))
step(210)
assert(not wreck:FindFirstChild("Embers") and wreck:FindFirstChild("Glass"))
keys={}ui.geran_remove.cb()
launch(4)step(25)
keys[Enum.KeyCode.W]=true
step(50)
assert(own.v.h2 and wreck:FindFirstChild("Embers"))
api.key("X")step(14)
assert(wreck:FindFirstChild("Glass") and wreck:FindFirstChild("Roof"))
print("Second hit, lasting debris, 15s fire + replay skip OK")
user.CharacterRemoving:fire()
assert(workspace:FindFirstChild("TCK_Wreck"))
print("persistent van + WalkSpeed restore OK")
keys={}ui.geran_remove.cb()
selectKind(2)
action()
root.CFrame=cf(-5,47,22)
keys[Enum.KeyCode.W]=true
step(42)
api.key("E")step(15)
assert(workspace:FindFirstChild("TCK_Canopy") and own.p.g and own.c and own.a==0)
root.CFrame=cf(0,3,20)
step(220)
assert(not workspace:FindFirstChild("TCK_Canopy") and own.p.h and workspace:FindFirstChild("TCK_BiplaneWreck"))
print("bailout + chute landing + independent plane crash OK")
keys={}
ui.local_uniform.cb()step(15)
assert(own.u and workspace:FindFirstChild("TCK_LocalUniform"))
ui.local_uniform.cb()step(15)
assert(not own.u and not workspace:FindFirstChild("TCK_LocalUniform"))
print("R15 uniform on/off OK")
ui.garage_clear.cb()
local pose={0,0,0,0,0,0}
peerState={a=0,z=1,u=true,c=true,b=false,v={i=13,f=pose,t={0,0,0}},d={k=4,i=42,m=1,f=pose,fly={1,5,0,0,0,0}}}
step(20)
assert(workspace:FindFirstChild("TCK_LocalVan") and workspace:FindFirstChild("TCK_Quad") and workspace:FindFirstChild("TCK_LocalUniform") and workspace:FindFirstChild("TCK_Canopy"),ui.garage_sync.Text)
ui.garage_toggle.cb()
step(20)
assert(not own and leaves==1 and not workspace:FindFirstChild("TCK_LocalVan"))
assert(not workspace:FindFirstChild("TCK_Quad") and not workspace:FindFirstChild("TCK_Canopy"))
assert(ui.garage_toggle.Text:match("ВЫКЛ"))
ui.garage_toggle.cb()
step(20)
assert(own and workspace:FindFirstChild("TCK_LocalVan") and ui.garage_toggle.Text:match("ВКЛ"))
print("Opt-in, leave, cleanup and reconnect OK")
peerState.v.h={0,2,0,0,1,0}
peerState.d.m=2
step(22)
assert(workspace:FindFirstChild("TCK_Wreck"))
peerState=nil
step(14)
assert(not workspace:FindFirstChild("TCK_Wreck") and not workspace:FindFirstChild("TCK_Quad") and not workspace:FindFirstChild("TCK_Canopy"))
print("late peer render + wreck + departure OK")
peerState={a=0,z=1,u=false,c=false,b=true,v={i=77,f=pose,t={0,0,0}}}
step(20)
root.CFrame=cf(-5.5,3,24)
launch(4)
step(25)
keys[Enum.KeyCode.W]=true
step(42)
assert(lastImpact and lastImpact.to=="2" and lastImpact.id==77 and lastImpact.slot=="v")
step(132)
assert(workspace:FindFirstChild("TCK_Wreck"))
keys={}peerState=nil
ui.geran_remove.cb() step(14)
selectKind(1)
root.CFrame=cf(0,3,0)
action()step(12)
forceHit=true
step(22)
assert(hum.WalkSpeed==16 and workspace:FindFirstChild("TCK_Wreck"))
assert(own.v.h and own.a==0)
print("remote van hit + owner damage OK")
local original=own.v.i
action()step(12)
assert(own.v.i~=original and not own.v.h and hum.WalkSpeed==48)
api.key("E")step(12)
ui.garage_clear.cb()
for _,o in ipairs(user.Character:GetChildren())do if o:IsA("BasePart") and o~=root then o:Destroy() end end
for _,n in ipairs({"Head","Torso","Right Leg","Left Leg","Right Arm","Left Arm"})do obj("Part",n,user.Character) end
hum.RigType=Enum.HumanoidRigType.R6
ui.local_uniform.cb()step(20)
assert(#workspace:FindFirstChild("TCK_LocalUniform"):GetChildren()==6)
ui.local_uniform.cb()step(10)
print("replacement + R6 uniform OK")
cam.CFrame=cf(0,4,8)
user.CameraMode=Enum.CameraMode.Classic
input.MouseBehavior=Enum.MouseBehavior.Default
hum.RigType="R15"
root.CFrame=cf(0,3,0)
hum.CameraOffset=v()
local arm=user.Character:FindFirstChild("Right Arm")
arm.CFrame=cf(1,4,-1.25)
gear("ak")step(15)
assert(user.Character:FindFirstChild("АК"))
local weapon=workspace:FindFirstChild("TCK_AK")
local grip=weapon:FindFirstChild("Receiver"):FindFirstChild("Grip")
assert((grip.Position-arm.CFrame*v(0,-.38,0)).Magnitude<.04)
assert(workspace:FindFirstChild("TCK_Instruments").IgnoreGuiInset)
assert(workspace:FindFirstChild("TCK_AK") and own.kit.w==1)
assert(hum.CameraOffset.X>1.5)
api.key("Z")step(22)
assert(user.CameraMode==Enum.CameraMode.LockFirstPerson and weapon.Parent.Name=="Hands")
api.key("Z")step(22)
assert(user.CameraMode==Enum.CameraMode.Classic and weapon.Parent==workspace)
api.key("C")api.key("Z")step(22)
assert(user.CameraMode==Enum.CameraMode.LockFirstPerson and math.abs(cam.FieldOfView-38.59)<.12)
assert(hum.CameraOffset.X<.01)
assert(weapon.Parent.Name=="Hands" and weapon.Parent.Visible and weapon.Parent.CurrentCamera)
local beforeRifle=own.kit.seq
hold(148)
step(14)
assert(own.kit.seq==beforeRifle+30 and own.kit.reload)
local shot=own.kit.shots[#own.kit.shots]
assert(shot.z[2]>4 and shot.z[3]<-725,"automatic fire must climb")
assert(not workspace:FindFirstChild("TCK_Fragments"):FindFirstChild("Tracer"))
cam.CFrame=cf(0,4,8)
step(72)
assert(not own.kit.reload)
api.key("C")
hold(1)step(12)
assert(own.kit.seq==beforeRifle+31 and user.CameraMode==Enum.CameraMode.Classic)
api.key("R")step(70)
gear("off")step(12)
assert(cam.FieldOfView==70 and not workspace:FindFirstChild("TCK_AK"))
assert(hum.CameraOffset.Magnitude==0)
print("AK 30-round mag, reload, 2x, first/third person and camera restore OK")
assert(bag:FindFirstChild("АК"))
ui.garage_audio.cb(nil,4)
root.CFrame=cf(0,3,0)
gear("bike")step(12)
local parked=item("bike")
assert(parked and not own.kit.riding and hum.WalkSpeed==16 and workspace:FindFirstChild("TCK_Pitbike"))
assert(api.key("E"))step(12)
assert(own.kit.riding==parked.i and hum.WalkSpeed==0 and hum.Sit and root.Anchored)
local engine=workspace:FindFirstChild("TCK_LocalAudio"):FindFirstChild("bikeEngine")
assert(engine and engine.IsPlaying and engine.Volume>0)
local idleRate=engine.PlaybackSpeed
keys[Enum.KeyCode.A]=true step(22)
assert(item("bike").t>.3 and math.abs(item("bike").f[5])<.001 and math.abs(root.Position.Z+3.92)<.02)
keys[Enum.KeyCode.LeftShift]=true keys[Enum.KeyCode.W]=true
gear("ak")hold(24)step(12)
assert(own.kit.w==1 and own.kit.seq>beforeRifle+31 and item("bike").f[2]>1 and math.abs(item("bike").f[5])>.2)
assert(engine.PlaybackSpeed>idleRate)
keys={}api.key("E")step(12)
assert(not engine.IsPlaying)
assert(hum.WalkSpeed==16 and not own.kit.riding and not hum.Sit and not root.Anchored)
local stop=item("bike")
assert(stop.i==parked.i and stop.f[2]==0 and stop.t==0)
step(30)
assert(item("bike").f[1]==stop.f[1] and item("bike").f[3]==stop.f[3])
assert(api.key("E"))step(12)
assert(own.kit.riding==parked.i)
api.key("E") gear("off") gear("remove")
root.CFrame=cf(0,3,0)
gear("gun")step(18)
assert(own.kit.w==0 and item("gun") and not root.Anchored)
assert(api.key("E"))step(14)
assert(own.kit.w==3 and own.kit.mount==item("gun").i and root.Anchored and hum.Sit)
assert(hum.CameraOffset.Magnitude==0)
local aim={UserInputType=Enum.UserInputType.MouseButton2}
input.InputBegan:fire(aim,false)step(17)
assert(math.abs(cam.FieldOfView-38.59)<.12)
input.InputEnded:fire(aim)
local before=own.kit.seq
cam.CFrame=cf(0,4,8)*angles(0,.63,0)
hold(60)step(12)
local stopped=own.kit.seq
assert(stopped>before+8 and root.CFrame.LookVector:Dot(cam.CFrame.LookVector)>.999)
local z=own.kit.shots[#own.kit.shots].z
assert((v(z[1],z[2],z[3])-cam.CFrame*v(0,0,-880)).Magnitude<1.8)
step(20)
assert(own.kit.seq==stopped)
api.key("R")step(125)
assert(own.kit.reload)
step(76)
assert(not own.kit.reload)
api.key("E")step(14)
assert(not root.Anchored and not hum.Sit and item("gun") and not own.kit.mount)
gear("remove")
print("Park, sit, steer, ride, wheelie, drive-by, remount and hold-to-fire turret OK")
root.CFrame=cf(0,3,0)
placeHouse()step(17)
local house=workspace:FindFirstChild("TCK_Blockhouse")
assert(item("house") and #house:GetChildren()==4732 and house:FindFirstChild("Hatch") and house:FindFirstChild("Roof ladder"))
assert(house:FindFirstChild("Floor") and house:FindFirstChild("Partition") and house:FindFirstChild("Step"))
local door=house:FindFirstChild("Door")
local closed=door.CFrame
root.CFrame=cf(0,3,-7)
assert(api.key("E")) step(20)
assert(item("house").o and (closed.Position-door.Position).Magnitude>2)
api.key("E")step(20)
assert(not item("house").o and (closed.Position-door.Position).Magnitude<.001)
root.CFrame=cf(0,3,0)
print("House, floors and reversible door OK")
gear("rpg")step(14)
cam.CFrame=cf(5,6,8)
hold(1)step(50)
assert(item('house').c:find('[1-9a-f]') and item('house').c:find('0'))
local cuts=item("house").c
cam.CFrame=cf(-6,13,8)
step(52)hold(1)step(12)
assert(cuts==item("house").c and own.kit.reload)
step(74)hold(1)step(40)
assert(#cuts==#item("house").c and cuts~=item("house").c)
gear("off")gear("remove")step(12)
print("RPG + two partial building hits OK")
placeHouse()step(15)
launch(4)step(25)
keys[Enum.KeyCode.W]=true
step(42)
assert(item("house").c:find("[1-9a-f]"))
keys={}api.key("X")ui.geran_remove.cb()gear("remove")
cam.CFrame=look(v(0,6,8),v(0,0,-15))
gear("net")step(14)
assert(not item("net"))
api.key("R")hold(1)step(14)
assert(math.abs(item("net").f[5])>.25 and item("net").f[2]==0 and item("net").f[4]==0)
cam.CFrame=look(v(0,6,8),v(0,0,-26))
hold(1)step(14)
assert(item("net",2) and not item("net",3))
api.key("X")
launch(4)step(23)
keys[Enum.KeyCode.W]=true
step(34)
assert(item("net").c and item("net").c:find("[1-9a-f]"))
keys={}api.key("X")ui.geran_remove.cb()gear("remove")
print("Drone contacts with walls and vertical mesh OK")
cam.CFrame=cf(0,4,8)
peerState={a=0,z=1,kit={life=91,w=1,seq=0},d={k=4,i=15,m=1,f=pose,fly={0,4,-21,0,0,0}}}
other.Character:FindFirstChild("HumanoidRootPart").CFrame=cf(16,3,9)
step(20)
gear("ak")step(12)
hold(1)step(14)
assert(own.kit.shots[#own.kit.shots].s=="d")
peerState.d=nil
other.Character:FindFirstChild("HumanoidRootPart").CFrame=cf(0,3,-20)
step(12)hold(1)step(14)
local last=own.kit.shots[#own.kit.shots]
assert(last.s=="user" and last.j==91 and last.u=="2")
local oldLife=own.kit.life
peerState.kit.seq=1
peerState.kit.shots={{n=1,k=1,s="user",u="1",j=oldLife,a={0,4,-20},z={0,3,0}}}
step(30)
assert(own.kit.dead and own.kit.w==0 and workspace:FindFirstChild("TCK_Fallen"))
step(214)
assert(not own.kit.dead and own.kit.life~=oldLife and not workspace:FindFirstChild("TCK_Fallen"))
peerState=nil
print("Drone and player targeting, elimination, deduplication and respawn OK")
step(15)
root.CFrame=cf(0,3,0)
launch(4)step(40)
root.CFrame=cf(5.5,3,-14)
keys[Enum.KeyCode.W]=true
step(35)
assert(own.kit.dead and own.d.m==2 and hum.Health==0)
hum.Health=100
keys={}api.key("X")step(210)
ui.geran_remove.cb()
peerState={a=0,z=1,kit={life=453,w=1,seq=0}}
step(20)
root.CFrame=cf(0,3,0)
launch(4)step(35)
local d=own.d
peerState.kit.seq=1
peerState.kit.shots={{n=1,k=1,s="d",u="1",j=d.i,a={0,4,-20},z={d.fly[1],d.fly[2],d.fly[3]}}}
step(25)
assert(own.d.m==2 and own.kit.dead and hum.Health==0)
api.key("X")peerState=nil
hum.Health=100 step(210)
ui.geran_remove.cb()
print("FPV self-hit and interception by another participant OK")
do
    gear("remove")
    root.CFrame=cf(0,3,0)
    gear("gun")step(15)
    local first=item("gun").i
    for i=1,10 do
        root.CFrame=cf(i*8,3,0)
        gear("gun")
    end
    gear("bike")step(15)
    assert(#own.kit.items==11 and item("bike") and item("gun",10) and not item("gun",11))
    for _,r in ipairs(own.kit.items) do assert(r.i~=first) end
    local second=item("gun")
    cam.CFrame=cf(8,3,9)
    peerState={a=0,z=1,kit={life=80,w=0,seq=0,items={{i=second.i,k="gun",f={8,0,2,0,0,0}}}}}
    step(16)
    api.key("Delete")step(15)
    assert(#own.kit.items==11 and item("gun").i==second.i)
    peerState=nil step(15)
    api.key("Delete")step(15)
    assert(#own.kit.items==10 and item("gun").i~=second.i and item("bike"))
    gear("remove")step(15)
    assert(not own.kit.items)
    print("Per-owner FIFO, independent kinds and pointer deletion with colliding IDs OK")
end
do
    root.CFrame=cf(0,3,0)
    gear("auto")step(12)
    local serial=own.kit.seq
    peerState={a=0,z=1,kit={life=41,w=0,seq=0},d={k=4,i=90,m=1,f=pose,fly={0,10,-55,0,0,0}}}
    step(32)
    assert(own.kit.seq==serial and item("auto").d)
    peerState.d={k=3,i=91,m=1,f=pose,fly={0,22,-190,0,0,0}}
    step(30)
    assert(own.kit.seq==serial)
    peerState.d.fly={0,22,-55,0,0,0}
    step(45)
    local shot=own.kit.shots[#own.kit.shots]
    local hit=false
    for _,q in ipairs(own.kit.shots) do if q.s=="d" and q.u=="2" and q.j==91 then hit=true end end
    assert(own.kit.seq>serial+1 and hit)
    peerState.d.m=2 step(18)
    serial=own.kit.seq step(22)
    assert(own.kit.seq==serial)
    gear("bike")gear("gun")step(15)
    peerState.e={k=1,i=123,h={0,2,-6,0,1,0}}
    step(27)
    assert(item("auto").x and item("bike").x and item("gun").x)
    peerState=nil gear("remove")step(16)
    print("Radar altitude cutoff, sustained tracking, stop on down and blast damage OK")
end
do
    root.CFrame=cf(0,3,0)
    placeHouse()step(15)
    local target=item("house").i
    peerState={a=0,z=1,kit={life=73,w=0,seq=0,items={{i=66,k="house",f={70,0,-23,0,0,0},o=true,c="8"}}}}
    local remoteRoot=other.Character:FindFirstChild("HumanoidRootPart")
    remoteRoot.CFrame=cf(0,3,-7)
    step(15)
    local replica
    for _,obj in ipairs(workspace:GetChildren()) do
        if obj.Name=="TCK_Blockhouse" and obj:FindFirstChild("Door").Position.X>40 then replica=obj end
    end
    assert(replica and replica:FindFirstChild("Door").CFrame.LookVector.X<-.9)
    local function sendShot(n,k,slot,light)
        peerState.kit.seq=n
        peerState.kit.shots={{n=n,k=k,s=slot,u="1",j=target,a={0,4,-10},z={0,4,-10},light=light}}
        step(22)
    end
    sendShot(1,5,"door")
    assert(item("house").o)
    step(20)
    assert(item("house").o)
    sendShot(2,5,"door")
    assert(not item("house").o)
    root.CFrame=cf(35,3,0)
    sendShot(3,4,"house")
    local light=item("house").c
    assert(light and #light==1183)
    sendShot(4,4,"house",true)
    assert(item("house").c~=light)
    peerState.kit.items=nil peerState.kit.partial=true step(15)
    assert(replica.Parent)
    peerState.kit.partial=nil step(15)
    assert(not replica.Parent)
    peerState=nil
    gear("remove")step(15)
    print("Remote door, delayed duplicate, damage masks, light vs full and partial snapshots OK")
    root.CFrame=cf(0,3,0)
    placeHouse()step(15)
    local home=item("house")
    local function block()
        local f=home.f
        return {f[1]+6,f[2]+.3,f[3]+15}
    end
    peerState={a=0,z=1,kit={life=321,seq=0,w=2}}
    step(18)
    local k=peerState.kit
    k.seq=1
    k.impacts={{n=1,k=2,z=block()}}
    step(20)
    local mask=item("house").c
    assert(mask and mask:find("[1-9a-f]"),"near miss must damage a wall")
    -- Same event number with altered coordinates cannot apply a second hit.
    k.impacts[1].z[1]=home.f[1]-7
    step(20)
    assert(item("house").c==mask)
    local gone=home.i
    gear("remove")step(15)placeHouse()step(15)
    home=item("house")
    assert(home.i~=gone)
    k.seq=2
    k.impacts={{n=2,k=4,z=block(),u="1",j=gone,s="house"}}
    step(20)
    assert(not item("house").c and not own.kit.dead,"stale damage or player hit")
    k.seq=3
    k.impacts={{n=3,k=4,light=true,z=block(),u="1",j=home.i,s="house"}}
    step(20)
    assert(item("house").c and not own.kit.dead)
    peerState=nil gear("remove")step(15)
    print("Splash, duplicate suppression, replacement ID and delayed drone structure-only recovery OK")
end
do
    root.CFrame=cf(0,3,0)
    placeHouse()step(15)
    local wall=workspace:FindFirstChild("TCK_Blockhouse"):FindFirstChild("Brick")
    local saved=workspace.Blockcast
    selectKind(1)action()step(12)
    keys[Enum.KeyCode.W]=true
    for i=1,10 do root.CFrame=cf(0,3,-i*1.17) step(1) end
    function workspace:Blockcast(frame,size,d)
        if math.abs(d.Z)>4 then
            wall=surface -- native map wall, not just a TCK_Blockhouse
            return {Position=v(0,3,-19),Normal=v(0,0,1),Distance=7.1,Instance=wall}
        end
        return saved(self,frame,size,d)
    end
    step(16)
    assert(own.a==1 and not own.v.h and hum.command.Magnitude==0)
    workspace.Blockcast=saved
    keys={} api.key("E")step(16)
    ui.garage_clear.cb()
    print("Fast van contact with map wall stops without wrecking OK")
end
do
    root.CFrame=cf(0,3,0)
    local peer=other.Character
    local pivot=obj("Motor6D","Root",peer)
    pivot.C0=cf()
    peerState={a=0,z=1,kit={life=81,w=0,seq=0,riding=94,items={{i=94,k="bike",f={10,0,8,0,0,0},t=.2}}}}
    step(16)
    local bike=workspace:FindFirstChild("TCK_Pitbike")
    local tank=bike:FindFirstChild("Enduro"):FindFirstChild("Tank")
    assert(tank:FindFirstChild("Bike").IsPlaying and pivot.C0.Position.Magnitude>1)
    cam.CFrame=cf(10,4,19)
    gear("ak")step(12)
    hold(1)step(15)
    local direct=own.kit.shots[#own.kit.shots]
    assert(direct.s=="user" and direct.u=="2" and direct.j==81)
    gear("off")
    peerState.kit.items[1].f={12,0,8,0,0,0}
    step(12)
    peerState.kit.riding=nil
    step(16)
    assert(not tank:FindFirstChild("Bike") and pivot.C0.Position.Magnitude==0)
    assert(math.abs(tank.Position.X-12)<.01)
    peerState=nil step(16)
    assert(not bike.Parent)
    print("Remote rider pose, motor, dismount, parked position and disconnect OK")
end
do
    -- Fill all six categories concurrently and send a full real kit.
    for i=1,10 do
        root.CFrame=cf(i*40,3,0)
        placeHouse()gear("bike")gear("gun")gear("auto")
        root.CFrame=cf(i*40,3,13) gear("crate")
    end
    gear("net")
    for i=1,10 do
        cam.CFrame=look(v(400,6,8),v(400,0,-i*6))
        input.InputBegan:fire(click,false)
        input.InputEnded:fire(click)
    end
    api.key("X") step(15)
    assert(#own.kit.items==51 and item("crate") and not item("crate",2))
    for _,kind in ipairs({"house","net","bike","gun","auto"}) do assert(item(kind,10)) end
    gear("remove")step(15)
    assert(not own.kit.items)
    print("All 51 local objects in one client packet OK")
end
do
    root.CFrame=cf(0,3,0)
    selectKind(1) action() step(12)
    assert(api.key("E")) step(15)
    root.CFrame=cf(-5.5,3,20)
    launch(3)step(40)
    assert(own.d.m==2 and own.v.h and own.v.h2 and workspace:FindFirstChild("TCK_Wreck"))
    api.key("X") step(14)
    assert(own.v.h2 and not root.Anchored)
    ui.garage_clear.cb()
    print("One Geran collision destroys both local van stages OK")
end
hum.Health=100 step(210)
-- New construction variants, glass and per-owner alerts.
do
    local function named(parent,name)
        for _,p in ipairs(parent:GetDescendants()) do if p.Name==name then return p end end
    end
    root.CFrame=cf(0,3,0)
    cam.CFrame=look(v(0,7,9),v(0,0,-25))
    gear("cottage")step(12)
    assert(not item("house"))
    api.key("R")hold(1)step(12)
    assert(item("house").alt and math.abs(item("house").f[5])>.24)
    assert(named(workspace,"Porch"))
    gear("canopy")hold(1)step(12)
    assert(item("net").alt and named(workspace,"Pole"))
    api.key("X")gear("remove")step(12)
    placeHouse()step(12)
    local home=workspace:FindFirstChild("TCK_Blockhouse")
    cam.CFrame=cf(9,4.76,8)
    user.Character:FindFirstChild("Right Arm").CFrame=cf(1,4,-1.25)
    local function glass()
        local intact=0
        for _,part in ipairs(home:GetChildren())do
            if part.Name=="Window" and part.Transparency<1 then intact=intact+1 end
        end
        return intact
    end
    local panes=glass()
    gear("ak")step(18)hold(1)step(16)
    assert(glass()==panes-1 and item("house").c)
    gear("off")gear("remove")step(15)
    root.CFrame=cf(0,3,0)
    gear("crate")step(16)
    cam.CFrame=cf(0,1.3,8)
    gear("ak")step(15)hold(1)step(15)
    local alert=named(workspace,"SupplyAlert")
    assert(item("crate").x and alert.Visible and alert.Text:find("User"))
    gear("off")gear("remove")step(165)
    assert(not alert.Visible)
    peerState={a=0,z=1,kit={life=123,seq=0,w=0,items={{i=22,k="crate",f=pose}}}}
    step(16)
    peerState.kit.items[1].x=true step(15)
    assert(alert.Visible)
    step(174)
    assert(not alert.Visible)
    peerState=nil step(16)
    print("Cottage preview, overhead net, single broken pane, local and remote crate alerts OK")
    root.CFrame=cf(0,3,0)
    gear("bike")step(13)
    local lamp=named(workspace:FindFirstChild("TCK_Pitbike"),"Headlight")
    assert(not lamp:FindFirstChildOfClass("SpotLight").Enabled)
    api.key("E")step(12)
    assert(lamp:FindFirstChildOfClass("SpotLight").Enabled)
    keys[Enum.KeyCode.W]=true keys[Enum.KeyCode.LeftControl]=true
    step(51)
    assert(item("bike").f[2]>.5 and own.kit.riding)
    step(82)
    assert(not own.kit.riding and not root.Anchored and not lamp:FindFirstChildOfClass("SpotLight").Enabled)
    keys={} gear("remove")
    print("Ctrl wheelie, overbalance, automatic dismount and lights OK")
    root.CFrame=cf(0,3,0)
    selectKind(2)action()step(10)
    root.CFrame=cf(0,30,0)
    keys[Enum.KeyCode.LeftControl]=true step(36)
    for i=0,10 do root.CFrame=cf(0,6-i*.3,0) step(2) end
    keys={} step(12)
    assert(own.a==2 and not own.p.h)
    api.key("E")step(16)
    ui.garage_clear.cb()
    print("Controlled plane touchdown and exit OK")
    root.CFrame=cf(0,3,0)
    launch(3)step(8)api.key("X")step(15)
    local first=own.d
    assert(first.m==2)
    ui.launcher_refill.cb()step(16)
    assert(own.d.m==0 and own.d.i~=first.i and own.d.f[1]==first.f[1] and own.d.f[3]==first.f[3])
    selectKind(4)action()step(15)
    assert(own.d.k==4 and own.fleet[1].k==3 and own.d.f[1]~=own.fleet[1].f[1])
    local ua=named(workspace:FindFirstChild("TCK_Quad"),"UA pennant")
    gear("flags")
    assert(ua.LocalTransparencyModifier==1)
    gear("flags")
    assert(ua.LocalTransparencyModifier==0)
    api.key("F")api.key("R")step(10)api.key("X")step(16)
    assert(own.d.k==4 and own.d.m==2)
    api.key("F")api.key("R")step(16)
    assert(own.d.k==4 and own.d.m==0 and own.fleet[1].k==3)
    api.key("F")
    for kind=3,4 do
        selectKind(kind)
        for i=2,6 do
            root.CFrame=cf(i*20,3,kind*30)
            ui.garage_recall.cb()step(12)
        end
    end
    assert(#own.fleet==9)
    print("Coexisting launchers, refill by button and R, markings toggle, five per type OK")
    for kind=1,2 do
        selectKind(kind)
        for i=1,6 do
            root.CFrame=cf(i*32,3,kind*25)
            if i==1 then action() else ui.garage_recall.cb() end
            step(10)
            assert(own.a==kind)
            api.key("E")step(13)
        end
    end
    assert(#own.fleet==17)
    for _,row in ipairs(own.fleet) do
        if row.k<=2 then assert(row.f[1]>40) end
    end
    root.CFrame=cf(64,3,25)
    assert(api.key("E"))step(13)
    assert(own.a==1 and own.v.f[1]==64 and #own.fleet==17)
    api.key("E")step(13)
    root.CFrame=cf(250,3,25)
    ui.garage_recall.cb() step(14)
    assert(#own.fleet==17)
    for _,row in ipairs(own.fleet) do
        if row.k==1 then assert(row.f[1]>75) end
    end
    api.key("E")step(14)
    -- Fire at the front pane from outside the van.
    root.CFrame=cf(250,3,6)
    user.Character:FindFirstChild("Right Arm").CFrame=cf(251,5,7)
    cam.CFrame=look(v(250,6,2),v(250,6,25))
    gear("ak")step(14)
    hold(1)step(15)
    assert(own.v.glass==1 and not own.v.h)
    gear("off")
    ui.garage_clear.cb()step(14)
    assert(not own.fleet and not own.v and not own.p and not own.d)
    print("20 simultaneous vehicles, FIFO and boarding a parked van by E OK")
end
root.CFrame=cf(0,3,0)
hum.Health=100
for _,fn in ipairs(api.cleanup)do fn() end
if capture then capture:close() end
print("Cleanup OK")
-- Run the real optional server relay with a mock clock and local RemoteFunction.
if io.open("relay.lua","r") then
    local stamp=100
    local oldClock=os.clock
    os.clock=function()return stamp end
    game.JobId=string.rep("a",36) game.PlaceId=123
    game.ReplicatedStorage=obj("ReplicatedStorage")
    players.PlayerRemoving=signal()
    http.HttpEnabled=true
    local bridge
    task.wait=function()
        bridge=game.ReplicatedStorage:FindFirstChild("AXAHUB_Garage71")
        bridge.Parent=nil
    end
    dofile("relay.lua")
    local otherHum=other.Character:FindFirstChildOfClass("Humanoid")
    local hits=0
    local function damage()hits=hits+1 end
    hum.TakeDamage=damage
    otherHum.TakeDamage=damage
    other.Character:FindFirstChild("HumanoidRootPart").CFrame=cf(0,3,-20)
    local seq=0
    local function send(p,kit,d,enabled,elapsed)
        stamp=stamp+(elapsed or .25)
        seq=seq+1
        return bridge.OnServerInvoke(p,http:JSONEncode({state={kit=kit,d=d},seq=seq,sid=string.rep("b",32),sync=enabled~=false,leave=kit==nil}))
    end
    local function event(n,z)
        return {life=11,w=1,seq=n,shots={{n=n,k=1,s="user",u="2",j=22,a={0,4,0},z={0,3,z}}}}
    end
    send(other,{life=22,seq=0,w=0},nil,false)
    send(user,{life=11,seq=0,w=1})
    send(user,event(1,-20))
    assert(hits==0)
    send(other,{life=22,seq=0,w=0})
    send(user,event(2,-80))
    assert(hits==0)
    local early=send(user,event(3,-20),nil,true,.08)
    assert(early=='{"v":4,"full":false,"peers":[]}' and hits==0,"jitter must not trigger reconnect or damage")
    send(user,event(3,-20))
    send(user,event(3,-20))
    assert(hits==1)
    local oldCast=workspace.Raycast
    function workspace:Raycast()
        return {Instance={IsDescendantOf=function()return false end}}
    end
    send(user,event(4,-20))
    assert(hits==1)
    workspace.Raycast=oldCast
    send(user,{life=11,w=0,seq=4},{i=31,k=4,m=1,fly={0,5,-4,0,0,0}})
    send(user,{life=11,w=0,seq=5,shots={{n=5,k=4,s="user",u="1",j=11,a={0,3,-1},z={0,3,0}}}},{i=31,k=4,m=2})
    assert(hits==1 and hum.Health==0)
    hum.Health=100
    send(other,{life=22,seq=0,w=0})
    local function splash(kind,seq)
        send(user,{life=11,w=0,seq=seq-1},{i=seq,k=kind,m=1,fly={0,4,-10,0,0,0}})
        send(user,{life=11,w=0,seq=seq,shots={{n=seq,k=4,a={0,4,-10},z={0,3,-10}}}},{i=seq,k=kind,m=2})
    end
    splash(4,6)
    assert(hits==1 and hum.Health==100)
    splash(3,7)
    assert(hits==2 and hum.Health==0)
    send(other,nil)
    send(user,event(8,-20))
    assert(hits==2,"damage after opt-out")
    os.clock=oldClock
    print("Server relay gameplay checks OK")
end
