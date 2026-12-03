-- Mog Quest Analyzer V1 | Read-only visible quest journal
local Players = game:GetService("Players")
local W = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
local Http = game:GetService("HttpService")
local PS = game:GetService("ProximityPromptService")
if game.PlaceId ~= 114734437066467 then warn("[Mog Quest] Wrong place"); return end
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local env = type(getgenv)=="function" and getgenv() or _G
local previous = env.MogQuestAnalyzer
if type(previous)=="table" and type(previous.Stop)=="function" then pcall(previous.Stop) end
local state={}
env.MogQuestAnalyzer=state
local started=os.clock()
local stamp=os.date("!%Y%m%d_%H%M%S")
local filename="Mog_QuestAnalyzer_"..stamp..".json"
local latest="Mog_QuestAnalyzer_LATEST.json"
local report={version="1.0",placeId=game.PlaceId,startedUTC=os.date("!%Y-%m-%dT%H:%M:%SZ"),events={},initialWorld={},uiCandidates={},finished=false,droppedEvents=0,notes={"Only local visible quest information and manual interaction observations.","No remote calls, simulated input, script source, chat or inventory collected.","Streaming may hide objects outside the current area."}}
local stopped=false
local conns={}
local MAX_EVENTS=3000
local MAX_UI=150
local MAX_WORLD=300
local lastUI,lastWorld,lastPos
local lastSave=0
local function safe(fn)
    local ok,v=pcall(fn)
    if ok then return v end
end
local function rounded(n) return math.floor(n*10+0.5)/10 end
local function vector(v) return v and {rounded(v.X),rounded(v.Y),rounded(v.Z)} or nil end
local function pos()
    local c=player.Character
    local p=c and c:FindFirstChild("HumanoidRootPart")
    return p and p.Position
end
local function path(o,root)
    local names={}
    while o and o~=root do
        table.insert(names,1,o.Name)
        o=o.Parent
    end
    return table.concat(names,"/")
