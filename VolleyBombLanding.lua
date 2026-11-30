




local CORE = [=[




local P=game:GetService('Players')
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
    Crimp=false,CrimpKey='Q',
    CameraServe=false,Indicator=true,IndicatorCounter=false,Touchs=true}
local env=_G
if type(getgenv)=='function' then
    local ok,e=pcall(getgenv)
    if ok and type(e)=='table' then env=e end
end

local saveFile='VolleyBombLanding_settings.json'
local savedKeys={'SmartDive',
    'DiveLead','Crimp','CrimpKey','CameraServe','Indicator','IndicatorCounter','Touchs'}
local uiPrefs={}
local saveLocation='sessao'
local hasV65Preferences=false

local function loadSettings(data)
    if type(data)~='table' then return end
    if data.Version=='6.5' or data.Version=='6.6' or data.Version=='6.7' or data.Version=='6.8' or data.Version=='6.9' or data.Version=='7.0' or data.Version=='7.1' or data.Version=='7.2' or data.Version=='7.3' or data.Version=='7.4' or data.Version=='7.5' or data.Version=='7.6' or data.Version=='7.7' or data.Version=='7.8' or data.Version=='7.9' or data.Version=='8.0' or data.Version=='8.1' or data.Version=='8.2' or data.Version=='8.3' or data.Version=='8.4' or data.Version=='8.5' or data.Version=='8.6' or data.Version=='8.8' or data.Version=='8.9' or data.Version=='9.0' or data.Version=='9.1' or data.Version=='9.2' or data.Version=='9.3' or data.Version=='9.4' or data.Version=='9.5' or data.Version=='9.6' or data.Version=='9.7' or data.Version=='9.8' or data.Version=='9.9' or data.Version=='9.10' or data.Version=='9.11' or data.Version=='9.12' or data.Version=='9.13' or data.Version=='9.14' or data.Version=='9.15' or data.Version=='9.16' or data.Version=='9.17' or data.Version=='9.18' or data.Version=='9.19' or data.Version=='9.20' or data.Version=='9.21' or data.Version=='9.22' or data.Version=='9.23' or data.Version=='9.24' or data.Version=='9.25' or data.Version=='9.26' or data.Version=='9.27' or data.Version=='9.28' or data.Version=='9.29' or data.Version=='9.30' or data.Version=='9.31' or data.Version=='9.32' or data.Version=='9.33' or data.Version=='9.34' or data.Version=='9.35' or data.Version=='9.36' or data.Version=='9.37' or data.Version=='9.38' or data.Version=='9.39' or data.Version=='9.40' or data.Version=='9.41' or data.Version=='9.42' or data.Version=='9.43' or data.Version=='9.44' or data.Version=='9.45' or data.Version=='9.46' or data.Version=='9.47' or data.Version=='9.48' or data.Version=='9.49' or data.Version=='9.50' or data.Version=='9.51' or data.Version=='9.52' or data.Version=='9.53' or data.Version=='9.54' then hasV65Preferences=true end
    for _,key in ipairs(savedKeys) do
        local value=data[key]
        if key=='DiveLead' then
            if type(value)=='number' and value==value then
                C[key]=math.clamp(value,C.MinLead,C.MaxLead)
            end
        elseif key=='CrimpKey' then
            
            if type(value)=='string' and value:match('^[A-Z]$')
                and not string.find('WASDE',value,1,true) then
                C.CrimpKey=value
            end
        elseif type(value)=='boolean' then
            C[key]=value
        end
    end
    if type(data.UI)=='table' then
        for _,key in ipairs({'IconX','IconY','PanelX','PanelY'}) do
            local v=data.UI[key]
            if type(v)=='number' and v==v and math.abs(v)<100000 then
                uiPrefs[key]=v
            end
        end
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

-- O AutoPlayer experimental usa Humanoid:Move num RenderStep mais tardio,
-- sobrescrevendo as direcoes do Smart Dive. Nao deixar os dois ativos.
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
    local data={Version='9.54',UI={}}
    for _,key in ipairs(savedKeys) do data[key]=C[key] end
    for _,key in ipairs({'IconX','IconY','PanelX','PanelY'}) do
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
-- Usa os mesmos modulos que o proprio cliente do jogo utiliza.
-- O modulo Ball tem At, VelocityAt, Bounce, Launch e Ground.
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
local renderKey='VolleyLanding85_Render'
local crimpActionKey='VolleyLanding85_Crimp'
local actionKey='VolleyLanding85_E'
local inputBound=false
local refreshSmart
local steerUntil=0
local steerActive=false
local liveTracks={Main={Samples={},Next=0},Practice={Samples={},Next=0}}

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
local function params()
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
    return p
end
local function radius(arena)
    local name=arena=='Main' and 'Bowling Ball' or 'Default'
    local b=W:FindFirstChild(name)
    if not b or not b:IsA('BasePart') then return 1.5 end
    return math.clamp(math.min(b.Size.X,b.Size.Y,b.Size.Z)*0.5,0.4,4)
end



local function predictionCast(origin,direction,p,castRadius)
    -- Usa a fisica normal do mapa, sem filtros de visibilidade locais.
    local ok,hit=pcall(function()
        if castRadius then
            return W:Spherecast(origin,castRadius,direction,p)
        end
        return W:Raycast(origin,direction,p)
    end)
    if not ok then return nil,false end
    return hit,true
end

-- Indicador inspirado no video: disco translucido com borda
-- e um segundo circulo que cresce conforme o impacto se aproxima.
-- Usa SurfaceGui em vez de dezenas de Parts animadas por frame.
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

    -- Contador opcional original do Indicator 2.0, acima do ponto de queda.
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
        Visible=false,Color=color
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
    -- O proprio jogo atribui InRound ao jogador nas partidas oficiais.
    -- Em Main, as zonas podem mudar entre rounds e a posicao sozinha
    -- pode ser classificada incorretamente como Lobby.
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

-- O visual pode ser desligado sem afetar as previsoes do Smart Dive.
local function updateIndicatorVisibility(m)
    local enabled=C.Indicator and m.Visible
    m.Surface.Enabled=enabled
    m.CounterGui.Enabled=enabled and C.IndicatorCounter==true
end
local function show(m,visible)
    if not visible then
        -- Toda nova previsao comeca sem progresso ou ponto visual antigo.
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
        return
    end
    m.Visible=true
    updateIndicatorVisibility(m)
end
local function setMarkerSide(m,isOwn)
    local color=isOwn and indicatorGreen or indicatorRed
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

    -- Em rebotes no mesmo lance, nao deixa o anel encolher
    -- por pequenas alteracoes no EndTime da previsao.
    local key=(raw and type(raw.HitAt)=='number' and raw.HitAt)
        or s.Time
    local newCycle=m.ProgressKey~=key
    -- O mesmo estado da bola pode mudar de destino apos um rebote.
    -- Nesse caso, nao reaproveitar um anel que ja chegou a 100%.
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
    -- A previsao e atualizada em uma frequencia menor que o render.
    -- O render faz a transicao sem precisar recalcular a trajetoria.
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
    local mode=detectMode()
    for arena,m in pairs(markers) do
        local track=liveTracks[arena]
        local state=states[arena]
        local magnetUnsafe=state and state.Raw and state.Raw.Magnet~=nil
        -- Magnet prende a bola fora da fisica normal. Nenhum alvo
        -- estimado pode acompanhar o efeito ou permanecer em grace.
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
            -- Suaviza SOMENTE a exibicao de previsoes ao vivo.
            -- O calculo da queda e a disponibilidade do indicador nao mudam.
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
            local mine=root and indicatorOwnSide
                and indicatorOwnSide(s,root) or false
            setMarkerSide(m,mine==true)
            updateMarkerProgress(m,s)
            if C.IndicatorCounter then
                local timeLeft=math.max(0,s.EndTime-W:GetServerTimeNow())
                m.CounterText.Text=string.format('%.1fs',timeLeft)
            end
            show(m,true)
        else
            -- Nao pisca por um unico frame sem estimativa.
            local grace=C.Indicator and not magnetUnsafe
                and m.Visible and m.LastVisibleAt
                and os.clock()-m.LastVisibleAt<0.10 and arena==mode
            if not grace then
                show(m,false)
            elseif C.IndicatorCounter then
                -- Continua decrementando durante a curta tolerancia visual.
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
-- O efeito Tornado ja replica o destino em raw.Target.
-- Ball.At(raw, raw.EndTime) termina exatamente nesse Target,
-- portanto nao precisa aguardar samples da bola visual.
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
    -- O dado de destino deve ser mostrado ate se o piso nao for
    -- detectavel por raycast (por exemplo, em areas nao colidiveis).
    ground=ground or target
    return ground,Vector3.yAxis,0.05,nil,raw.EndTime,false,'floor',0
end

-- Previsao a partir da fisica ORIGINAL (Ball.At + Ball.Bounce).
-- Nao reproduz rebotes com coeficientes estimados nem usa velocidade de Assembly.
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
local function ownSide(s,root)
    local impact=zoneAt(s.Zones,s.Point)
    -- Prioriza a zona exata; a margem cobre so quem esta na borda.
    local mine=zoneAt(s.Zones,root.Position)
        or zoneAt(s.Zones,root.Position,3.5)

    -- Na publica/rankeada, a zona do round anterior nao e prova
    -- de que a bola atual caira do nosso lado. Sem zona atual
    -- confirmada, nao interfere no dive original.
    if impact and mine then return impact==mine end
    if s.Arena=='Main' then return false end
    if not impact then return false end
    if next(owned[s.Arena])~=nil then
        for zone in pairs(owned[s.Arena]) do
            if zone==impact and zone.Parent then return true end
        end
    end
    if s.Arena~='Practice' then return false end
    local a=floorAt(root.Position)
    local b=floorAt(s.Point)
    return a~=nil and b~=nil and a.Instance==b.Instance
        and a.Normal.Y>0.9 and b.Normal.Y>0.9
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
-- O BallState replica o jogador que esta sacando no campo Server.
-- Na transicao do saque para a bola em voo, Server some enquanto
-- Hits ainda pode ser 0. A protecao persiste ate a primeira rebatida.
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
        -- O estado Magnet pode sumir um pouco antes de terminar a tech.
        serveTechnique.MagnetUntil=now+0.95
    end
end

local function protectNativeDive()
    local now=os.clock()
    local raw=states.Main and states.Main.Raw
    -- Quase todo frame pode retornar sem recalcular a arena, evitando
    -- overhead em PCs de FPS baixo.
    if now>=serveTechnique.MineUntil and now>=serveTechnique.MagnetUntil
        and not (raw and (raw.Server==me or raw.Magnet==me)) then
        return false
    end
    -- Nao bloqueia dives do Practice quando houver estado Main antigo.
    return detectMode()=='Main'
end

-- Quick Look: usa o sacador fornecido diretamente pelo servidor em BallState.
-- Zero heuristica de proximidade, zero lock-on ou acompanhamento de bola.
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
    -- InRound e usado pelo BallController original para definir a arena ativa.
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

-- O servidor envia o LIMITE da regra atual em RoundNotification/Sub:
-- "+20% Gravity | +15% Spike Angle | 3 touches".
-- O alerta "1/3 touches left" indica regra de 3, nao 1.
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

-- Quick Look tambem usa esse evento; o contador independe
-- completamente de CameraServe estar habilitado.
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
        -- Quando o saque comecou, nao vira a camera atrasado.
        -- O primeiro arremesso pode ainda ter Hits=0; Velocity/Hitter
        -- indicam que ja saiu da fase de preparo do sacador.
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
    -- Mantem pendente ate o cliente entrar em Main e a camera ficar livre.
    -- Nao espera um tempo fixo antes de virar a camera.
    cameraSnapPlayer=player
    cameraSnapUntil=os.clock()+3
end

-- Aplica um unico giro apos o controlador de camera nativo.
-- Nunca altera CameraType, CameraSubject nem segue o sacador.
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
    -- Magnet segurando a bola nao envia EndTime, apenas Time.
    -- Versoes anteriores ignoravam esse pacote, deixando a
    -- previsao da jogada ANTERIOR ativa ate o proximo arremesso.
    if type(raw.Time)~='number' then return end
    local hasFlightTime=type(raw.EndTime)=='number'
        and raw.EndTime~=math.huge
    if not hasFlightTime and raw.Magnet==nil then return end
    local oldState=states[arena]
    if oldState and raw.Time<oldState.Time then return end
    if oldState and oldState.Raw==raw and raw.Time==oldState.Time
        and raw.EndTime==oldState.RawEndTime
        and (raw.Magnet~=nil)==oldState.HadMagnet then return end
    local magnetTrack=liveTracks[arena]
    if magnetTrack then
        local hadMagnet=magnetTrack.MagnetActive==true
        local hasMagnet=raw.Magnet~=nil
        magnetTrack.MagnetActive=hasMagnet
        if hasMagnet or hadMagnet then
            -- Nao reutiliza as posicoes calculadas enquanto a bola
            -- estava presa ao jogador, nem os samples contaminados.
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
            -- Ao pegar ou soltar a bola, limpa AMOSTRAS antigas.
            -- Nao bloqueia o proximo BallState valido nem por 1 frame.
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
        -- Estado real de Magnet ativo, sem impacto previsivel.
        -- Oculta SOMENTE enquanto estiver segurando a bola.
        -- O proximo pacote (soltou/bateu) recalcula imediatamente.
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
        -- O fallback antigo so pode mostrar impacto DIRETO no piso.
        -- Nunca tenta imaginar a trajetoria apos bater na parede.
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
        -- Reaprende a zona da rodada, sem acumular Parts obsoletas.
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
    -- Indicacao ja nesta atualizacao; sem aguardar outro Heartbeat.
    detectMode(true)
    updateMarkers()
end

links[#links+1]=event.OnClientEvent:Connect(ingestBallState)

-- O controlador nativo mantem a ultima bola de cada arena mesmo que
-- o script seja ligado no meio do round ou receba um Remote atrasado.
-- So calcula novamente quando a referencia do estado mudar.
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

-- Recupera imediatamente o estado existente ao executar em partida.
syncControllerState('Main')
syncControllerState('Practice')

-- A mudanca de InRound pode chegar DEPOIS do BallState no publico.
-- Reavalia a arena na mesma notificacao em que o jogo troca o foco.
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
            local part=getTrackedBallPart(arena)
            local s=liveState(arena)
            if part and part:IsA('BasePart') and s and s.Raw then
                local samples=track.Samples
                -- Um novo round pode substituir o modelo, mesmo com
                -- o mesmo valor Time recebido anteriormente.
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

                -- O BallController interpola a bola visual; a diferenca
                -- entre modelo e simulacao nao invalida a previsao
                -- NATIVA do BallState, principalmente em Main.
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
        -- O Tornado pode cruzar zonas com piso nao-colidivel.
        -- Usa a altura real ja observada, sem fabricar altura de outra arena.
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
    if not s then return nil end
    local track=liveTracks[arena]
    local now=os.clock()
    -- Magnet nao possui um ponto de impacto estavel: nunca usar
    -- liveFloor nem o ultimo ponto salvo enquanto estiver ativo.
    if s.Raw and s.Raw.Magnet~=nil then
        return nil
    end
    -- O Target vem pronto no pacote, antes de qualquer amostra de voo.
    -- Nao substitui esse destino exato por extrapolacao da espiral.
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







local spikeHeld=false
local spikeJumped=false
local spikeJumpHum=nil
local spikeStateLink=nil
local crimpCaptureKey=false
local crimpKeyRefresh=nil
local spikeLockedDir=nil
local spikeLockedUntil=0
local spikeLastClick=-math.huge
local function clearSpikeLock()
    spikeLockedDir=nil
    spikeLockedUntil=0
end
local function directionFromCamera()
    local cam=W.CurrentCamera
    if not cam then return nil end
    local look=cam.CFrame.LookVector
    local flat=Vector3.new(look.X,0,look.Z)
    if flat.Magnitude<0.025 then return nil end
    return flat.Unit
end
local function isSpikeJump(hum)
    if not hum or hum.Health<=0 or not spikeJumped or spikeJumpHum~=hum then
        return false
    end
    return hum.FloorMaterial==Enum.Material.Air
end
local function attachSpikeJump(char)
    if spikeStateLink then spikeStateLink:Disconnect() spikeStateLink=nil end
    spikeJumped=false
    spikeJumpHum=nil
    clearSpikeLock()
    local hum=char:FindFirstChildOfClass('Humanoid') or char:WaitForChild('Humanoid',5)
    if stopped or not hum then return end
    spikeJumpHum=hum
    if hum:GetState()==Enum.HumanoidStateType.Jumping then spikeJumped=true end
    spikeStateLink=hum.StateChanged:Connect(function(_,newState)
        if newState==Enum.HumanoidStateType.Jumping then
            spikeJumped=true
        elseif newState==Enum.HumanoidStateType.Landed
            or newState==Enum.HumanoidStateType.Running
            or newState==Enum.HumanoidStateType.RunningNoPhysics
            or newState==Enum.HumanoidStateType.Dead
            or newState==Enum.HumanoidStateType.Seated then
            spikeJumped=false
        end
    end)
end
if me.Character then attachSpikeJump(me.Character) end
links[#links+1]=me.CharacterAdded:Connect(attachSpikeJump)

-- Crimp usa os controles nativos do Magnet e Swing do VolleyBomb.
-- A tecla configurada ARMA a cravada; nao e necessario mante-la pressionada.
local crimp={Stage='idle',Until=0,PullAt=0,SwingAt=0,Root=nil,Arena=nil,
    Dir=nil,Remote=nil,LastPress=-math.huge,Reason='',Binding=false,
    Blocked='nenhuma bola elegivel',JumpRequestedAt=0,LastJumpAt=0,
    JumpInputSent=false,LastOwnMagnet=0,NextSwingAt=0,SwingTries=0,
    FirstSwingAt=0}
do
    local folderNet=R:FindFirstChild('Packages')
    folderNet=folderNet and folderNet:FindFirstChild('Net')
    local direct=folderNet and (folderNet:FindFirstChild('RE/PullBall')
        or folderNet:FindFirstChild('PullBall'))
    if direct and direct:IsA('RemoteEvent') then crimp.Remote=direct end
    if not crimp.Remote then
        local ok,net=pcall(function() return require(R.Packages.Net) end)
        if ok and net and type(net.RemoteEvent)=='function' then
            local good,remote=pcall(function() return net:RemoteEvent('PullBall') end)
            if good and remote and type(remote.FireServer)=='function' then
                crimp.Remote=remote
            end
        end
    end
end
local function cancelCrimp(reason)
    if reason then crimp.Reason=reason end
    local was=crimp.Stage~='idle'
    crimp.Stage='idle'
    crimp.Until=0
    crimp.Root=nil
    crimp.Arena=nil
    crimp.Dir=nil
    crimp.JumpRequestedAt=0
    crimp.LastJumpAt=0
    crimp.JumpInputSent=false
    crimp.LastOwnMagnet=0
    crimp.NextSwingAt=0
    crimp.SwingTries=0
    crimp.FirstSwingAt=0
    if was then
        if crimp.Reason~='finalizado' and crimp.Reason~='cancelado'
            and crimp.Reason~='script fechado'
            and crimp.Reason~='desligado'
            and crimp.Reason~='respawn' then
            warn('[Crimp] '..crimp.Reason)
        end
        if not steerActive then restoreRotation() end
    end
end
-- Algumas partidas atualizam BallController e BallState em frames diferentes.
-- Priorizar a amostra que comprova o Magnet do proprio jogador.
crimp.IsMine=function(raw)
    local owner=raw and raw.Magnet
    return owner~=nil and (
        owner==me or owner==me.Character or owner==me.UserId
        or (type(owner)=='string' and owner==me.Name))
end
crimp.TryJump=function(hum)
    -- So um pedido de pulo, depois que o servidor confirma o Magnet.
    -- ChangeState e input Space repetido elevavam demais o personagem.
    if hum.FloorMaterial==Enum.Material.Air then return true end
    if crimp.JumpRequestedAt~=0 then return false end
    crimp.JumpRequestedAt=os.clock()
    hum.Jump=true
    return false
end
local function crimpBallState(arena)
    local entry=ballController and ballController._balls
        and ballController._balls[arena]
    local client=entry and entry.State
    local network=states[arena] and states[arena].Raw
    if crimp.IsMine(client) then return client end
    if crimp.IsMine(network) then return network end
    if type(client)=='table' and type(network)=='table'
        and type(client.Time)=='number' and type(network.Time)=='number'
        and network.Time>client.Time then
        return network
    end
    return client or network or (ballController and ballController._state)
end
local function crimpAim(root,arena)
    local look=root.CFrame.LookVector
    local flat=Vector3.new(look.X,0,look.Z)
    local fallback=flat.Magnitude>0.04 and flat.Unit or Vector3.new(0,0,-1)
    local list=zones[arena]
    local mine=type(list)=='table' and zoneAt(list,root.Position,3)
    if not mine then return fallback end
    local dir,distance=nil,0
    for _,z in ipairs(list) do
        if z~=mine and z.Parent and z:IsA('BasePart') then
            local heading,dist=horizontal(root.Position,z.Position)
            if heading and dist>distance then dir,distance=heading,dist end
        end
    end
    return dir or fallback
end
local function onSpikeClick()
    -- Nome antigo preservado internamente; agora acionado pela tecla de Crimp.
    if stopped or not C.Crimp or crimpCaptureKey
        or U:GetFocusedTextBox() then return end
    local now=os.clock()
    if now-crimp.LastPress<0.18 then return end
    crimp.LastPress=now
    if crimp.Stage~='idle' then cancelCrimp('cancelado') return end
    local root,hum=character()
    local arena=detectMode(true)
    if not root or not hum or steerActive
        or (arena~='Main' and arena~='Practice') then
        warn('[Crimp] Precisa estar numa arena e fora de um Dive.')
        return
    end
    if not crimp.Remote then
        local netFolder=R:FindFirstChild('Packages')
        netFolder=netFolder and netFolder:FindFirstChild('Net')
        local remote=netFolder and (netFolder:FindFirstChild('RE/PullBall')
            or netFolder:FindFirstChild('PullBall'))
        if remote and remote:IsA('RemoteEvent') then crimp.Remote=remote end
    end
    if not crimp.Remote then
        warn('[Crimp] PullBall indisponivel: nenhum RemoteEvent encontrado.')
        return
    end
    crimp.JumpRequestedAt=0
    crimp.LastJumpAt=0
    crimp.JumpInputSent=false
    crimp.LastOwnMagnet=0
    crimp.NextSwingAt=0
    crimp.SwingTries=0
    crimp.FirstSwingAt=0
    crimp.Stage='armed'
    crimp.Blocked='aguardando previsao valida'
    crimp.Until=now+4.5
    crimp.Root=root
    crimp.Arena=arena
    crimp.Dir=crimpAim(root,arena)
    crimp.Reason='aguardando ultimos instantes da queda'
end
local function updateCrimp()
    if crimp.Stage=='idle' then return end
    local now=os.clock()
    local root,hum=character()
    if stopped or not C.Crimp or not root or root~=crimp.Root
        or detectMode()~=crimp.Arena then
        cancelCrimp('jogador saiu da arena')
        return
    end
    if now>=crimp.Until then
        cancelCrimp('janela terminou: '..tostring(crimp.Blocked))
        return
    end
    local raw=crimpBallState(crimp.Arena)
    local owned=crimp.IsMine(raw)
    if owned then crimp.LastOwnMagnet=now end
    if crimp.Stage=='armed' then
        if owned then
            crimp.Stage='pulled'
            crimp.PullAt=now
            crimp.Until=math.min(crimp.Until,now+1.5)
            crimp.Blocked='Magnet detectado; iniciando pulo'
            crimp.TryJump(hum)
            return
        end
        if not raw or raw.Dead or raw.Magnet~=nil then
            crimp.Blocked='bola indisponivel ou sob Magnet'
            return
        end
        local s=correctedState and correctedState(crimp.Arena)
        if not s or s.Surface~='floor'
            or typeof(s.Point)~='Vector3' or type(s.EndTime)~='number' then
            crimp.Blocked='sem previsao valida de queda'
            return
        end
        local impactZone=type(s.Zones)=='table' and zoneAt(s.Zones,s.Point)
        local playerZone=type(s.Zones)=='table'
            and (zoneAt(s.Zones,root.Position) or zoneAt(s.Zones,root.Position,3.5))
        if impactZone and playerZone and impactZone~=playerZone then
            crimp.Blocked='bola na quadra adversaria'
            return
        end
        local _,dist=horizontal(root.Position,s.Point)
        if not dist or dist>22 then
            crimp.Blocked='fora do alcance da queda'
            return
        end
        local remaining=s.EndTime-W:GetServerTimeNow()
        if remaining>math.clamp(0.26+ping*1.3,0.30,0.55) then
            crimp.Blocked='aguardando bola descer'
            return
        end
        if remaining< -0.06 then
            crimp.Blocked='previsao ja expirou'
            return
        end
        local ok,err=pcall(function()
            crimp.Remote:FireServer(W:GetServerTimeNow())
        end)
        if not ok then
            cancelCrimp('PullBall falhou: '..tostring(err))
            return
        end
        crimp.Blocked='Magnet solicitado; aguardando confirmacao'
        crimp.Stage='pulling'
        crimp.PullAt=now
        return
    end
    if crimp.Stage=='pulling' then
        -- Nao pula quando o Magnet foi negado ou ainda nao confirmado.
        if owned then
            crimp.Stage='pulled'
            crimp.Until=math.min(crimp.Until,now+1.5)
            crimp.Blocked='Magnet confirmado; aguardando Spike'
            crimp.TryJump(hum)
        elseif now-crimp.PullAt>math.clamp(ping*3+0.30,0.50,1.15) then
            cancelCrimp('Magnet nao confirmado (cooldown, alcance ou servidor)')
        end
        return
    end
    if crimp.Stage~='pulled' and crimp.Stage~='swing' then return end

    -- Magnet pode deixar de ser replicado pouco antes do final da batida.
    -- Preserva uma curta janela para executar o golpe apos a confirmacao.
    if not owned and now-crimp.LastOwnMagnet>0.32 then
        cancelCrimp('Magnet terminou antes do Spike')
        return
    end
    if hum.FloorMaterial~=Enum.Material.Air then
        crimp.Blocked='aguardando pulo ser reconhecido'
        crimp.TryJump(hum)
        return
    end
    if not ballController or type(ballController.Swing)~='function' then
        cancelCrimp('BallController:Swing indisponivel')
        return
    end
    if ballController._spiked then
        cancelCrimp('finalizado')
        return
    end
    if raw and raw.HitBy==me and not owned then
        cancelCrimp('finalizado')
        return
    end
    if crimp.SwingTries>=3 then
        if now-(crimp.FirstSwingAt or now)>0.42 then
            cancelCrimp('Swing chamado sem confirmacao de Spike')
        end
        return
    end
    if now<crimp.NextSwingAt then return end

    -- InRange pode estar um frame atrasado durante o Magnet.
    -- O controlador nativo continua responsavel por aceitar ou negar Swing.
    local inRange=false
    if type(raw)=='table' and nativeBall
        and type(nativeBall.At)=='function' then
        local okPos,pos=pcall(nativeBall.At,raw,W:GetServerTimeNow())
        local head=me.Character and me.Character:FindFirstChild('Head')
        if okPos and typeof(pos)=='Vector3' and head then
            if type(nativeBall.InRange)=='function' then
                local okRange,valid=pcall(nativeBall.InRange,
                    'Spike',head.Position,pos,math.clamp(ping,0.06,0.25))
                inRange=okRange and valid==true
            end
            if not inRange then
                inRange=(head.Position-pos).Magnitude<=11
            end
        end
    end
    if not inRange then
        crimp.Blocked='bola ainda fora do alcance de Spike'
        return
    end

    crimp.Dir=crimpAim(root,crimp.Arena)
    keepRotation(hum)
    root.CFrame=CFrame.lookAt(root.Position,root.Position+crimp.Dir)
    -- Swing nativo recebe o estado da bola. A chamada antiga sem
    -- argumento causava "attempt to index nil with Server".
    local success,err=pcall(function() ballController:Swing(raw) end)
    if not success then
        -- Se a assinatura do controlador mudou, simular o clique de
        -- ataque padrao, em vez de travar a sequencia inteira.
        local ok,vim=pcall(function()
            return game:GetService('VirtualInputManager')
        end)
        if not ok or not vim then
            cancelCrimp('Swing falhou: '..tostring(err))
            return
        end
        local camera=W.CurrentCamera
        local viewport=camera and camera.ViewportSize or Vector2.new(800,600)
        local x,y=math.floor(viewport.X*0.5),math.floor(viewport.Y*0.5)
        success=pcall(function()
            vim:SendMouseButtonEvent(x,y,0,true,game,0)
        end)
        if not success then
            cancelCrimp('Clique de ataque indisponivel: '..tostring(err))
            return
        end
        task.delay(0.04,function()
            pcall(function()
                vim:SendMouseButtonEvent(x,y,0,false,game,0)
            end)
        end)
    end
    crimp.SwingTries=crimp.SwingTries+1
    if crimp.FirstSwingAt==0 then crimp.FirstSwingAt=now end
    crimp.SwingAt=now
    crimp.NextSwingAt=now+0.18
    crimp.Stage='swing'
    crimp.Blocked='Swing enviado '..tostring(crimp.SwingTries)..' vez(es)'
end
local function updateSpikeFacing(root,hum)
    if crimp.Stage~='swing' or crimp.Root~=root or not crimp.Dir
        or hum.FloorMaterial~=Enum.Material.Air then return false end
    keepRotation(hum)
    root.CFrame=CFrame.lookAt(root.Position,root.Position+crimp.Dir)
    return true
end

local function refreshCrimpBinding()
    if crimp.Binding then CAS:UnbindAction(crimpActionKey) end
    crimp.Binding=false
    if stopped or not C.Crimp then return end
    local ok=pcall(function()
        CAS:BindActionAtPriority(crimpActionKey,function(_,state)
            if state==Enum.UserInputState.Begin then onSpikeClick() end
            return Enum.ContextActionResult.Sink
        end,false,11000,Enum.KeyCode[C.CrimpKey])
    end)
    crimp.Binding=ok
end
links[#links+1]=U.InputBegan:Connect(function(input,processed)
    if stopped then return end
    if crimpCaptureKey and input.UserInputType==Enum.UserInputType.Keyboard then
        local key=input.KeyCode.Name
        if key=='Escape' then
            crimpCaptureKey=false
            if crimpKeyRefresh then crimpKeyRefresh() end
            return
        end
        if key:match('^[A-Z]$') and not string.find('WASDE',key,1,true) then
            C.CrimpKey=key
            crimpCaptureKey=false
            cancelCrimp('tecla configurada')
            saveSettings()
            refreshCrimpBinding()
            if crimpKeyRefresh then crimpKeyRefresh() end
        end
        return
    end
    if processed or crimp.Binding or not C.Crimp or U:GetFocusedTextBox() then return end
    if input.UserInputType==Enum.UserInputType.Keyboard
        and input.KeyCode.Name==C.CrimpKey then onSpikeClick() end
end)
links[#links+1]=me.CharacterAdded:Connect(function() cancelCrimp('respawn') end)
refreshCrimpBinding()
local smartTriggerAt=-math.huge
local smartInputDebounce=-math.huge
local smartMovementDir=nil
local smartMovementKeys=nil
local smartFacingForward=nil
local smartFacingRight=nil
local smartDirectionalRender='VolleyLanding85_DiveDirectional'
local smartNoShiftFacing=false
-- Estado agrupado para nao aumentar o numero de locais do CORE.
local smartVisual={
    Root=nil,Arena=nil,Start=nil,Look=nil,
    Until=0,Last=nil,StopLink=nil
}
local naturalDiveRng=Random.new()

-- O assistente escolhe UMA direcao apenas no inicio do E.
-- A fisica continua sendo do jogo, mas o corpo nao deve dar um snap
-- de rotacao no mesmo frame da ativacao sem Shift Lock.
local function stopSteering(keepFacing)
    steerActive=false
    steerUntil=0
    smartMovementDir=nil
    smartMovementKeys=nil
    smartFacingForward=nil
    smartFacingRight=nil
    if keepFacing and smartNoShiftFacing
        and smartVisual.Look and os.clock()<smartVisual.Until then
        -- A animacao pode comecar antes do periodo de controle da
        -- direcao terminar. Solta o movimento, nao a orientacao.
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

-- Correção visual exclusiva do dive sem Shift Lock:
-- admite uma virada gradual de no maximo 34 graus rumo a bola visivel.
-- Nunca usa a posicao FINAL de queda para girar o corpo.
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

    -- Mantem a posicao e a velocidade originais do dive;
    -- altera somente a orientacao horizontal do corpo.
    root.CFrame=CFrame.lookAt(root.Position,root.Position+smartVisual.Look)
    return true
end

local function safeDiveTarget(root)
    local arena=detectMode(true)
    if arena~='Main' and arena~='Practice' then
        return nil,'arena nao reconhecida'
    end
    syncControllerState(arena)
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
    -- Publico/rankeada anuncia quedas futuras de ate ~3.3 segundos.
    -- Permite calcular a direcao imediatamente ao pressionar E.
    local maxLead=arena=='Main' and 3.5 or 1.65
    if timeLeft < -0.045 or timeLeft>maxLead then
        return nil,string.format('tempo de impacto %.2fs',timeLeft)
    end
    local direction,dist=horizontal(root.Position,s.Point)
    if not direction or dist>43 then
        return nil,string.format('distancia %.1f studs',dist or 0)
    end

    -- So segue ponto validado do proprio lado. Se a zona anterior mudou,
    -- usa primeiramente a Part atual onde o personagem esta.
    if type(s.Zones)=='table' and #s.Zones>0 then
        if not ownSide(s,root) then
            return nil,'queda fora da zona atual'
        end
    elseif dist>25 then
        return nil,'sem zona e alvo distante'
    end
    return s,arena,direction,dist,timeLeft
end

-- Escolhe W, A, S, D ou diagonais a partir da direcao da camera.
-- Nunca gira o avatar na direcao da bola: o dive pode ser lateral ou para tras.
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

    -- Projeta o alvo nos eixos horizontais da camera.
    -- Nao usa mais setores de 22.5 graus, que classificavam
    -- uma bola na diagonal esquerda como somente W ou A.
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

    -- O Humanoid aceita uma direcao analogica em coordenadas do mundo:
    -- utiliza a direcao EXATA do indicador e nao o vetor discretizado
    -- de 45 graus. Assim WA/WD/SA/SD sao escolhidos sem desviar do alvo.
    return direction,keys
end

-- Natural Dive: perto das paredes, prioriza um mergulho CONTRA a parede.
-- Longe delas, mantem uma pequena variacao lateral por acionamento do E.
-- A assistencia so escolhe a direcao inicial: a fisica do dive e nativa.
local function wallDiveVector(landing)
    if typeof(landing.Point)~='Vector3' then return nil end
    local point=landing.Point
    local origin=point+Vector3.new(0,2.7,0)
    local search=5.5
    local p=params()
    local bestNormal,bestDistance=nil,math.huge

    -- Inspeciona superficies verticais proximas ao PONTO DE QUEDA,
    -- nao obstaculos que estejam entre o jogador e a bola.
    for i=0,11 do
        local angle=(math.pi*2*i)/12
        local direction=Vector3.new(math.cos(angle),0,math.sin(angle))
        local hit=W:Raycast(origin,direction*search,p)
        if hit and hit.Instance and hit.Instance:IsA('BasePart')
            and math.abs(hit.Normal.Y)<0.28
            and hit.Instance.Size.Y>=4.5 then
            local name=string.lower(hit.Instance.Name)
            -- Nao confunde a rede, divisorias ou objetos do lobby com paredes.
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

-- As Zones nao sao necessariamente paredes (podem incluir a linha central).
-- So servem como protecao para impedir variacao aleatoria junto as bordas.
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

-- Intercept Dive: simula varios encontros com a bola antes da queda.
-- Direcoes validas apontam para posicoes REAIS da trajetoria prevista
-- no instante futuro, nao para offsets aleatorios do destino final.
local function trajectoryDiveDirection(root,landing,dist,timeLeft,originalDir)
    if not nativeBall or type(nativeBall.At)~='function'
        or not landing.Raw or landing.Live
        or not landing.Reliable or timeLeft<=0.17
        or timeLeft>1.3 or dist<=3.5 or dist>=38 then
        return nil
    end

    local state=landing.Raw
    -- Resolve rebotes previstos usando o mesmo Ball.Bounce do jogo.
    for _=1,7 do
        if type(state)~='table' or type(state.Time)~='number'
            or type(state.EndTime)~='number'
            or state.EndTime<=state.Time then return nil end
        if state.Reflect~=true then break end
        if type(nativeBall.Bounce)~='function' then return nil end
        local ok,nextState=pcall(nativeBall.Bounce,state)
        if not ok or type(nextState)~='table'
            or type(nextState.EndTime)~='number'
            or nextState.EndTime<=state.EndTime+0.01 then return nil end
        state=nextState
    end
    if state.Reflect==true or math.abs(state.EndTime-landing.EndTime)>0.12
        or typeof(landing.Point)~='Vector3' then return nil end

    local now=W:GetServerTimeNow()
    local landingPos=landing.Point
    local zone=nil
    if type(landing.Zones)=='table' and #landing.Zones>0 then
        zone=zoneAt(landing.Zones,landingPos,0.5)
    end
    local momentum=root.AssemblyLinearVelocity
    local horizontalMomentum=Vector3.new(momentum.X,0,momentum.Z)
    local offsets={0,1.15,-1.15}
    local beforeImpact={0.07,0.11,0.16,0.23,0.31,0.43,0.54}
    local candidates={}

    for _,back in ipairs(beforeImpact) do
        local moment=state.EndTime-back
        if moment>=math.max(now+0.045,state.Time+0.015) then
            local ok,ballPos=pcall(nativeBall.At,state,moment)
            if ok and typeof(ballPos)=='Vector3' then
                local altitude=ballPos.Y-landingPos.Y
                local incoming=Vector3.new(ballPos.X-landingPos.X,0,
                    ballPos.Z-landingPos.Z)
                local fromLanding=incoming.Magnitude

                -- Somente a parte baixa e descendente do voo.
                local descending=true
                if type(nativeBall.VelocityAt)=='function' then
                    local okV,vel=pcall(nativeBall.VelocityAt,state,moment)
                    if okV and typeof(vel)=='Vector3' then
                        descending=vel.Y<=1.5
                    end
                end

                if descending and altitude>=0.75 and altitude<=12
                    and fromLanding>=2 and fromLanding<=17 then
                    local forward=(-incoming).Unit
                    local lateral=Vector3.new(-forward.Z,0,forward.X)
                    for _,sideAmount in ipairs(offsets) do
                        local candidate=Vector3.new(ballPos.X,landingPos.Y,ballPos.Z)
                            +lateral*sideAmount
                        local diff=candidate-landingPos
                        local separation=Vector3.new(diff.X,0,diff.Z).Magnitude
                        local direction,distance=horizontal(root.Position,candidate)

                        if direction and distance>2 and distance<42
                            and separation>=2.4 and separation<=15
                            and (not zone or zoneAt(landing.Zones,candidate,0.5)==zone) then
                            -- Evita uma rota impossivel ate a interceptacao.
                            local eta=moment-now
                            local plausibleReach=11+eta*105
                            local angleDot=math.clamp(direction:Dot(originalDir),-1,1)
                            if distance<=plausibleReach and angleDot>=0.70
                                and angleDot<=0.987 then
                                local angleBenefit=math.clamp((1-angleDot)*4.2,0,1)
                                local heightFit=1-math.clamp(math.abs(altitude-4.2)/10,0,1)
                                local motionFit=0
                                if horizontalMomentum.Magnitude>2 then
                                    motionFit=direction:Dot(horizontalMomentum.Unit)
                                end
                                local score=angleBenefit*1.8+heightFit*0.65
                                    +math.clamp(separation/12,0,1)*0.3
                                    +motionFit*0.22
                                    +naturalDiveRng:NextNumber(0,0.48)
                                candidates[#candidates+1]={
                                    Dir=direction,Point=candidate,Score=score,
                                    Offset=separation,ETA=eta
                                }
                            end
                        end
                    end
                end
            end
        end
    end

    if #candidates==0 then return nil end
    table.sort(candidates,function(a,b) return a.Score>b.Score end)
    -- Varia entre bons caminhos viaveis, nao seleciona sempre o otimo.
    local pool=math.min(4,#candidates)
    local pick=candidates[naturalDiveRng:NextInteger(1,pool)]
    return pick.Dir,pick.Offset
end

local function naturalDiveDirection(root,landing,dist,timeLeft,originalDir)
    if not root or not landing or not originalDir
        or type(dist)~='number' or type(timeLeft)~='number' then
        return originalDir,0
    end

    -- Regra de prioridade: nunca desvia a jogada PARA LONGE da parede.
    -- Se a bola cair encostada nela, inclina o alvo ~0.7 a 1 stud
    -- em direcao a superficie, preservando contato com a bola.
    local wallDir,wallDistance=wallDiveVector(landing)
    if wallDir then
        local bias=math.clamp((5.5-wallDistance)/4.5,0.25,1)
        local offset=0.65+0.35*bias
        local wallTarget=landing.Point+wallDir*offset
        local direction=horizontal(root.Position,wallTarget)
        if direction then return direction,offset end
        return originalDir,0
    end

    -- Se nao conseguir ler a parede, evita o desvio imprevisivel
    -- proximo da borda. Preferir o ponto original a afastar-se dela.
    if landingNearZoneEdge(landing) then return originalDir,0 end

    -- Primeira escolha: interceptar a bola ainda em movimento, numa
    -- das trajetorias viaveis. So usa o destino final quando necessario.
    if timeLeft>0.17 and naturalDiveRng:NextNumber()<0.86 then
        local interceptDir,interceptOffset=
            trajectoryDiveDirection(root,landing,dist,timeLeft,originalDir)
        if interceptDir then return interceptDir,interceptOffset end
    end

    -- Reactive Dive v2: mira num ponto proximo ao caminho de CHEGADA
    -- da bola, nao somente no pixel final da marcacao.
    -- A unica decisao acontece quando o jogador aperta E.
    local function incomingPath()
        local fall=landing.Point
        local raw=landing.Raw

        -- Para uma queda direta, o Ball.At original permite recuperar
        -- onde a bola estava instantes antes do impacto. Funciona ate
        -- quando ela ja esta muito perto do chao.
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

        -- Se houver rebote ou o modulo nativo nao descrever o voo
        -- atual, usa a propria bola visual.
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

        -- Ultimas posicoes observadas podem mostrar melhor de onde a
        -- bola vinha, mesmo se ela ja estiver quase tocando o piso.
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

    -- Jogada normal: o ponto de recepcao pode ficar um pouco antes
    -- do destino final. O limite aumenta so com folga de distancia
    -- e tempo; na defesa apertada prevalece o ponto exato.
    if dist>3.2 and dist<37 and timeLeft>0.065 then
        local inbound=incomingPath()
        if inbound and naturalDiveRng:NextNumber()<=0.20 then
            -- Em parte das jogadas, mantem o direcionamento preciso.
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

                -- Favor leve ao movimento que o jogador ja iniciou.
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

    -- Movimento natural de menor intensidade quando nao ha
    -- uma bola em voo utilizavel para orientar a reacao.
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

-- A direcao de deslocamento NAO determina a direcao para onde o avatar olha.
-- Conserva a orientacao original durante o E, mesmo que o jogo reoriente
-- o HumanoidRootPart para a trajetoria do mergulho.


local function beginSmartDive(origin)
    -- Somente E pode criar uma janela de correcao. Animacoes e WASD nao iniciam.
    if origin~='E' then return end
    if stopped or not C.SmartDive or crimpCaptureKey
        or U:GetFocusedTextBox() then return end
    local now=os.clock()
    lastPhysicalPress=now
    if protectNativeDive() then
        -- E continua no jogo (ContextActionResult.Pass), mas nenhum
        -- Humanoid:Move, CFrame ou ajuste de velocidade e aplicado.
        if steerActive then stopSteering() end
        lastDecision='E original: saque proprio / Magnet'
        return
    end
    if now-smartInputDebounce<0.12 then return end
    smartInputDebounce=now
    if steerActive then stopSteering() end

    local root,hum=character()
    if not root or not hum or hum.Health<=0 or root.Anchored then return end
    local target,arena,originalDir,dist,timeLeft=safeDiveTarget(root)
    if not target then
        lastDecision='E sem assistencia: '..tostring(arena)
        warn('[VolleyBomb Smart Dive] '..lastDecision)
        return
    end

    -- Uma unica decisao de direcao, no instante do E.
    -- O jogo cuida do impulso, da velocidade e do caminho inteiro.
    smartFacingForward,smartFacingRight=smartCameraAxes(root)
    local toBall=naturalDiveDirection(root,target,dist,timeLeft,originalDir)
    smartMovementDir,smartMovementKeys=smartSelectWASD(toBall)

    -- Sem Shift Lock, o Humanoid costuma virar o avatar imediatamente
    -- para o MoveDirection escolhido pelo assistente. Isso deixa a
    -- defesa com aparencia de snap artificial.
    -- Conserva o angulo que o jogador ja estava olhando APENAS durante
    -- a janela inicial do E; libera no inicio da animacao nativa.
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
        ..' ('..arena..'); fisica original'
        ..(smartNoShiftFacing and '; rotacao livre preservada' or '')
    clearSpikeLock()
end

-- O PlayerModule pode atualizar o movimento depois do input E.
-- Aplique a direcao escolhida apenas no comeco e solte o controle
-- assim que a animacao nativa comecar ou apos 0,13 segundo.
-- NUNCA muda CFrame, velocidade, BodyVelocity ou LinearVelocity.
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

-- O dive continua 100% nativo. Capturar E nao bloqueia o jogo.
local function onSmartDive(_,inputState)
    if stopped or not C.SmartDive then return Enum.ContextActionResult.Pass end
    if inputState==Enum.UserInputState.Begin then
        beginSmartDive('E')
    end
    return Enum.ContextActionResult.Pass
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
        stopSteering()
    end
end
links[#links+1]=U.InputBegan:Connect(function(input)
    if stopped or not C.SmartDive or inputBound
        or input.KeyCode~=Enum.KeyCode.E then return end
    beginSmartDive('E')
end)

-- A animacao do jogo confirma o dive mesmo quando o impulso muda com ping.
-- Nao inicia uma jogada automaticamente.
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
            -- O impulso e 100% nativo ao iniciar a animacao.
            -- Sem Shift Lock, ainda segura a rotacao visual ate o
            -- fim da animacao para evitar o snap de AutoRotate.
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
    stopSteering()
    attachAnimator()
end)

local function cancelSmart()
    stopSteering()
    pending=nil
    aimTarget=nil
    aimUntil=0
end

-- Le ping uma vez por segundo; a funcao havia sido removida e
-- seu uso no Heartbeat abortava o Crimp e o Indicator a cada frame.
local function samplePing()
    local now=os.clock()
    if now-lastPing<1 then return end
    lastPing=now
    local ok,value=pcall(function() return me:GetNetworkPing() end)
    if ok and type(value)=='number' and value==value
        and value>=0 and value<2 then
        ping=value
    end
end

local lastControllerPoll=0
links[#links+1]=Run.Heartbeat:Connect(function()
    if stopped then return end
    samplePing()
    -- Snapshot leve: evita perder o primeiro aviso de um round publico.
    local now=os.clock()
    if now-(lastControllerPoll or 0)>=0.11 then
        lastControllerPoll=now
        syncControllerState('Main')
        syncControllerState('Practice')
    end
    if loadPulseUpdate then loadPulseUpdate() end
    updateBallMotion()
    if now>=(liveTracks.Main.NextMarkerUpdate or 0) then
        liveTracks.Main.NextMarkerUpdate=now+0.035
        updateMarkers()
    end
    updateCrimp()
    updateEIntercept()
    if touchDisplayUpdate and os.clock()>=touchDisplayNext then
        touchDisplayNext=os.clock()+0.16
        touchDisplayUpdate()
    end
end)

Run:BindToRenderStep(renderKey,Enum.RenderPriority.Camera.Value+10,function()
    if stopped then return end
    -- Animacao leve e independente do calculo pesado do Indicator.
    local drawAt=os.clock()
    for _,m in pairs(markers) do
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
        -- Com Shift Lock, preserva o comportamento antigo.
        return
    end

    if updateSpikeFacing(root,hum) then return end

    
    -- Lock-on removido: nao gira personagem/camera em direcao a bola.
    if os.clock()>aimUntil then
        restoreRotation()
    end
end)









-- Menu inteiro em uma funcao isolada. Os registradores locais da
-- interface nao consomem o limite de 200 do CORE principal.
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

-- Touchs: limite de toques anunciado pelo servidor para a regra vigente.
-- Nao confundir com BallState.Hits, que contabiliza toques ja feitos.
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

-- Sinal discreto de inicio/transicao: pisca sobre o local do Touchs.
-- 5px brancos, sem texto, independente da configuracao do contador.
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
    -- Failsafe: mesmo se um frame falhar, o ponto nao fica preso.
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

-- Antes da troca de servidor, sinaliza a transicao no cliente atual.
-- No servidor novo, o CORE carregado novamente inicia outro pulso.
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
    -- Enquanto o ponto pisca, ele substitui visualmente os numeros.
    if os.clock()<pulseEndsAt then
        touchNumber.Visible=false
        return
    end
    local assigned=me:GetAttribute('InRound')
    local isMain=assigned=='Main' or
        (assigned==nil and detectMode()=='Main')
    -- Intervalos curtos entre rounds nao apagam a regra da publica.
    -- Saiu da partida por 15s: esquece o limite antigo.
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

-- Painel unico, sem escurecer o jogo. F8 mostra/oculta.
local theme={
    panel=Color3.fromRGB(77,75,74),
    card=Color3.fromRGB(108,105,103),
    text=Color3.fromRGB(250,249,247),
    secondary=Color3.fromRGB(226,221,216),
    muted=Color3.fromRGB(192,190,190),
    border=Color3.fromRGB(212,205,200),
    blue=Color3.fromRGB(43,184,246),
    inactive=Color3.fromRGB(123,119,117)
}
local width,height=600,255
local panel=make('CanvasGroup',{
    Name='GlassMenu',Size=UDim2.fromOffset(width,height),
    AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.fromScale(0.5,0.5),
    BackgroundColor3=theme.panel,BackgroundTransparency=0.61,
    BorderSizePixel=0,GroupTransparency=0,
    Visible=false,Active=true,ClipsDescendants=true
},gui)
make('UICorner',{CornerRadius=UDim.new(0,17)},panel)
make('UIStroke',{
    Color=theme.border,Transparency=0.56,Thickness=1
},panel)
local scale=make('UIScale',{Scale=1},panel)
local baseScale=1
local function updateScale()
    local camera=W.CurrentCamera
    if not camera then return end
    local vp=camera.ViewportSize
    baseScale=math.clamp(
        math.min((vp.X-24)/width,(vp.Y-24)/height),0.45,1)
    scale.Scale=baseScale
end
updateScale()

-- Faixa invisivel de arrastar; sem titulo, abas ou icones.
local dragHeader=make('Frame',{
    Name='DragArea',BackgroundTransparency=1,Active=true,
    Position=UDim2.fromOffset(14,1),
    Size=UDim2.fromOffset(width-28,22)
},panel)
-- Pequeno X para encerrar o script por completo.
local exitButton=make('TextButton',{
    Name='CloseScript',
    Text='×',Font=Enum.Font.GothamMedium,TextSize=17,
    TextColor3=Color3.fromRGB(235,229,226),
    BackgroundTransparency=1,AutoButtonColor=true,
    BorderSizePixel=0,
    Position=UDim2.fromOffset(width-27,3),
    Size=UDim2.fromOffset(22,21),
    ZIndex=20
},panel)
-- Isola variaveis de UI para nao atingir 200 registradores locais no CORE.
local stopReloadSpin
do
-- Reload: uma bolinha vazada, menor que o X e sem animacao giratoria.
local reloadButton=make('TextButton',{
    Name='ReloadScript',Text='',
    BackgroundTransparency=1,AutoButtonColor=true,
    BorderSizePixel=0,
    Position=UDim2.fromOffset(width-44,3),
    Size=UDim2.fromOffset(17,21),
    ZIndex=20
},panel)
local reloadGlyph=make('Frame',{
    Name='ReloadDot',BackgroundTransparency=1,BorderSizePixel=0,
    AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.new(1,-2,0.5,-1),
    Size=UDim2.fromOffset(5,5),ZIndex=21
},reloadButton)
make('UICorner',{CornerRadius=UDim.new(1,0)},reloadGlyph)
local reloadStroke=make('UIStroke',{
    Color=Color3.fromRGB(235,229,226),
    Thickness=1.0,Transparency=0.05,
    ApplyStrokeMode=Enum.ApplyStrokeMode.Border
},reloadGlyph)
local reloading=false
local function startReloadSpin()
    reloadStroke.Color=theme.blue
end
stopReloadSpin=function()
    if reloadStroke.Parent then
        reloadStroke.Color=Color3.fromRGB(235,229,226)
    end
end
links[#links+1]=reloadButton.MouseButton1Click:Connect(function()
    if stopped or reloading then return end
    reloading=true
    startReloadSpin()
    task.spawn(function()
        -- GUID evita receber uma versao antiga do cache HTTP.
        local url='https://raw.githubusercontent.com/pocketaungrandaun/volleybomb/main/VolleyBombLanding.lua?reload='
            ..Http:GenerateGUID(false)
        local ok,source=pcall(function() return game:HttpGet(url) end)
        if not ok or type(source)~='string' or #source<12000
            or not source:find('local CORE =',1,true)
            or not source:find('local RUNNER =',1,true) then
            warn('[VolleyBomb] Reload: download invalido ou indisponivel: '..tostring(source))
            if not stopped then stopReloadSpin() end
            reloading=false
            return
        end
        local compiled,compileErr=loadstring(source)
        if type(compiled)~='function' then
            warn('[VolleyBomb] Reload: codigo invalido: '..tostring(compileErr))
            if not stopped then stopReloadSpin() end
            reloading=false
            return
        end
        -- O proprio CORE novo chama Stop('replace') no anterior e herda as configs.
        local success,runErr=pcall(compiled)
        if not success then
            warn('[VolleyBomb] Reload: falha ao iniciar: '..tostring(runErr))
            if not stopped then stopReloadSpin() end
        elseif not stopped then
            warn('[VolleyBomb] Reload: a nova versao nao substituiu o script atual.')
            stopReloadSpin()
        end
        reloading=false
    end)
end)
end -- libera os locais temporarios do botao Reload.

local function label(parent,title,x,y,w,h,fontSize,muted)
    return make('TextLabel',{
        Text=title,Font=Enum.Font.GothamMedium,
        TextSize=fontSize or 13,
        TextColor3=muted and theme.secondary or theme.text,
        TextStrokeColor3=Color3.fromRGB(23,23,25),
        TextStrokeTransparency=0.86,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        TextYAlignment=Enum.TextYAlignment.Center,
        Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h)
    },parent)
end
local function card(x,y,w,h)
    local button=make('TextButton',{
        Text='',AutoButtonColor=false,
        BackgroundColor3=theme.card,BackgroundTransparency=0.63,
        BorderSizePixel=0,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h)
    },panel)
    make('UICorner',{CornerRadius=UDim.new(0,12)},button)
    make('UIStroke',{
        Color=theme.border,Thickness=1,Transparency=0.79
    },button)
    return button
end
local function switch(parent,x,y,key)
    local button=make('TextButton',{
        Name='Switch_'..key,Text='',AutoButtonColor=false,
        Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(46,25),
        BackgroundColor3=theme.inactive,BorderSizePixel=0,ZIndex=5
    },parent)
    make('UICorner',{CornerRadius=UDim.new(1,0)},button)
    local knob=make('Frame',{
        Size=UDim2.fromOffset(19,19),Position=UDim2.fromOffset(3,3),
        BackgroundColor3=Color3.fromRGB(253,253,252),
        BorderSizePixel=0,ZIndex=6
    },button)
    make('UICorner',{CornerRadius=UDim.new(1,0)},knob)
    local function refresh(animated)
        local active=C[key]==true
        local color=active and theme.blue or theme.inactive
        local pos=UDim2.fromOffset(active and 24 or 3,3)
        if animated then
            T:Create(button,TweenInfo.new(0.18,Enum.EasingStyle.Quad),
                {BackgroundColor3=color}):Play()
            T:Create(knob,TweenInfo.new(0.18,Enum.EasingStyle.Quad),
                {Position=pos}):Play()
        else
            button.BackgroundColor3=color
            knob.Position=pos
        end
    end
    refresh(false)
    return button,refresh
end

local function applyToggle(key)
    C[key]=not C[key]
    if key=='Indicator' then
        for _,indicator in pairs(markers) do
            -- Reiniciar o desenho evita herdar um anel parado ao reativar.
            show(indicator,false)
        end
    end
    if key=='CameraServe' and not C.CameraServe then
        cancelServeCamera()
    end
    if key=='Touchs' and touchDisplayUpdate then
        touchDisplayUpdate()
    end
    if key=='Crimp' then
        if not C[key] then cancelCrimp('desligado') end
        refreshCrimpBinding()
    end
    if key=='SmartDive' then
        if not C.SmartDive then cancelSmart(false) end
        if C.SmartDive then
            stopSteering()
        else
            aimTarget=nil
            aimUntil=0
            restoreRotation()
        end
    end
    saveSettings()
    updateMarkers()
    if key=='SmartDive' then updateEIntercept() end
end

local function feature(title,key,x,y,w,h)
    local tile=card(x,y,w,h)
    label(tile,title,16,math.floor((h-29)/2),w-90,29,15,false)
    local toggleButton,refresh=switch(tile,w-62,14,key)
    links[#links+1]=toggleButton.MouseButton1Click:Connect(function()
        applyToggle(key)
        refresh(true)
    end)
    links[#links+1]=tile.MouseButton1Click:Connect(function()
        applyToggle(key)
        refresh(true)
    end)
    return refresh,tile
end


-- Escopo separado: nenhuma referencia ao contador precisa ser local do CORE.
do
-- Menu apenas com nomes, sem descricoes.
refreshSmart=feature('Smart Dive','SmartDive',18,18,276,66)
feature('Quick Look','CameraServe',306,18,276,66)
local _,indicatorTile=
    feature('Indicator','Indicator',18,94,276,66)
feature('Touchs','Touchs',306,94,276,66)

-- Variavel opcional do Indicator, sem criar nova aba no menu.
local counterButton=make('TextButton',{
    Name='IndicatorCounter',Text='0.0s',
    Font=Enum.Font.GothamMedium,TextSize=12,
    BackgroundTransparency=1,BorderSizePixel=0,
    AutoButtonColor=true,
    TextColor3=C.IndicatorCounter and theme.blue or theme.muted,
    Position=UDim2.fromOffset(132,20),
    Size=UDim2.fromOffset(58,25),ZIndex=8
},indicatorTile)
links[#links+1]=counterButton.MouseButton1Click:Connect(function()
    C.IndicatorCounter=not C.IndicatorCounter
    counterButton.TextColor3=C.IndicatorCounter and theme.blue or theme.muted
    for _,m in pairs(markers) do updateIndicatorVisibility(m) end
    saveSettings()
end)
end -- libera indicadorTile e counterButton antes das demais secoes do menu.

-- Crimp: clique no cartao para configurar a tecla.
-- O interruptor a direita continua habilitando/desabilitando.
local crimpCard=card(18,170,564,66)
label(crimpCard,'Crimp',16,18,405,29,15,false)
local crimpKeyLetter=make('TextLabel',{
    Name='CrimpKeyLabel',Text=C.CrimpKey,
    Font=Enum.Font.GothamBold,TextSize=15,
    TextColor3=theme.text,BackgroundColor3=theme.card,
    BackgroundTransparency=0.38,BorderSizePixel=0,
    Position=UDim2.fromOffset(449,17),
    Size=UDim2.fromOffset(35,32)
},crimpCard)
make('UICorner',{CornerRadius=UDim.new(0,8)},crimpKeyLetter)
local crimpSwitch,refreshCrimpSwitch=switch(crimpCard,502,20,'Crimp')
links[#links+1]=crimpSwitch.MouseButton1Click:Connect(function()
    applyToggle('Crimp')
    refreshCrimpSwitch(true)
end)
crimpKeyRefresh=function()
    crimpKeyLetter.Text=C.CrimpKey
end
links[#links+1]=crimpCard.MouseButton1Click:Connect(function()
    crimpCaptureKey=true
    spikeHeld=false
    cancelCrimp('configurando tecla')
end)

saveSettings()

local opened=false
local seq=0
local tweens={}
local function cancelTweens()
    for _,tw in ipairs(tweens) do pcall(function() tw:Cancel() end) end
    table.clear(tweens)
end
local function openMenu(value)
    if stopped or value==opened then return end
    opened=value
    seq=seq+1
    local generation=seq
    cancelTweens()
    if value then
        panel.Visible=true
        updateScale()
    else
        crimpCaptureKey=false
    end
    local transition=TweenInfo.new(value and 0.2 or 0.14,
        Enum.EasingStyle.Quad,
        value and Enum.EasingDirection.Out or Enum.EasingDirection.In)
    local fade=T:Create(panel,transition,
        {GroupTransparency=value and 0 or 1})
    tweens={fade}
    fade:Play()
    fade.Completed:Once(function()
        if not stopped and generation==seq and not opened then
            panel.Visible=false
        end
    end)
end

-- F8 substitui F9, sem avatar, titulo ou barra lateral.
local menuAction='VolleyBombLanding_MenuF8'
local lastMenuInput=-math.huge
local function toggleMenuFromKey()
    if stopped or U:GetFocusedTextBox() then return end
    local now=os.clock()
    if now-lastMenuInput<0.15 then return end
    lastMenuInput=now
    openMenu(not opened)
end
local menuBindOK=pcall(function()
    CAS:BindActionAtPriority(menuAction,function(_,state)
        if state==Enum.UserInputState.Begin then toggleMenuFromKey() end
        return Enum.ContextActionResult.Sink
    end,false,10000,Enum.KeyCode.F8)
end)
links[#links+1]=U.InputBegan:Connect(function(input)
    if input.KeyCode==Enum.KeyCode.F8 then toggleMenuFromKey() end
end)

-- Arrastar pela pequena faixa vazia no topo.
local dragging=nil
links[#links+1]=dragHeader.InputBegan:Connect(function(input)
    if input.UserInputType~=Enum.UserInputType.MouseButton1
        and input.UserInputType~=Enum.UserInputType.Touch then return end
    dragging={Input=input,Origin=input.Position,Position=panel.Position}
end)
links[#links+1]=U.InputChanged:Connect(function(input)
    if not dragging or not opened then return end
    if dragging.Input.UserInputType==Enum.UserInputType.Touch then
        if input~=dragging.Input then return end
    elseif input.UserInputType~=Enum.UserInputType.MouseMovement then
        return
    end
    local delta=input.Position-dragging.Origin
    local camera=W.CurrentCamera
    local vp=camera and camera.ViewportSize or Vector2.new(1280,720)
    local xLimit=math.max(0,vp.X*0.5-width*baseScale*0.5-9)
    local yLimit=math.max(0,vp.Y*0.5-height*baseScale*0.5-9)
    panel.Position=UDim2.new(0.5,
        math.clamp(dragging.Position.X.Offset+delta.X,-xLimit,xLimit),
        0.5,math.clamp(dragging.Position.Y.Offset+delta.Y,-yLimit,yLimit))
end)
links[#links+1]=U.InputEnded:Connect(function(input)
    if dragging and (input==dragging.Input or
        (dragging.Input.UserInputType==Enum.UserInputType.MouseButton1 and
        input.UserInputType==Enum.UserInputType.MouseButton1)) then
        dragging=nil
    end
end)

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
    -- Nao deixar nenhum overlay antigo sobreviver a um Reload.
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
    crimpCaptureKey=false
    spikeHeld=false
    spikeJumped=false
    cancelCrimp('script fechado')
    clearSpikeLock()
    if spikeStateLink then spikeStateLink:Disconnect() end
    if crimp.Binding then CAS:UnbindAction(crimpActionKey) end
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
env.VolleyBombLanding={Stop=stop,Config=C,UI=uiPrefs,Version='9.54'}
print('[VolleyBomb v9.54] Menu original restaurado (v9.41); jogo e funcoes preservados. Corte: '..C.CrimpKey..'. Config: '..saveLocation)
]=]

