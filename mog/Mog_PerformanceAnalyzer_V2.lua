-- Mog Performance Analyzer V2
-- Temporary, reversible visual A/B/A benchmarks; no map geometry is deleted.
local W = game:GetService("Workspace")
local L = game:GetService("Lighting")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
if game.PlaceId ~= 114734437066467 then warn("[Mog Bench] Wrong place."); return end
local env = type(getgenv) == "function" and getgenv() or _G
if env.MogOptimizer and type(env.MogOptimizer.Stop) == "function" then
    pcall(env.MogOptimizer.Stop)
end
if env.MogPerformanceAnalyzer and type(env.MogPerformanceAnalyzer.Stop) == "function" then
    env.MogPerformanceAnalyzer.Stop()
end
local config = {SampleSeconds=5, SettleSeconds=2, SliceSeconds=0.003, DistantNPCStuds=80}
local state = {Config=config}
env.MogPerformanceAnalyzer=state
local cancelled, finished = false, false
local changes = {}
local connection
local report = {version="2.0", placeId=game.PlaceId, timestampUTC=os.date("!%Y-%m-%dT%H:%M:%SZ"), tests={}, config=config, notes={
    "A/B/A: original, changed, restored. Compare against the average of both original samples.",
    "Only temporary local visual changes. No scripts, remotes, collision or interaction modifications.",
    "Memory can stay cached after changes; short samples do not prove long-term RAM savings.",
    "FPS caps, streaming, movement and other players can confound measurements."
}}
local function safe(fn)
    local ok, v = pcall(fn)
    if ok then return v end
end
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function round(n) if finite(n) then return math.floor(n*100+0.5)/100 end end
local function restore()
    local fail=0
    for i=#changes,1,-1 do
        local c=changes[i]
        if not pcall(function() if c.obj[c.prop]==c.applied then c.obj[c.prop]=c.old end end) then
            -- Objects removed by streaming need no restoration.
            if c.obj.Parent then fail+=1 end
        end
    end
    table.clear(changes)
    return fail
end
local function save()
    report.cancelled=cancelled
    report.finished=finished
    local json=safe(function() return Http:JSONEncode(report) end)
    if not json then warn("[Mog Bench] JSON serialization failed"); return end
    local filename="Mog_PerformanceAnalyzer_V2_"..report.timestampUTC:gsub("[^%d]","")..".json"
    if type(writefile)=="function" and pcall(writefile,filename,json) then
        print("[Mog Bench] Report saved: "..filename)
    elseif type(setclipboard)=="function" and pcall(setclipboard,json) then
        print("[Mog Bench] Report copied to clipboard.")
    else
        print("[Mog Bench] Save unavailable. JSON:")
        for i=1,#json,4000 do print(json:sub(i,i+3999)) end
    end
end
function state.Stop()
    if finished or cancelled then return end
    cancelled=true
    report.cancelRestoreFailures=restore()
    if connection then connection:Disconnect() end
    save()
    print("[Mog Bench] Cancelled. Visual settings restored where possible.")
end
connection=UIS.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode==Enum.KeyCode.F7 then state.Stop() end
end)
local function waitFor(seconds)
    local untilTime=os.clock()+seconds
    while not cancelled and os.clock()<untilTime do task.wait(0.1) end
    return not cancelled
