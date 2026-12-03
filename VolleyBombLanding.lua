




local CORE = [=[local P=game:GetService('Players')
local R=game:GetService('ReplicatedStorage')
local Run=game:GetService('RunService')
local U=game:GetService('UserInputService')
local CAS=game:GetService('ContextActionService')
local T=game:GetService('TweenService')
local W=game:GetService('Workspace')
local Http=game:GetService('HttpService')
local me=P.LocalPlayer
local C={Main=true,Practice=true,SmartDive=false,
    Radius=3.1,MainColor=Color3.fromRGB(75,255,150),
    PracticeColor=Color3.fromRGB(85,200,255),
    DiveLead=0.55,MinLead=0.15,MaxLead=1.5,
    MinSpeed=52,MinFall=5,MaxError=1.2,
    DiveReach=24,DiveSpeed=100,DiveCooldown=1.2,
    ChaseRange=85,ChaseWindow=3.5,StopDistance=11,
    AimDelay=0.06,InputDelay=0.065,LockSpeed=9,
    SafetyLead=0.08, MinNativeLead=0.24,
    MaxEarlyWait=5.2, EmergencyWindow=0.020,
    SteerDive=true, 
    CameraServe=false,Indicator=true,IndicatorCounter=false,Touchs=true,
    Optimizer=false}
local env=_G
if type(getgenv)=='function' then
    local ok,e=pcall(getgenv)
    if ok and type(e)=='table' then env=e end
end
local saveFile='VolleyBombLanding_settings.json'
local savedKeys={'SmartDive',
    'DiveLead','CameraServe','Indicator','IndicatorCounter','Touchs',
    'Optimizer'}
local uiPrefs={}
local saveLocation='sessao'
local hasV65Preferences=false
local function loadSettings(data)
    if type(data)~='table' then return end
    if data.Version=='6.5' or data.Version=='6.6' or data.Version=='6.7' or data.Version=='6.8' or data.Version=='6.9' or data.Version=='7.0' or data.Version=='7.1' or data.Version=='7.2' or data.Version=='7.3' or data.Version=='7.4' or data.Version=='7.5' or data.Version=='7.6' or data.Version=='7.7' or data.Version=='7.8' or data.Version=='7.9' or data.Version=='8.0' or data.Version=='8.1' or data.Version=='8.2' or data.Version=='8.3' or data.Version=='8.4' or data.Version=='8.5' or data.Version=='8.6' or data.Version=='8.8' or data.Version=='8.9' or data.Version=='9.0' or data.Version=='9.1' or data.Version=='9.2' or data.Version=='9.3' or data.Version=='9.4' or data.Version=='9.5' or data.Version=='9.6' or data.Version=='9.7' or data.Version=='9.8' or data.Version=='9.9' or data.Version=='9.10' or data.Version=='9.11' or data.Version=='9.12' or data.Version=='9.13' or data.Version=='9.14' or data.Version=='9.15' or data.Version=='9.16' or data.Version=='9.17' or data.Version=='9.18' or data.Version=='9.19' or data.Version=='9.20' or data.Version=='9.21' or data.Version=='9.22' or data.Version=='9.23' or data.Version=='9.24' or data.Version=='9.25' or data.Version=='9.26' or data.Version=='9.27' or data.Version=='9.28' or data.Version=='9.29' or data.Version=='9.30' or data.Version=='9.31' or data.Version=='9.32' or data.Version=='9.33' or data.Version=='9.34' or data.Version=='9.35' or data.Version=='9.36' or data.Version=='9.37' or data.Version=='9.38' or data.Version=='9.39' or data.Version=='9.40' or data.Version=='9.41' or data.Version=='9.42' or data.Version=='9.43' or data.Version=='9.44' or data.Version=='9.45' or data.Version=='9.46' or data.Version=='9.47' or data.Version=='9.48' or data.Version=='9.49' or data.Version=='9.50' or data.Version=='9.51' or data.Version=='9.52' or data.Version=='9.53' or data.Version=='9.54' or data.Version=='9.55' or data.Version=='9.56' or data.Version=='9.57' or data.Version=='9.59' or data.Version=='9.60' or data.Version=='9.61' or data.Version=='9.62' or data.Version=='9.63' or data.Version=='9.64' or data.Version=='9.65' or data.Version=='9.66' or data.Version=='9.67' or data.Version=='9.68' or data.Version=='9.69' or data.Version=='9.70' or data.Version=='9.71' or data.Version=='9.72' or data.Version=='9.73' or data.Version=='9.74' or data.Version=='9.75' or data.Version=='9.76' or data.Version=='9.77' or data.Version=='9.78' or data.Version=='9.79' or data.Version=='9.80' or data.Version=='9.81' or data.Version=='9.82' or data.Version=='9.83' or data.Version=='9.84' or data.Version=='9.85' or data.Version=='9.86' or data.Version=='9.87' or data.Version=='9.88' or data.Version=='9.89' or data.Version=='9.90' then hasV65Preferences=true end
    for _,key in ipairs(savedKeys) do
        local value=data[key]
        if key=='DiveLead' then
            if type(value)=='number' and value==value then
                C[key]=math.clamp(value,C.MinLead,C.MaxLead)
            end
        elseif type(value)=='boolean' then
            C[key]=value
        end
    end
    if type(data.UI)=='table' then
        for _,key in ipairs({'IconX','IconY','PanelX','PanelY','Hue','Saturation','Brightness','Opacity','MenuScale'}) do
            local v=data.UI[key]
            if type(v)=='number' and v==v and math.abs(v)<100000 then
                uiPrefs[key]=v
            end
        end
        if type(data.UI.MenuKey)=='string' then uiPrefs.MenuKey=data.UI.MenuKey end
        if type(data.UI.LookKey)=='string' then uiPrefs.LookKey=data.UI.LookKey end
    end
end
loadSettings(env.VolleyBombLandingSettings)
if type(readfile)=='function' then
    pcall(function()
        if type(isfile)~='function' or isfile(saveFile) then
            loadSettings(Http:JSONDecode(readfile(saveFile)))
        end
    end)
end
local old=env.VolleyBombLanding
if type(old)=='table' then
    loadSettings(old.Config)
    if type(old.UI)=='table' then loadSettings({UI=old.UI}) end
    if type(old.Stop)=='function' then pcall(old.Stop,'replace') end
end
do
    local auto=env.VolleyBombAutoPlayer
    if type(auto)=='table' and type(auto.Stop)=='function' then
        pcall(auto.Stop)
        warn('[VolleyBomb] AutoPlayer anterior encerrado para nao disputar WASD com Smart Dive.')
    end
end
C.Main=true
C.Practice=true
C.SteerDive=true
local function saveSettings()
    local data={Version='9.90',UI={}}
    for _,key in ipairs(savedKeys) do data[key]=C[key] end
    for _,key in ipairs({'IconX','IconY','PanelX','PanelY','Hue','Saturation','Brightness','Opacity','MenuScale','MenuKey','LookKey'}) do
        data.UI[key]=uiPrefs[key]
    end
    env.VolleyBombLandingSettings=data
    saveLocation='sessao'
    if type(writefile)=='function' then
        local ok=pcall(function()
            writefile(saveFile,Http:JSONEncode(data))
        end)
        if ok and type(readfile)=='function' then saveLocation='arquivo' end
    end
    return saveLocation
end
local event=R:WaitForChild('Packages'):WaitForChild('Net'):WaitForChild('RE/BallState')
local nativeBall=nil
local ballController=nil
do
    local ok,mod=pcall(function()
        return require(R:WaitForChild('Shared',8):WaitForChild('Modules',8):WaitForChild('Ball',8))
    end)
    if ok and type(mod)=='table' and type(mod.At)=='function'
        and type(mod.Bounce)=='function' and type(mod.Ground)=='function'
        and type(mod.VelocityAt)=='function' then
        nativeBall=mod
    else
        warn('[VolleyBomb] Fisica nativa indisponivel; previsoes com rebote serao ocultadas.')
    end
    local ok2,controller=pcall(function()
        return require(R:WaitForChild('Shared',8):WaitForChild('Controllers',8):WaitForChild('BallController',8))
    end)
    if ok2 and type(controller)=='table' then ballController=controller end
end
local function getTrackedBallPart(arena)
    local entry=ballController and ballController._balls
        and ballController._balls[arena]
    local part=entry and entry.Part
    if part and part:IsA('BasePart') and part.Parent then
        return part
    end
    local backup=W:FindFirstChild(arena=='Main' and 'Bowling Ball' or 'Default')
    if backup and backup:IsA('BasePart') then return backup end
    return nil
end
local folder=Instance.new('Folder')
folder.Name='VolleyLanding85'
folder.Parent=W
local links,states,markers={},{},{}
local touchRuleLimit=nil
local touchDisplayUpdate=nil
local touchDisplayNext=0
local loadPulseUpdate=nil
local touchOutOfMatchAt=nil
local zones={Main={},Practice={}}
local owned={Main={},Practice={}}
local areaAttempt={Main=false,Practice=false}
local stopped=false
local rotHum,rotOriginal=nil,nil
local aimTarget,pending=nil,nil
local diveAnimations={}
local lastPhysicalPress=-math.huge
local lastNativeStart=-math.huge
local lastDecision='Aguardando E'
local aimUntil=0
local lastDive=-math.huge
local ping=0.08
local lastPing=0
local pingLabel=nil
-- GetNetworkPing retorna segundos de latencia isolada (RTT).
-- Compensar apenas uma fracao evita dives cedo demais.
local function pingDiveLead()
    return math.clamp(ping*0.53+0.025,0.055,0.24)
end
local renderKey='VolleyLanding85_Render'
local actionKey='VolleyLanding85_E'
local inputBound=false
local refreshSmart
local steerUntil=0
local steerActive=false
local liveTracks={Main={Samples={},Next=0},Practice={Samples={},Next=0}}
local optimizer={Active=false,Generation=0,
    Changed=setmetatable({},{__mode='k'}),Connections={}}
do
    local light=game:GetService('Lighting')
    local decor={
        'tree','palm','bush','shrub','plant','flower','grass',
        'rock','stone','fountain','waterfall','scenery',
        'decoration','decor','foliage','cloud','ocean','sea'
    }
    local protected={
        'ball','arena','court','zone','net','floor','ground',
        'wall','fence','boundary','barrier','collider','hitbox',
        'player','character','avatar','skill','ability',
        'effect','vfx','magnet','tornado','spike','serve',
        'projectile','trail','beam','outline','highlight',
        'landing','match','volley','indicator','score',
        'goal','practice','platform','trigger','button',
        'shop','spin','wheel','leaderboard','npc'
    }
    local rootNames={
        decoration=true,decorations=true,scenery=true,
        trees=true,plants=true,foliage=true,rocks=true,
        shrubs=true,bushes=true,flowers=true
    }
    local function hasWord(name,words)
        for _,word in ipairs(words) do
            if name:find(word,1,true) then return true end
        end
        return false
    end
    local function safeDecoration(inst)
        if not inst or not inst.Parent or inst:IsDescendantOf(folder)
            then return false end
        local eligible=false
        local node=inst
        while node and node~=W do
            local low=node.Name:lower()
            if hasWord(low,protected) then return false end
            if hasWord(low,decor) then eligible=true end
            if node:IsA('Model') and node:FindFirstChildOfClass('Humanoid') then
                return false
            end
            node=node.Parent
        end
        return eligible and node==W
    end
    local function setIfDifferent(inst,property,value)
        if not optimizer.Active or not inst or not inst.Parent then return end
        local ok,old=pcall(function() return inst[property] end)
        if not ok or old==value then return end
        local snapshot=optimizer.Changed[inst]
        if not snapshot then
            snapshot={}
            optimizer.Changed[inst]=snapshot
        end
        if not snapshot[property] then
            snapshot[property]={Previous=old,Applied=value}
        end
        local assigned=pcall(function() inst[property]=value end)
        if not assigned then snapshot[property]=nil end
    end
    local function optimizeOne(inst)
        if not optimizer.Active then return end
        local part=inst:IsA('BasePart')
        if not part and not inst:IsA('Decal')
            and not inst:IsA('Texture') then return end
        if not safeDecoration(inst) then return end
        if inst:IsA('BasePart') and inst.Anchored then
            setIfDifferent(inst,'CastShadow',false)
            if inst.Material~=Enum.Material.Plastic
                and inst.Material~=Enum.Material.SmoothPlastic then
                setIfDifferent(inst,'Material',Enum.Material.SmoothPlastic)
            end
        elseif inst:IsA('Decal') or inst:IsA('Texture') then
            setIfDifferent(inst,'Transparency',1)
        end
    end
    local function scanRoot(root,generation)
        if not root or not root.Parent then return end
        local stack={root}
        local count=0
        while #stack>0 do
            if not optimizer.Active or optimizer.Generation~=generation
                then return end
            local inst=table.remove(stack)
            if inst and inst.Parent then
                optimizeOne(inst)
                for _,child in ipairs(inst:GetChildren()) do
                    stack[#stack+1]=child
                end
            end
            count=count+1
            if count%20==0 then task.wait(0.04) end
        end
    end
    local function allowedRoot(root)
        if not root or not root.Parent then return false end
        local name=root.Name:lower()
        return rootNames[name] or name:match('^tree%d*$')~=nil
            or name:match('^plant%d*$')~=nil
            or name:match('^palm%d*$')~=nil
            or name:match('^bush%d*$')~=nil
    end

    -- Water Cleaner: agua visual local, independente da pausa do lobby.
    -- Cache fraco de candidatos; guarda originais para restauracao.
    local water={
        Active=false,Generation=0,ScanCompleted=false,
        Cache=setmetatable({},{__mode='k'}),
        Changed=setmetatable({},{__mode='k'}),Connections={}
    }
    local waterNames={'water','ocean','river','pond','lake','fountain'}
    local waterProtected={
        'ball','player','character','arena','court','net','floor',
        'ground','wall','barrier','hitbox','goal','zone','score',
        'spawn','projectile','magnet','tornado','spike','indicator',
        'trigger','attack','weapon'
    }
    local function isWaterVisual(inst)
        if inst:IsA('BasePart') then return inst.Anchored end
        return inst:IsA('Decal') or inst:IsA('Texture')
            or inst:IsA('ParticleEmitter') or inst:IsA('Beam')
            or inst:IsA('Trail')
    end
    local function waterCandidate(inst)
        if not inst or not inst.Parent or not isWaterVisual(inst) then
            return false
        end
        if water.Cache[inst] and inst:IsDescendantOf(W)
            and not inst:IsDescendantOf(folder) then return true end
        if not inst:IsDescendantOf(W) or inst:IsDescendantOf(folder)
            then return false end
        local marked=false
        local node=inst
        while node and node~=W do
            local low=node.Name:lower()
            if hasWord(low,waterProtected) then return false end
            if hasWord(low,waterNames) or low=='sea' or low=='pool'
                or low=='seawater' then marked=true end
            if node:IsA('Model') and
                node:FindFirstChildOfClass('Humanoid') then
                return false
            end
            node=node.Parent
        end
        if marked and node==W then
            water.Cache[inst]=true
            return true
        end
        return false
    end
    local function waterProperty(inst,property,value)
        if not water.Active or not inst or not inst.Parent then return end
        local ok,previous=pcall(function() return inst[property] end)
        if not ok or previous==value then return end
        local props=water.Changed[inst]
        if not props then
            props={}
            water.Changed[inst]=props
        end
        if not props[property] then
            props[property]={Previous=previous,Applied=value}
        end
        if not pcall(function() inst[property]=value end) then
            props[property]=nil
        end
    end
    local function hideWaterVisual(inst)
        if not water.Active or not waterCandidate(inst) then return end
        if inst:IsA('BasePart') then
            waterProperty(inst,'LocalTransparencyModifier',1)
            waterProperty(inst,'CastShadow',false)
        elseif inst:IsA('Decal') or inst:IsA('Texture') then
            waterProperty(inst,'LocalTransparencyModifier',1)
        elseif inst:IsA('ParticleEmitter') or inst:IsA('Beam')
            or inst:IsA('Trail') then
            waterProperty(inst,'Enabled',false)
        end
    end
    local function scanWater(generation)
        -- DFS iterativo: nao carrega todos os descendentes de uma vez.
        -- O tamanho da pilha acompanha somente a largura do mapa.
        local stack=W:GetChildren()
        local count=0
        while #stack>0 do
            if not water.Active or water.Generation~=generation then return end
            local inst=table.remove(stack)
            if inst and inst.Parent and inst~=folder
                and not inst:IsA('Terrain')
                and not (inst:IsA('Model')
                and inst:FindFirstChildOfClass('Humanoid')) then
                hideWaterVisual(inst)
                for _,child in ipairs(inst:GetChildren()) do
                    stack[#stack+1]=child
                end
            end
            count=count+1
            if count%20==0 then task.wait(0.045) end
        end
        water.ScanCompleted=true
    end
    function water.Set(enabled)
        enabled=enabled==true
        if water.Active==enabled then return end
        water.Generation=water.Generation+1
        water.Active=enabled
        optimizer.WaterActive=enabled
        if optimizer.OnChange then optimizer.OnChange() end
        if not enabled then
            for _,link in ipairs(water.Connections) do
                pcall(function() link:Disconnect() end)
            end
            table.clear(water.Connections)
            for inst,props in pairs(water.Changed) do
                if inst and inst.Parent then
                    for property,snapshot in pairs(props) do
                        pcall(function()
                            if inst[property]==snapshot.Applied then
                                inst[property]=snapshot.Previous
                            end
                        end)
                    end
                end
            end
            table.clear(water.Changed)
            return
        end
        local terrain=W:FindFirstChildOfClass('Terrain')
        if terrain then
            waterProperty(terrain,'WaterTransparency',1)
            waterProperty(terrain,'WaterWaveSize',0)
            waterProperty(terrain,'WaterReflectance',0)
        end
        -- Reaplica as pecas conhecidas imediatamente, sem reclassificar.
        -- O scan em lotes logo depois encontra agua nova ou respawnada.
        for inst in pairs(water.Cache) do
            if inst and inst.Parent then hideWaterVisual(inst) end
        end
        local generation=water.Generation
        water.Connections[#water.Connections+1]=W.DescendantAdded:Connect(function(inst)
            if water.Active and water.Generation==generation then
                -- Algumas pecas nascem antes de receberem os filhos.
                -- DescendantAdded cobre o restante sem revarrer o mapa.
                hideWaterVisual(inst)
            end
        end)
        if not water.ScanCompleted then
            task.spawn(function() scanWater(generation) end)
        end
    end


    -- Decor Cleaner: identificacoes do inventario VolleyBomb_FPS_Objetos
    -- e do antigo FPS Turbo v9.7, com restauracao integral.
    -- Nunca destroi, desparenta ou altera propriedades de colisao.
    local decoration={
        Active=false,Generation=0,ScanCompleted=false,
        Roots=setmetatable({},{__mode='k'}),
        Scanned=setmetatable({},{__mode='k'}),
        Originals=setmetatable({},{__mode='k'}),
        Connections={},HiddenCount=0
    }
    local decorPatterns={
        'leaderboard','leader board','topwins','topplayers','topdonat',
        'rankboard','rankings','statboard','trophy',
        'spinwheel','luckywheel','prizewheel','roulette','roleta',
        'eventnpc','shopnpc','questgiver','merchant','vendor',
        'shopstand','packstand','skillpack','packstand',
        'palmtree','pinetree','foliage','vegetation','shrub',
        'decorative','decoration','grassdecor','flowerbed',
        'hay bay','haybay','statue','furniture'
    }
    local decorExact={
        ['bountynpc']=true,['hay bay']=true,['haybay']=true,
        ['tree']=true,['trees']=true,['bush']=true,['bushes']=true,
        ['plant']=true,['plants']=true,['palm']=true,
        ['leaves']=true,['branch']=true,['branches']=true,
        ['flower']=true,['flowers']=true,['bench']=true,
        ['crate']=true,['crates']=true,['vegetation']=true,
        ['deco']=true,['decor']=true,['props']=true
    }
    local decorCritical={
        'arena','court','practice','ranked','match','queue',
        'teleport','portal','spawn','trigger','collider','hitbox',
        'collision','floor','ground','platform','bridge','stairs',
        'net','wall','fence','ball','volley','serve','goal','score',
        'indicator','projectile','magnet','tornado','skill',
        'ability','effect','vfx','camera','checkpoint'
    }
    local function decorName(inst)
        local name=inst.Name:lower()
        if decorExact[name] then return true end
        for _,word in ipairs(decorPatterns) do
            if name:find(word,1,true) then return true end
        end
        return name:match('^tree%d+$')~=nil
            or name:match('^bush%d+$')~=nil
            or name:match('^palm%d+$')~=nil
    end
    local function decorRootEligible(inst)
        if not inst or not inst.Parent
            or not (inst:IsA('Model') or inst:IsA('Folder')
                or inst:IsA('BasePart'))
            or inst:IsDescendantOf(folder)
            or not inst:IsDescendantOf(W)
            or not decorName(inst) then return false end
        if inst:IsA('BasePart') and not inst.Anchored then
            return false
        end
        if inst:IsA('Model') and P:GetPlayerFromCharacter(inst) then
            return false
        end
        local parent=inst.Parent
        local context=parent==W
        local current=parent
        while current and current~=W do
            local name=current.Name:lower()
            if hasWord(name,decorCritical) then return false end
            if name=='map' or name=='gameobjects' or name=='lobby'
                or name=='hub' or name=='scenery' or name=='decorations'
                or name=='trees' or name=='island' or name=='props' then
                context=true
            end
            if current:IsA('Model')
                and P:GetPlayerFromCharacter(current) then return false end
            current=current.Parent
        end
        return context
    end
    local function decorFindRoot(inst)
        local node=inst
        while node and node~=W do
            if decoration.Roots[node] then return node end
            if decorRootEligible(node) then
                decoration.Roots[node]=true
                return node
            end
            node=node.Parent
        end
        return nil
    end
    local function decorChange(inst,property,value)
        if not inst or not inst.Parent then return end
        local ok,previous=pcall(function() return inst[property] end)
        if not ok or previous==value then return end
        if pcall(function() inst[property]=value end) then
            local props=decoration.Originals[inst]
            if not props then
                props={}
                decoration.Originals[inst]=props
            end
            if not props[property] then
                props[property]={Previous=previous,Applied=value}
            end
        end
    end
    local function decorHideVisual(inst)
        if not decoration.Active or not inst or not inst.Parent then return end
        if inst:IsA('BasePart') then
            decorChange(inst,'LocalTransparencyModifier',1)
            decorChange(inst,'CastShadow',false)
        elseif inst:IsA('Decal') or inst:IsA('Texture') then
            decorChange(inst,'Transparency',1)
        elseif inst:IsA('ParticleEmitter') or inst:IsA('Beam')
            or inst:IsA('Trail') or inst:IsA('PointLight')
            or inst:IsA('SpotLight') or inst:IsA('SurfaceLight')
            or inst:IsA('Highlight') or inst:IsA('Fire')
            or inst:IsA('Smoke') or inst:IsA('Sparkles')
            or inst:IsA('SurfaceGui') or inst:IsA('BillboardGui') then
            decorChange(inst,'Enabled',false)
        end
    end
    local function decorHideGroup(root,generation)
        if not decoration.Active or decoration.Generation~=generation then
            return
        end
        if decoration.Scanned[root]==generation then return end
        decoration.Scanned[root]=generation
        local stack={root}
        local processed=0
        while #stack>0 do
            if not decoration.Active
                or decoration.Generation~=generation then return end
            local inst=table.remove(stack)
            if inst and inst.Parent then
                decorHideVisual(inst)
                for _,child in ipairs(inst:GetChildren()) do
                    stack[#stack+1]=child
                end
            end
            processed=processed+1
            if processed%20==0 then task.wait(0.045) end
        end
    end
    local function decorScan(generation)
        local stack=W:GetChildren()
        local count=0
        while #stack>0 do
            if not decoration.Active
                or decoration.Generation~=generation then return end
            local inst=table.remove(stack)
            if inst and inst.Parent and inst~=folder
                and not inst:IsA('Terrain')
                and not (inst:IsA('Model')
                and P:GetPlayerFromCharacter(inst)) then
                if decorRootEligible(inst) then
                    decoration.Roots[inst]=true
                    decorHideGroup(inst,generation)
                else
                    -- Nunca explorar modelos com Humanoid desconhecidos:
                    -- apenas BountyNpc e NPCs explicitamente decorativos.
                    local npc=inst:IsA('Model')
                        and inst:FindFirstChildOfClass('Humanoid')
                    if not npc then
                        for _,child in ipairs(inst:GetChildren()) do
                            stack[#stack+1]=child
                        end
                    end
                end
            end
            count=count+1
            if count%20==0 then task.wait(0.045) end
        end
        decoration.ScanCompleted=true
    end
    function decoration.Set(enabled)
        enabled=enabled==true
        if decoration.Active==enabled then return end
        decoration.Generation=decoration.Generation+1
        decoration.Active=enabled
        optimizer.DecorActive=enabled
        if not enabled then
            for _,link in ipairs(decoration.Connections) do
                pcall(function() link:Disconnect() end)
            end
            table.clear(decoration.Connections)
            for inst,props in pairs(decoration.Originals) do
                if inst and inst.Parent then
                    for prop,record in pairs(props) do
                        pcall(function()
                            if inst[prop]==record.Applied then
                                inst[prop]=record.Previous
                            end
                        end)
                    end
                end
            end
            table.clear(decoration.Originals)
            return
        end
        local generation=decoration.Generation
        -- Aplica imediatamente nos modelos ja classificados.
        for root in pairs(decoration.Roots) do
            if root and root.Parent then
                task.spawn(function() decorHideGroup(root,generation) end)
            end
        end
        decoration.Connections[#decoration.Connections+1]=
            W.DescendantAdded:Connect(function(inst)
                if not decoration.Active or decoration.Generation~=generation
                    or not inst or not inst.Parent then return end
                -- Fast path: filhos de decoracoes ja classificadas.
                -- Sem analisar todos os nomes de cada ancestral.
                local current=inst.Parent
                while current and current~=W do
                    if decoration.Roots[current] then
                        decorHideVisual(inst)
                        return
                    end
                    current=current.Parent
                end
                -- Novos grupos decorativos surgem muito menos
                -- frequentemente do que efeitos/pecas das partidas.
                if (inst:IsA('Model') or inst:IsA('Folder')
                    or inst:IsA('BasePart')) and decorName(inst)
                    and decorRootEligible(inst) then
                    decoration.Roots[inst]=true
                    task.spawn(function() decorHideGroup(inst,generation) end)
                end
            end)
        if not decoration.ScanCompleted then
            task.spawn(function() decorScan(generation) end)
        end
    end
    -- Render Cull de 70 studs aposentado na versao 9.87:
    -- custo alto de verificacao continua e risco de esconder a arena.
    -- Water/Decor Cleaner preservados e mais baratos.

    function optimizer.Set(enabled)
        enabled=enabled==true
        if optimizer.Active==enabled then return end
        optimizer.Generation=optimizer.Generation+1
        if not enabled then
            optimizer.Active=false
            for _,link in ipairs(optimizer.Connections) do
                pcall(function() link:Disconnect() end)
            end
            table.clear(optimizer.Connections)
            for inst,properties in pairs(optimizer.Changed) do
                if inst and inst.Parent then
                    for property,snapshot in pairs(properties) do
                        pcall(function()
                            if inst[property]==snapshot.Applied then
                                inst[property]=snapshot.Previous
                            end
                        end)
                    end
                end
            end
            table.clear(optimizer.Changed)
            return
        end
        optimizer.Active=true
        local generation=optimizer.Generation
        setIfDifferent(light,'GlobalShadows',false)
        local seen={}
        local function watch(root)
            if not root or seen[root] or not allowedRoot(root) then return end
            seen[root]=true
            optimizer.Connections[#optimizer.Connections+1]=root.DescendantAdded:Connect(function(inst)
                if optimizer.Active and optimizer.Generation==generation then
                    optimizeOne(inst)
                end
            end)
            task.spawn(function() scanRoot(root,generation) end)
        end
        for _,root in ipairs(W:GetChildren()) do
            watch(root)
        end
        optimizer.Connections[#optimizer.Connections+1]=W.ChildAdded:Connect(function(root)
            if optimizer.Active and optimizer.Generation==generation then
                watch(root)
            end
        end)
    end
    function optimizer.Sync(mode)
        local now=os.clock()
        local assigned=me:GetAttribute('InRound')
        local lobby=mode=='Lobby'
            and assigned~='Main' and assigned~='Practice'
        optimizer.LobbySince=lobby and (optimizer.LobbySince or now) or nil
        local enable=C.Optimizer and lobby and optimizer.LobbySince
            and now-optimizer.LobbySince>=1.75 or false
        -- Apenas limpeza de agua/decoracoes nas partidas.
        -- Sem loop continuo de objetos por distancia.
        decoration.Set(C.Optimizer)
        water.Set(C.Optimizer)
        if optimizer.Active~=enable then
            optimizer.Set(enable)
            if optimizer.OnChange then optimizer.OnChange() end
        end
    end
    function optimizer.Shutdown()
        water.Set(false)
        decoration.Set(false)
        optimizer.Set(false)
    end
end
local function make(class,properties,parent)
    local o=Instance.new(class)
    for k,v in pairs(properties) do o[k]=v end
    o.Parent=parent
    return o
end
local function character()
    local ch=me.Character
    if not ch then return nil end
    local root=ch:FindFirstChild('HumanoidRootPart')
    local hum=ch:FindFirstChildOfClass('Humanoid')
    if not root or not hum or hum.Health<=0 then return nil end
    return root,hum
end
local function horizontal(a,b)
    local d=Vector3.new(b.X-a.X,0,b.Z-a.Z)
    if d.Magnitude<0.01 then return nil,0 end
    return d.Unit,d.Magnitude
end
-- Evita reconstruir filtros e percorrer jogadores a cada raycast.
-- Cache curto para atualizar automaticamente ao trocar personagens.
local cachedCastParams=nil
local cachedCastAt=-math.huge
local function params()
    local now=os.clock()
    if cachedCastParams and now-cachedCastAt<0.12 then
        return cachedCastParams
    end
    local exclude={folder}
    for _,n in ipairs({'Default','Bowling Ball','BallShadow'}) do
        local o=W:FindFirstChild(n)
        if o then table.insert(exclude,o) end
    end
    for _,pl in ipairs(P:GetPlayers()) do
        if pl.Character then table.insert(exclude,pl.Character) end
    end
    local p=RaycastParams.new()
    p.FilterType=Enum.RaycastFilterType.Exclude
    p.FilterDescendantsInstances=exclude
    p.RespectCanCollide=true
    p.IgnoreWater=true
    cachedCastParams=p
    cachedCastAt=now
    return p
end
local function radius(arena)
    local name=arena=='Main' and 'Bowling Ball' or 'Default'
    local b=W:FindFirstChild(name)
    if not b or not b:IsA('BasePart') then return 1.5 end
    return math.clamp(math.min(b.Size.X,b.Size.Y,b.Size.Z)*0.5,0.4,4)
end
local function predictionCast(origin,direction,p,castRadius)
    local ok,hit=pcall(function()
        if castRadius then
            return W:Spherecast(origin,castRadius,direction,p)
        end
        return W:Raycast(origin,direction,p)
    end)
    if not ok then return nil,false end
    return hit,true
end
local indicatorRed=Color3.fromRGB(245,78,91)
local indicatorGreen=Color3.fromRGB(77,232,145)
local function marker(arena,color)
    local model=make('Model',{Name=arena..'Landing'},folder)
    local pad=make('Part',{
        Name='IndicatorSurface',Size=Vector3.new(C.Radius*2,0.04,C.Radius*2),
        CFrame=CFrame.new(),Anchored=true,Transparency=1,
        CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false
    },model)
    local surface=make('SurfaceGui',{
        Name='LandingCircles',Face=Enum.NormalId.Top,
        CanvasSize=Vector2.new(896,896),
        AlwaysOnTop=true,LightInfluence=0,Enabled=false
    },pad)
    local outer=make('Frame',{
        Name='OuterCircle',
        Size=UDim2.new(1,-32,1,-32),
        Position=UDim2.fromScale(0.5,0.5),
        AnchorPoint=Vector2.new(0.5,0.5),
        BorderSizePixel=0,BackgroundColor3=color,
        BackgroundTransparency=0.76
    },surface)
    make('UICorner',{CornerRadius=UDim.new(1,0)},outer)
    local outerStroke=make('UIStroke',{
        Color=color,Thickness=6.2,Transparency=0.18,
        ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    },outer)
    local inner=make('Frame',{
        Name='GrowingCircle',
        Position=UDim2.fromScale(0.5,0.5),
        AnchorPoint=Vector2.new(0.5,0.5),
        Size=UDim2.fromScale(0.04,0.04),
        BorderSizePixel=0,BackgroundColor3=color,
        BackgroundTransparency=0.84
    },outer)
    make('UICorner',{CornerRadius=UDim.new(1,0)},inner)
    local innerStroke=make('UIStroke',{
        Color=color,Thickness=5.6,Transparency=0.17,
        ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    },inner)
    local counterGui=make('BillboardGui',{
        Name='ImpactTime',Adornee=pad,
        Size=UDim2.fromOffset(82,30),
        StudsOffsetWorldSpace=Vector3.new(0,2.4,0),
        AlwaysOnTop=true,LightInfluence=0,Enabled=false
    },model)
    local counterText=make('TextLabel',{
        Name='Seconds',BackgroundTransparency=1,
        Size=UDim2.fromScale(1,1),
        Text='0.0s',Font=Enum.Font.GothamBold,TextSize=17,
        TextColor3=Color3.fromRGB(252,252,252),
        TextStrokeColor3=Color3.fromRGB(18,18,18),
        TextStrokeTransparency=0.2,
        TextXAlignment=Enum.TextXAlignment.Center,
        TextYAlignment=Enum.TextYAlignment.Center
    },counterGui)
    model.WorldPivot=CFrame.new()
    return {
        Model=model,Surface=surface,
        Outer=outer,Inner=inner,OuterStroke=outerStroke,
        InnerStroke=innerStroke,CounterGui=counterGui,CounterText=counterText,
        Visible=false,Color=color,Arena=arena
    }
end
markers.Main=marker('Main',C.MainColor)
markers.Practice=marker('Practice',C.PracticeColor)
local currentMode='Lobby'
local modeCheckAt=-math.huge
local modeLastConfirmed=-math.huge
local function detectMode(force)
    local now=os.clock()
    if not force and now-modeCheckAt<0.12 then return currentMode end
    modeCheckAt=now
    local root=character()
    if not root then
        currentMode='Lobby'
        return currentMode
    end
    local assigned=me:GetAttribute('InRound')
    if assigned=='Main' or assigned=='Practice' then
        currentMode=assigned
        modeLastConfirmed=now
        return currentMode
    end
    local chosen='Lobby'
    local bestDist=math.huge
    local pos=root.Position
    for _,arena in ipairs({'Main','Practice'}) do
        for _,zone in ipairs(zones[arena]) do
            if typeof(zone)=='Instance' and zone:IsA('BasePart') and zone.Parent then
                local localPos=zone.CFrame:PointToObjectSpace(pos)
                if math.abs(localPos.Y)<=math.max(60,zone.Size.Y/2+15) then
                    local dx=math.max(0,math.abs(localPos.X)-zone.Size.X/2)
                    local dz=math.max(0,math.abs(localPos.Z)-zone.Size.Z/2)
                    local distance=math.sqrt(dx*dx+dz*dz)
                    local tolerance=(arena=='Main' and 23 or 12)
                    if distance<bestDist and distance<=tolerance then
                        chosen=arena
                        bestDist=distance
                    end
                end
            end
        end
    end
    if chosen=='Lobby' then
        for _,arena in ipairs({'Main','Practice'}) do
            local s=states[arena]
            if s and W:GetServerTimeNow()<=s.EndTime+0.25 and #zones[arena]==0 then
                local ball=W:FindFirstChild(arena=='Main' and 'Bowling Ball' or 'Default')
                if ball and ball:IsA('BasePart') then
                    local delta=ball.Position-pos
                    local distance=Vector3.new(delta.X,0,delta.Z).Magnitude
                    if math.abs(delta.Y)<65 and distance<bestDist and distance<=115 then
                        chosen=arena
                        bestDist=distance
                    end
                end
            end
        end
    end
    if chosen~='Lobby' then
        modeLastConfirmed=now
    elseif currentMode~='Lobby' and now-modeLastConfirmed<0.35 then
        chosen=currentMode
    end
    currentMode=chosen
    return currentMode
end
local function updateIndicatorVisibility(m)
    local enabled=C.Indicator and m.Visible
    m.Surface.Enabled=enabled
    local state=states[m.Arena]
    local counterEnabled=enabled and C.IndicatorCounter==true
        and type(m.ProgressEndTime)=='number'
        and W:GetServerTimeNow()<m.ProgressEndTime
        and state~=nil and state.Raw~=nil and state.Raw.Dead~=true
    m.CounterGui.Enabled=counterEnabled
    m.CounterText.Visible=counterEnabled
end
local function show(m,visible)
    if not visible then
        if m.Visible or m.ProgressKey~=nil or m.LastPoint~=nil then
            m.LastPoint=nil
            m.LastNormal=nil
            m.LastVisibleAt=nil
            m.SmoothAt=nil
            m.ProgressKey=nil
            m.ProgressEndTime=nil
            m.ProgressPoint=nil
            m.LastProgress=nil
            m.DisplayProgress=0
            m.TargetProgress=0
            m.ProgressDrawAt=nil
            m.Inner.Size=UDim2.fromScale(0.04,0.04)
        end
        m.Visible=false
        m.Surface.Enabled=false
        m.CounterGui.Enabled=false
        m.CounterText.Visible=false
        return
    end
    m.Visible=true
    updateIndicatorVisibility(m)
end
local function setMarkerSide(m,isOwn)
    local color=isOwn==nil and Color3.fromRGB(178,178,178)
        or (isOwn and indicatorGreen or indicatorRed)
    if m.CounterText then m.CounterText.TextColor3=color end
    if m.Color==color then return end
    m.Color=color
    m.Outer.BackgroundColor3=color
    m.Inner.BackgroundColor3=color
    m.OuterStroke.Color=color
    m.InnerStroke.Color=color
end
local function updateMarkerProgress(m,s)
    local now=W:GetServerTimeNow()
    local endTime=type(s.EndTime)=='number' and s.EndTime or now+0.2
    local startTime=type(s.Time)=='number' and s.Time or endTime-0.8
    local raw=s.Raw
    if raw and type(raw.HitAt)=='number'
        and raw.HitAt<endTime and raw.HitAt>now-12 then
        startTime=raw.HitAt
    end
    local duration=math.clamp(endTime-startTime,0.18,12)
    local remaining=math.max(0,endTime-now)
    local progress=math.clamp(1-remaining/duration,0,1)
    local key=(raw and type(raw.HitAt)=='number' and raw.HitAt)
        or s.Time
    local newCycle=m.ProgressKey~=key
    if not newCycle and not s.Live and m.ProgressEndTime
        and math.abs(endTime-m.ProgressEndTime)>1.25 then
        newCycle=true
    end
    if not newCycle and not s.Live and m.ProgressPoint
        and typeof(s.Point)=='Vector3'
        and (s.Point-m.ProgressPoint).Magnitude>15 then
        newCycle=true
    end
    if newCycle then
        m.ProgressKey=key
        m.LastProgress=0
        m.DisplayProgress=0
        m.TargetProgress=0
        m.ProgressDrawAt=nil
        m.Inner.Size=UDim2.fromScale(0.04,0.04)
    end
    m.ProgressEndTime=endTime
    m.ProgressPoint=s.Point
    m.TargetProgress=math.max(progress,m.TargetProgress or 0)
    m.LastProgress=m.TargetProgress
end
local function frame(point,normal)
    local ref=math.abs(normal:Dot(Vector3.yAxis))>0.95 and Vector3.xAxis or Vector3.yAxis
    return CFrame.fromMatrix(point+normal*0.15,ref:Cross(normal).Unit,normal)
end
local function active(arena)
    local s=states[arena]
    if not s or W:GetServerTimeNow()>s.EndTime+0.08 then return nil end
    return s
end
local function liveState(arena)
    local s=active(arena)
    if s then return s end
    s=states[arena]
    if not s or not s.Raw then return nil end
    local special=s.AbilitySpecial or s.Raw.Tornado~=nil or s.Raw.Magnet~=nil
    if not special then return nil end
    if type(s.RawEndTime)~='number' or s.RawEndTime==math.huge then return nil end
    if W:GetServerTimeNow()>s.RawEndTime+0.60 then return nil end
    return s
end
local correctedState
local indicatorOwnSide
local function updateMarkers()
    if not C.Indicator then
        for _,marker in pairs(markers) do
            if marker.Visible or marker.Surface.Enabled
                or marker.CounterGui.Enabled then
                show(marker,false)
            end
        end
        return
    end
    local mode=detectMode()
    for arena,m in pairs(markers) do
        local track=liveTracks[arena]
        local state=states[arena]
        local magnetUnsafe=state and state.Raw and state.Raw.Magnet~=nil
        if magnetUnsafe then
            m.LastPoint=nil
            m.LastNormal=nil
            m.LastVisibleAt=nil
        end
        local s=(not magnetUnsafe and arena==mode)
            and correctedState and correctedState(arena) or nil
        if s and C.Indicator
            and typeof(s.Point)=='Vector3'
            and typeof(s.Normal)=='Vector3'
            and s.Surface=='floor' and s.Normal.Y>=0.88
            and type(s.EndTime)=='number' and s.EndTime==s.EndTime
            and s.EndTime~=math.huge
            and s.EndTime>=W:GetServerTimeNow()-0.08 then
            local displayPoint=s.Point
            local showTime=os.clock()
            if s.Live and m.LastPoint and m.LastVisibleAt
                and showTime-m.LastVisibleAt<0.15 then
                local remaining=math.max(0,s.EndTime-W:GetServerTimeNow())
                local tau=remaining>0.5 and 0.14
                    or (remaining>0.20 and 0.08 or 0.025)
                local dt=math.clamp(showTime-(m.SmoothAt or showTime-0.035),0.006,0.10)
                local weight=1-math.exp(-dt/tau)
                displayPoint=m.LastPoint:Lerp(s.Point,weight)
            end
            m.SmoothAt=showTime
            m.Model:PivotTo(frame(displayPoint,s.Normal))
            m.LastPoint=displayPoint
            m.LastNormal=s.Normal
            m.LastVisibleAt=showTime
            local root=character()
            local mine=nil
            if root and indicatorOwnSide then
                mine=indicatorOwnSide(s,root)
            end
            setMarkerSide(m,mine)
            updateMarkerProgress(m,s)
            if C.IndicatorCounter then
                local timeLeft=math.max(0,s.EndTime-W:GetServerTimeNow())
                m.CounterText.Text=string.format('%.1fs',timeLeft)
            end
            show(m,true)
        else
            local grace=C.Indicator and not magnetUnsafe
                and m.Visible and m.LastVisibleAt
                and os.clock()-m.LastVisibleAt<0.10 and arena==mode
            if not grace then
                show(m,false)
            elseif C.IndicatorCounter then
                local remaining=(m.ProgressEndTime or W:GetServerTimeNow())
                    -W:GetServerTimeNow()
                m.CounterText.Text=string.format('%.1fs',math.max(0,remaining))
            end
            if arena==mode and liveState(arena) then
                m.LastPoint=nil
                m.LastNormal=nil
                m.LastVisibleAt=nil
            end
        end
    end
end
local function tornadoFloorForecast(raw,arena)
    if type(raw)~='table' or raw.Tornado==nil or raw.Magnet~=nil
        or raw.Dead or typeof(raw.Target)~='Vector3'
        or type(raw.Time)~='number' or type(raw.EndTime)~='number'
        or raw.EndTime<=raw.Time
        or raw.EndTime==math.huge then return nil end
    local target=raw.Target
    local ground=nil
    if nativeBall and type(nativeBall.Ground)=='function' then
        local ok,pos=pcall(nativeBall.Ground,target)
        if ok and typeof(pos)=='Vector3'
            and math.abs(pos.Y-target.Y)<15 then
            ground=pos
        end
    end
    if not ground then
        local hit=predictionCast(target+Vector3.new(0,8,0),
            Vector3.new(0,-70,0),params())
        if hit and hit.Normal.Y>=0.86 then
            ground=hit.Position
        end
    end
    ground=ground or target
    return ground,Vector3.yAxis,0.05,nil,raw.EndTime,false,'floor',0
end
local function nativeFloorForecast(raw)
    if not nativeBall or type(raw)~='table' or raw.Dead
        or raw.Tornado or raw.Magnet then return nil end
    if typeof(raw.Origin)~='Vector3' or typeof(raw.Velocity)~='Vector3'
        or typeof(raw.Gravity)~='Vector3'
        or type(raw.Time)~='number' or type(raw.EndTime)~='number'
        or raw.EndTime<=raw.Time+0.015
        or raw.EndTime==math.huge then return nil end
    local state=raw
    local now=W:GetServerTimeNow()
    local rebotes=0
    for _=1,7 do
        if type(state.EndTime)~='number' or type(state.Time)~='number'
            or state.EndTime~=state.EndTime or state.EndTime==math.huge
            or state.EndTime<=state.Time+0.001
            or state.EndTime>now+8 then return nil end
        local success,point=pcall(nativeBall.At,state,state.EndTime)
        if not success or typeof(point)~='Vector3' then return nil end
        if state.Reflect==true then
            if typeof(state.Normal)~='Vector3' or not state.Multipliers then
                return nil
            end
            local good,nextState=pcall(nativeBall.Bounce,state)
            if not good or type(nextState)~='table'
                or type(nextState.EndTime)~='number'
                or nextState.EndTime<=state.EndTime+0.01 then return nil end
            rebotes=rebotes+1
            state=nextState
        else
            if typeof(state.Normal)~='Vector3'
                or state.Normal.Y<0.88 then return nil end
            local groundOk,ground=pcall(nativeBall.Ground,point)
            if not groundOk or typeof(ground)~='Vector3'
                or math.abs(point.Y-ground.Y)>7 then return nil end
            local velocityOk,impactVelocity=pcall(nativeBall.VelocityAt,state,state.EndTime)
            if not velocityOk or typeof(impactVelocity)~='Vector3' then
                return nil
            end
            return ground,state.Normal,0.02,impactVelocity,
                state.EndTime,true,'floor',rebotes
        end
    end
    return nil
end
local function position(s,t)
    return s.Origin+s.Velocity*t+s.Gravity*(t*t*0.5)
end
local function forecast(s,arena)
    if typeof(s.Origin)~='Vector3' or typeof(s.Velocity)~='Vector3'
        or typeof(s.Gravity)~='Vector3' or type(s.Time)~='number'
        or type(s.EndTime)~='number' then return nil end
    local duration=s.EndTime-s.Time
    if duration<=0 or duration>12 or duration~=duration
        or s.EndTime==math.huge then return nil end
    local endpoint=position(s,duration)
    local endVelocity=s.Velocity+s.Gravity*duration
    local ballRadius=radius(arena)
    local serverNormal=s.Normal
    if typeof(serverNormal)=='Vector3' and serverNormal.Magnitude>0.9
        and serverNormal.Magnitude<1.1
        and -endVelocity:Dot(serverNormal)>0.5
        and s.Tornado==nil and s.Magnet==nil then
        local n=serverNormal.Unit
        local kind=n.Y>=0.88 and 'floor'
            or (n.Y<=-0.72 and 'ceiling' or 'wall')
        if not (s.IgnoreWalls and kind=='wall') then
            return endpoint-n*ballRadius,n,0.03,endVelocity,
                s.EndTime,true,kind
        end
    end
    local p=params()
    local segments=math.clamp(math.ceil(duration/0.08),2,110)
    local castRadius=math.max(0.35,ballRadius*0.89)
    local nearEnd=math.clamp(duration*0.10,0.075,0.16)
    for i=1,segments do
        local t0=duration*(i-1)/segments
        local t1=duration*i/segments
        local a,b=position(s,t0),position(s,t1)
        local motion=b-a
        local length=motion.Magnitude
        if length>0.025 then
            local hit,ok=predictionCast(a,motion,p,castRadius)
            if ok and hit then
                local fraction=math.clamp(hit.Distance/length,0,1)
                local hitT=t0+(t1-t0)*fraction
                local velocity=s.Velocity+s.Gravity*hitT
                local closeInTime=math.abs(duration-hitT)<=nearEnd
                local closeInSpace=(hit.Position-endpoint).Magnitude <= ballRadius+2.1
                if -velocity:Dot(hit.Normal)>0.3
                    and closeInTime and closeInSpace then
                    local kind=hit.Normal.Y>=0.88 and 'floor'
                        or (hit.Normal.Y<=-0.72 and 'ceiling' or 'wall')
                    if not (s.IgnoreWalls and kind=='wall') then
                        return hit.Position,hit.Normal,0.05,velocity,
                            s.Time+hitT,true,kind
                    end
                end
            end
        end
    end
    local best,err=nil,math.huge
    local directions={Vector3.xAxis,-Vector3.xAxis,Vector3.yAxis,
        -Vector3.yAxis,Vector3.zAxis,-Vector3.zAxis}
    if endVelocity.Magnitude>0.1 then
        table.insert(directions,endVelocity.Unit)
    end
    for _,dir in ipairs(directions) do
        local hit=predictionCast(endpoint,dir*math.max(ballRadius+1.5,3.5),p)
        if hit then
            local gap=math.abs((hit.Position-endpoint).Magnitude-ballRadius)
            if gap<err and gap<=0.60 and -endVelocity:Dot(hit.Normal)>0.5 then
                best,err=hit,gap
            end
        end
    end
    if best then
        local kind=best.Normal.Y>=0.88 and 'floor'
            or (best.Normal.Y<=-0.72 and 'ceiling' or 'wall')
        if kind=='wall' and (err>0.25 or s.IgnoreWalls) then return nil end
        return best.Position,best.Normal,err,endVelocity,
            s.EndTime,true,kind
    end
    return nil
end
local bounceModels={Main={Normal=0.60,Tangent=0.60},
    Practice={Normal=0.60,Tangent=0.60}}
local function bounceVelocity(velocity,normal,model)
    local along=velocity:Dot(normal)
    if along>=-0.3 then return nil end
    local tangent=velocity-normal*along
    return tangent*model.Tangent-normal*along*model.Normal
end
local function predictFloorAfterBounce(raw,arena,hitPoint,hitNormal,hitVelocity,startTime)
    if typeof(raw.Gravity)~='Vector3' then return nil end
    local model=bounceModels[arena]
    if not model then return nil end
    local r=radius(arena)
    local castRadius=math.max(0.35,r*0.89)
    local point=hitPoint+hitNormal*(r+0.13)
    local velocity=bounceVelocity(hitVelocity,hitNormal,model)
    if not velocity then return nil end
    local param=params()
    local total=0
    local bounceCount=1
    for _=1,115 do
        if total>4 or bounceCount>5 or velocity.Magnitude>320 then break end
        local dt=0.04
        local delta=velocity*dt+raw.Gravity*(0.5*dt*dt)
        if delta.Magnitude<0.025 then
            point=point+delta
            velocity=velocity+raw.Gravity*dt
            total=total+dt
        else
            local hit,ok=predictionCast(point,delta,param,castRadius)
            if not ok then return nil end
            if hit then
                local f=math.clamp(hit.Distance/delta.Magnitude,0,1)
                local elapsed=dt*f
                local incident=velocity+raw.Gravity*elapsed
                local n=hit.Normal
                if n.Y>=0.88 and incident.Y< -1.2 then
                    return hit.Position,n,startTime+total+elapsed,bounceCount
                end
                local reflected=bounceVelocity(incident,n,model)
                if not reflected then
                    return nil
                end
                bounceCount=bounceCount+1
                point=hit.Position+n*(r+0.13)
                velocity=reflected
                total=total+math.max(elapsed,0.014)
            else
                point=point+delta
                velocity=velocity+raw.Gravity*dt
                total=total+dt
            end
        end
    end
    return nil
end
local function zoneAt(list,point,margin)
    local chosen,smallest=nil,math.huge
    local padding=margin or 1
    for _,z in ipairs(list) do
        if z.Parent then
            local p=z.CFrame:PointToObjectSpace(point)
            if math.abs(p.X)<=z.Size.X/2+padding
                and math.abs(p.Z)<=z.Size.Z/2+padding then
                local size=z.Size.X*z.Size.Z
                if size<smallest then chosen,smallest=z,size end
            end
        end
    end
    return chosen
end
local function lockZone(arena,add)
    local root=character()
    if not root then return false end
    local z=zoneAt(zones[arena],root.Position)
    if not z then return false end
    if not add then table.clear(owned[arena]) end
    owned[arena][z]=true
    return true
end
local function floorAt(point)
    return W:Raycast(point+Vector3.new(0,2,0),Vector3.new(0,-9,0),params())
end
local function nearestCourtZone(list,point,maxGap)
    if type(list)~='table' or typeof(point)~='Vector3' then return nil end
    local best,gapBest,centerBest=nil,math.huge,math.huge
    for _,z in ipairs(list) do
        if typeof(z)=='Instance' and z:IsA('BasePart') and z.Parent then
            local p=z.CFrame:PointToObjectSpace(point)
            local halfX,halfZ=z.Size.X*0.5,z.Size.Z*0.5
            local dx=math.max(0,math.abs(p.X)-halfX)
            local dz=math.max(0,math.abs(p.Z)-halfZ)
            local gap=math.sqrt(dx*dx+dz*dz)
            local center=(p.X/math.max(halfX,1))^2
                +(p.Z/math.max(halfZ,1))^2
            if gap<gapBest-0.05
                or (math.abs(gap-gapBest)<=0.05 and center<centerBest) then
                best,gapBest,centerBest=z,gap,center
            end
        end
    end
    if gapBest<=(maxGap or 0) then return best end
    return nil
end
local function ownSide(s,root)
    if not s or not root or typeof(s.Point)~='Vector3' then return nil end
    local list=type(s.Zones)=='table' and s.Zones or zones[s.Arena]
    local impact=nearestCourtZone(list,s.Point,7)
    local mine=nearestCourtZone(list,root.Position,12)
    if impact and mine then return impact==mine end
    if impact and not mine and s.Arena=='Practice'
        and type(list)=='table' and owned[s.Arena] then
        for _,zone in ipairs(list) do
            if owned[s.Arena][zone] and zone.Parent then
                return impact==zone
            end
        end
    end
    if s.Arena=='Practice' and not impact and #list==0 then
        local a=floorAt(root.Position)
        local b=floorAt(s.Point)
        if a and b and a.Normal.Y>0.9 and b.Normal.Y>0.9 then
            return a.Instance==b.Instance
        end
    end
    return nil
end
indicatorOwnSide=ownSide
local function abilityTagged(raw)
    if raw.Tornado~=nil or raw.Magnet~=nil then return true end
    for _,value in pairs(raw) do
        if type(value)=='string' then
            local str=string.lower(value)
            if string.find(str,'curve',1,true)
                or string.find(str,'tornado',1,true) then
                return true
            end
        end
    end
    return false
end
local serveTechnique={
    MineUntil=0,
    MagnetUntil=0
}
local function updateServeTechnique(raw)
    if type(raw)~='table' or raw.Arena~='Main' then return end
    local now=os.clock()
    local owner=raw.Server
    if owner==me then
        serveTechnique.MineUntil=now+10
    elseif typeof(owner)=='Instance' and owner:IsA('Player') then
        serveTechnique.MineUntil=0
    elseif type(raw.Hits)=='number' and raw.Hits>=1 then
        serveTechnique.MineUntil=0
    end
    if raw.Magnet==me then
        serveTechnique.MagnetUntil=now+0.95
    end
end
local function protectNativeDive()
    local now=os.clock()
    local raw=states.Main and states.Main.Raw
    if now>=serveTechnique.MineUntil and now>=serveTechnique.MagnetUntil
        and not (raw and (raw.Server==me or raw.Magnet==me)) then
        return false
    end
    return detectMode()=='Main'
end
local cameraServeBind='VolleyBombServeCamera_'..tostring(me.UserId)
local cameraSnapPlayer=nil
local cameraSnapUntil=0
local lastServeStateTime=-math.huge
local announcedServerName=nil
local announcedServerAt=-math.huge
local function cancelServeCamera()
    cameraSnapPlayer=nil
    cameraSnapUntil=0
end
local function mainMatchActive()
    local assigned=me:GetAttribute('InRound')
    if assigned~=nil then return assigned=='Main' end
    return detectMode(true)=='Main'
end
local function announcedServer()
    if not announcedServerName or os.clock()-announcedServerAt>1.5 then
        return nil
    end
    local found=nil
    for _,player in ipairs(P:GetPlayers()) do
        if player.Name==announcedServerName
            or player.DisplayName==announcedServerName then
            if found then return nil end
            found=player
        end
    end
    return found
end
local function updateTouchRule(kind,message)
    if kind~='Sub' or type(message)~='string' then return end
    local clean=string.lower(message:gsub('<[^>]*>',''))
    local _,denominator=clean:match('(%d+)%s*/%s*(%d+)%s+touches%s+left')
    local limit=tonumber(denominator)
    if not limit and not clean:find('touches left',1,true) then
        limit=tonumber(clean:match('(%d+)%s+touches'))
    end
    if limit and limit>=1 and limit<=20 and limit%1==0 then
        touchRuleLimit=limit
        touchOutOfMatchAt=nil
        if touchDisplayUpdate then touchDisplayUpdate() end
    end
end
local serveAnnouncement=R:WaitForChild('Packages'):WaitForChild('Net')
    :FindFirstChild('RE/RoundNotification')
if serveAnnouncement and serveAnnouncement:IsA('RemoteEvent') then
    links[#links+1]=serveAnnouncement.OnClientEvent:Connect(function(kind,message)
        if stopped or type(message)~='string' then return end
        updateTouchRule(kind,message)
        if not C.CameraServe then return end
        local name=message:match('^(.+) is serving$')
        if name then
            announcedServerName=name
            announcedServerAt=os.clock()
        end
    end)
end
local function watchPublicServe(raw)
    if stopped or not C.CameraServe or raw.Arena~='Main'
        or raw.Dead or raw.Hits~=0
        or type(raw.Time)~='number'
        or type(raw.EndTime)~='number'
        or math.abs(raw.EndTime-raw.Time)>0.02
        or typeof(raw.Velocity)~='Vector3'
        or raw.Velocity.Magnitude>0.2 then
        if type(raw)=='table' and raw.Arena=='Main' and
            ((type(raw.Hits)=='number' and raw.Hits>0)
            or raw.Hitter~=nil
            or (raw.Server==nil and typeof(raw.Velocity)=='Vector3'
                and raw.Velocity.Magnitude>1)) then
            cancelServeCamera()
        end
        return
    end
    if raw.Time<=lastServeStateTime then return end
    lastServeStateTime=raw.Time
    local player=raw.Server
    if typeof(player)~='Instance' or not player:IsA('Player') then
        player=announcedServer()
    end
    if not player or player==me then return end
    cameraSnapPlayer=player
    cameraSnapUntil=os.clock()+3
end
Run:BindToRenderStep(cameraServeBind,Enum.RenderPriority.Camera.Value+15,function()
    local target=cameraSnapPlayer
    if stopped or not C.CameraServe or not target then return end
    if os.clock()>cameraSnapUntil then
        cancelServeCamera()
        return
    end
    if not mainMatchActive() then return end
    local cam=W.CurrentCamera
    if not cam or cam.CameraType~=Enum.CameraType.Custom then return end
    local char=target.Character
    local root=char and char:FindFirstChild('HumanoidRootPart')
    local hum=char and char:FindFirstChildOfClass('Humanoid')
    if not root or not hum or hum.Health<=0 then return end
    local eye=cam.CFrame.Position
    local aim=root.Position+Vector3.new(0,1.8,0)
    if (aim-eye).Magnitude>0.5 then
        cam.CFrame=CFrame.lookAt(eye,aim)
    end
    cancelServeCamera()
end)
local function ingestBallState(raw)
    if stopped or type(raw)~='table' then return end
    local arena=raw.Arena
    if not markers[arena] then return end
    if type(raw.Time)~='number' and raw.Dead~=true then return end
    local oldState=states[arena]
    if oldState and type(raw.Time)=='number' and raw.Time<oldState.Time then
        return
    end
    if oldState and oldState.Dead and raw.Dead~=true
        and type(raw.Time)=='number' and raw.Time<=oldState.Time then
        return
    end
    if raw.Dead==true then
        liveTracks[arena].DivePoint=nil
        liveTracks[arena].DivePointEnd=nil
        liveTracks[arena].DiveJumpUntil=nil
        states[arena]={
            Arena=arena,Raw=raw,
            Time=type(raw.Time)=='number' and raw.Time
                or (oldState and oldState.Time or W:GetServerTimeNow()),
            EndTime=W:GetServerTimeNow()-1,
            RawEndTime=nil,Point=nil,Normal=nil,Surface=nil,
            Reliable=false,MotionUncertain=true,Zones=zones[arena],
            Dead=true
        }
        show(markers[arena],false)
        return
    end
    local hasFlightTime=type(raw.EndTime)=='number'
        and raw.EndTime~=math.huge
    if not hasFlightTime and raw.Magnet==nil then return end
    if oldState and oldState.Raw==raw and raw.Time==oldState.Time
        and raw.EndTime==oldState.RawEndTime
        and (raw.Magnet~=nil)==oldState.HadMagnet then return end
    local magnetTrack=liveTracks[arena]
    if magnetTrack then
        local hadMagnet=magnetTrack.MagnetActive==true
        local hasMagnet=raw.Magnet~=nil
        magnetTrack.MagnetActive=hasMagnet
        if hasMagnet or hadMagnet then
            magnetTrack.DivePoint=nil
            magnetTrack.DivePointEnd=nil
            magnetTrack.DiveJumpUntil=nil
            magnetTrack.LastLivePoint=nil
            magnetTrack.LastLiveNormal=nil
            magnetTrack.LastGroundPoint=nil
            magnetTrack.LastGroundNormal=nil
            magnetTrack.LastGroundRawTime=nil
            magnetTrack.LastGroundAt=nil
            magnetTrack.LastLiveRawTime=nil
            magnetTrack.LastLiveCalc=nil
        end
        if hasMagnet or hadMagnet then
            table.clear(magnetTrack.Samples)
            magnetTrack.RawTime=nil
            magnetTrack.RawState=nil
            magnetTrack.RawPart=nil
            magnetTrack.StateSeenAt=nil
            magnetTrack.UncertainHits=0
            magnetTrack.PreviousSpecial=false
            magnetTrack.UncertainUntil=nil
            magnetTrack.UncertainRawTime=nil
        end
    end
    updateServeTechnique(raw)
    watchPublicServe(raw)
    if not hasFlightTime then
        states[arena]={
            Arena=arena,Raw=raw,Time=raw.Time,
            EndTime=W:GetServerTimeNow()+0.25,
            RawEndTime=nil,Point=nil,Normal=nil,Surface=nil,
            Reliable=false,MotionUncertain=true,Zones=zones[arena],
            HadMagnet=true
        }
        updateMarkers()
        return
    end
    local point,normal,error,velocity,collisionTime,reliable,surface,bounces=
        nativeFloorForecast(raw)
    if raw.Tornado~=nil then
        point,normal,error,velocity,collisionTime,reliable,surface,bounces=
            tornadoFloorForecast(raw,arena)
    end
    local nativePrediction=point~=nil
    bounces=bounces or 0
    if not nativePrediction then
        if raw.Reflect~=true and raw.Tornado==nil and raw.Magnet==nil then
            point,normal,error,velocity,collisionTime,reliable,surface=forecast(raw,arena)
        end
        if surface~='floor' then
            point,normal,collisionTime,reliable,surface=nil,nil,nil,false,nil
        end
    end
    local firstPoint,firstNormal,firstVelocity,firstSurface=
        point,normal,velocity,surface
    local estimated=bounces>0
    local zoneList={}
    if type(raw.Zones)=='table' then
        for _,z in pairs(raw.Zones) do
            if typeof(z)=='Instance' and z:IsA('BasePart') then
                table.insert(zoneList,z)
            end
        end
    end
    local previousZones=zones[arena]
    local changedZones=#previousZones~=#zoneList
    if not changedZones then
        local set={}
        for _,z in ipairs(previousZones) do set[z]=true end
        for _,z in ipairs(zoneList) do
            if not set[z] then changedZones=true break end
        end
    end
    if point and surface=='floor' and #zoneList>0 then
        local inCourt=false
        for _,zone in ipairs(zoneList) do
            local localPoint=zone.CFrame:PointToObjectSpace(point)
            if math.abs(localPoint.X)<=zone.Size.X*0.5+7
                and math.abs(localPoint.Z)<=zone.Size.Z*0.5+7 then
                inCourt=true
                break
            end
        end
        if not inCourt then
            point,normal,collisionTime,reliable,surface=nil,nil,nil,false,nil
            estimated=false
        end
    end
    zones[arena]=zoneList
    detectMode(true)
    if C.SmartDive and #zoneList>0
        and (changedZones or not areaAttempt[arena]) then
        if lockZone(arena,false) then areaAttempt[arena]=true end
    end
    if surface=='floor' and point and not estimated and normal and normal.Y>=0.88 then
        liveTracks[arena].FloorY=point.Y
    end
    states[arena]={Arena=arena,Raw=raw,Time=raw.Time,
        EndTime=collisionTime or raw.EndTime,
        RawEndTime=raw.EndTime,
        Point=point,Normal=normal,Error=error or math.huge,
        Reliable=reliable==true,Surface=surface,
        BounceEstimated=estimated,NativePrediction=nativePrediction,BounceCount=bounces,
        FirstImpactPoint=firstPoint,FirstImpactNormal=firstNormal,
        FirstIncoming=firstVelocity,FirstSurface=firstSurface,
        MotionUncertain=abilityTagged(raw),AbilitySpecial=abilityTagged(raw),Live=false,
        ImpactSpeed=velocity and velocity.Magnitude or 0,
        FallSpeed=velocity and -velocity.Y or 0,Zones=zoneList,
        HadMagnet=raw.Magnet~=nil}
    -- Uma troca brusca de previsao nao deve redirecionar o E
    -- durante a reacao do jogador. Registra apenas impactos validos.
    do
        local track=liveTracks[arena]
        local nextState=states[arena]
        local serverNow=W:GetServerTimeNow()
        if nextState.Reliable and not nextState.MotionUncertain
            and nextState.Surface=='floor' and typeof(nextState.Point)=='Vector3'
            and type(nextState.EndTime)=='number' and nextState.EndTime>=serverNow-0.045 then
            local previous=track.DivePoint
            if previous and track.DivePointEnd and track.DivePointEnd>=serverNow-0.10 then
                local delta=nextState.Point-previous
                local jump=Vector3.new(delta.X,0,delta.Z).Magnitude
                local unstable=jump>=5
                if not unstable and jump>=1.5 then
                    local root=character()
                    if root then
                        local before,beforeDist=horizontal(root.Position,previous)
                        local after,afterDist=horizontal(root.Position,nextState.Point)
                        unstable=before~=nil and after~=nil
                            and math.min(beforeDist,afterDist)<=12
                            and before:Dot(after)<0.5
                    end
                end
                if unstable then track.DiveJumpUntil=os.clock()+0.14 end
            else
                track.DiveJumpUntil=nil
            end
            track.DivePoint=nextState.Point
            track.DivePointEnd=nextState.EndTime
        end
    end
    detectMode(true)
    updateMarkers()
end
links[#links+1]=event.OnClientEvent:Connect(ingestBallState)
local function syncControllerState(arena)
    if not ballController or type(ballController._balls)~='table' then
        return
    end
    local entry=ballController._balls[arena]
    local raw=entry and entry.State
    if type(raw)~='table' or raw.Arena~=arena then return end
    local previous=states[arena]
    if not previous or previous.Raw~=raw then
        ingestBallState(raw)
    end
end
syncControllerState('Main')
syncControllerState('Practice')
links[#links+1]=me:GetAttributeChangedSignal('InRound'):Connect(function()
    if stopped then return end
    detectMode(true)
    local arena=me:GetAttribute('InRound')
    if arena=='Main' or arena=='Practice' then
        syncControllerState(arena)
    end
    updateMarkers()
end)
local function updateBallMotion()
    local now=os.clock()
    for arena,track in pairs(liveTracks) do
        if now>=track.Next then
            track.Next=now+0.035
            -- Primeiro valida o estado: evita procurar bola nas duas
            -- arenas dezenas de vezes por segundo enquanto o lobby esta parado.
            local s=liveState(arena)
            local part=s and getTrackedBallPart(arena) or nil
            if part and part:IsA('BasePart') and s.Raw then
                local samples=track.Samples
                if track.RawState~=s.Raw or track.RawPart~=part then
                    local special=s.AbilitySpecial or s.Raw.Tornado~=nil or s.Raw.Magnet~=nil
                    local last=samples[#samples]
                    local continuous=special and track.PreviousSpecial
                        and track.RawPart==part and last
                        and now-last.T<0.20
                        and (last.P-part.Position).Magnitude<12
                    if not continuous then table.clear(samples) end
                    track.RawTime=s.Raw.Time
                    track.RawState=s.Raw
                    track.RawPart=part
                    track.StateSeenAt=now
                    track.UncertainHits=0
                    track.PreviousSpecial=special
                    if not special then
                        track.UncertainUntil=nil
                        track.UncertainRawTime=nil
                    end
                end
                samples[#samples+1]={P=part.Position,T=now}
                while #samples>15 or (#samples>2 and now-samples[1].T>0.48) do
                    table.remove(samples,1)
                end
                if #samples>=4 and not s.NativePrediction then
                    local first,last=samples[1],samples[#samples]
                    local dt=last.T-first.T
                    local pastKnownBounce=s.BounceEstimated and
                        W:GetServerTimeNow()>=s.RawEndTime-0.03
                    if dt>=0.14 and not pastKnownBounce
                        and now-(track.StateSeenAt or now)>=0.19 then
                        local raw=s.Raw
                        local serverNow=W:GetServerTimeNow()
                        local t0=math.clamp(serverNow-raw.Time-dt,0,12)
                        local t1=math.clamp(serverNow-raw.Time,0,12)
                        local expected=position(raw,t1)-position(raw,t0)
                        local observed=last.P-first.P
                        local error=(observed-expected).Magnitude
                        local speed=observed.Magnitude/dt
                        local unstable=error>math.max(7.5,dt*42)
                            and speed>10
                        if unstable then
                            track.UncertainHits=(track.UncertainHits or 0)+1
                            if track.UncertainHits>=3 then
                                s.MotionUncertain=true
                                track.UncertainUntil=now+0.20
                                track.UncertainRawTime=s.Raw.Time
                            end
                        else
                            track.UncertainHits=0
                            if track.UncertainUntil
                                and now>track.UncertainUntil then
                                s.MotionUncertain=false
                                track.UncertainUntil=nil
                            end
                        end
                    end
                end
            else
                -- Nao zera tabelas ja vazias no lobby a cada tick.
                if track.RawState or track.RawPart or #track.Samples>0
                    or track.PreviousSpecial then
                    table.clear(track.Samples)
                    track.RawTime=nil
                    track.RawState=nil
                    track.RawPart=nil
                    track.StateSeenAt=nil
                    track.UncertainHits=0
                    track.PreviousSpecial=false
                end
            end
        end
    end
end
local function liveFloor(arena)
    local track=liveTracks[arena]
    local s=liveState(arena)
    if not track or not s or not s.Raw then return nil end
    local now=os.clock()
    if track.LastLiveCalc and track.LastLiveRawTime==s.Raw.Time
        and now-track.LastLiveCalc<0.085 then
        if track.LastLivePoint then
            return track.LastLivePoint,track.LastLiveNormal,
                math.max(0.04,(track.LastLiveDelay or 0.3)-(now-track.LastLiveCalc))
        end
        return nil
    end
    track.LastLiveCalc=now
    track.LastLiveRawTime=s.Raw.Time
    local q=track.Samples
    local last=q[#q]
    if not last or now-last.T>0.14 then return nil end
    local ballPos=last.P
    local p=params()
    local floorY=track.FloorY
    local groundHit=nil
    local function validGround(hit)
        return hit and hit.Normal.Y>=0.86
    end
    local root=character()
    if root and (not track.FloorCheckedAt or now-track.FloorCheckedAt>0.55) then
        track.FloorCheckedAt=now
        local underPlayer=predictionCast(root.Position+Vector3.new(0,3,0),
            Vector3.new(0,-50,0),p)
        if validGround(underPlayer) and math.abs(root.Position.Y-underPlayer.Position.Y)<22 then
            floorY=underPlayer.Position.Y
            groundHit=underPlayer
        end
    end
    if not floorY then
        local underBall=predictionCast(ballPos+Vector3.new(0,3,0),
            Vector3.new(0,-200,0),p)
        if validGround(underBall) then
            floorY=underBall.Position.Y
            groundHit=underBall
        end
    end
    if not floorY then
        if root and detectMode() == arena then
            floorY=root.Position.Y-3
        end
    end
    if floorY then track.FloorY=floorY end
    local v=Vector3.zero
    local acc=Vector3.zero
    local measured=false
    if #q>=2 then
        local prev=q[math.max(1,#q-4)]
        local dt=last.T-prev.T
        if dt>=0.022 then
            local estimate=(last.P-prev.P)/dt
            if estimate.Magnitude<320 then
                v=estimate
                measured=true
            end
        end
    end
    if #q>=5 then
        local first=q[math.max(1,#q-8)]
        local mid=q[math.max(2,#q-4)]
        local dt1=mid.T-first.T
        local dt2=last.T-mid.T
        if dt1>=0.035 and dt2>=0.035 then
            local v1=(mid.P-first.P)/dt1
            local v2=(last.P-mid.P)/dt2
            local a=(v2-v1)/math.max(0.04,(dt1+dt2)*0.5)
            local horizontal=Vector3.new(a.X,0,a.Z)
            if horizontal.Magnitude>80 then horizontal=horizontal.Unit*80 end
            acc=horizontal
            if v2.Magnitude<320 then v=v2; measured=true end
        end
    end
    local raw=s.Raw
    local gravity=raw.Gravity
    if typeof(gravity)~='Vector3' or gravity.Y>=-0.5 then
        gravity=Vector3.new(0,-10,0)
    end
    if not measured then
        if typeof(raw.Velocity)=='Vector3' and raw.Velocity.Magnitude>1 then
            v=raw.Velocity
        else
            v=Vector3.zero
        end
    end
    if not measured and #q<3 and typeof(raw.Target)~='Vector3' then
        return nil
    end
    local t=0.55
    if floorY then
        local h=ballPos.Y-(floorY+radius(arena))
        if h>0.05 then
            local d=v.Y*v.Y-2*gravity.Y*h
            if d>=0 then
                local solution=(-v.Y-math.sqrt(d))/gravity.Y
                if solution==solution and solution>=0 then
                    t=math.clamp(solution,0.04,6.0)
                end
            end
        else
            t=0.08
        end
    else
        local remaining=type(raw.EndTime)=='number'
            and (raw.EndTime-W:GetServerTimeNow()) or nil
        if remaining and remaining>0 and remaining<6 then
            t=math.clamp(remaining,0.15,4.0)
        end
    end
    local effectTime=math.min(t,0.65)
    local shift=Vector3.new(v.X*t+acc.X*0.5*effectTime*effectTime,
        0,v.Z*t+acc.Z*0.5*effectTime*effectTime)
    local guessed=ballPos+shift
    if not measured and typeof(raw.Target)=='Vector3' then
        local target=raw.Target
        if (Vector3.new(target.X-ballPos.X,0,target.Z-ballPos.Z)).Magnitude<180 then
            guessed=target
        end
    end
    local chosen,minimum=nil,math.huge
    for _,z in ipairs(zones[arena]) do
        if typeof(z)=='Instance' and z:IsA('BasePart') and z.Parent then
            local lp=z.CFrame:PointToObjectSpace(guessed)
            local lx=math.clamp(lp.X,-math.max(1,z.Size.X*0.5-1),math.max(1,z.Size.X*0.5-1))
            local lz=math.clamp(lp.Z,-math.max(1,z.Size.Z*0.5-1),math.max(1,z.Size.Z*0.5-1))
            local clamped=z.CFrame:PointToWorldSpace(Vector3.new(lx,lp.Y,lz))
            local dx=clamped.X-guessed.X
            local dz=clamped.Z-guessed.Z
            local dist=dx*dx+dz*dz
            if dist<minimum then minimum,chosen=dist,clamped end
        end
    end
    if chosen and minimum>0 then
        if math.sqrt(minimum)>10 then return nil end
        guessed=Vector3.new(chosen.X,guessed.Y,chosen.Z)
    end
    local topY=math.max(ballPos.Y+25,(floorY or ballPos.Y)+90)
    local landing=predictionCast(Vector3.new(guessed.X,topY,guessed.Z),
        Vector3.new(0,-270,0),p)
    local finalPos,finalNormal
    if validGround(landing) and (not floorY
        or math.abs(landing.Position.Y-floorY)<13) then
        finalPos,finalNormal=landing.Position,landing.Normal
        floorY=landing.Position.Y
        track.FloorY=floorY
    elseif floorY and (not chosen or minimum<=9) then
        finalPos=Vector3.new(guessed.X,floorY,guessed.Z)
        finalNormal=Vector3.yAxis
    else
        if floorY and (not chosen or minimum<=9) then
            finalPos=Vector3.new(guessed.X,floorY,guessed.Z)
            finalNormal=Vector3.yAxis
        else
            return nil
        end
    end
    track.LastLivePoint=finalPos
    track.LastLiveNormal=finalNormal
    track.LastLiveDelay=t
    track.LastGroundPoint=finalPos
    track.LastGroundNormal=finalNormal
    track.LastGroundAt=now
    track.LastGroundRawTime=raw.Time
    return finalPos,finalNormal,t
end
correctedState=function(arena)
    local s=liveState(arena)
    if not s or (s.Raw and s.Raw.Dead==true) then return nil end
    local track=liveTracks[arena]
    local now=os.clock()
    if s.Raw and s.Raw.Magnet~=nil then
        return nil
    end
    if s.Raw and s.Raw.Tornado~=nil and s.NativePrediction
        and s.Point and s.Surface=='floor'
        and type(s.RawEndTime)=='number'
        and W:GetServerTimeNow()<=s.RawEndTime+0.08 then
        return s
    end
    local special=s.AbilitySpecial or (s.Raw and
        (s.Raw.Tornado~=nil or s.Raw.Magnet~=nil))
    if special then
        local point,normal,delay=liveFloor(arena)
        if point then
            return {Arena=arena,Time=s.Time,EndTime=W:GetServerTimeNow()+delay,
                Point=point,Normal=normal,Surface='floor',
                Zones=s.Zones,Error=2,ImpactSpeed=s.ImpactSpeed,
                FallSpeed=1,Reliable=false,Live=true}
        end
        if track.LastGroundPoint and track.LastGroundRawTime==s.Raw.Time
            and now-(track.LastGroundAt or -math.huge)<0.16 then
            return {Arena=arena,Time=s.Time,EndTime=W:GetServerTimeNow()+0.08,
                Point=track.LastGroundPoint,Normal=track.LastGroundNormal,
                Surface='floor',Zones=s.Zones,Error=3,
                ImpactSpeed=s.ImpactSpeed,FallSpeed=1,Reliable=false,Live=true}
        end
        return nil
    end
    if s.MotionUncertain or (track.UncertainUntil and
        now<track.UncertainUntil and track.UncertainRawTime==s.Raw.Time) then
        return nil
    end
    if s.BounceEstimated and not s.NativePrediction and type(s.RawEndTime)=='number'
        and W:GetServerTimeNow()>s.RawEndTime+0.07 then
        return nil
    end
    return s
end
local function shiftLockAtivo()
    return U.MouseBehavior==Enum.MouseBehavior.LockCenter
end
local function restoreRotation()
    if rotHum and rotHum.Parent and rotOriginal~=nil then
        rotHum.AutoRotate=rotOriginal
    end
    rotHum,rotOriginal=nil,nil
end
local function keepRotation(hum)
    if rotHum~=hum then
        restoreRotation()
        rotHum,rotOriginal=hum,hum.AutoRotate
    end
    hum.AutoRotate=false
end
local function restoreCamera()
    restoreRotation()
end
local function face(root,hum,target)
    local dir=horizontal(root.Position,target)
    if not dir then return end
    keepRotation(hum)
    root.CFrame=CFrame.lookAt(root.Position,root.Position+dir)
end
local function targetLock(root)
    local best,distance=nil,math.huge
    local mode=detectMode()
    for arena in pairs(markers) do
        if arena==mode then
            local s=active(arena)
            if s and s.Point and s.Surface=='floor'
                and s.Reliable and not s.MotionUncertain then
                local d=(s.Point-root.Position).Magnitude
                if d<distance then best,distance=s.Point,d end
            end
        end
    end
    return best
end
local smartTriggerAt=-math.huge
local smartInputDebounce=-math.huge
local smartMovementDir=nil
local smartMovementKeys=nil
local smartFacingForward=nil
local smartFacingRight=nil
local smartDirectionalRender='VolleyLanding85_DiveDirectional'
local smartNoShiftFacing=false
local smartVisual={
    Root=nil,Arena=nil,Start=nil,Look=nil,
    Until=0,Last=nil,StopLink=nil
}
local naturalDiveRng=Random.new()
local diveHold={
    Active=false,Root=nil,Arena=nil,RawTime=nil,
    ImpactAt=0,QueuedAt=0,Temporary=false
}
local function clearDiveHold()
    diveHold.Active=false
    diveHold.Root=nil
    diveHold.Arena=nil
    diveHold.RawTime=nil
    diveHold.ImpactAt=0
    diveHold.QueuedAt=0
    diveHold.Temporary=false
end
function diveHold.Block(root,arena,landing,temporary,reason)
    local raw=landing and landing.Raw
    local rawTime=raw and raw.Time or (landing and landing.Time)
    if not diveHold.Active or diveHold.Root~=root
        or diveHold.Arena~=arena or diveHold.RawTime~=rawTime then
        clearDiveHold()
        diveHold.Active=true
        diveHold.Root=root
        diveHold.Arena=arena
        diveHold.RawTime=rawTime
        diveHold.QueuedAt=os.clock()
    end
    diveHold.ImpactAt=landing and landing.EndTime or 0
    diveHold.Temporary=temporary==true
    lastDecision='E antecipado bloqueado: '..tostring(reason or 'aguarde a bola')
    return 'held'
end
local function stopSteering(keepFacing)
    steerActive=false
    steerUntil=0
    smartMovementDir=nil
    smartMovementKeys=nil
    smartFacingForward=nil
    smartFacingRight=nil
    if keepFacing and smartNoShiftFacing
        and smartVisual.Look and os.clock()<smartVisual.Until then
        return
    end
    smartNoShiftFacing=false
    smartVisual.Root=nil
    smartVisual.Arena=nil
    smartVisual.Start=nil
    smartVisual.Look=nil
    smartVisual.Until=0
    smartVisual.Last=nil
    if smartVisual.StopLink then
        smartVisual.StopLink:Disconnect()
        smartVisual.StopLink=nil
    end
    restoreRotation()
end
local function updateNoShiftDiveFacing(root,hum)
    if not smartNoShiftFacing then return false end
    local now=os.clock()
    if root~=smartVisual.Root or hum.Health<=0 or now>=smartVisual.Until
        or not smartVisual.Start or not smartVisual.Look then
        stopSteering()
        return false
    end
    keepRotation(hum)
    local dt=math.clamp(now-(smartVisual.Last or now),0,0.05)
    smartVisual.Last=now
    local part=smartVisual.Arena and getTrackedBallPart(smartVisual.Arena)
    if part and part.Parent then
        local towards=part.Position-root.Position
        local desired=Vector3.new(towards.X,0,towards.Z)
        if desired.Magnitude>2 then
            desired=desired.Unit
            local current=smartVisual.Look
            local delta=math.atan2(current:Cross(desired).Y,
                math.clamp(current:Dot(desired),-1,1))
            local maxStep=math.rad(95)*dt
            local relative=math.atan2(smartVisual.Start:Cross(current).Y,
                math.clamp(smartVisual.Start:Dot(current),-1,1))
            local nextAngle=math.clamp(relative+
                math.clamp(delta,-maxStep,maxStep),-math.rad(34),math.rad(34))
            local changed=CFrame.fromAxisAngle(Vector3.yAxis,nextAngle)
                :VectorToWorldSpace(smartVisual.Start)
            smartVisual.Look=changed.Unit
        end
    end
    root.CFrame=CFrame.lookAt(root.Position,root.Position+smartVisual.Look)
    return true
end
local function safeDiveTarget(root)
    local arena=detectMode(true)
    if arena~='Main' and arena~='Practice' then
        return nil,'arena nao reconhecida'
    end
    syncControllerState(arena)
    if os.clock()<(liveTracks[arena].DiveJumpUntil or -math.huge) then
        return nil,'previsao instavel',true
    end
    local s=correctedState and correctedState(arena)
    if not s then return nil,'BallState sem alvo valido em '..arena end
    local entry=ballController and ballController._balls
        and ballController._balls[arena]
    if entry and entry.State and s.Raw~=entry.State
        and type(entry.State.Time)=='number'
        and entry.State.Time>=s.Time then
        return nil,'estado da bola mudou, aguardando nova previsao'
    end
    if not s.Raw or s.Raw.Dead
        or s.Surface~='floor' or not s.Reliable
        or s.MotionUncertain or s.Live
        or typeof(s.Point)~='Vector3'
        or typeof(s.Normal)~='Vector3' or s.Normal.Y<0.88
        or type(s.EndTime)~='number' then
        return nil,'impacto nao confirmado no chao'
    end
    local timeLeft=s.EndTime-W:GetServerTimeNow()
    local maxLead=arena=='Main' and 3.5 or 2.1
    if timeLeft < -0.045 or timeLeft>maxLead then
        return nil,string.format('tempo de impacto %.2fs',timeLeft)
    end
    local direction,dist=horizontal(root.Position,s.Point)
    if not direction or dist>65 then
        return nil,string.format('distancia %.1f studs',dist or 0)
    end
    local nearMissPoint=nil
    local opponentLanding=false
    if arena=='Main' then
        local list=type(s.Zones)=='table' and #s.Zones>0
            and s.Zones or zones.Main
        if type(list)=='table' and #list>0 then
            local mine=nearestCourtZone(list,root.Position,12)
            local other=zoneAt(list,s.Point,0.2)
            if mine and other and other~=mine then
                -- Quadra adversaria: tentar o ponto previsto OU um
                -- ponto ate 4 studs para direita/esquerda/frente/tras.
                -- Usa os eixos da quadra, sem teleporte nem boost.
                opponentLanding=true
                local right=mine.CFrame.RightVector
                local forward=mine.CFrame.LookVector
                local offsets={
                    Vector3.zero,
                    Vector3.new(right.X,0,right.Z)*4,
                    Vector3.new(-right.X,0,-right.Z)*4,
                    Vector3.new(forward.X,0,forward.Z)*4,
                    Vector3.new(-forward.X,0,-forward.Z)*4
                }
                local bestDist=math.huge
                for _,offset in ipairs(offsets) do
                    local candidate=s.Point+offset
                    local candidateDir,candidateDist=horizontal(root.Position,candidate)
                    if candidateDir and candidateDist>0.01
                        and candidateDir:Dot(direction)>=0.70
                        and candidateDist<bestDist then
                        bestDist=candidateDist
                        nearMissPoint=candidate
                    end
                end
                if bestDist>65 then
                    return nil,string.format(
                        'queda adversaria distante %.1f studs',bestDist)
                end
            elseif mine and not other then
                -- Caso antigo: bola fora da quadra, perto da borda.
                local p=mine.CFrame:PointToObjectSpace(s.Point)
                local hx,hz=mine.Size.X*0.5,mine.Size.Z*0.5
                local dx=math.max(0,math.abs(p.X)-hx)
                local dz=math.max(0,math.abs(p.Z)-hz)
                local gap=math.sqrt(dx*dx+dz*dz)
                if gap>0.2 and gap<=6 and dist<=40 then
                    local nearest=mine.CFrame:PointToWorldSpace(Vector3.new(
                        math.clamp(p.X,-hx,hx),p.Y,math.clamp(p.Z,-hz,hz)))
                    local toward=Vector3.new(nearest.X-s.Point.X,0,
                        nearest.Z-s.Point.Z)
                    if toward.Magnitude>0.15 then
                        local offset=naturalDiveRng:NextNumber(0.4,4)
                        nearMissPoint=s.Point+toward.Unit*offset
                    end
                end
            end
        end
    end
    if type(s.Zones)=='table' and #s.Zones>0 then
        if not ownSide(s,root) and not nearMissPoint then
            return nil,'queda fora da zona atual'
        end
    elseif dist>25 and not nearMissPoint then
        return nil,'sem zona e alvo distante'
    end
    if nearMissPoint then
        local adjustedDir,adjustedDist=horizontal(root.Position,nearMissPoint)
        if adjustedDir and adjustedDir:Dot(direction)>=0.70
            and adjustedDist<=(opponentLanding and 65 or 43) then
            return s,arena,adjustedDir,adjustedDist,timeLeft,
                nearMissPoint,opponentLanding
        end
    end
    if dist>43 then
        return nil,string.format('distancia %.1f studs',dist)
    end
    return s,arena,direction,dist,timeLeft
end
local function smartCameraAxes(root)
    local camera=W.CurrentCamera
    local look=camera and camera.CFrame.LookVector or root.CFrame.LookVector
    local forward=Vector3.new(look.X,0,look.Z)
    if forward.Magnitude<0.04 then
        local body=root.CFrame.LookVector
        forward=Vector3.new(body.X,0,body.Z)
    end
    if forward.Magnitude<0.04 then forward=Vector3.new(0,0,-1) end
    forward=forward.Unit
    local right=forward:Cross(Vector3.yAxis).Unit
    return forward,right
end
local function smartSelectWASD(direction)
    local forward,right=smartFacingForward,smartFacingRight
    if not forward or not right then return direction,'W' end
    local front=direction:Dot(forward)
    local side=direction:Dot(right)
    local tiny=0.025 -- ignora apenas ruido quase em cima de um eixo
    local keys=''
    if front>tiny then
        keys='W'
    elseif front < -tiny then
        keys='S'
    end
    if side>tiny then
        keys=keys..'D'
    elseif side < -tiny then
        keys=keys..'A'
    end
    if keys=='' then
        keys=math.abs(front)>=math.abs(side)
            and (front>=0 and 'W' or 'S')
            or (side>=0 and 'D' or 'A')
    end
    return direction,keys
end
local function wallDiveVector(landing)
    if typeof(landing.Point)~='Vector3' then return nil end
    local point=landing.Point
    local origin=point+Vector3.new(0,2.7,0)
    local search=5.5
    local p=params()
    local bestNormal,bestDistance=nil,math.huge
    for i=0,11 do
        local angle=(math.pi*2*i)/12
        local direction=Vector3.new(math.cos(angle),0,math.sin(angle))
        local hit=W:Raycast(origin,direction*search,p)
        if hit and hit.Instance and hit.Instance:IsA('BasePart')
            and math.abs(hit.Normal.Y)<0.28
            and hit.Instance.Size.Y>=4.5 then
            local name=string.lower(hit.Instance.Name)
            if not name:find('net',1,true)
                and not name:find('lobby',1,true)
                and not name:find('zone',1,true) then
                local d=hit.Distance
                if d<bestDistance then
                    local n=Vector3.new(hit.Normal.X,0,hit.Normal.Z)
                    if n.Magnitude>0.5 then
                        bestNormal=n.Unit
                        bestDistance=d
                    end
                end
            end
        end
    end
    if not bestNormal then return nil end
    return -bestNormal,bestDistance
end
local function landingNearZoneEdge(landing)
    if type(landing.Zones)~='table' then return false end
    for _,z in ipairs(landing.Zones) do
        if typeof(z)=='Instance' and z:IsA('BasePart') and z.Parent then
            local p=z.CFrame:PointToObjectSpace(landing.Point)
            local dx=z.Size.X*0.5-math.abs(p.X)
            local dz=z.Size.Z*0.5-math.abs(p.Z)
            if dx>=-1 and dz>=-1 and math.min(dx,dz)<=4 then
                return true
            end
        end
    end
    return false
end
local function trajectoryDiveDirection(root,landing,dist,timeLeft,originalDir)
    -- Smart Intercept: curva real de alcance calibrada em 24 dives de 1v1.
    -- So calcula ao apertar E; nao interfere no render nem na fisica.
    if not root or not nativeBall or not landing.Raw
        or not landing.Reliable or landing.Live or landing.BounceEstimated
        or not originalDir or timeLeft<=0.11 or timeLeft>1.3
        or dist<=3.5 or dist>=38 then return nil end
    local state=landing.Raw
    if state.Magnet~=nil or state.Tornado~=nil then return nil end
    if typeof(landing.Point)~='Vector3'
        or type(state.Time)~='number'
        or type(state.EndTime)~='number' then return nil end
    for _=1,7 do
        if state.EndTime<=state.Time then return nil end
        if state.Reflect~=true then break end
        if type(nativeBall.Bounce)~='function' then return nil end
        local ok,nextState=pcall(nativeBall.Bounce,state)
        if not ok or type(nextState)~='table'
            or type(nextState.Time)~='number'
            or type(nextState.EndTime)~='number'
            or nextState.EndTime<=state.EndTime+0.01 then return nil end
        state=nextState
    end
    if state.Reflect==true
        or math.abs(state.EndTime-landing.EndTime)>0.12
        or typeof(state.Origin)~='Vector3'
        or typeof(state.Velocity)~='Vector3'
        or typeof(state.Gravity)~='Vector3' then return nil end
    local zone=nil
    if type(landing.Zones)=='table' and #landing.Zones>0 then
        zone=zoneAt(landing.Zones,landing.Point,0.5)
        if not zone then return nil end
    end
    local now=W:GetServerTimeNow()
    local momentum=root.AssemblyLinearVelocity
    local flatMomentum=Vector3.new(momentum.X,0,momentum.Z)
    local reachTimes={0,0.06,0.10,0.15,0.20,0.25,0.30,0.36}
    local reachStuds={0,5.2,9.0,12.7,14.9,16.0,16.6,17.5}
    local function expectedTravel(t)
        for i=2,#reachTimes do
            if t<=reachTimes[i] then
                local a,b=reachTimes[i-1],reachTimes[i]
                local alpha=(t-a)/(b-a)
                return reachStuds[i-1]+(reachStuds[i]-reachStuds[i-1])*alpha
            end
        end
        return reachStuds[#reachStuds]
    end
    local times={0.055,0.08,0.11,0.14,0.17,0.20,0.23,0.26,0.30,0.34}
    local candidates={}
    for _,dt in ipairs(times) do
        local moment=now+dt
        if moment>=state.Time+0.015
            and moment<=state.EndTime-0.025
            and moment<=landing.EndTime-0.025 then
            local ok,ballPos=pcall(nativeBall.At,state,moment)
            if not ok or typeof(ballPos)~='Vector3' then
                ballPos=position(state,moment-state.Time)
            end
            local height=ballPos.Y-root.Position.Y
            if height>=-3.1 and height<=5.6 then
                local candidate=Vector3.new(ballPos.X,landing.Point.Y,ballPos.Z)
                if not zone or zoneAt(landing.Zones,candidate,0.5)==zone then
                    local direction,distance=horizontal(root.Position,candidate)
                    local deviation=Vector3.new(
                        ballPos.X-landing.Point.X,0,
                        ballPos.Z-landing.Point.Z).Magnitude
                    if direction and distance>2.2 and distance<35
                        and deviation>=1.5 and deviation<=16
                        and direction:Dot(originalDir)>=0.55 then
                        local reach=expectedTravel(dt)
                        if flatMomentum.Magnitude>12
                            and direction:Dot(flatMomentum.Unit)<-0.3 then
                            reach=reach*0.88
                        end
                        local mismatch=math.abs(distance-reach)
                        local tolerance=dt<=0.22 and 2.7 or 3.1
                        if mismatch<=tolerance then
                            local score=4.5-mismatch*0.9
                                -math.max(0,math.abs(height)-2.5)*0.23
                                +math.min(deviation/12,1)*0.48
                                -math.abs(dt-0.17)*0.55
                                +naturalDiveRng:NextNumber(0,0.12)
                            candidates[#candidates+1]={
                                Dir=direction,Offset=deviation,Score=score
                            }
                        end
                    end
                end
            end
        end
    end
    if #candidates==0 then return nil end
    table.sort(candidates,function(a,b) return a.Score>b.Score end)
    local best=candidates[1]
    local pool=1
    for i=2,math.min(4,#candidates) do
        if candidates[i].Score<best.Score-0.38 then break end
        pool=i
    end
    local chosen=candidates[naturalDiveRng:NextInteger(1,pool)]
    return chosen.Dir,chosen.Offset
end

local function naturalDiveDirection(root,landing,dist,timeLeft,originalDir)
    if not root or not landing or not originalDir
        or type(dist)~='number' or type(timeLeft)~='number' then
        return originalDir,0
    end
    local wallDir,wallDistance=wallDiveVector(landing)
    if wallDir then
        local bias=math.clamp((5.5-wallDistance)/4.5,0.25,1)
        local offset=0.65+0.35*bias
        local wallTarget=landing.Point+wallDir*offset
        local direction=horizontal(root.Position,wallTarget)
        if direction then return direction,offset end
        return originalDir,0
    end
    if landingNearZoneEdge(landing) then return originalDir,0 end
    if timeLeft>0.11 then
        local interceptDir,interceptOffset=
            trajectoryDiveDirection(root,landing,dist,timeLeft,originalDir)
        if interceptDir then return interceptDir,interceptOffset end
    end
    local function incomingPath()
        local fall=landing.Point
        local raw=landing.Raw
        if nativeBall and raw and type(nativeBall.At)=='function'
            and raw.Reflect~=true and not landing.BounceEstimated
            and type(raw.Time)=='number' and type(raw.EndTime)=='number'
            and raw.EndTime>raw.Time+0.18
            and typeof(raw.Normal)=='Vector3' and raw.Normal.Y>=0.88 then
            local okEnd,endpoint=pcall(nativeBall.At,raw,raw.EndTime)
            if okEnd and typeof(endpoint)=='Vector3'
                and (Vector3.new(endpoint.X-fall.X,0,endpoint.Z-fall.Z)).Magnitude<5 then
                local lookback=math.min(0.32,(raw.EndTime-raw.Time)*0.45)
                local ok,earlier=pcall(nativeBall.At,raw,raw.EndTime-lookback)
                if ok and typeof(earlier)=='Vector3' then
                    local inbound=Vector3.new(earlier.X-fall.X,0,earlier.Z-fall.Z)
                    if inbound.Magnitude>1.2 and inbound.Magnitude<100 then
                        return inbound
                    end
                end
            end
        end
        local ball=getTrackedBallPart(landing.Arena)
        if ball and ball.Parent then
            local pos=ball.Position
            local altitude=pos.Y-fall.Y
            local inbound=Vector3.new(pos.X-fall.X,0,pos.Z-fall.Z)
            if altitude>=1 and altitude<95
                and inbound.Magnitude>1.2 and inbound.Magnitude<85 then
                return inbound
            end
        end
        local track=liveTracks[landing.Arena]
        if track and track.RawTime==landing.Time and track.Samples then
            local samples=track.Samples
            local now=os.clock()
            for i=#samples,1,-1 do
                local sample=samples[i]
                if sample and now-sample.T<=0.40 and sample.T<=now then
                    local inbound=Vector3.new(sample.P.X-fall.X,0,sample.P.Z-fall.Z)
                    if inbound.Magnitude>1.2 and inbound.Magnitude<85
                        and sample.P.Y-fall.Y>0.7 then
                        return inbound
                    end
                end
            end
        end
        return nil
    end
    if dist>3.2 and dist<37 and timeLeft>0.065 then
        local inbound=incomingPath()
        if inbound and naturalDiveRng:NextNumber()<=0.20 then
            return originalDir,0
        end
        if inbound then
            local nearFactor=math.clamp((dist-3.2)/6.5,0,1)
            local farFactor=math.clamp((41-dist)/11,0,1)
            local timeFactor=0.40+0.60*math.clamp((timeLeft-0.065)/0.40,0,1)
            local limit=math.min(3.8,dist*0.22)
                *nearFactor*farFactor*timeFactor
            local amount=math.min(inbound.Magnitude*0.42,limit)
                *naturalDiveRng:NextNumber(0.68,1.0)
            if amount>0.20 then
                local candidate=landing.Point+inbound.Unit*amount
                local momentum=root.AssemblyLinearVelocity
                local planar=Vector3.new(momentum.X,0,momentum.Z)
                if planar.Magnitude>3 and planar:Dot(originalDir)>0 then
                    candidate=candidate+planar.Unit*math.min(0.45,amount*0.16)
                end
                local zone=nil
                if type(landing.Zones)=='table' and #landing.Zones>0 then
                    zone=zoneAt(landing.Zones,landing.Point,0.5)
                end
                if not zone or zoneAt(landing.Zones,candidate,0.5)==zone then
                    local direction=horizontal(root.Position,candidate)
                    if direction then return direction,amount end
                end
            end
        end
    end
    if dist<=2.5 or dist>=36 or timeLeft<=0.15 then
        return originalDir,0
    end
    local nearFactor=math.clamp((dist-2.5)/8,0,1)
    local farFactor=math.clamp((40-dist)/8,0,1)
    local urgencyFactor=math.clamp((timeLeft-0.15)/0.35,0,1)
    local maxOffset=math.min(1,dist*0.065)*nearFactor*farFactor*urgencyFactor
    if maxOffset<0.08 then return originalDir,0 end
    local amount=maxOffset*naturalDiveRng:NextNumber(0.55,1)
    local sideVector=Vector3.new(-originalDir.Z,0,originalDir.X)
    local lateralVelocity=root.AssemblyLinearVelocity:Dot(sideVector)
    local sign
    if math.abs(lateralVelocity)>2 then
        sign=lateralVelocity>=0 and 1 or -1
    else
        sign=naturalDiveRng:NextInteger(0,1)==0 and -1 or 1
    end
    local homeZone=nil
    if type(landing.Zones)=='table' and #landing.Zones>0 then
        homeZone=zoneAt(landing.Zones,landing.Point,0.5)
    end
    local adjusted
    for attempt=1,4 do
        local candidate=landing.Point+sideVector*(amount*sign)
        if not homeZone or zoneAt(landing.Zones,candidate,0.5)==homeZone then
            adjusted=candidate
            break
        end
        if attempt==1 then
            sign=-sign
        else
            amount=amount*0.5
        end
    end
    if not adjusted then return originalDir,0 end
    local direction=horizontal(root.Position,adjusted)
    return direction or originalDir,amount
end

local function beginSmartDive(origin)
    if origin~='E' then return 'normal' end
    if stopped or not C.SmartDive or U:GetFocusedTextBox() then
        return 'normal'
    end
    local now=os.clock()
    lastPhysicalPress=now
    if protectNativeDive() then
        if steerActive then stopSteering() end
        clearDiveHold()
        lastDecision='E original: saque proprio / Magnet'
        return 'normal'
    end
    if now-smartInputDebounce<0.12 then
        return diveHold.Active and 'held' or 'normal'
    end
    smartInputDebounce=now
    if steerActive then stopSteering() end
    local root,hum=character()
    if not root or not hum or hum.Health<=0 or root.Anchored then
        clearDiveHold()
        return 'normal'
    end
    local target,arena,originalDir,dist,timeLeft,nearMissPoint,opponentLanding=safeDiveTarget(root)
    if not target then
        if originalDir==true then
            clearDiveHold()
            lastDecision='E original: previsao instavel'
            return 'normal'
        end
        local currentArena=detectMode(true)
        if inputBound and (currentArena=='Main' or currentArena=='Practice') then
            syncControllerState(currentArena)
            local state=states[currentArena]
            local raw=state and state.Raw
            if raw and raw.Dead~=true and raw.Magnet==nil
                and typeof(raw.Velocity)=='Vector3'
                and raw.Velocity.Magnitude>1 then
                local predicted=correctedState and correctedState(currentArena)
                local landing=predicted or state
                local endTime=landing and landing.EndTime
                local remaining=type(endTime)=='number'
                    and endTime-W:GetServerTimeNow() or -1
                -- Com ping alto e a bola perto, deixar o E nativo
                -- passar em vez de bloquear por alvo incerto.
                if remaining>math.max(0.65,1.1+pingDiveLead())
                    and remaining<8 then
                    return diveHold.Block(root,currentArena,landing,true,
                        string.format('estado incerto (%.2fs)',remaining))
                end
            end
        end
        clearDiveHold()
        lastDecision='E sem assistencia: '..tostring(arena)
        return 'normal'
    end
    local allowAt=dist<=10 and 0.70
        or (dist<=18 and 0.85
        or (dist<=28 and 1.00 or 1.15))
    -- Mais antecedencia em conexoes 120-380ms; maximo +240ms.
    -- Nao altera fisica, cooldown ou duracao do dive nativo.
    local advance=pingDiveLead()
    allowAt=math.min(1.40,allowAt+advance)
    if timeLeft>allowAt and inputBound and not opponentLanding then
        return diveHold.Block(root,arena,target,false,
            string.format('%.2fs, janela %.2fs',timeLeft,allowAt))
    end
    smartFacingForward,smartFacingRight=smartCameraAxes(root)
    clearDiveHold()
    local toBall=nearMissPoint and originalDir
        or naturalDiveDirection(root,target,dist,timeLeft,originalDir)
    smartMovementDir,smartMovementKeys=smartSelectWASD(toBall)
    smartNoShiftFacing=not shiftLockAtivo()
    if smartNoShiftFacing then
        local current=root.CFrame.LookVector
        local flat=Vector3.new(current.X,0,current.Z)
        if flat.Magnitude<0.04 then
            flat=smartFacingForward or Vector3.new(0,0,-1)
        end
        smartVisual.Start=flat.Unit
        smartVisual.Look=flat.Unit
        smartVisual.Root=root
        smartVisual.Arena=arena
        smartVisual.Last=now
        smartVisual.Until=now+0.60
        keepRotation(hum)
    end
    steerActive=true
    smartTriggerAt=now
    steerUntil=now+0.13 -- so alguns frames para o dive nativo ler o input
    hum:Move(smartMovementDir,false)
    lastDecision='E -> direcao inicial '..(smartMovementKeys or 'W')
        ..' ('..arena..'); ping '..math.floor(ping*1000+0.5)
        ..'ms, antecipacao '..math.floor(advance*1000+0.5)
        ..'ms; fisica original'
        ..(opponentLanding and '; quadra adversaria (alvo ate 4 studs)'
            or (nearMissPoint and '; bola rente a quadra (desvio <=4 studs)' or ''))
        ..(smartNoShiftFacing and '; rotacao livre preservada' or '')
    return 'smart'
end
Run:BindToRenderStep(smartDirectionalRender,
    Enum.RenderPriority.Input.Value+2,function()
        if stopped or not C.SmartDive or not steerActive
            or not smartMovementDir then return end
        if protectNativeDive() then
            stopSteering()
            return
        end
        if os.clock()>=steerUntil then
            stopSteering(true)
            return
        end
        local root,hum=character()
        if not root or not hum or hum.Health<=0 or root.Anchored then
            stopSteering()
            return
        end
        hum:Move(smartMovementDir,false)
    end)
local function onSmartDive(_,inputState)
    if stopped or not C.SmartDive then return Enum.ContextActionResult.Pass end
    if inputState==Enum.UserInputState.Begin then
        local mode=beginSmartDive('E')
        if mode=='held' then return Enum.ContextActionResult.Sink end
    elseif diveHold.Active then
        return Enum.ContextActionResult.Sink
    end
    return Enum.ContextActionResult.Pass
end
local function updateHeldDive()
    if not diveHold.Active then return end
    local now=os.clock()
    local root=character()
    if stopped or not C.SmartDive or not root or root~=diveHold.Root
        or detectMode()~=diveHold.Arena or protectNativeDive() then
        clearDiveHold()
        return
    end
    local s=correctedState and correctedState(diveHold.Arena)
    local rawTime=s and s.Raw and s.Raw.Time or s and s.Time
    if not s or not s.Reliable or s.Live or s.MotionUncertain
        or s.Surface~='floor' or rawTime~=diveHold.RawTime
        or type(s.EndTime)~='number'
        or math.abs(s.EndTime-diveHold.ImpactAt)>0.35 then
        if diveHold.Temporary and now-diveHold.QueuedAt<0.55 then return end
        clearDiveHold()
        return
    end
    local remaining=s.EndTime-W:GetServerTimeNow()
    if remaining< -0.05 or now-diveHold.QueuedAt>4.5 then
        clearDiveHold()
    end
end
local function updateEIntercept()
    local bind=not stopped and C.SmartDive
    if bind and not inputBound then
        local ok,err=pcall(function()
            CAS:BindActionAtPriority(actionKey,onSmartDive,false,
                10000,Enum.KeyCode.E)
        end)
        inputBound=ok
        if not ok then
            warn('[VolleyBomb] Nao foi possivel monitorar E: '..tostring(err))
        end
    elseif not bind and inputBound then
        CAS:UnbindAction(actionKey)
        inputBound=false
        clearDiveHold()
        stopSteering()
    end
end
links[#links+1]=U.InputBegan:Connect(function(input)
    if stopped or input.KeyCode~=Enum.KeyCode.E then return end
    if not C.SmartDive or inputBound then return end
    beginSmartDive('E')
end)
local animationLink
local function attachAnimator()
    if animationLink then animationLink:Disconnect() animationLink=nil end
    local ch=me.Character
    if not ch then return end
    task.spawn(function()
        local hum=ch:WaitForChild('Humanoid',5)
        if stopped or not hum then return end
        local animator=hum:WaitForChild('Animator',5)
        if stopped or not animator then return end
        animationLink=animator.AnimationPlayed:Connect(function(track)
            local anim=track.Animation
            local id=anim and anim.AnimationId or ''
            if not id:find('125582828675515',1,true) then return end
            lastNativeStart=os.clock()
            lastDive=lastNativeStart
            if C.SmartDive and smartNoShiftFacing
                and os.clock()-smartTriggerAt<=0.30 then
                smartVisual.Until=os.clock()+1.15
                if smartVisual.StopLink then
                    smartVisual.StopLink:Disconnect()
                    smartVisual.StopLink=nil
                end
                smartVisual.StopLink=track.Stopped:Connect(function()
                    if smartVisual.StopLink then
                        stopSteering()
                    end
                end)
            end
            if C.SmartDive and steerActive
                and os.clock()-smartTriggerAt<=0.30 then
                stopSteering(true)
            end
        end)
    end)
end
attachAnimator()
links[#links+1]=me.CharacterAdded:Connect(function()
    clearDiveHold()
    stopSteering()
    attachAnimator()
end)
local function cancelSmart()
    clearDiveHold()
    stopSteering()
    pending=nil
    aimTarget=nil
    aimUntil=0
end
local function samplePing()
    local now=os.clock()
    if now-lastPing<1 then return end
    lastPing=now
    local ok,value=pcall(function() return me:GetNetworkPing() end)
    if ok and type(value)=='number' and value==value
        and value>=0 and value<2 then
        -- Sobe rapido quando a latencia piora; desce devagar
        -- para nao perder a antecipacao com pequenas oscilacoes.
        if value>ping then
            ping=ping*0.25+value*0.75
        else
            ping=ping*0.65+value*0.35
        end
    end
    if pingLabel and pingLabel.Parent then
        local ms=math.floor(ping*1000+0.5)
        local lead=math.floor(pingDiveLead()*1000+0.5)
        pingLabel.Text=string.format('PING %d ms  |  Smart Dive +%d ms',ms,lead)
        pingLabel.TextColor3=ms>=250
            and Color3.fromRGB(255,174,116)
            or Color3.fromRGB(145,155,169)
    end
end
-- Agendador leve: os loops internos mantem a frequencia original
-- em jogadas ativas; no lobby e com recursos OFF fazem menos trabalho.
local lastControllerPoll=0
local nextPingPoll=0
local nextMotionPoll=0
local nextDivePoll=0
local nextHoldPoll=0
local nextPulsePoll=0
local function indicatorHasBall()
    if not C.Indicator then return false end
    local serverNow=W:GetServerTimeNow()
    for _,arena in ipairs({'Main','Practice'}) do
        local state=states[arena]
        if state and state.Raw and not state.Raw.Dead then
            local finish=state.EndTime
            local rawEnd=state.RawEndTime
            if (type(finish)=='number' and finish~=math.huge
                and finish>=serverNow-0.12)
                or (state.AbilitySpecial and type(rawEnd)=='number'
                    and rawEnd~=math.huge and rawEnd>=serverNow-0.4) then
                return true
            end
        end
    end
    return false
end
links[#links+1]=Run.Heartbeat:Connect(function()
    if stopped then return end
    local now=os.clock()
    if now>=nextPingPoll then
        nextPingPoll=now+1
        samplePing()
    end
    if now-lastControllerPoll>=0.11 then
        lastControllerPoll=now
        syncControllerState('Main')
        syncControllerState('Practice')
    end
    if now>=(liveTracks.Main.NextOptimizerSync or 0) then
        liveTracks.Main.NextOptimizerSync=now+0.35
        if C.Optimizer or optimizer.Active
            or optimizer.WaterActive or optimizer.DecorActive then
            optimizer.Sync(detectMode())
        end
    end
    if loadPulseUpdate and pulseWasActive and now>=nextPulsePoll then
        nextPulsePoll=now+0.12
        loadPulseUpdate()
    end
    if now>=nextMotionPoll then
        nextMotionPoll=now+0.032
        updateBallMotion()
    end
    if now>=(liveTracks.Main.NextMarkerUpdate or 0) then
        local visibleMarker=markers.Main.Visible or markers.Practice.Visible
        local watchIndicator=C.Indicator or visibleMarker
        local markerHot=visibleMarker or indicatorHasBall()
        -- ~28 Hz com bola em jogo; ~3 Hz no lobby sem bola.
        liveTracks.Main.NextMarkerUpdate=now+
            (markerHot and 0.035 or 0.30)
        if watchIndicator then updateMarkers() end
    end
    if now>=nextDivePoll then
        nextDivePoll=now+0.14
        updateEIntercept()
    end
    if diveHold.Active and now>=nextHoldPoll then
        nextHoldPoll=now+0.05
        updateHeldDive()
    end
    if touchDisplayUpdate and now>=touchDisplayNext then
        touchDisplayNext=now+0.16
        touchDisplayUpdate()
    end
end)
Run:BindToRenderStep(renderKey,Enum.RenderPriority.Camera.Value+10,function()
    if stopped then return end
    -- Sem marcador nem rotacao especial, nada para fazer por frame.
    if not markers.Main.Visible and not markers.Practice.Visible
        and not rotHum and not smartNoShiftFacing
        and not steerActive and not diveHold.Active then
        return
    end
    local drawAt=os.clock()
    for arena,m in pairs(markers) do
        local state=states[arena]
        if (m.CounterGui.Enabled or m.CounterText.Visible)
            and (not m.Visible or not C.Indicator
            or not C.IndicatorCounter or not state
            or (state.Raw and state.Raw.Dead==true)
            or type(m.ProgressEndTime)~='number'
            or W:GetServerTimeNow()>=m.ProgressEndTime) then
            m.CounterGui.Enabled=false
            m.CounterText.Visible=false
        end
        local flash=diveHold.Active and C.Indicator and m.Visible
            and arena==diveHold.Arena
        if flash then
            local pulse=0.5+0.5*math.sin(drawAt*12)
            local blue=Color3.fromRGB(60,170,255)
            m.Outer.BackgroundColor3=blue
            m.Inner.BackgroundColor3=blue
            m.OuterStroke.Color=blue
            m.InnerStroke.Color=blue
            m.Outer.BackgroundTransparency=0.78+0.17*pulse
            m.OuterStroke.Transparency=0.32+0.55*pulse
            m.InnerStroke.Transparency=0.30+0.55*pulse
            m.HoldFlash=true
        elseif m.HoldFlash then
            m.Outer.BackgroundColor3=m.Color
            m.Inner.BackgroundColor3=m.Color
            m.OuterStroke.Color=m.Color
            m.InnerStroke.Color=m.Color
            m.Outer.BackgroundTransparency=0.76
            m.OuterStroke.Transparency=0.18
            m.InnerStroke.Transparency=0.17
            m.HoldFlash=false
        end
        if m.Visible and C.Indicator then
            local dt=math.clamp(drawAt-(m.ProgressDrawAt or drawAt-0.016),0.005,0.05)
            m.ProgressDrawAt=drawAt
            local shown=m.DisplayProgress or 0
            local target=m.TargetProgress or 0
            if target>shown then
                local alpha=1-math.exp(-dt/0.075)
                shown=math.min(target,shown+(target-shown)*alpha)
                m.DisplayProgress=shown
                local scale=0.04+0.96*shown
                m.Inner.Size=UDim2.fromScale(scale,scale)
            end
        end
    end
    local root,hum=character()
    if not root then restoreCamera() return end
    if smartNoShiftFacing and updateNoShiftDiveFacing(root,hum) then
        return
    end
    if steerActive then
        return
    end
    if os.clock()>aimUntil then
        restoreRotation()
    end
end)
local holder=me:WaitForChild('PlayerGui')
if type(gethui)=='function' then
    local ok,p=pcall(gethui)
    if ok and typeof(p)=='Instance' then holder=p end
end
local gui=make('ScreenGui',{
    Name='VolleyBombLandingUI',IgnoreGuiInset=true,
    ResetOnSpawn=false,DisplayOrder=150,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling
},holder)
local touchNumber=make('TextLabel',{
    Name='TouchsCounter',BackgroundTransparency=1,BorderSizePixel=0,
    AnchorPoint=Vector2.new(1,1),
    Position=UDim2.new(1,-14,1,-14),
    Size=UDim2.fromOffset(32,27),
    Font=Enum.Font.GothamBold,TextSize=18,
    Text='',TextColor3=Color3.fromRGB(255,255,255),
    TextStrokeColor3=Color3.fromRGB(0,0,0),
    TextStrokeTransparency=0.25,TextXAlignment=Enum.TextXAlignment.Center,
    TextYAlignment=Enum.TextYAlignment.Center,
    ZIndex=50,Visible=false
},gui)
local pulseStartedAt=0
local pulseEndsAt=0
local pulseWasActive=false
local pulseGeneration=0
local pulseDot=make('Frame',{
    Name='StartupPulse',AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.new(1,-30,1,-27),
    Size=UDim2.fromOffset(5,5),
    BorderSizePixel=0,BackgroundColor3=Color3.fromRGB(255,255,255),
    BackgroundTransparency=0,Visible=false,ZIndex=51
},gui)
make('UICorner',{CornerRadius=UDim.new(1,0)},pulseDot)
local function startLoadPulse(duration)
    pulseGeneration=pulseGeneration+1
    local generation=pulseGeneration
    local lifetime=duration or 1.5
    pulseStartedAt=os.clock()
    pulseEndsAt=pulseStartedAt+lifetime
    pulseWasActive=true
    pulseDot.Visible=true
    touchNumber.Visible=false
    task.delay(lifetime+0.05,function()
        if stopped or generation~=pulseGeneration or not pulseDot.Parent then
            return
        end
        pulseEndsAt=0
        pulseWasActive=false
        pulseDot.Visible=false
        if touchDisplayUpdate then touchDisplayUpdate() end
    end)
end
startLoadPulse(1.5)
loadPulseUpdate=function()
    if stopped or not pulseDot.Parent then return end
    local now=os.clock()
    local active=now<pulseEndsAt
    pulseDot.Visible=active
        and math.floor((now-pulseStartedAt)/0.24)%2==0
    if active then
        touchNumber.Visible=false
    elseif pulseWasActive then
        pulseWasActive=false
        if touchDisplayUpdate then touchDisplayUpdate() end
    end
end
links[#links+1]=me.OnTeleport:Connect(function(phase)
    if stopped then return end
    local name=tostring(phase)
    if name:find('Started',1,true)
        or name:find('WaitingForServer',1,true)
        or name:find('InProgress',1,true) then
        startLoadPulse(1.5)
    elseif name:find('Failed',1,true) then
        pulseEndsAt=0
        loadPulseUpdate()
    end
end)
touchDisplayUpdate=function()
    if stopped or not touchNumber.Parent then return end
    if os.clock()<pulseEndsAt then
        touchNumber.Visible=false
        return
    end
    local assigned=me:GetAttribute('InRound')
    local isMain=assigned=='Main' or
        (assigned==nil and detectMode()=='Main')
    if isMain then
        touchOutOfMatchAt=nil
    else
        if not touchOutOfMatchAt then touchOutOfMatchAt=os.clock() end
        if os.clock()-touchOutOfMatchAt>15 then
            touchRuleLimit=nil
        end
    end
    touchNumber.Visible=C.Touchs and isMain
        and type(touchRuleLimit)=='number' or false
    if touchNumber.Visible then
        local value=tostring(touchRuleLimit)
        if touchNumber.Text~=value then touchNumber.Text=value end
    end
end
touchDisplayUpdate()
local stopReloadSpin=function() end
local cancelTweens=function() end
local exitButton
local menuAction='VolleyBombLanding_MenuF8'
local menuBindOK=false
-- O menu tem funcao propria para nao usar os registradores locais do CORE.
do
    (function()
    local black=Color3.fromRGB(5,5,7)
    local sidebarColor=Color3.fromRGB(3,4,6)
    local rowColor=Color3.fromRGB(9,10,14)
    local rowAlt=Color3.fromRGB(12,12,18)
    local textColor=Color3.fromRGB(244,243,248)
    local muted=Color3.fromRGB(118,118,132)
    local border=Color3.fromRGB(34,34,44)
    local width,height=684,472
    local opened=false
    local closingTween=nil
    local waitingKey=nil
    local holdingWheel=false
    local activeSlider=nil
    local drag=nil
    local toggles={}
    local accents={}
    local navs={}
    local pages={}
    local settings={
        H=math.clamp(tonumber(uiPrefs.Hue) or 0.744,0,1),
        S=math.clamp(tonumber(uiPrefs.Saturation) or 0.52,0,1),
        V=math.clamp(tonumber(uiPrefs.Brightness) or 1,0.08,1),
        Opacity=math.clamp(tonumber(uiPrefs.Opacity) or 0.95,0.88,1),
        Scale=math.clamp(tonumber(uiPrefs.MenuScale) or 1,0.75,1.15),
    }
    local accent=Color3.fromHSV(settings.H,settings.S,settings.V)
    local function saveVisual()
        uiPrefs.Hue=settings.H
        uiPrefs.Saturation=settings.S
        uiPrefs.Brightness=settings.V
        uiPrefs.Opacity=settings.Opacity
        uiPrefs.MenuScale=settings.Scale
        saveSettings()
    end
    local function corner(parent,r)
        make('UICorner',{CornerRadius=UDim.new(0,r)},parent)
    end
    local function stroke(parent,color,transparency,thick)
        return make('UIStroke',{
            Color=color or border,Transparency=transparency or 0,
            Thickness=thick or 1
        },parent)
    end
    local function txt(parent,value,x,y,w,h,size,color,bold)
        return make('TextLabel',{
            BackgroundTransparency=1,Text=value,
            TextColor3=color or textColor,
            Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,
            TextSize=size or 12,TextXAlignment=Enum.TextXAlignment.Left,
            TextYAlignment=Enum.TextYAlignment.Center,
            TextTruncate=Enum.TextTruncate.AtEnd,
            Position=UDim2.fromOffset(x,y),
            Size=UDim2.fromOffset(w,h),ZIndex=5
        },parent)
    end
    local function button(parent,value,x,y,w,h)
        local b=make('TextButton',{
            BackgroundColor3=Color3.fromRGB(26,22,37),
            BackgroundTransparency=0.15,BorderSizePixel=0,
            AutoButtonColor=false,Text=value,
            Font=Enum.Font.GothamMedium,TextSize=11,
            TextColor3=textColor,Position=UDim2.fromOffset(x,y),
            Size=UDim2.fromOffset(w,h),ZIndex=8
        },parent)
        corner(b,6)
        stroke(b,Color3.fromRGB(73,59,99),0.25)
        return b
    end
    local function accentBind(obj,property,activeOnly)
        accents[#accents+1]={Object=obj,Property=property,Active=activeOnly}
    end
    local panel=make('CanvasGroup',{
        Name='VolleyBombHub',Size=UDim2.fromOffset(width,height),
        AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(0.5,uiPrefs.PanelX or 0,0.5,uiPrefs.PanelY or 0),
        BackgroundColor3=black,
        BackgroundTransparency=1-settings.Opacity,
        BorderSizePixel=0,GroupTransparency=0,
        Visible=false,Active=true,ClipsDescendants=true,
        ZIndex=2
    },gui)
    corner(panel,12)
    stroke(panel,Color3.fromRGB(55,53,69),0.20)
    local uiScale=make('UIScale',{Scale=1},panel)
    local function updateScale()
        local camera=W.CurrentCamera
        local vp=camera and camera.ViewportSize or Vector2.new(1280,720)
        local fit=math.min((vp.X-25)/width,(vp.Y-25)/height)
        uiScale.Scale=math.clamp(fit,0.42,1)*settings.Scale
    end
    updateScale()
    local side=make('Frame',{
        Name='Sidebar',Position=UDim2.fromOffset(0,0),
        Size=UDim2.new(0,163,1,0),
        BorderSizePixel=0,BackgroundColor3=sidebarColor,
        ZIndex=3
    },panel)
    local sideLine=make('Frame',{
        Size=UDim2.new(0,1,1,0),Position=UDim2.new(1,-1,0,0),
        BorderSizePixel=0,BackgroundColor3=border,ZIndex=4
    },side)
    txt(side,'VolleyBomb',17,16,120,20,12,textColor,true)
    txt(side,'HUB',17,35,80,14,9,muted)
    make('Frame',{
        Position=UDim2.fromOffset(13,57),Size=UDim2.fromOffset(133,1),
        BackgroundColor3=border,BorderSizePixel=0,ZIndex=4
    },side)
    txt(side,'NAVEGACAO',17,69,120,18,9,muted,true)
    local header=make('Frame',{
        Name='Header',BackgroundTransparency=1,Active=true,
        Position=UDim2.fromOffset(163,0),
        Size=UDim2.new(1,-163,0,56),ZIndex=4
    },panel)
    make('Frame',{
        Position=UDim2.new(0,0,1,-1),
        Size=UDim2.new(1,0,0,1),BackgroundColor3=border,
        BorderSizePixel=0,ZIndex=4
    },header)
    local pageTitle=txt(header,'Principal',20,13,175,30,14,textColor,true)
    local reloadBtn=button(header,'R',421,14,28,27)
    reloadBtn.Name='ReloadScript'
    local closeBtn=button(header,'X',457,14,28,27)
    closeBtn.Name='CloseScript'
    exitButton=closeBtn
    local reloadBusy=false
    stopReloadSpin=function()
        if reloadBtn and reloadBtn.Parent then reloadBtn.TextColor3=textColor end
    end
    links[#links+1]=reloadBtn.Activated:Connect(function()
        if stopped or reloadBusy then return end
        reloadBusy=true
        reloadBtn.TextColor3=accent
        task.spawn(function()
            local url='https://raw.githubusercontent.com/pocketaungrandaun/volleybomb/main/VolleyBombLanding.lua?reload='..Http:GenerateGUID(false)
            local ok,source=pcall(function() return game:HttpGet(url) end)
            if not ok or type(source)~='string' or #source<12000
                or not source:find('local CORE =',1,true)
                or not source:find('local RUNNER =',1,true) then
                warn('[VolleyBomb] Reload: download invalido: '..tostring(source))
            else
                local code,err=loadstring(source)
                if type(code)~='function' then
                    warn('[VolleyBomb] Reload: codigo invalido: '..tostring(err))
                else
                    local success,message=pcall(code)
                    if not success then
                        warn('[VolleyBomb] Reload: erro: '..tostring(message))
                    end
                end
            end
            reloadBusy=false
            if not stopped then stopReloadSpin() end
        end)
    end)
    local function page(id)
        local frame=make('Frame',{
            Name='Page_'..id,BackgroundTransparency=1,
            Size=UDim2.new(1,-183,1,-94),
            Position=UDim2.fromOffset(179,69),
            Visible=id=='Principal',ZIndex=4
        },panel)
        pages[id]=frame
        return frame
    end
    local principal=page('Principal')
    local visual=page('Visual')
    local extra=page('Extra')
    local function navigate(id)
        for name,frame in pairs(pages) do frame.Visible=name==id end
        for name,nav in pairs(navs) do
            local selected=name==id
            nav.BackgroundTransparency=selected and 0.88 or 1
            nav.BackgroundColor3=accent
            nav.TextColor3=selected and textColor or muted
            local bar=nav:FindFirstChild('SelectionBar')
            if bar then bar.Visible=selected; bar.BackgroundColor3=accent end
        end
        pageTitle.Text=id
    end
    local function nav(id,y)
        local b=make('TextButton',{
            Name='Tab_'..id,Text='    '..id,
            Font=Enum.Font.GothamMedium,TextSize=12,
            TextXAlignment=Enum.TextXAlignment.Left,
            TextColor3=muted,BackgroundTransparency=1,
            BorderSizePixel=0,AutoButtonColor=false,
            Position=UDim2.fromOffset(10,y),
            Size=UDim2.fromOffset(144,37),ZIndex=5
        },side)
        corner(b,7)
        local bar=make('Frame',{
            Name='SelectionBar',Visible=false,
            BackgroundColor3=accent,BorderSizePixel=0,
            Position=UDim2.fromOffset(0,7),
            Size=UDim2.fromOffset(2,23),ZIndex=6
        },b)
        navs[id]=b
        links[#links+1]=b.Activated:Connect(function() navigate(id) end)
    end
    nav('Principal',95)
    nav('Visual',137)
    nav('Extra',179)
    txt(side,'v9.91',17,436,110,18,9,muted)
    txt(panel,'VOLLEYBOMB',181,448,170,18,9,muted)
    local menuFooter=txt(panel,'F8',626,448,42,18,9,accent,true)
    accentBind(menuFooter,'TextColor3')
    local function heading(parent,name,description)
        txt(parent,name,0,0,350,25,17,textColor,true)
    end
    local function section(parent,title,y)
        txt(parent,title,1,y,380,19,9,muted,true)
    end
    local function group(parent,y,h)
        local frame=make('Frame',{
            Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,-9,0,h),
            BackgroundColor3=rowColor,BorderSizePixel=0,ZIndex=5
        },parent)
        corner(frame,9)
        stroke(frame,border,0.35)
        return frame
    end
    do
    local iconAtlas=nil
    do
        local resolver=type(getcustomasset)=='function' and getcustomasset
            or (type(getsynasset)=='function' and getsynasset
            or (type(getasset)=='function' and getasset or nil))
        if type(resolver)=='function' and type(writefile)=='function' then
            local ok,result=pcall(function()
                local path='VolleyBomb_Icons_RGB_01.png'
                local exists=type(isfile)=='function' and isfile(path)
                if not exists then
                    local bytes=game:HttpGet('https://raw.githubusercontent.com/pocketaungrandaun/volleybomb/main/assets/icons_tintable.png')
                    if type(bytes)~='string' or bytes:sub(1,8)~='\137PNG\r\n\26\n' then
                        error('icone PNG invalido')
                    end
                    writefile(path,bytes)
                end
                return resolver(path)
            end)
            if ok and type(result)=='string' and result~='' then
                iconAtlas=result
            else
                warn('[VolleyBomb Hub] Nao foi possivel carregar os icones: '..tostring(result))
            end
        end
    end
    local iconSlots={SmartDive=0,CameraServe=1,Indicator=2,Touchs=3}
    local function feature(parent,key,title,y)
        local item=make('Frame',{
            BackgroundTransparency=1,Position=UDim2.fromOffset(0,y),
            Size=UDim2.new(1,0,0,51),ZIndex=6
        },parent)
        local label=txt(item,title,0,9,370,30,13,textColor,true)
        label.Size=UDim2.new(1,-69,0,30)
        label.TextXAlignment=Enum.TextXAlignment.Center
        if iconAtlas then
            local pictogram=make('ImageLabel',{
                Name='Icon_'..key,
                BackgroundTransparency=1,BorderSizePixel=0,
                Position=UDim2.fromOffset(18,10),
                Size=UDim2.fromOffset(33,33),
                Image=iconAtlas,ImageColor3=accent,
                ImageRectSize=Vector2.new(88,88),
                ImageRectOffset=Vector2.new((iconSlots[key] or 0)*88,0),
                ScaleType=Enum.ScaleType.Fit,ZIndex=8
            },item)
            accentBind(pictogram,'ImageColor3')
        end
        local sw=make('TextButton',{
            Name='Switch_'..key,Text='',AutoButtonColor=false,
            Size=UDim2.fromOffset(37,21),
            Position=UDim2.new(1,-52,0,14),
            BackgroundColor3=Color3.fromRGB(43,43,54),
            BorderSizePixel=0,ZIndex=10
        },item)
        corner(sw,11)
        local knob=make('Frame',{
            Position=UDim2.fromOffset(3,3),
            Size=UDim2.fromOffset(15,15),
            BackgroundColor3=Color3.fromRGB(184,180,195),
            BorderSizePixel=0,ZIndex=11
        },sw)
        corner(knob,9)
        local function refresh()
            local on=C[key]==true
            sw.BackgroundColor3=on and accent or Color3.fromRGB(43,43,54)
            knob.Position=UDim2.fromOffset(on and 19 or 3,3)
            knob.BackgroundColor3=on and Color3.new(1,1,1)
                or Color3.fromRGB(184,180,195)
        end
        toggles[#toggles+1]=refresh
        links[#links+1]=sw.Activated:Connect(function()
            if stopped then return end
            C[key]=not C[key]
            if key=='Indicator' then
                for _,markerItem in pairs(markers) do show(markerItem,false) end
            elseif key=='CameraServe' and not C.CameraServe then
                cancelServeCamera()
            elseif key=='Touchs' and touchDisplayUpdate then
                touchDisplayUpdate()
            elseif key=='SmartDive' then
                if not C.SmartDive then cancelSmart() else stopSteering() end
                updateEIntercept()
            end
            refresh()
            updateMarkers()
            saveSettings()
        end)
        refresh()
        if key=='SmartDive' then refreshSmart=refresh end
        return item
    end
    heading(principal,'Funcoes')
    local allFeatures=group(principal,41,204)
    feature(allFeatures,'SmartDive','Smart Dive',0)
    feature(allFeatures,'CameraServe','Quick Look',51)
    feature(allFeatures,'Indicator','Indicator',102)
    feature(allFeatures,'Touchs','Touchs',153)
    for _,y in ipairs({51,102,153}) do
        make('Frame',{
            Position=UDim2.fromOffset(15,y),Size=UDim2.new(1,-30,0,1),
            BackgroundColor3=border,BackgroundTransparency=0.46,
            BorderSizePixel=0,ZIndex=6
        },allFeatures)
    end
    end -- libera iconAtlas, iconSlots, feature, allFeatures
    do
    heading(visual,'Visual','Personalize a aparencia do menu.')
    local picker=group(visual,36,218)
    local wheel=make('Frame',{
        Name='ColorWheel',Active=true,
        Position=UDim2.fromOffset(13,12),
        Size=UDim2.fromOffset(198,198),
        BackgroundTransparency=1,ZIndex=6
    },picker)
    local circleRadius=96
    local center=Vector2.new(99,99)
    local wheelImage=make('ImageLabel',{
        Name='RGBWheelImage',BackgroundTransparency=1,
        BorderSizePixel=0,Active=false,Visible=false,
        Position=UDim2.fromOffset(0,0),
        Size=UDim2.fromOffset(198,198),
        ScaleType=Enum.ScaleType.Fit,
        Image='',ZIndex=7
    },wheel)
    local wheelUrl='https://raw.githubusercontent.com/pocketaungrandaun/volleybomb/main/assets/colorwheel.png'
    local wheelPath='VolleyBomb_RGB_Wheel_01.png'
    local assetResolver=type(getcustomasset)=='function' and getcustomasset
        or (type(getsynasset)=='function' and getsynasset
        or (type(getasset)=='function' and getasset or nil))
    local loaded=false
    if type(assetResolver)=='function' and type(writefile)=='function' then
        local ok,result=pcall(function()
            local cached=type(isfile)=='function' and isfile(wheelPath)
            if not cached then
                local bytes=game:HttpGet(wheelUrl)
                if type(bytes)~='string'
                    or bytes:sub(1,8)~='\137PNG\r\n\26\n' then
                    error('imagem RGB invalida')
                end
                writefile(wheelPath,bytes)
            end
            return assetResolver(wheelPath)
        end)
        if ok and type(result)=='string' and result~='' then
            wheelImage.Image=result
            wheelImage.Visible=true
            loaded=true
        else
            warn('[VolleyBomb] RGB: falha ao carregar PNG; usando fallback: '..tostring(result))
        end
    end
    if not loaded then
        for i=0,143 do
            local a=i*math.pi*2/144
            local h=(i/144+0.25)%1
            local ray=make('Frame',{
                Position=UDim2.fromOffset(center.X+math.cos(a)*circleRadius/2,
                    center.Y+math.sin(a)*circleRadius/2),
                AnchorPoint=Vector2.new(0.5,0.5),
                Size=UDim2.fromOffset(6,circleRadius+2),
                Rotation=math.deg(a)+90,
                BackgroundColor3=Color3.new(1,1,1),
                BorderSizePixel=0,ZIndex=7
            },wheel)
            make('UIGradient',{
                Rotation=90,
                Color=ColorSequence.new(
                    Color3.fromHSV(h,1,1),Color3.new(1,1,1))
            },ray)
        end
    end
    local cursor=make('Frame',{
        Name='ColorCursor',Size=UDim2.fromOffset(15,15),
        AnchorPoint=Vector2.new(0.5,0.5),
        BackgroundColor3=accent,BorderSizePixel=0,
        ZIndex=12
    },wheel)
    corner(cursor,8)
    stroke(cursor,Color3.new(1,1,1),0,2)
    txt(picker,'COR SELECIONADA',214,19,240,20,10,muted,true)
    local swatch=make('Frame',{
        BackgroundColor3=accent,Position=UDim2.fromOffset(214,47),
        Size=UDim2.fromOffset(215,45),
        BorderSizePixel=0,ZIndex=7
    },picker)
    corner(swatch,7)
    local hexLabel=txt(picker,'#A77BFF',224,56,190,24,17,Color3.new(1,1,1),true)
    local rgbLabel=txt(picker,'R 167  G 123  B 255',214,100,230,19,10,muted)
    txt(picker,'BRILHO',214,130,208,17,10,muted,true)
    local function updateColors()
        accent=Color3.fromHSV(settings.H,settings.S,settings.V)
        swatch.BackgroundColor3=accent
        local R=math.floor(accent.R*255+0.5)
        local G=math.floor(accent.G*255+0.5)
        local B=math.floor(accent.B*255+0.5)
        hexLabel.Text=string.format('#%02X%02X%02X',R,G,B)
        rgbLabel.Text=string.format('R %d   G %d   B %d',R,G,B)
        cursor.BackgroundColor3=accent
        local angle=((settings.H-0.25)%1)*math.pi*2
        cursor.Position=UDim2.fromOffset(
            center.X+math.cos(angle)*circleRadius*settings.S,
            center.Y+math.sin(angle)*circleRadius*settings.S)
        for _,entry in ipairs(accents) do
            if entry.Object.Parent then
                entry.Object[entry.Property]=accent
            end
        end
        for _,refresh in ipairs(toggles) do refresh() end
        -- Atualiza o destaque de todas as abas imediatamente,
        -- inclusive a barra lateral da aba selecionada.
        for _,navItem in pairs(navs) do
            navItem.BackgroundColor3=accent
            local selectionBar=navItem:FindFirstChild('SelectionBar')
            if selectionBar then selectionBar.BackgroundColor3=accent end
        end
    end
    local function fromWheel(pos)
        local location=wheel.AbsolutePosition
        local extent=wheel.AbsoluteSize
        local localPt=Vector2.new(pos.X-location.X,pos.Y-location.Y)
        local dx=(localPt.X-extent.X/2)
        local dy=(localPt.Y-extent.Y/2)
        settings.S=math.clamp(math.sqrt(dx*dx+dy*dy)/(math.min(extent.X,extent.Y)*0.5),0,1)
        settings.H=(math.atan2(dy,dx)/(math.pi*2)+0.25)%1
        updateColors()
    end
    settings.FromWheel=fromWheel
    links[#links+1]=wheel.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1
            or input.UserInputType==Enum.UserInputType.Touch then
            holdingWheel=input
            fromWheel(input.Position)
        end
    end)
    local function slider(parent,y,title,min,max,initial,onChange,format,barX,barW)
        local value=math.clamp(initial,min,max)
        txt(parent,title,1,y,270,20,11,textColor,true)
        local valueLabel=txt(parent,format(value),410,y,78,20,11,accent,true)
        accentBind(valueLabel,'TextColor3')
        local bar=make('Frame',{
            Active=true,Position=UDim2.fromOffset(barX or 7,y+27),
            Size=UDim2.fromOffset(barW or 435,9),
            BackgroundColor3=Color3.fromRGB(44,43,52),
            BorderSizePixel=0,ZIndex=6
        },parent)
        corner(bar,7)
        local fill=make('Frame',{
            BackgroundColor3=accent,BorderSizePixel=0,
            Size=UDim2.fromScale((value-min)/(max-min),1),
            ZIndex=7
        },bar)
        corner(fill,7)
        accentBind(fill,'BackgroundColor3')
        local knob=make('Frame',{
            AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.fromScale((value-min)/(max-min),0.5),
            Size=UDim2.fromOffset(15,15),
            BackgroundColor3=Color3.new(1,1,1),
            BorderSizePixel=0,ZIndex=8
        },bar)
        corner(knob,9)
        local function change(pos)
            local x=math.clamp((pos.X-bar.AbsolutePosition.X)
                /math.max(1,bar.AbsoluteSize.X),0,1)
            value=min+x*(max-min)
            fill.Size=UDim2.fromScale(x,1)
            knob.Position=UDim2.fromScale(x,0.5)
            valueLabel.Text=format(value)
            onChange(value)
        end
        links[#links+1]=bar.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1
                or input.UserInputType==Enum.UserInputType.Touch then
                activeSlider={Input=input,Change=change}
                change(input.Position)
            end
        end)
    end
    slider(picker,151,'',0.08,1,settings.V,function(value)
        settings.V=value
        updateColors()
    end,function(v) return tostring(math.floor(v*100+0.5))..'%' end,214,214)
    slider(visual,279,'Opacidade do painel',0.88,1,settings.Opacity,function(value)
        settings.Opacity=value
        panel.BackgroundTransparency=1-value
    end,function(v) return tostring(math.floor(v*100+0.5))..'%' end)
    slider(visual,331,'Tamanho do menu',0.75,1.15,settings.Scale,function(value)
        settings.Scale=value
        updateScale()
    end,function(v) return tostring(math.floor(v*100+0.5))..'%' end)
    updateColors()
    end -- libera picker/wheel/slider e demais widgets RGB
    heading(extra,'Extra')
    local extraGroup=group(extra,42,231)
    txt(extraGroup,'Contador do Indicator',14,10,280,22,12,textColor,true)
    local counterButton=button(extraGroup,'OFF',374,8,84,27)
    local function refreshCounter()
        counterButton.Text=C.IndicatorCounter and 'ON' or 'OFF'
        counterButton.TextColor3=C.IndicatorCounter and accent or muted
    end
    links[#links+1]=counterButton.Activated:Connect(function()
        C.IndicatorCounter=not C.IndicatorCounter
        for _,m in pairs(markers) do
            updateIndicatorVisibility(m)
            if not C.IndicatorCounter then
                m.CounterGui.Enabled=false
                m.CounterText.Visible=false
            end
        end
        refreshCounter()
        saveSettings()
    end)
    refreshCounter()
    local function keyRow(y,label,value)
        txt(extraGroup,label,14,y+7,270,20,12,textColor,true)
        return button(extraGroup,value,374,y+4,84,27)
    end
    local menuKey=keyRow(53,'Menu',uiPrefs.MenuKey or 'F8')
    local lookKey=keyRow(109,'Quick Look','Nenhum')
    txt(extraGroup,'Optimizer',14,166,280,22,12,textColor,true)
    local optimizerButton=button(extraGroup,'OFF',374,168,84,27)
    local function refreshOptimizer()
        optimizerButton.Text=not C.Optimizer and 'OFF'
            or (optimizer.Active and 'ON'
            or (optimizer.DecorActive and 'DEC+AG' or 'PAUSA'))
        optimizerButton.TextColor3=C.Optimizer and accent or muted
    end
    optimizer.OnChange=refreshOptimizer
    links[#links+1]=optimizerButton.Activated:Connect(function()
        if stopped then return end
        C.Optimizer=not C.Optimizer
        optimizer.Sync(detectMode())
        refreshOptimizer()
        saveSettings()
    end)
    refreshOptimizer()
    pingLabel=txt(extraGroup,'PING -- ms  |  Smart Dive +-- ms',
        14,207,430,19,10,muted)
    local hint={Text=''}
    local function safeKey(name)
        if type(name)~='string' then return nil end
        local ok,key=pcall(function() return Enum.KeyCode[name] end)
        if ok and key and key~=Enum.KeyCode.Unknown then return key end
        return nil
    end
    local function keyAllowed(name)
        if name=='Escape' then return false end
        if name=='W' or name=='A' or name=='S' or name=='D'
            or name=='E' or name=='Q' or name=='Space'
            or name=='LeftShift' or name=='RightShift' then return false end
        return safeKey(name)~=nil
    end
    uiPrefs.MenuKey=keyAllowed(uiPrefs.MenuKey) and uiPrefs.MenuKey or 'F8'
    uiPrefs.LookKey=keyAllowed(uiPrefs.LookKey) and uiPrefs.LookKey or 'None'
    if uiPrefs.LookKey=='None' then uiPrefs.LookKey='None' end
    local function renderKeybinds()
        menuKey.Text=uiPrefs.MenuKey or 'F8'
        lookKey.Text=uiPrefs.LookKey=='None' and 'Nenhum' or uiPrefs.LookKey
    end
    local function toggleMenu()
        if stopped or U:GetFocusedTextBox() or waitingKey then return end
        opened=not opened
        if closingTween then pcall(function() closingTween:Cancel() end) end
        if opened then
            updateScale()
            panel.Visible=true
            closingTween=T:Create(panel,TweenInfo.new(0.16),
                {GroupTransparency=0})
            closingTween:Play()
        else
            closingTween=T:Create(panel,TweenInfo.new(0.13),
                {GroupTransparency=1})
            closingTween:Play()
            closingTween.Completed:Once(function()
                if not opened and not stopped then panel.Visible=false end
            end)
        end
    end
    cancelTweens=function()
        if closingTween then pcall(function() closingTween:Cancel() end) end
    end
    local lastMenuPress=-math.huge
    local function bindMenu()
        if menuBindOK then CAS:UnbindAction(menuAction) end
        local ok=pcall(function()
            CAS:BindActionAtPriority(menuAction,function(_,state)
                if waitingKey then return Enum.ContextActionResult.Sink end
                if state==Enum.UserInputState.Begin
                    and os.clock()-lastMenuPress>0.14 then
                    lastMenuPress=os.clock()
                    toggleMenu()
                end
                return Enum.ContextActionResult.Sink
            end,false,10000,safeKey(uiPrefs.MenuKey) or Enum.KeyCode.F8)
        end)
        menuBindOK=ok
    end
    bindMenu()
    links[#links+1]=menuKey.Activated:Connect(function()
        waitingKey='Menu'
        menuKey.Text='...'
        hint.Text='Pressione a nova tecla. ESC cancela.'
    end)
    links[#links+1]=lookKey.Activated:Connect(function()
        waitingKey='Look'
        lookKey.Text='...'
        hint.Text='Pressione a nova tecla. ESC cancela; Backspace remove.'
    end)
    links[#links+1]=U.InputBegan:Connect(function(input,processed)
        if stopped then return end
        local key=input.KeyCode
        if waitingKey then
            local requested=waitingKey
            if key==Enum.KeyCode.Escape then
                hint.Text='Alteracao cancelada.'
            elseif key==Enum.KeyCode.Backspace and requested=='Look' then
                uiPrefs.LookKey='None'
                hint.Text='Atalho do Quick Look removido.'
                saveSettings()
            elseif keyAllowed(key.Name) then
                if requested=='Menu' then
                    uiPrefs.MenuKey=key.Name
                    bindMenu()
                else
                    uiPrefs.LookKey=key.Name
                end
                hint.Text='Atalho atualizado.'
                saveSettings()
            else
                hint.Text='Use uma tecla livre (nao E, Q, WASD ou Space).'
            end
            waitingKey=nil
            renderKeybinds()
            return
        end
        if key==safeKey(uiPrefs.MenuKey) and not U:GetFocusedTextBox() then
            if os.clock()-lastMenuPress>0.14 then
                lastMenuPress=os.clock()
                toggleMenu()
            end
        elseif not processed and uiPrefs.LookKey~='None'
            and key==safeKey(uiPrefs.LookKey)
            and not U:GetFocusedTextBox() then
            C.CameraServe=not C.CameraServe
            if not C.CameraServe then cancelServeCamera() end
            for _,refresh in ipairs(toggles) do refresh() end
            saveSettings()
        end
    end)
    renderKeybinds()
    navigate('Principal')
    links[#links+1]=header.InputBegan:Connect(function(input)
        if input.UserInputType~=Enum.UserInputType.MouseButton1
            and input.UserInputType~=Enum.UserInputType.Touch then return end
        drag={Input=input,Origin=input.Position,Position=panel.Position}
    end)
    links[#links+1]=U.InputChanged:Connect(function(input)
        if holdingWheel and (input==holdingWheel
            or (holdingWheel.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseMovement)) then
            settings.FromWheel(input.Position)
        end
        if activeSlider and (input==activeSlider.Input
            or (activeSlider.Input.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseMovement)) then
            activeSlider.Change(input.Position)
        end
        if drag and opened and (input==drag.Input
            or (drag.Input.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseMovement)) then
            local delta=input.Position-drag.Origin
            local camera=W.CurrentCamera
            local vp=camera and camera.ViewportSize or Vector2.new(1280,720)
            local halfW=width*uiScale.Scale/2
            local halfH=height*uiScale.Scale/2
            local maxX=math.max(0,vp.X/2-halfW-6)
            local maxY=math.max(0,vp.Y/2-halfH-6)
            local dx=math.clamp(drag.Position.X.Offset+delta.X,-maxX,maxX)
            local dy=math.clamp(drag.Position.Y.Offset+delta.Y,-maxY,maxY)
            panel.Position=UDim2.new(0.5,dx,0.5,dy)
        end
    end)
    links[#links+1]=U.InputEnded:Connect(function(input)
        local function ended(held)
            return held and (input==held or
                (held.UserInputType==Enum.UserInputType.MouseButton1
                    and input.UserInputType==Enum.UserInputType.MouseButton1))
        end
        if ended(holdingWheel) then
            holdingWheel=false
            saveVisual()
        end
        if activeSlider and ended(activeSlider.Input) then
            activeSlider=nil
            saveVisual()
        end
        if drag and ended(drag.Input) then
            uiPrefs.PanelX=panel.Position.X.Offset
            uiPrefs.PanelY=panel.Position.Y.Offset
            drag=nil
            saveSettings()
        end
    end)
    optimizer.Sync(detectMode())
    saveSettings()
    end)()
end
local function stop(reason)
    if stopped then return end
    if reason~='replace' then
        local active=env.VolleyBombLanding
        if type(active)=='table' and active.Stop==stop
            and type(active.CancelTeleport)=='function' then
            pcall(active.CancelTeleport)
        end
    end
    saveSettings()
    stopped=true
    optimizer.Shutdown()
    clearDiveHold()
    pulseGeneration=pulseGeneration+1
    pulseEndsAt=0
    pulseWasActive=false
    if pulseDot.Parent then pulseDot.Visible=false end
    for _,indicator in pairs(markers) do show(indicator,false) end
    stopReloadSpin()
    cancelServeCamera()
    Run:UnbindFromRenderStep(cameraServeBind)
    Run:UnbindFromRenderStep(smartDirectionalRender)
    pending,aimTarget=nil,nil
    stopSteering()
    cancelTweens()
    if menuBindOK then CAS:UnbindAction(menuAction) end
    restoreCamera()
    Run:UnbindFromRenderStep(renderKey)
    if animationLink then animationLink:Disconnect() end
    if inputBound then CAS:UnbindAction(actionKey) end
    for _,link in ipairs(links) do link:Disconnect() end
    gui:Destroy()
    folder:Destroy()
    if type(env.VolleyBombLanding)=='table'
        and env.VolleyBombLanding.Stop==stop then
        env.VolleyBombLanding=nil
    end
end
links[#links+1]=exitButton.MouseButton1Click:Connect(function()
    stop('close')
end)
env.VolleyBombLanding={Stop=stop,Config=C,UI=uiPrefs,Version='9.90'}
print('[VolleyBomb v9.91] Menu carregado. Config: '..saveLocation)
]=]

local RUNNER = [==[return function(expectedUniverse, core, runner)
    if not game:IsLoaded() then game.Loaded:Wait() end
    local universe = game.GameId
    if type(universe) ~= 'number' or universe == 0 then
        warn('[VolleyBomb v9.91] Nao foi possivel reconhecer o universo do jogo.')
        return
    end
    if expectedUniverse and expectedUniverse ~= universe then
        warn('[VolleyBomb v9.91] Outro jogo detectado. Autoexecucao ignorada.')
        return
    end
    local replicated = game:GetService('ReplicatedStorage')
    local packages = replicated:FindFirstChild('Packages')
        or replicated:WaitForChild('Packages', 25)
    local net = packages and (packages:FindFirstChild('Net')
        or packages:WaitForChild('Net', 25))
    local ballState = net and (net:FindFirstChild('RE/BallState')
        or net:WaitForChild('RE/BallState', 25))
    if not ballState or not ballState:IsA('RemoteEvent') then
        warn('[VolleyBomb v9.91] Estrutura do VolleyBomb nao encontrada; nada sera carregado.')
        return
    end
    local environ = _G
    if type(getgenv)=='function' then
        local ok,e=pcall(getgenv)
        if ok and type(e)=='table' then environ=e end
    end
    local function getTeleportQueue()
        if type(queue_on_teleport)=='function' then return queue_on_teleport end
        if type(queueonteleport)=='function' then return queueonteleport end
        if type(queue_on_tp)=='function' then return queue_on_tp end
        if type(queueteleport)=='function' then return queueteleport end
        if type(syn)=='table' and type(syn.queue_on_teleport)=='function' then
            return syn.queue_on_teleport
        end
        return nil
    end
    local function getTeleportClear()
        if type(clearqueueonteleport)=='function' then return clearqueueonteleport end
        if type(clearteleportqueue)=='function' then return clearteleportqueue end
        if type(clear_teleport_queue)=='function' then return clear_teleport_queue end
        if type(clear_tp_queue)=='function' then return clear_tp_queue end
        if type(cleartpqueue)=='function' then return cleartpqueue end
        if type(syn)=='table' then
            if type(syn.clearqueueonteleport)=='function' then
                return syn.clearqueueonteleport
            end
            if type(syn.clear_teleport_queue)=='function' then
                return syn.clear_teleport_queue
            end
        end
        return nil
    end
    local function clearQueuedTeleports()
        local clear=getTeleportClear()
        if not clear then return false,'Executor nao oferece funcao para limpar fila.' end
        local ok,err=pcall(clear)
        if ok then
            environ.VolleyBombLandingTeleportQueued=nil
            return true
        end
        return false,tostring(err)
    end
    local compiled,err=loadstring(core)
    if not compiled then
        warn('[VolleyBomb v9.91] Erro ao ler codigo principal: '..tostring(err))
        return
    end
    local ok,runtimeErr=pcall(compiled)
    if not ok then
        warn('[VolleyBomb v9.91] Erro na execucao: '..tostring(runtimeErr))
        return
    end
    local current=environ.VolleyBombLanding
    if type(current)~='table' or current.Version~='9.90' then return end
    current.CancelTeleport=function()
        local success,message=clearQueuedTeleports()
        if success then
            print('[VolleyBomb v9.91] X: Auto-inicio desligado e fila de teleportes limpa.')
        else
            warn('[VolleyBomb v9.91] Nao foi possivel cancelar o auto-inicio: '..tostring(message))
        end
        return success
    end
    local cleared,why=clearQueuedTeleports()
    if not cleared then
        warn('[VolleyBomb v9.91] Nao deu para limpar copias antigas: '..tostring(why))
    end
    local queue=getTeleportQueue()
    if not queue then
        warn('[VolleyBomb v9.91] Executor nao tem queue_on_teleport. Auto-inicio indisponivel.')
        return
    end
    local queuedCode=string.format([=[
local expectedUniverse = %d
local core = %q
local runner = %q
local compiler, errorMessage = loadstring(runner)
if not compiler then
    warn('[VolleyBomb v9.91] Erro no auto-inicio: '..tostring(errorMessage))
else
    local success, launch = pcall(compiler)
    if success and type(launch)=='function' then
        launch(expectedUniverse, core, runner)
    else
        warn('[VolleyBomb v9.91] Auto-inicio indisponivel: '..tostring(launch))
    end
end
]=], universe, core, runner)
    local registered,queueErr=pcall(queue,queuedCode)
    if registered then
        environ.VolleyBombLandingTeleportQueued=
            tostring(universe)..'/'..tostring(game.JobId)..'/v9.91'
        print('[VolleyBomb v9.91] Auto-inicio preparado. X cancela o proximo servidor.')
    else
        warn('[VolleyBomb v9.91] Falha ao preparar proximo servidor: '..tostring(queueErr))
    end
end
]==]

local compiled,err=loadstring(RUNNER)
if not compiled then error('[VolleyBomb v9.91] Erro de inicializacao: '..tostring(err)) end
local start=compiled()
start(nil,CORE,RUNNER)