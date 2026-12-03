-- Mog Optimizer V4: reversible, distance-based cosmetic simplification
local W = game:GetService("Workspace")
local P = game:GetService("Players")
local U = game:GetService("UserInputService")
local R = game:GetService("RunService")
local S = game:GetService("Stats")
local H = game:GetService("HttpService")
if game.PlaceId ~= 114734437066467 then warn("[Mog V4] Wrong place"); return end
local env = type(getgenv) == "function" and getgenv() or _G
local old = env.MogOptimizer
if type(old) == "table" and type(old.Stop) == "function" then pcall(old.Stop) end
local state = {}
env.MogOptimizer = state
local gui = P.LocalPlayer:WaitForChild("PlayerGui")
local enabled, stopped, strong, mapOff, testing = false, false, false, false, true
local token = 0
local cache = setmetatable({}, {__mode="k"})
local tracked = {}
local conns = {}
local saved = {}
local viewportCache = {}
local mapDirty = true
local cfg = {interval=3, far=90, near=65, strongFar=60, strongNear=40, slice=0.002}
state.Config = cfg
local function safe(f)
    local ok,v=pcall(f)
    if ok then return v end
end
local function set(o,p,v,kind)
    if not enabled or stopped or not o.Parent then return end
    local rec=saved[o]
    if rec and rec[p] then return end
    local ok,b=pcall(function() return o[p] end)
    if not ok or b==v then return end
    if pcall(function() o[p]=v end) then
        rec=rec or {}
        rec[p]={old=b,new=v,kind=kind}
        saved[o]=rec
    end
end
local function restore(o,kind)
    local rec=saved[o]
    if not rec then return end
    for p,r in pairs(rec) do
        if not kind or r.kind==kind then
            pcall(function() if o[p]==r.new then o[p]=r.old end end)
            rec[p]=nil
        end
    end
    if not next(rec) then saved[o]=nil end
end
local function restoreAll(kind)
    for o in pairs(saved) do restore(o,kind) end
end
local function alive(t) return enabled and not stopped and token==t end
local function pause(t,deadline)
    if os.clock()>=deadline then task.wait(); deadline=os.clock()+cfg.slice end
    return alive(t),deadline
end
local types={Hair=true,Hat=true,Back=true,Shoulder=true,Neck=true,Waist=true}
local function accessory(a)
    if not a:IsA("Accessory") then return end
    local h=a:FindFirstChild("Handle")
    if not h or not h:IsA("BasePart") or h.CanCollide then return end
    local k=safe(function() return a.AccessoryType.Name end)
    if not types[k] then return end
    for _,d in ipairs(a:GetDescendants()) do
        if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") or d:IsA("TouchTransmitter")
            or d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Trail")
            or d:IsA("Beam") or d:IsA("Highlight") or d:IsA("BillboardGui") then return end
    end
    return h
end
local function rootNpc(o,root)
    while o and o.Parent~=root do o=o.Parent end
    return o
