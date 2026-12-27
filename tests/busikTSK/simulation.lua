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
 if k=="Activated" or k=="InputBegan" or k=="InputEnded" or k=="DescendantAdded" or k=="DescendantRemoving" or k=="CharacterRemoving" or k=="RenderStepped" or k=="MenuOpened" or k=="MenuClosed" then self[k]=signal() return self[k] end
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
function methods:PivotTo(frame)
 local change=frame*(self.WorldPivot or cf()):Inverse()
 for _,p in ipairs(self:GetDescendants()) do if p:IsA('BasePart') then p.CFrame=change*p.CFrame end end
 self.WorldPivot=frame
end
function methods:Destroy()self.Parent=nil self.dead=true for _,p in ipairs(self:GetChildren())do p:Destroy()end end
function methods:GetPropertyChangedSignal()return signal()end
function methods:Play()end
function methods:Stop()end
function methods:Move()end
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
function input:GetMouseDelta()return v()end
function input:IsMouseButtonPressed()return false end
input.MouseEnabled=true input.KeyboardEnabled=true
input.TouchEnabled=true input.InputChanged=signal()
function http:GenerateGUID()return string.rep("a",32)end
local data={}
function http:JSONDecode(body)if #body>1000 then return dofile("glb.lua")end return assert(data[body])end
function http:JSONEncode(t)local k=tostring(t)data[k]=t return k end
game={RunService=run,Players=players,UserInputService=input,HttpService=http,PlaceId=123,JobId=string.rep("a",36)}
function game:GetService(k)return self[k]end
function players:GetPlayerByUserId(id)return self[id]end
local function player(id)
 local p=obj("Player","User",players)
 p.UserId=id players[id]=p
 p.CameraMinZoomDistance=1 p.CameraMaxZoomDistance=40
 local char=obj("Model","Avatar",workspace)
 p.Character=char
 local root=obj("Part","HumanoidRootPart",char)
 root.Size=v(2,2,1) root.CFrame=cf(0,3,0) root.Anchored=false
 local hum=obj("Humanoid","Humanoid",char)
 hum.HipHeight=2 hum.WalkSpeed=16 hum.FloorMaterial="Ground" hum.MoveDirection=v() hum.Health=100 hum.AutoRotate=true hum.RigType="R15"
 for _,n in ipairs({"Head","UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftHand","RightHand","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot"})do obj("Part",n,char).CFrame=cf(0,3,0) end
 return p,root,hum
end
local user,root,hum=player(1)
local other=player(2)
players.LocalPlayer=user
local api={Colors={Accent=v(),Muted=v()},ui={},cleanup={},Garage={}}
local peerState
local own
local lastImpact,forceHit
function api.Garage:Exchange(body)
 local m=http:JSONDecode(body)
 own=m.state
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
if arg[2]=="ws" then
 WebSocket={connect=function(url)
    assert(url:match("wss://axahub%-garage%-v4"))
    local s={OnMessage=signal(),OnClose=signal()}
    function s:Send(data)self.OnMessage:fire(api.Garage:Exchange(data))end
    function s:Close()self.OnClose:fire()end
    return s
 end}
end
if arg[2]=="offline" then api.Garage=nil end
local addon=dofile("AXAHUB_TCK.lua")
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
step(14)
if arg[2]~="offline" then assert(own and own.z==1,ui.garage_sync.Text) end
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
step(18)
assert(workspace:FindFirstChild("TCK_LocalFX"):FindFirstChild("Flash"))
step(120)
keys={}
ui.geran_remove.cb()
print("FPV hover + impact OK")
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
for _,fn in ipairs(api.cleanup)do fn() end
print("Cleanup OK")