end
local function snapshot()
    local camera=W.CurrentCamera
    local pos=camera and camera.CFrame.Position
    local dir=camera and camera.CFrame.LookVector
    return {pos=pos,dir=dir,players=#Players:GetPlayers(),instances=safe(function() return Stats.InstanceCount end)}
end
local function sample()
    local frames, sum, bad33, bad50=0,0,0,0
    local times={}
    local statNames={"RenderCPUFrameTime","RenderGPUFrameTime","FrameTime","SceneDrawcallCount","SceneTriangleCount","InstanceCount"}
    local sums, nums={},{}
    local t0=os.clock()
    local nextStat=t0
    local start=snapshot()
    local movement,angle=0,0
    local minPlayers,maxPlayers=start.players,start.players
    local minInstances,maxInstances=start.instances,start.instances
    while not cancelled and os.clock()-t0<config.SampleSeconds do
        local dt=RS.RenderStepped:Wait()
        if cancelled then return end
        frames+=1;sum+=dt
        times[#times+1]=dt*1000
        if dt>1/30 then bad33+=1 end
        if dt>0.05 then bad50+=1 end
        if os.clock()>=nextStat then
            nextStat=os.clock()+0.5
            for _,name in ipairs(statNames) do
                local v=safe(function() return Stats[name] end)
                if finite(v) then sums[name]=(sums[name] or 0)+v;nums[name]=(nums[name] or 0)+1 end
            end
            local s=snapshot()
            if start.pos and s.pos then movement=math.max(movement,(start.pos-s.pos).Magnitude) end
            if start.dir and s.dir then angle=math.max(angle,math.deg(math.acos(math.clamp(start.dir:Dot(s.dir),-1,1)))) end
            minPlayers=math.min(minPlayers,s.players);maxPlayers=math.max(maxPlayers,s.players)
            if finite(s.instances) then
                minInstances=math.min(minInstances or s.instances,s.instances)
                maxInstances=math.max(maxInstances or s.instances,s.instances)
            end
        end
    end
    if cancelled or frames==0 then return end
    table.sort(times)
    local result={fps=round(frames/math.max(sum,0.001)),meanFrameMs=round(sum*1000/frames),
        medianFrameMs=round(times[math.ceil(frames*.5)]),p95FrameMs=round(times[math.ceil(frames*.95)]),
        p99FrameMs=round(times[math.ceil(frames*.99)]),worstFrameMs=round(times[frames]),
        slow33Percent=round(bad33*100/frames),slow50Percent=round(bad50*100/frames),
        frames=frames,seconds=round(sum),cameraMovement=round(movement),cameraAngle=round(angle),
        playersMin=minPlayers,playersMax=maxPlayers,instancesMin=minInstances,instancesMax=maxInstances}
    for _,name in ipairs(statNames) do
        if nums[name] then
            local v=sums[name]/nums[name]
            if name:find("Time",1,true) then result[name.."Ms"]=round(v*1000) else result[name]=round(v) end
        end
    end
    result.memoryMB=round(safe(function() return Stats:GetTotalMemoryUsageMb() end))
    result.memoryTagsMB={}
    for _,tag in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
        if tag.Name:find("Graphics") or tag.Name=="Instances" or tag.Name=="LuaHeap" then
            local v=round(safe(function() return Stats:GetMemoryUsageMbForTag(tag) end))
            if v then result.memoryTagsMB[tag.Name]=v end
        end
    end
    return result
end
local function set(o,prop,value,t)
    if cancelled or not o.Parent then return end
    local ok,old=pcall(function() return o[prop] end)
    if not ok then t.unavailable+=1; return end
    if old==value then t.already+=1; return end
    local success,err=pcall(function() o[prop]=value end)
    if success then
        changes[#changes+1]={obj=o,prop=prop,old=old,applied=value}
        local actual=safe(function() return o[prop] end)
        if actual==value then t.changed+=1
        else t.unavailable+=1 end
    else
        t.unavailable+=1
        if not t.firstError then t.firstError=tostring(err):sub(1,250) end
    end
end
local function scan(roots,fn)
    local stack={}
    for _,o in ipairs(roots) do stack[#stack+1]=o end
    local limit=os.clock()+config.SliceSeconds
    while #stack>0 and not cancelled do
        local o=table.remove(stack)
        if o.Parent then
            fn(o)
            for _,c in ipairs(o:GetChildren()) do stack[#stack+1]=c end
        end
        if os.clock()>=limit then task.wait();limit=os.clock()+config.SliceSeconds end
    end
end
local function cityRoots()
    local out={}
    local city=W:FindFirstChild("USJP_City")
    if city then out[#out+1]=city end
    for _,o in ipairs(W:GetChildren()) do
        if o.Name:match("^StreetTree_%d+$") then out[#out+1]=o end
    end
    return out
end
local function streetLights()
    local out={}
    local city=W:FindFirstChild("USJP_City")
    if city then
        for _,n in ipairs({"UnitedStates","Japan"}) do
            local country=city:FindFirstChild(n)
            local lights=country and country:FindFirstChild("Lights_v20")
            if lights then out[#out+1]=lights end
        end
    end
    return out
end
local tests={
    {id="city_mesh_automatic",label="City mesh automatic LOD",run=function(t)
        scan(cityRoots(),function(o)
            if o:IsA("MeshPart") and o.Anchored and o.RenderFidelity==Enum.RenderFidelity.Precise then
                set(o,"RenderFidelity",Enum.RenderFidelity.Automatic,t)
            end
        end)
    end},
    {id="city_mesh_performance",label="City mesh performance LOD",run=function(t)
        scan(cityRoots(),function(o)
            if o:IsA("MeshPart") and o.Anchored then set(o,"RenderFidelity",Enum.RenderFidelity.Performance,t) end
        end)
    end},
    {id="distant_npc_lod",label="Distant NPC mesh automatic LOD",run=function(t)
        local roots={}
        local cam=W.CurrentCamera
        if not cam then return end
        local p=cam.CFrame.Position
        for _,name in ipairs({"HallwayNPCs","QuestNPCs"}) do
            local folder=W:FindFirstChild(name)
            if folder then
                for _,npc in ipairs(folder:GetChildren()) do
                    local r=npc:FindFirstChild("HumanoidRootPart")
                    if r and r:IsA("BasePart") and (r.Position-p).Magnitude>config.DistantNPCStuds then roots[#roots+1]=npc end
                end
            end
        end
        scan(roots,function(o)
            if o:IsA("MeshPart") and o.RenderFidelity==Enum.RenderFidelity.Precise then set(o,"RenderFidelity",Enum.RenderFidelity.Automatic,t) end
        end)
    end},
    {id="city_material_reflections",label="City material reflections",run=function(t)
        scan(cityRoots(),function(o)
            if o:IsA("BasePart") and o.Anchored and o.Reflectance>0 then set(o,"Reflectance",0,t) end
        end)
    end},
    {id="city_surface_detail",label="City surface normal/roughness/metal detail only",run=function(t)
        scan(cityRoots(),function(o)
            if o:IsA("SurfaceAppearance") and o.Parent:IsA("BasePart") and o.Parent.Anchored then
                for _,prop in ipairs({"NormalMap","RoughnessMap","MetalnessMap"}) do set(o,prop,"",t) end
            end
        end)
    end},
    {id="street_lights",label="Decorative street lights only",run=function(t)
        scan(streetLights(),function(o) if o:IsA("Light") then set(o,"Enabled",false,t) end end)
    end},
    {id="environment_post",label="Ambient post effects",run=function(t)
        for _,o in ipairs(L:GetChildren()) do
            if o:IsA("BloomEffect") or o:IsA("SunRaysEffect") or o:IsA("DepthOfFieldEffect") then set(o,"Enabled",false,t) end
        end
    end},
    {id="water_and_grass",label="Water reflections/waves and terrain grass",run=function(t)
        local o=W:FindFirstChildOfClass("Terrain")
        if o then
            set(o,"WaterReflectance",0,t);set(o,"WaterWaveSize",0,t);set(o,"WaterWaveSpeed",0,t);set(o,"Decoration",false,t)
        end
    end},
    {id="global_shadows",label="Global shadows",run=function(t) set(L,"GlobalShadows",false,t) end},
}
local function compare(a,b,c)
    local d={}
    local function delta(k,lower)
        if finite(a[k]) and finite(b[k]) and finite(c[k]) then
            local base=(a[k]+c[k])/2
            if base>0 then d[k.."ImprovementPercent"]=round((lower and (base-b[k]) or (b[k]-base))*100/base) end
            d[k.."Delta"]=round(b[k]-base)
        end
    end
    delta("fps",false);delta("meanFrameMs",true);delta("p95FrameMs",true)
    delta("p99FrameMs",true);delta("memoryMB",true);delta("RenderCPUFrameTimeMs",true)
    delta("RenderGPUFrameTimeMs",true);delta("SceneDrawcallCount",true);delta("SceneTriangleCount",true)
    d.baselineDriftPercent=round(math.abs(a.fps-c.fps)/math.max((a.fps+c.fps)/2,0.01)*100)
    local moved=math.max(a.cameraMovement,b.cameraMovement,c.cameraMovement)>2 or math.max(a.cameraAngle,b.cameraAngle,c.cameraAngle)>5
    local playersChanged=math.min(a.playersMin,b.playersMin,c.playersMin)~=math.max(a.playersMax,b.playersMax,c.playersMax)
    local streaming=false
    if a.instancesMin and b.instancesMin and c.instancesMin and a.instancesMax and b.instancesMax and c.instancesMax then
        local lo=math.min(a.instancesMin,b.instancesMin,c.instancesMin)
        local hi=math.max(a.instancesMax,b.instancesMax,c.instancesMax)
        streaming=(hi-lo)/math.max(lo,1)>.03
    end
    d.cameraMoved=moved;d.playerCountChanged=playersChanged;d.instanceCountChanged=streaming
    d.reliable=not moved and not playersChanged and not streaming and d.baselineDriftPercent<=10
    return d
end
local function main()
    report.graphicsQuality=safe(function() return tostring(UserSettings():GetService("UserGameSettings").SavedQualityLevel) end)
    report.streamingEnabled=safe(function() return W.StreamingEnabled end)
    print("[Mog Bench] Keep camera still, avoid combat. F7 cancels and restores.")
    if not waitFor(3) then return end
    for i,test in ipairs(tests) do
        if cancelled then return end
        local t={id=test.id,label=test.label,changed=0,already=0,unavailable=0,status="running"}
        report.tests[#report.tests+1]=t
        print(("[Mog Bench] %d/%d %s"):format(i,#tests,test.label))
        t.before=sample()
        if cancelled then return end
        local ok,err=pcall(test.run,t)
        if cancelled then return end
        if not ok then t.error=tostring(err):sub(1,250) end
        if not ok or t.changed==0 then
            t.restoreFailures=restore()
            t.status=not ok and "error" or (t.unavailable>0 and "unsupported" or "no_changes")
        else
            if not waitFor(config.SettleSeconds) then return end
            t.during=sample()
            if cancelled then return end
            t.restoreFailures=restore()
            if not waitFor(config.SettleSeconds) then return end
            t.after=sample()
            if cancelled then return end
            if t.before and t.during and t.after then
                t.comparison=compare(t.before,t.during,t.after)
                t.status="measured"
                print(("[Mog Bench] FPS %.1f -> %.1f -> %.1f | changed %d | drift %.1f%%"):format(t.before.fps,t.during.fps,t.after.fps,t.changed,t.comparison.baselineDriftPercent))
            else t.status="incomplete" end
        end
        save()
        if t.restoreFailures>0 then error("Restoration failed; stop further tests") end
        if not waitFor(0.5) then return end
    end
end
task.spawn(function()
    local ok,err=xpcall(main,debug.traceback)
    if cancelled then return end
    report.finalRestoreFailures=restore()
    if not ok then report.error=tostring(err):sub(1,1000);warn("[Mog Bench] "..tostring(err)) end
    finished=true
    if connection then connection:Disconnect() end
    save()
    print("[Mog Bench] Finished. All temporary changes restored where possible.")
end)