end
local function track(root)
    if tracked[root] then return end
    tracked[root]=true
    local function dirty(o)
        local npc=rootNpc(o,root)
        if npc and cache[npc] then cache[npc].dirty=true end
    end
    conns[#conns+1]=root.DescendantAdded:Connect(dirty)
    conns[#conns+1]=root.DescendantRemoving:Connect(dirty)
end
local function restoreEntry(e)
    for _,o in ipairs(e.handles) do restore(o) end
    for _,o in ipairs(e.strokes) do restore(o) end
end
local function build(npc,t)
    local prev=cache[npc]
    if prev and not prev.dirty then return prev end
    if prev then restoreEntry(prev) end
    local e={handles={},strokes={},dirty=false,far=false}
    cache[npc]=e
    local stack=npc:GetChildren()
    local deadline=os.clock()+cfg.slice
    while #stack>0 do
        local ok;ok,deadline=pause(t,deadline)
        if not ok then cache[npc]=nil;return end
        local o=table.remove(stack)
        if o.Parent then
            if o:IsA("Accessory") then
                local h=accessory(o)
                if h then e.handles[#e.handles+1]=h end
            elseif o:IsA("UIStroke") then
                local a=o.Parent
                while a and a~=npc do
                    if a:IsA("BillboardGui") then e.strokes[#e.strokes+1]=o;break end
                    a=a.Parent
                end
            end
            for _,d in ipairs(o:GetChildren()) do stack[#stack+1]=d end
        end
    end
    return e
end
local function updateNpc(npc,pos,t)
    if not npc:IsA("Model") or P:GetPlayerFromCharacter(npc) then return end
    local hrp=npc:FindFirstChild("HumanoidRootPart")
    if not hrp or not hrp:IsA("BasePart") or not npc:FindFirstChildOfClass("Humanoid") then return end
    local d=(hrp.Position-pos).Magnitude
    local far=strong and cfg.strongFar or cfg.far
    local near=strong and cfg.strongNear or cfg.near
    local e=cache[npc]
    if not e and d<far then return end
    e=build(npc,t)
    if not e or not alive(t) then return end
    if e.far and d<=near then restoreEntry(e);e.far=false
    elseif not e.far and d>=far then
        for _,o in ipairs(e.handles) do
            if o.Parent and accessory(o.Parent)==o then set(o,"LocalTransparencyModifier",1,"accessory") end
        end
        for _,o in ipairs(e.strokes) do set(o,"Enabled",false,"stroke") end
        e.far=true
    end
end
local function isMap(o)
    if not o:IsA("ViewportFrame") then return false end
    local a=o
    while a and a~=gui do
        local n=a.Name:lower():gsub("[^%w]","")
        if n=="minimap" or n=="minimapgui" or n=="minimapframe" or n=="minimapviewport" or n=="minimaphud" then return true end
        a=a.Parent
    end
    return false
end
local function updateMap(t)
    if not mapOff then return end
    if mapDirty then
        viewportCache={}
        local stack=gui:GetChildren()
        local deadline=os.clock()+cfg.slice
        while #stack>0 do
            local ok;ok,deadline=pause(t,deadline)
            if not ok then return end
            local o=table.remove(stack)
            if o.Parent then
                if isMap(o) then viewportCache[#viewportCache+1]=o end
                if not o:IsA("ViewportFrame") then
                    for _,d in ipairs(o:GetChildren()) do stack[#stack+1]=d end
                end
            end
        end
        mapDirty=false
    end
    for _,o in ipairs(viewportCache) do set(o,"Visible",false,"map") end
end
local function sweep(t)
    local cam=W.CurrentCamera
    if not cam then return end
    local pos=cam.CFrame.Position
    local deadline=os.clock()+cfg.slice
    for _,name in ipairs({"HallwayNPCs","QuestNPCs"}) do
        local root=W:FindFirstChild(name)
        if root then
            track(root)
            for _,npc in ipairs(root:GetChildren()) do
                local ok;ok,deadline=pause(t,deadline)
                if not ok then return end
                updateNpc(npc,pos,t)
            end
        end
    end
    for npc,e in pairs(cache) do
        if not npc:IsDescendantOf(W) then restoreEntry(e);cache[npc]=nil end
    end
    for o in pairs(saved) do if not o.Parent then saved[o]=nil end end
    if alive(t) then updateMap(t) end
end
local function toggle(on)
    token+=1
    enabled=on
    if not on then restoreAll();cache=setmetatable({}, {__mode="k"}) end
    print("[Mog V4] "..(on and "ON" or "OFF"))
end
function state.Stop()
    if stopped then return end
    toggle(false);stopped=true
    for _,c in ipairs(conns) do c:Disconnect() end
    if env.MogOptimizer==state then env.MogOptimizer=nil end
end
state.SetEnabled=toggle
conns[#conns+1]=gui.DescendantAdded:Connect(function(o)
    if o:IsA("ViewportFrame") then mapDirty=true end
end)
conns[#conns+1]=U.InputBegan:Connect(function(i,processed)
    if processed or stopped then return end
    if i.KeyCode==Enum.KeyCode.F9 then state.Stop();return end
    if testing then return end
    if i.KeyCode==Enum.KeyCode.F8 then toggle(not enabled)
    elseif i.KeyCode==Enum.KeyCode.F6 then
        strong=not strong;token+=1
        restoreAll("accessory");restoreAll("stroke")
        cache=setmetatable({}, {__mode="k"})
        print("[Mog V4] "..(strong and "Performance" or "Balanced"))
    elseif i.KeyCode==Enum.KeyCode.F7 then
        mapOff=not mapOff;mapDirty=true;token+=1
        if not mapOff then restoreAll("map") end
        print("[Mog V4] Optional minimap viewport: "..(mapOff and "OFF" or "ON"))
    end
end)
local function rnd(x) return math.floor(x*100+0.5)/100 end
local function sample(sec)
    local start=os.clock()
    local n,total,slow=0,0,0
    local times={}
    local pmin,pmax=#P:GetPlayers(),#P:GetPlayers()
    local camera=W.CurrentCamera
    local cf=camera and camera.CFrame
    local moved=false
    local nextCheck=0
    while not stopped and os.clock()-start<sec do
        local dt=R.RenderStepped:Wait()
        if stopped then return end
        n+=1;total+=dt;times[#times+1]=dt*1000
        if dt>0.05 then slow+=1 end
        if os.clock()>=nextCheck then
            nextCheck=os.clock()+0.5
            local count=#P:GetPlayers()
            pmin=math.min(pmin,count);pmax=math.max(pmax,count)
            local c=W.CurrentCamera
            if cf and c and ((cf.Position-c.CFrame.Position).Magnitude>2 or cf.LookVector:Dot(c.CFrame.LookVector)<0.996) then moved=true end
        end
    end
    if n==0 or stopped then return end
    table.sort(times)
    return {fps=rnd(n/math.max(total,0.001)),p95Ms=rnd(times[math.ceil(n*0.95)]),worstMs=rnd(times[#times]),slow50Percent=rnd(slow*100/n),memoryMB=safe(function()return rnd(S:GetTotalMemoryUsageMb())end),drawCalls=safe(function()return S.SceneDrawcallCount end),triangles=safe(function()return S.SceneTriangleCount end),playersMin=pmin,playersMax=pmax,cameraMoved=moved}
end
local function countChanges()
    local out={accessory=0,stroke=0,map=0}
    for _,rec in pairs(saved) do for _,r in pairs(rec) do out[r.kind]+=1 end end
    return out
end
task.spawn(function()
    print("[Mog V4] Initial test: stay still; F9 stops and restores.")
    local ok,err=pcall(function()
        local a=sample(6)
        if not a or stopped then return end
        toggle(true);sweep(token);task.wait(2)
        local b=sample(6)
        if not b or stopped then return end
        local affected=countChanges()
        toggle(false);task.wait(2)
        local c=sample(6)
        if not c or stopped then return end
        local base=(a.fps+c.fps)/2
        local drift=math.abs(a.fps-c.fps)/math.max(base,0.01)*100
        local comparable=a.playersMin==a.playersMax and a.playersMin==b.playersMin and b.playersMin==b.playersMax and b.playersMin==c.playersMin and c.playersMin==c.playersMax and not a.cameraMoved and not b.cameraMoved and not c.cameraMoved and drift<=10
        local report={version="4.0",before=a,during=b,after=c,affected=affected,comparable=comparable,baselineDriftPercent=rnd(drift),fpsChangePercent=rnd((b.fps-base)/math.max(base,0.01)*100)}
        print(("[Mog V4] FPS %.1f -> %.1f -> %.1f | accessories=%d | strokes=%d | comparable=%s"):format(a.fps,b.fps,c.fps,affected.accessory,affected.stroke,tostring(comparable)))
        if type(writefile)=="function" then pcall(function()writefile("Mog_Optimizer_V4_Test.json",H:JSONEncode(report))end) end
    end)
    testing=false
    if stopped then return end
    if not ok then warn("[Mog V4] Test failed: "..tostring(err));toggle(false) end
    toggle(true)
    print("[Mog V4] F8 toggle | F6 stronger distance mode | F7 optional minimap | F9 stop")
    while not stopped do
        if enabled then
            local success,e=pcall(sweep,token)
            if not success then warn("[Mog V4] "..tostring(e));toggle(false) end
        end
        task.wait(cfg.interval)
    end
end)