local RUNNER = [==[
return function(expectedUniverse, core, runner)
    if not game:IsLoaded() then game.Loaded:Wait() end
    local universe = game.GameId
    if type(universe) ~= 'number' or universe == 0 then
        warn('[VolleyBomb v9.54] Nao foi possivel reconhecer o universo do jogo.')
        return
    end
    if expectedUniverse and expectedUniverse ~= universe then
        warn('[VolleyBomb v9.54] Outro jogo detectado. Autoexecucao ignorada.')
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
        warn('[VolleyBomb v9.54] Estrutura do VolleyBomb nao encontrada; nada sera carregado.')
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
        warn('[VolleyBomb v9.54] Erro ao ler codigo principal: '..tostring(err))
        return
    end
    local ok,runtimeErr=pcall(compiled)
    if not ok then
        warn('[VolleyBomb v9.54] Erro na execucao: '..tostring(runtimeErr))
        return
    end

    local current=environ.VolleyBombLanding
    if type(current)~='table' or current.Version~='9.54' then return end

    
    
    current.CancelTeleport=function()
        local success,message=clearQueuedTeleports()
        if success then
            print('[VolleyBomb v9.54] X: Auto-inicio desligado e fila de teleportes limpa.')
        else
            warn('[VolleyBomb v9.54] Nao foi possivel cancelar o auto-inicio: '..tostring(message))
        end
        return success
    end

    
    
    local cleared,why=clearQueuedTeleports()
    if not cleared then
        warn('[VolleyBomb v9.54] Nao deu para limpar copias antigas: '..tostring(why))
    end

    local queue=getTeleportQueue()
    if not queue then
        warn('[VolleyBomb v9.54] Executor nao tem queue_on_teleport. Auto-inicio indisponivel.')
        return
    end

    local queuedCode=string.format([=[
local expectedUniverse = %d
local core = %q
local runner = %q
local compiler, errorMessage = loadstring(runner)
if not compiler then
    warn('[VolleyBomb v9.54] Erro no auto-inicio: '..tostring(errorMessage))
else
    local success, launch = pcall(compiler)
    if success and type(launch)=='function' then
        launch(expectedUniverse, core, runner)
    else
        warn('[VolleyBomb v9.54] Auto-inicio indisponivel: '..tostring(launch))
    end
end
]=], universe, core, runner)
    local registered,queueErr=pcall(queue,queuedCode)
    if registered then
        environ.VolleyBombLandingTeleportQueued=
            tostring(universe)..'/'..tostring(game.JobId)..'/v9.54'
        print('[VolleyBomb v9.54] Auto-inicio preparado. X cancela o proximo servidor.')
    else
        warn('[VolleyBomb v9.54] Falha ao preparar proximo servidor: '..tostring(queueErr))
    end
end
]==]

local compiled,err=loadstring(RUNNER)
if not compiled then error('[VolleyBomb v9.54] Erro de inicializacao: '..tostring(err)) end
local start=compiled()
start(nil,CORE,RUNNER)