end
local function event(kind,data)
    if stopped then return end
    if #report.events>=MAX_EVENTS then
        report.droppedEvents+=1
        return
    end
    report.events[#report.events+1]={time=rounded(os.clock()-started),kind=kind,position=vector(pos()),data=data}
end
local function save(copy)
    report.durationSeconds=rounded(os.clock()-started)
    local json=safe(function() return Http:JSONEncode(report) end)
    if not json then warn("[Mog Quest] Could not encode report");return end
    local success=false
    if type(writefile)=="function" then
        success=pcall(writefile,filename,json)
        pcall(writefile,latest,json)
    end
    if success then
        print(("[Mog Quest] Saved %d events: %s"):format(#report.events,filename))
    elseif copy and type(setclipboard)=="function" and pcall(setclipboard,json) then
        print("[Mog Quest] Report copied to clipboard.")
    elseif copy then
        print("[Mog Quest] JSON follows:")
        for i=1,#json,4000 do print(json:sub(i,i+3999)) end
    else
        warn("[Mog Quest] File API unavailable. Press F6 to export.")
    end
    lastSave=os.clock()
end
local function questPath(o)
    local a=o
    while a and a.Parent~=W do a=a.Parent end
    if a and (a.Name=="QuestWorld" or a.Name=="QuestNPCs" or a.Name=="HallwayNPCs") then
        return path(o,W)
    end
end
local function visible(o)
    local a=o
    while a and a~=gui do
        if a:IsA("GuiObject") and (not a.Visible or a.AbsoluteSize.X<=0 or a.AbsoluteSize.Y<=0) then return false end
        if a:IsA("LayerCollector") and not a.Enabled then return false end
        a=a.Parent
    end
    return a==gui
end
local hints={"quest","mission","objective","task","dialog","dialogue","talk","chapter","story","progress","journal","subtitle","conversation"}
local blocked={"chat","bubblechat","trade","whisper","message","friends","leaderboard","inventory","playerlist","password","email"}
local function has(s,words)
    for _,word in ipairs(words) do if s:find(word,1,true) then return true end end
    return false
end
local function clean(s)
    s=tostring(s or ""):gsub("<[^>]->",""):gsub("%s+"," "):sub(1,400)
    return s
end
local function uiSnapshot()
    local out={}
    local stack=gui:GetChildren()
    local deadline=os.clock()+0.003
    while #stack>0 and not stopped do
        local o=table.remove(stack)
        if o.Parent then
            local p=path(o,gui)
            local lower=p:lower()
            if not has(lower,blocked) then
                if (o:IsA("TextLabel") or o:IsA("TextButton")) and visible(o) and has(lower,hints) then
                    local value=clean(o.Text)
                    if value~="" and #out<MAX_UI then
                        out[#out+1]={path=p,text=value,class=o.ClassName}
                    end
                end
                for _,c in ipairs(o:GetChildren()) do stack[#stack+1]=c end
            end
        end
        if os.clock()>=deadline then task.wait();deadline=os.clock()+0.003 end
    end
    table.sort(out,function(a,b) return a.path..a.text<b.path..b.text end)
    return out
end
local function fingerprint(items)
    local s={}
    for _,v in ipairs(items) do s[#s+1]=v.path.."|"..tostring(v.text or v.action or "").."|"..tostring(v.enabled).."|"..tostring(v.object or "") end
    return table.concat(s,"\n")
end
local function worldSnapshot()
    local out={}
    local roots={}
    local q=W:FindFirstChild("QuestWorld")
    local n=W:FindFirstChild("QuestNPCs")
    if q then roots[#roots+1]=q end
    if n then roots[#roots+1]=n end
    local origin=pos()
    local deadline=os.clock()+0.003
    while #roots>0 and not stopped do
        local o=table.remove(roots)
        if o.Parent then
            local p=path(o,W)
            if o:IsA("ProximityPrompt") then
                local parent=o.Parent
                local v
                if parent:IsA("Attachment") then v=parent.WorldPosition
                elseif parent:IsA("BasePart") then v=parent.Position end
                if #out<MAX_WORLD then
                    out[#out+1]={path=p,action=clean(o.ActionText),object=clean(o.ObjectText),enabled=o.Enabled,position=vector(v),maxDistance=o.MaxActivationDistance}
                end
            elseif o:IsA("BasePart") and p:find("QuestWorld/Waypoints/",1,true) then
                if #out<MAX_WORLD then out[#out+1]={path=p,position=vector(o.Position),class=o.ClassName} end
            end
            for _,c in ipairs(o:GetChildren()) do roots[#roots+1]=c end
        end
        if os.clock()>=deadline then task.wait();deadline=os.clock()+0.003 end
    end
    table.sort(out,function(a,b) return a.path<b.path end)
    return out
end
local function promptData(prompt)
    local p=questPath(prompt)
    local name=prompt.Name:lower()
    local action=clean(prompt.ActionText)
    if not p and not has(name,{"quest","talk","mission","dialog"}) and not has(action:lower(),{"talk","quest","mission","speak","convers","falar"}) then return end
    return {path=p or path(prompt,W),action=action,object=clean(prompt.ObjectText)}
end
conns[#conns+1]=PS.PromptShown:Connect(function(prompt)
    local d=promptData(prompt)
    if d then event("prompt_shown",d) end
end)
conns[#conns+1]=PS.PromptTriggered:Connect(function(prompt,who)
    if who and who~=player then return end
    local d=promptData(prompt)
    if d then event("manual_prompt",d) end
end)
local function mark()
    event("manual_checkpoint",{note="User marked important quest step"})
    print("[Mog Quest] Checkpoint recorded.")
end
function state.Stop()
    if stopped then return end
    event("session_end",{})
    stopped=true
    report.finished=true
    for _,c in ipairs(conns) do c:Disconnect() end
    save(true)
    if env.MogQuestAnalyzer==state then env.MogQuestAnalyzer=nil end
    print("[Mog Quest] Finished.")
end
conns[#conns+1]=UIS.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.KeyCode==Enum.KeyCode.F6 then save(true)
    elseif input.KeyCode==Enum.KeyCode.F7 then mark()
    elseif input.KeyCode==Enum.KeyCode.F9 then state.Stop() end
end)
task.spawn(function()
    local ok,err=pcall(function()
        print("[Mog Quest] Recording. F7 checkpoint | F6 save | F9 finish.")
        local candidates={}
        for _,o in ipairs(gui:GetChildren()) do
            if not has(o.Name:lower(),blocked) then candidates[#candidates+1]={name=o.Name,class=o.ClassName} end
        end
        report.uiCandidates=candidates
        report.initialWorld=worldSnapshot()
        lastWorld=fingerprint(report.initialWorld)
        event("session_start",{})
        local nextWorld=0
        local nextMovement=0
        while not stopped do
            local items=uiSnapshot()
            if stopped then break end
            local f=fingerprint(items)
            if f~=lastUI then
                lastUI=f
                event("visible_quest_ui",items)
            end
            local now=os.clock()
            if now>=nextWorld then
                nextWorld=now+4
                local world=worldSnapshot()
                local w=fingerprint(world)
                if not stopped and w~=lastWorld then
                    lastWorld=w
                    event("quest_world_changed",world)
                end
            end
            if now>=nextMovement then
                nextMovement=now+3
                local p=pos()
                if p and (not lastPos or (p-lastPos).Magnitude>=12) then
                    lastPos=p
                    event("movement_checkpoint",{})
                end
            end
            if now-lastSave>=30 and not stopped then save(false) end
            task.wait(0.45)
        end
    end)
    if not ok and not stopped then
        report.error=tostring(err):sub(1,500)
        warn("[Mog Quest] "..report.error)
        state.Stop()
    end
end)
