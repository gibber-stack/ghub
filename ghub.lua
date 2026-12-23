-- GHUB: v1.2 unified Specter controls and saved preferences.
if game.GameId~=4127666953 then return end
if not game:IsLoaded() then game.Loaded:Wait() end
local hubGlobal=getgenv()
hubGlobal.__GHUBVersion="v1.2"
local hubJob=tostring(game.JobId)
if hubGlobal.__GibberHubStarting==hubJob then return end
hubGlobal.__GibberHubStarting=hubJob
local modules={}
modules[ [=[potassium_suite_settings.lua]=] ] = [=[-- Shared feature schema and validated settings. No game input or rendering.
local definitions={}
local function option(id,label,page,group,side,default,min,max,step,key)
    definitions[#definitions+1]={Id=id,Label=label,Page=page,Group=group,Side=side,
        Kind=type(default)=="boolean" and "Toggle" or "Slider",Default=default,
        Min=min,Max=max,Step=step,Key=key or "None"}
end
option("CombatEnabled","Auto parry","Combat","Parrying","Left",true,nil,nil,nil,"F3")
option("ParryWhileSheathed","Parry while sheathed","Combat","Parrying","Left",false)
option("ParryPlayers","React to players","Combat","Parrying","Left",true)
option("ParryNPCs","React to NPCs / bosses","Combat","Parrying","Left",true)
option("RangedParry","Follow ranged projectiles","Combat","Parrying","Left",true)
option("PartyCheck","Ignore party in combat / cooldowns","Combat","Parrying","Left",true)
option("RaceCheck","Race Check: ignore my race","Combat","Parrying","Left",false)
option("LockOnEnabled","Lock-on","Combat","Lock-on","Right",false,nil,nil,nil,"F6")
option("LockOnDistance","Lock-on acquisition distance","Combat","Lock-on","Right",500,50,2000,25)
option("FilterAirSwings","Filter out-of-range / air swings","Combat","Filtering","Right",true)
option("FilterFeints","Cancel responses to feints","Combat","Filtering","Right",true)
option("UseLearnedTimings","Use learned move timings","Combat","Filtering","Right",true)
option("PingCompensation","Live ping compensation","Combat","Timing","Right",true)
option("ParryDistance","Base melee range","Combat","Timing","Right",17,5,30,1)
option("ExtraLeadMs","Parry lead (ms)","Combat","Timing","Right",25,0,100,1)
option("AutoDash","Automatic dodging","Dodging","Dodge behavior","Left",true)
option("PredictiveDodge","Dodge if parry cannot arrive","Dodging","Dodge behavior","Left",true)
option("AdaptiveDodgeFallback","Retreat after 3 unresolved attacks","Dodging","Dodge behavior","Left",true)
option("FeintLeftDodge","Feint: cancel parry and dash left","Dodging","Dodge behavior","Left",true)
option("GuardbreakDodge","NPC heavy warning dodge","Dodging","Dodge behavior","Left",true)
option("DashExtraLeadMs","Dodge lead (ms)","Dodging","Dodge behavior","Left",80,0,200,1)
option("ChargedStrikeDodge","Charged Strike: side dodge","Dodging","Move responses","Right",true)
option("RoarDodge","Demon Roar: retreat","Dodging","Move responses","Right",true)
option("SmashDodge","Smash: retreat","Dodging","Move responses","Right",true)
option("FleshSlamDodge","Flesh Slam: immediate retreat","Dodging","Move responses","Right",true)
option("ObiSpikeDodge","Obi Spike: early retreat","Dodging","Move responses","Right",true)
option("ShadowStrikeDodge","Shadow Strike: dodge","Dodging","Move responses","Right",true)
option("TemariBall","Temari ball auto parry","Ball mode","Ball defense","Left",true)
option("TemariRetries","Retry unconfirmed ball parry","Ball mode","Ball defense","Left",true)
option("AutoDreamMinigame","Auto Dream escape minigame","Events","Dream event","Left",true)
option("AutoWeightTraining","Auto weight training","Training","Training stations","Left",true)
option("AutoGourdTraining","Auto gourd training","Training","Training stations","Left",true)
option("AutoLimbTraining","Auto limb training","Training","Training stations","Left",true)
option("TemariContactRadius","Ball contact margin","Ball mode","Ball timing","Right",6,2,12,0.5)
option("TemariLeadMs","Ball extra lead (ms)","Ball mode","Ball timing","Right",35,0,150,1)
option("LearningEnabled","Learn timings during fights","Learning","Learning","Left",true)
option("ObserveOtherFights","Learn by watching fights","Learning","Learning","Left",true)
option("SpectatorLearning","Learn while spectating","Learning","Learning","Left",true)
option("AnnounceTracking","Print tracked moves","Learning","Learning","Left",true)
option("Debug","Detailed timing diagnostics","Learning","Learning","Left",false)
option("LearningDistance","Outcome attribution distance","Learning","Observation range","Right",25,10,60,1)
option("ObserverDistance","Spectator / observer radius","Learning","Observation range","Right",100,25,500,5)
option("LearningStartDistance","Attack startup watch radius","Learning","Observation range","Right",100,35,500,5)
option("LearningMinSamples","Required clean timing samples","Learning","Observation range","Right",3,3,10,1)
option("ESPEnabled","Player ESP","ESP","Visibility","Left",true,nil,nil,nil,"F2")
option("ThroughWalls","See ESP through the world","ESP","Visibility","Left",true)
option("HideSlayers","Hide Slayers","ESP","Visibility","Left",false)
option("HideDemons","Hide Demons","ESP","Visibility","Left",false)
option("HideParty","Hide Party","ESP","Visibility","Left",false)
option("BoxESP","Upright player boxes","ESP","Visibility","Left",false)
option("ESPDistance","ESP distance","ESP","Visibility","Left",500,50,2000,25)
option("HealthBar","Health bars","ESP","Bars and labels","Right",true)
option("BloodBar","Demon blood bars","ESP","Bars and labels","Right",true)
option("PostureBar","Posture bars","ESP","Bars and labels","Right",true)
option("EnemySurgeBar","Enemy surge bars","ESP","Bars and labels","Right",true)
option("LevelLabels","Levels above titles","ESP","Bars and labels","Right",true)
option("LimbBars","Demon limb health bars","ESP","Bars and labels","Right",true)
option("OwnSurgeBar","My surge bar visible","HUD","My bars","Left",true,nil,nil,nil,"F4")
option("OwnBreathBar","My breath meter under hotbar","HUD","My bars","Left",true)
option("PreSurgeMeter","Show surge before activation","HUD","My bars","Left",true)
option("HideActiveSurge","Hide my bar during active surge","HUD","My bars","Left",false)
option("OwnHudValues","My raw bar values (integers)","HUD","Numbers","Right",true)
option("BossHudValues","Boss HP / shield numbers","HUD","Numbers","Right",true)
option("GlobalChatVisible","Global chat visible","HUD","Chat","Right",true)
option("CooldownsEnabled","Cooldown panels","Cooldowns","Tracking","Left",true,nil,nil,nil,"F5")
option("BdaCooldowns","BDA cooldowns: right panel","Cooldowns","Tracking","Left",true)
option("DemonCooldowns","Normal demon moves: left panel","Cooldowns","Tracking","Left",true)
option("SlayerCooldowns","Slayer cooldown tracker","Cooldowns","Slayer tracking","Right",true)
option("CooldownDistance","Cooldown tracking distance","Cooldowns","Tracking","Left",500,50,2000,25)
option("MenuVisible","Menu visible","Settings","Interface","Left",true,nil,nil,nil,"F1")
definitions[#definitions].BindLabel="Show / hide menu key"
-- Main switches keep editable shortcuts beside their controls.
local keyFeatures={CombatEnabled=true,AutoDash=true,TemariBall=true,ESPEnabled=true,
    OwnSurgeBar=true,OwnBreathBar=true,CooldownsEnabled=true,MenuVisible=true,
    AutoWeightTraining=true,AutoGourdTraining=true,AutoLimbTraining=true,AutoDreamMinigame=true,LockOnEnabled=true}
for _,d in ipairs(definitions) do
    if d.Page=="Dodging" or d.Page=="Cooldowns" then d.Page="Combat" end
    if d.Page=="Ball mode" then d.Page="Events" end
    if d.Id=="ThroughWalls" or d.Id=="BoxESP" then d.Group="Rendering" end
    if d.Id=="RaceCheck" then d.Label="Race Check" end
    if d.Id=="PartyCheck" then d.Label="Party Check" end
    d.InlineBind=keyFeatures[d.Id]==true
end

local function newStore(io)
    local store={Build="specter-suite-v1",Definitions=definitions,Values={},Keys={},CooldownPositions={},Listeners={},
        File="potassium_suite_settings_4127666953.json",Dirty=false,SavePending=false,Managed=true}
    local byId={}
    for _,d in ipairs(definitions) do
        byId[d.Id]=d;store.Values[d.Id]=d.Default
        if d.Kind=="Toggle" then store.Keys[d.Id]=d.Key end
    end
    local function validKey(key)
        return type(key)=="string" and (key=="None" or (io.ValidKey and io.ValidKey(key)))
    end
    local function validPosition(category,x,y)
        if category~="BDA" and category~="Demon" and category~="Slayer" then return false end
        return type(x)=="number" and type(y)=="number" and x==x and y==y
            and math.abs(x)<math.huge and math.abs(y)<math.huge
    end
    local function normalize(d,value)
        if d.Kind=="Toggle" then
            if type(value)=="boolean" then return value end
            return nil
        end
        if type(value)~="number" or value~=value or math.abs(value)==math.huge then return nil end
        value=math.clamp(value,d.Min,d.Max)
        return math.clamp(math.floor((value-d.Min)/d.Step+0.5)*d.Step+d.Min,d.Min,d.Max)
    end
    function store:Notify(id)
        for _,fn in pairs(self.Listeners) do
            local ok,err=pcall(fn,self.Values,self.Keys,id)
            if not ok and io.Warn then io.Warn("Suite settings callback: "..tostring(err)) end
        end
    end
    function store:Subscribe(id,fn)
        self.Listeners[id]=fn
        fn(self.Values,self.Keys,nil)
        return function() if self.Listeners[id]==fn then self.Listeners[id]=nil end end
    end
    function store:Save()
        local ok,err=pcall(function()
            assert(io.Write,"File saving unavailable")
            io.Write(self.File,io.Encode({version=1,universeId=4127666953,values=self.Values,keys=self.Keys,
                cooldownPositions=self.CooldownPositions}))
        end)
        self.LastSaveError=not ok and tostring(err) or nil
        if ok then self.Dirty=false end
        return ok,err
    end
    function store:Changed(id)
        self.Dirty=true;self:Notify(id)
        if not self.SavePending and io.Defer then
            self.SavePending=true
            io.Defer(function() self.SavePending=false;if self.Dirty then self:Save() end end)
        end
    end
    function store:Set(id,value)
        local d=byId[id]
        if not d then return false,"Unknown setting" end
        value=normalize(d,value)
        if value==nil then return false,"Invalid value" end
        if self.Values[id]==value then return true end
        self.Values[id]=value;self:Changed(id)
        return true
    end
    function store:Bind(id,key)
        local d=byId[id]
        if not d or not d.InlineBind or not validKey(key) then return false,"Invalid keybind" end
        if id=="MenuVisible" and key=="None" then return false,"Keep a key assigned to the menu" end
        if self.Keys[id]==key then return true end
        self.Keys[id]=key;self:Changed("keys")
        return true
    end
    function store:SetCooldownPosition(category,x,y)
        if not validPosition(category,x,y) then return false,"Invalid cooldown position" end
        x,y=math.clamp(x,0,1),math.clamp(y,0,1)
        local old=self.CooldownPositions[category]
        if old and old.X==x and old.Y==y then return true end
        self.CooldownPositions[category]={X=x,Y=y}
        self:Changed("cooldownPositions")
        return true
    end
    function store:Load()
        if not io.Read then return false,"File loading unavailable" end
        local ok,data=pcall(function() return io.Decode(io.Read(self.File)) end)
        if not ok or type(data)~="table" or data.version~=1 or data.universeId~=4127666953 then
            return false,"No valid saved settings"
        end
        for _,d in ipairs(definitions) do
            local value=type(data.values)=="table" and normalize(d,data.values[d.Id])
            self.Values[d.Id]=value~=nil and value or d.Default
            -- Preserve false: Lua's and/or idiom would replace it with true defaults.
            if value==false then self.Values[d.Id]=false end
            if d.Kind=="Toggle" then
                local key=type(data.keys)=="table" and data.keys[d.Id]
                if not validKey(key) then key=d.Key end
                if not d.InlineBind then key="None" end
                self.Keys[d.Id]=key
            end
        end
        if self.Keys.MenuVisible=="None" then
            self.Keys.MenuVisible="F1"
        end
        self.CooldownPositions={}
        if type(data.cooldownPositions)=="table" then
            for category,position in pairs(data.cooldownPositions) do
                if type(position)=="table" and validPosition(category,position.X,position.Y) then
                    self.CooldownPositions[category]={X=math.clamp(position.X,0,1),Y=math.clamp(position.Y,0,1)}
                end
            end
        end
        self.Dirty=false;self:Notify(nil)
        return true
    end
    function store:Reset()
        self.CooldownPositions={}
        for _,d in ipairs(definitions) do self.Values[d.Id]=d.Default
            if d.Kind=="Toggle" then self.Keys[d.Id]=d.Key end end
        self:Changed(nil)
    end
    function store:HandleKey(key)
        local matches={}
        for _,definition in ipairs(definitions) do
            local id=definition.Id
            if definition.InlineBind and key~="None" and self.Keys[id]==key then
                matches[#matches+1]={Id=id,Value=not self.Values[id]}
            end
        end
        for _,match in ipairs(matches) do self:Set(match.Id,match.Value) end
        return matches[1] and matches[1].Id or nil,#matches
    end
    function store:ShowEspTarget(race,isParty)
        local v=self.Values
        if not v.ESPEnabled or (v.HideParty and isParty) then return false end
        if v.HideDemons and race=="Demon" then return false end
        if v.HideSlayers and (race=="Human" or race=="Slayer" or race=="Hybrid") then return false end
        return true
    end
    return store
end
return {New=newStore,Definitions=definitions}
]=]
modules[ [=[potassium_auto_parry.lua]=] ] = [=[-- Potassium auto parry and adaptive dash for players, NPCs, and bosses.
-- GHUB AP v1.2
local AP_VERSION="v1.2"
-- Starts enabled; F3 toggles combat input. Re-executing replaces the previous copy.
if game.GameId ~= 4127666953 then return end

local config = {
    Enabled = true,
    AlwaysOn = false,       -- Start enabled, while allowing the F3 manual toggle.
    ToggleKey = Enum.KeyCode.F3,
    RangedParry = true,       -- Follow supported projectiles until they approach the player.
    RangedWatchDistance = 200, -- Discovery cap; never a blanket parry trigger radius.
    RangedContactMargin = 2.5, -- Player contact allowance added to native projectile size.
    WatchDistance = 35,       -- Ignore attack cues that start farther away (studs).
    ParryDistance = 17,       -- Contact reach; approaching skills also account for travel during ping lead.
    ApproachWatchDistance = 100, -- Movement-component startup tracking only.
    ApproachPredictionMax = 0.25, -- Bound travel prediction even during a latency spike.
    GunDistance = 16,         -- Parry lead for an observed gun impact limit around 14.4 studs.
    GunImpactPosition = 0.40, -- Both shoot animations were at 0.401 when damage arrived.
    GunFacingDot = -0.2,     -- Broad front arc; -1 disables the facing check.
    FilterAirSwings = true,
    ThreatPredictionMax = 0.15,
    ExtraLeadMs = 25,         -- Initial margin until clean successful attempts calibrate a move.
    PingSmoothingSeconds = 0.40, -- Diagnostics and jitter only; dispatch uses the latest reading.
    MaxJitterMarginMs = 12,
    TimingCalibrationSamples = 2,
    MinParryGap = 1/120,      -- Short network-send guard; each actual cast is deduplicated separately.
    LearningEnabled = true,  -- Learn unfamiliar skill animations from clean outcomes.
    LearningDistance = 25,   -- Attribute observed outcomes only within this distance.
    LearningStartDistance = 100, -- Catch lunges that start beyond impact range.
    LearningMinSamples = 3,  -- Promote only after repeated, consistent impact times.
    LearningMaxSpread = 0.10,
    ObserveOtherFights = true,
    ObserverDistance = 100, -- Centered on the spectated player while spectating.
    ObserverMinSamples = 5,
    ObserverMaxSpread = 0.06,
    DashExtraLeadMs = 80,
    MinDashGap = 0.45,
    FeintLeftDodge = true, -- Confirmed native feint: cancel this cast and request left dash.
    AdaptiveDodgeFallback = true, -- Temporary retreat after three clean unresolved attacks.
    PredictiveDodge = true,  -- Dodge before impact when a parry cannot be sent in time.
    TemariBall = true,
    TemariContactRadius = 6, -- Contact margin; the server collision size is not replicated.
    TemariLeadSeconds = 0.035,
    TemariMinParryGap = 0.04,
    TemariRetryDelay = 0.10,
    TemariMaxAttempts = 2,
    RequeueOnTeleport = true, -- Reload from Potassium's workspace on teleport.
    DryRun = false,           -- If true, count trigger decisions without firing Block.
    AnnounceTracking = true,  -- Print one line for each recognized nearby attack.
    Debug = false,
}


local suiteSettings=getgenv().__PotassiumSuiteSettings
config.ParryWhileSheathed=false
config.PartyCheck=true
config.RaceCheck=false
local function applySuiteCombat(v)
    for key,value in pairs(v) do if config[key]~=nil then config[key]=value end end
    for _,key in ipairs({"ParryPlayers","ParryNPCs","FilterFeints","UseLearnedTimings",
        "SpectatorLearning","PingCompensation","GuardbreakDodge","ChargedStrikeDodge",
        "RoarDodge","SmashDodge","FleshSlamDodge","ObiSpikeDodge","ShadowStrikeDodge"}) do
        config[key]=v[key]
    end
    config.Enabled=v.CombatEnabled
    config.TemariLeadSeconds=v.TemariLeadMs/1000
    config.TemariMaxAttempts=v.TemariRetries and 2 or 1
    config.AlwaysOn=false
end
if suiteSettings then applySuiteCombat(suiteSettings.Values) end

-- BEGIN LATENCY CORE
-- Both inputs are round-trip measurements. Keep the measurement separate from
-- the bounded jitter margin, and never multiply it by two on a source switch.
local function updateLatencyEstimate(state, seconds, now, source)
    if type(seconds) ~= "number" or seconds ~= seconds
        or seconds < 0.001 or seconds > 2 then
        return false
    end
    -- Re-reading an unchanged engine value does not create a new measurement.
    if state.Raw == seconds and state.Source == source then return false end
    local mean = state.Mean
    if not mean or state.Source ~= source then
        state.Mean, state.Jitter = seconds, 0
    else
        local elapsed = math.max(0, now - state.At)
        local alpha = 1 - math.exp(-elapsed / config.PingSmoothingSeconds)
        -- Follow increases promptly, while filtering single-sample noise.
        if seconds > mean then alpha = math.max(alpha, 0.55) end
        state.Jitter += alpha * (math.abs(seconds - mean) - state.Jitter)
        state.Mean += alpha * (seconds - mean)
    end
    state.Raw, state.At, state.Source = seconds, now, source
    return true
end

local function latestLatency(state)
    return state.Raw or 0.10
end

local function liveJitter(state, now)
    if not state.At then return 0 end
    return (state.Jitter or 0)
        * math.exp(-math.max(0, now - state.At) / config.PingSmoothingSeconds)
end

local function getTimingLead(latency, jitter, extra)
    local margin = math.clamp(jitter or 0, 0, config.MaxJitterMarginMs / 1000)
    return math.clamp(latency + margin + extra, 0, 0.75), margin
end

local function getSuccessfulExtra(impact, position, speed, latency, jitter)
    if speed <= 0 then return nil end
    local margin = math.clamp(jitter or 0, 0, config.MaxJitterMarginMs / 1000)
    return math.clamp((impact - position) / speed - latency - margin, -0.06, 0.10)
end


local function responseEnabled(name)
    if config.ChargedStrikeDodge==false and (name=="Charged Strike" or name=="Charged Stike") then return false end
    if config.ShadowStrikeDodge==false and name=="Shadow Strike" then return false end
    if config.SmashDodge==false and name=="Smash" then return false end
    if config.FleshSlamDodge==false and (name=="EnmuGrab1" or name=="EnmuGrab2" or name=="Flesh Slam" or name=="FleshSlam") then return false end
    if config.ObiSpikeDodge==false and (name=="ObiGroundStart" or name=="Obi Spike") then return false end
    if config.RoarDodge==false and (name=="ChargeRoar" or name=="Roar" or name=="ChargeFocusedRoar"
        or name=="FocusedRoar" or name=="Full AOE Roar" or name=="ChargeRoarUseSpinMoveAnim") then return false end
    return true
end
local function responseActorAllowed(character,players,mine)
    if not character then return false end
    if config.RaceCheck and mine then
        local ownRace=mine:GetAttribute("Race")
        local otherRace=character:GetAttribute("Race")
        if ownRace=="Slayer" then ownRace="Human" end
        if otherRace=="Slayer" then otherRace="Human" end
        if type(ownRace)=="string" and ownRace~="" and ownRace==otherRace then return false end
    end
    if config.ParryPlayers~=false and config.ParryNPCs~=false then return true end
    local who=players:GetPlayerFromCharacter(character)
    return who and config.ParryPlayers~=false or not who and config.ParryNPCs~=false
end

local function isSideDodgeMove(name)
    return name=="Charged Strike" or name=="Charged Stike"
end

local function isFleshSlamUse(name)
    if type(name)~="string" then return false end
    local key=name:lower():gsub("[^a-z0-9]","")
    return key=="fleshslam" or key=="enmugrab1"
end

-- NPC M1s can accelerate after their windup. Learn that transition from track
-- playback itself; a hit is not needed to observe the speed curve.
local function sampleNpcTempo(state, position, speed)
    if state.Done or type(position)~="number" or position~=position
        or type(speed)~="number" or speed~=speed
        or position < 0.02 or position > 0.7 or speed <= 0 or speed>10 then return nil end
    local last = state.Last
    state.Last = {Position=position,Speed=speed}
    if not last then state.Windup=speed;return nil end
    if position < last.Position - 0.005 then state.Done=true;return nil end
    if speed > state.Windup * 1.2 and position >= 0.08 then
        state.Done=true
        return {Phase=(last.Position+position)/2,Windup=state.Windup,Release=speed,Samples=1}
    end
    if math.abs(speed-state.Windup)>0.08 then state.Done=true end
end

local function updateNpcTempo(old, sample)
    if not old or math.abs(old.Phase-sample.Phase)>0.04
        or math.abs(old.Windup-sample.Windup)>0.06
        or math.abs(old.Release-sample.Release)>0.10 then return sample end
    return {Phase=old.Phase*0.75+sample.Phase*0.25,
        Windup=old.Windup*0.75+sample.Windup*0.25,
        Release=old.Release*0.75+sample.Release*0.25,Samples=math.min(old.Samples+1,100000)}
end

local function resolveNpcTempo(profile, position, speed)
    if not profile or profile.Samples<2 then return nil end
    local expected=position<profile.Phase-0.02 and profile.Windup or profile.Release
    -- Around the transition either rate is valid. An unexpected slow/haste
    -- effect falls back to the current-speed scheduler until observed again.
    if math.abs(speed-expected)<=0.06 or math.abs(position-profile.Phase)<=0.03
        and (math.abs(speed-profile.Windup)<=0.06 or math.abs(speed-profile.Release)<=0.06) then
        return profile
    end
end

local function npcPhaseDuration(tempo, first, last)
    if last<first then return -npcPhaseDuration(tempo,last,first) end
    local windup=math.max(0,math.min(last,tempo.Phase)-first)
    local release=math.max(0,last-math.max(first,tempo.Phase))
    return windup/tempo.Windup+release/tempo.Release
end

local function npcPhaseBefore(tempo, impact, seconds)
    if impact<=tempo.Phase then return math.max(0,impact-seconds*tempo.Windup) end
    local release=(impact-tempo.Phase)/tempo.Release
    if seconds<=release then return math.max(0,impact-seconds*tempo.Release) end
    return math.max(0,tempo.Phase-(seconds-release)*tempo.Windup)
end

local function getNpcTimingWindow(tempo, impact, speed, latency, jitter, extra, activeEnd)
    local lead,margin=getTimingLead(latency,jitter,extra)
    local trigger=npcPhaseBefore(tempo,impact,lead)
    local deadline=math.max(trigger+speed*0.025,
        npcPhaseBefore(tempo,activeEnd or impact,latency*0.5+margin-0.015))
    return trigger,deadline,lead
end

local function confirmedTiming(old, attempt)
    -- Lunge contact depends on distance as well as animation phase. Do not
    -- teach its travel delay back into a fixed startup calibration.
    if attempt.Approach then return nil end
    if not attempt.OnTime or type(attempt.TargetPosition) ~= "number" then return nil end
    -- Validate the scheduled phase, not its later execution frame. Learning
    -- frame overshoot as the target moves every subsequent request later.
    local timingSpeed=attempt.TimingSpeed or attempt.Speed
    local extra = getSuccessfulExtra(attempt.Impact, attempt.TargetPosition,
        timingSpeed, attempt.Ping, attempt.Jitter)
    if not extra then return nil end
    if not old or old.Version ~= 2 then old = nil end
    local previous = old and (old.Extra + (attempt.Impact - old.Anchor) / timingSpeed)
    return {Version = 2, Anchor = attempt.Impact,
        Extra = math.clamp(previous and previous * 0.75 + extra * 0.25 or extra, -0.06, 0.10),
        Samples = old and math.min(old.Samples + 1, 100000) or 1}
end

local function claimMeleeCue(pending, character, id, track, token, now)
    for _, cue in pairs(pending) do
        if cue.Melee and cue.Character == character and cue.Id == id
            and ((cue.Track == track and (not cue.PlayToken or cue.PlayToken == token))
                or (not cue.Track and math.abs(now - cue.FirstSeen) <= 0.25)) then
            cue.Track, cue.PlayToken = track, token
            return cue
        end
    end
end

local function getTimingWindow(impact, speed, latency, jitter, extra, activeEnd)
    local lead, margin = getTimingLead(latency, jitter, extra)
    local trigger = math.max(0, impact - speed * lead)
    -- Retain the conservative RTT lead for the preferred send phase. A late
    -- replicated cue still gets an opportunity before the estimated one-way
    -- request budget expires; RTT is not the outbound trip alone.
    local outbound = latency * 0.5 + margin
    local deadline = math.max(trigger + speed * 0.025,
        (activeEnd or impact) - speed * outbound + speed * 0.015)
    return trigger, deadline, lead
end

local function selectParryAttempt(attempts, now, character, lastInputAt)
    if now - lastInputAt < 0.20 then return nil, "recent manual input" end
    local match
    for index = #attempts, 1, -1 do
        local attempt = attempts[index]
        local age = now - attempt.At
        if age > 0.6 then break end
        if age >= 0.005 and not attempt.Confirmed and not attempt.FailureCounted
            and attempt.OnTime and attempt.Character == character
            and math.abs(now - attempt.ExpectedAt) <= 0.16 then
            if match then return nil, "overlapping attempts" end
            match = attempt
        end
    end
    if match then return match end
    return nil, "no unique recent attempt"
end

local function timingCluster(samples, minimum, spread)
    if not samples or #samples < minimum then return nil end
    local sorted = table.clone(samples)
    table.sort(sorted, function(a, b) return a.p < b.p end)
    local bestFirst, bestLast, first = 1, 0, 1
    for last = 1, #sorted do
        while sorted[last].p - sorted[first].p > spread do first += 1 end
        if last - first > bestLast - bestFirst then bestFirst, bestLast = first, last end
    end
    if bestLast - bestFirst + 1 < minimum then return nil end
    local maximum = 0
    for index = bestFirst, bestLast do maximum = math.max(maximum, sorted[index].d) end
    return { Impact = sorted[math.floor((bestFirst + bestLast) / 2)].p,
        MaxDistance = maximum, Count = bestLast - bestFirst + 1 }
end

local function chooseLearningTiming(own, observed, ownMinimum, observerMinimum, ownSpread, observerSpread)
    local result = timingCluster(own, ownMinimum, ownSpread)
    if result then result.Source = "local"; return result end
    result = timingCluster(observed, observerMinimum, observerSpread)
    if result then result.Source = "observed"; return result end
    return nil
end

-- LEARNING CAPTURE FIX v1
-- Animation phase, not wall-clock windup. Zero Length means the asset is not loaded yet.
local function validLearningPosition(position,length)
    if type(position)~="number" or position~=position then return false end
    local limit=2.5
    if type(length)=="number" and length>0 and length<math.huge then limit=math.min(limit,length+0.05) end
    return position>=0.08 and position<=limit
end

-- BEGIN TEMPORARY ADAPTIVE RETREAT
local function clearAdaptiveRetreat(entry)
    entry.RetreatFailures=nil
    entry.RetreatUntil=nil
    entry.RetreatImpact=nil
end
local function adaptiveRetreatActive(entry,now,enabled)
    return enabled==true and entry~=nil and not entry.Disabled
        and type(entry.RetreatUntil)=="number" and now<entry.RetreatUntil
        and type(entry.RetreatImpact)=="number" and validLearningPosition(entry.RetreatImpact)
end
local function noteAdaptiveRetreat(entry,kind,now,eligible,position)
    if kind=="parry" or kind=="manual" then clearAdaptiveRetreat(entry);return false end
    if kind~="hit" or not eligible or not validLearningPosition(position) then return false end
    if entry.RetreatUntil then
        if now<entry.RetreatUntil then return false end
        clearAdaptiveRetreat(entry)
    end
    local failures=entry.RetreatFailures or {}
    if failures[#failures] and now-failures[1].At>60 then failures={} end
    failures[#failures+1]={At=now,Position=position}
    entry.RetreatFailures=failures
    if #failures<3 then return false end
    local earliest=position
    for _,failure in ipairs(failures)do earliest=math.min(earliest,failure.Position)end
    entry.RetreatImpact=earliest
    entry.RetreatUntil=now+30
    entry.RetreatFailures=nil
    return true
end
-- END TEMPORARY ADAPTIVE RETREAT

local function selectObservedAttack(candidates, maxDistance)
    local choice
    for _, row in ipairs(candidates) do
        if row.Current and row.Active and row.Age <= 3
            and validLearningPosition(row.Position,row.Length)
            and row.Distance <= maxDistance and row.Facing >= 0 then
            if choice then return nil, "multiple possible attacks" end
            choice = row
        end
    end
    return choice, choice and "isolated attack" or "no suitable attack"
end

local function perilousCueMatches(cue, started, token, now)
    return cue ~= nil and token ~= nil
        and now >= cue.At and now - cue.At <= 0.35
        and math.abs(cue.At - started) <= 0.25
        and (cue.Token == nil or cue.Token == token)
end

local movementComponents = {}
local function isApproachMove(name, learnedApproach)
    return movementComponents[name] == true or name == "Dashing Draw"
        or name == "Surface Slash" or learnedApproach == true
end

local function getMoveRanges(name, learnedRange, learnedApproach)
    -- THROAT SLICE TELEPORT STARTUP: its native effect includes PreTeleport/Teleport.
    -- Observe the windup before the attacker arrives; do not extend parry reach
    -- or invent a trail marker/timing for this teleporting move.
    if name=="Throat Slice User" then
        return math.max(config.WatchDistance,config.LearningStartDistance or config.ApproachWatchDistance),
            learnedRange or config.ParryDistance
    end
    if isApproachMove(name, learnedApproach) then
        return math.max(config.WatchDistance, config.ApproachWatchDistance),
            config.ParryDistance
    end
    return math.max(config.WatchDistance,learnedRange or 0), learnedRange or config.ParryDistance
end

local function motionNameEligible(name)
    if type(name) ~= "string" then return false end
    local lower = name:lower()
    if lower == "dash" then return false end
    for _, word in ipairs({"idle","run","walk","jump","fall","land","sit","rest"}) do
        if lower == word or lower:sub(1, #word + 1) == word .. " " then return false end
    end
    return not lower:find("stagger",1,true) and not lower:find("knockback",1,true)
        and not lower:find("victim",1,true) and not lower:find("death",1,true)
end

local function sampleLungeMotion(state, now, position, forward, blocked)
    if state.Invalid then return end
    if blocked then state.Invalid=true;return end
    local samples = state.Samples
    local last = samples[#samples]
    if last and ((position-last.Position).Magnitude>24
        or math.abs(position.Y-last.Position.Y)>8 or now-last.At>0.25) then
        state.Invalid=true;return
    end
    samples[#samples+1]={At=now,Position=position}
    while #samples>5 do table.remove(samples,1) end
    local first=samples[1]
    local elapsed=now-first.At
    if elapsed<0.06 then return end
    local delta=position-first.Position
    delta=Vector3.new(delta.X,0,delta.Z)
    local speed=delta.Magnitude/elapsed
    if speed<30 then state.SawSlow=true end
    state.ObservedTime=now-state.Started
    local total=position-state.StartPosition
    state.Travel=Vector3.new(total.X,0,total.Z).Magnitude
    local flatForward=Vector3.new(forward.X,0,forward.Z)
    local facing=delta.Magnitude>0.01 and flatForward.Magnitude>0.01
        and delta.Unit:Dot(flatForward.Unit) or 0
    if speed>=45 and speed<=180 and delta.Magnitude>=4 and facing>=0.65
        and (state.SawSlow or state.AllowFastStart) then
        state.FastWindows=(state.FastWindows or 0)+1
        if state.FastWindows>=2 and state.Travel>=5 then state.Lunged=true end
    end
end

local function hasLungeEvidence(samples)
    local positive=0
    for _, value in ipairs(samples or {}) do if value==true then positive+=1 end end
    return positive>=3 and positive/#samples>=0.6
end
-- BEGIN EXTENDED M1 REACH
local function meleeCueRanges(profile,enabled)
    local reach=config.ParryDistance
    local value=profile and profile.Range
    if enabled and profile and profile.Active and not profile.Disabled
        and type(value)=="number" and value==value and value>=reach and value<=500 then reach=value end
    return math.max(config.WatchDistance,reach),reach
end
-- END EXTENDED M1 REACH
-- BEGIN RESPONSE CORE
-- Proposals are collected first. Only the earliest feasible response commits.
local function newResponseArbiter()
    local arbiter={Rows={},Keys=setmetatable({},{__mode="k"}),Sequence=0}
    function arbiter:Begin(now)
        for key,row in pairs(self.Rows)do
            if not row.Persistent or now>row.DeadlineAt then
                self.Rows[key]=nil
                if now>row.DeadlineAt and row.OnExpired then pcall(row.OnExpired)end
            end
        end
    end
    function arbiter:Offer(row)
        if not row.Key or type(row.Execute)~="function" or type(row.ContactAt)~="number"
            or row.ContactAt~=row.ContactAt or type(row.DeadlineAt)~="number"
            or row.DeadlineAt~=row.DeadlineAt then return false end
        local sequence=self.Keys[row.Key]
        if not sequence then self.Sequence+=1;sequence=self.Sequence;self.Keys[row.Key]=sequence end
        row.Sequence=sequence
        row.Committed=false
        self.Rows[row.Key]=row
        return true
    end
    function arbiter:Flush(now,onFault)
        local rows={}
        for key,row in pairs(self.Rows)do
            if now<=row.DeadlineAt then rows[#rows+1]=row else self.Rows[key]=nil end
        end
        table.sort(rows,function(a,b)
            if a.ContactAt~=b.ContactAt then return a.ContactAt<b.ContactAt end
            if a.DeadlineAt~=b.DeadlineAt then return a.DeadlineAt<b.DeadlineAt end
            return a.Sequence<b.Sequence
        end)
        for _,row in ipairs(rows)do
            local ok,sent=pcall(row.Execute,row)
            if not ok then
                self.Rows[row.Key]=nil
                if onFault then onFault(row,sent)end
            end
            if row.Committed or ok and sent==true then
                self.Rows[row.Key]=nil
                self.Last={At=now,Source=row.Source,Name=row.Name,ContactAt=row.ContactAt}
                return row
            end
        end
    end
    function arbiter:Clear()table.clear(self.Rows)end
    return arbiter
end

-- Sample positions as well as native velocity: some movement is CFrame-driven.
-- Direction and speed are refreshed throughout the cast, with bounded lookahead.
local function sampleApproachMotion(state,now,position,nativeVelocity)
    if not state.Position then
        state.Position,state.At,state.FreshAt=position,now,now
        state.Velocity=nativeVelocity or Vector3.zero
        return state.Velocity
    end
    local elapsed=now-state.At
    if elapsed<0 or elapsed>0.25 or (position-state.Position).Magnitude>24 then
        state.Position,state.At,state.FreshAt=position,now,now
        state.Velocity,state.Measured=nil,nil
        state.Discontinuous=true
        return nil
    end
    if elapsed>=1/60 then
        local delta=position-state.Position
        if delta.Magnitude>0.03 then
            local measured=delta/elapsed
            state.Measured=measured.Magnitude<=240 and measured or nil
            state.FreshAt=now
        elseif now-(state.FreshAt or now)>0.08 then state.Measured=nil end
        state.Position,state.At=position,now
    end
    local native=nativeVelocity or Vector3.zero
    local measured=state.Measured
    local velocity=native
    -- Recent observed movement covers non-physical replication. A direction
    -- change uses the newest native direction immediately instead of smoothing it away.
    if measured and now-state.FreshAt<=0.08 then
        if native.Magnitude<5 then velocity=measured
        elseif measured.Magnitude>1 and native.Unit:Dot(measured.Unit)>=0.5 then
            velocity=native*0.75+measured*0.25
        end
    end
    if velocity.Magnitude>240 then state.Discontinuous=true;state.Velocity=nil;return nil end
    state.Discontinuous=false
    state.Velocity=velocity
    return velocity
end

local function missCategory(reason,attempt)
    if attempt then
        if attempt.ReadinessUncertain then return "readiness_uncertain" end
        if attempt.TransportLate then return "late_transport" end
        if not attempt.OnTime then return "late_dispatch" end
        if attempt.Position and attempt.TargetPosition and attempt.Speed
            and attempt.Position<attempt.TargetPosition-attempt.Speed*0.025 then return "early_dispatch" end
        return "timing_unconfirmed"
    end
    reason=tostring(reason or "unknown")
    if reason=="range" or reason:find("trajectory",1,true)or reason:find("facing",1,true)
        or reason:find("moving away",1,true)or reason:find("wall",1,true)then return "geometry" end
    if reason:find("gap",1,true)or reason:find("unavailable",1,true)
        or reason:find("sheathed",1,true)or reason:find("unready",1,true)then return "readiness" end
    if reason=="late" or reason=="no track" or reason=="late cue" then return "late_detection" end
    return "unresolved"
end

local function classifyDamageAttempt(attempt,hitPosition)
    if not attempt or attempt.Diagnosed then return nil end
    attempt.Diagnosed=true
    if not attempt.ReadinessUncertain and not attempt.Approach and not attempt.Projectile
        and type(hitPosition)=="number" and type(attempt.Position)=="number"
        and type(attempt.Speed)=="number" and attempt.Speed>0 then
        local elapsed=(hitPosition-attempt.Position)/attempt.Speed
        local outbound=(attempt.Ping or 0)*0.5+(attempt.Jitter or 0)
        attempt.TransportLate=elapsed>=0 and elapsed<outbound+0.015
    end
    return missCategory(nil,attempt)
end

local function applyTimingFailureEvidence(entry,category,attempt)
    if category~="late_transport" or not attempt.OnTime or attempt.ReadinessUncertain
        or attempt.Approach or attempt.Projectile then entry.LateFailureStreak=0;return false end
    entry.LateFailureStreak=(entry.LateFailureStreak or 0)+1
    if entry.LateFailureStreak<3 then return false end
    entry.LateFailureStreak=0
    local old=entry.TimingMissBias or 0
    entry.TimingMissBias=math.min(0.035,old+0.005)
    return entry.TimingMissBias~=old
end
-- END RESPONSE CORE

-- END LATENCY CORE

local global = getgenv()
if global.__PotassiumAutoParry and type(global.__PotassiumAutoParry.Stop) == "function" then
    pcall(function()
        global.__PotassiumAutoParry:Stop()
    end)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")

local localPlayer = Players.LocalPlayer
while not localPlayer do
    task.wait(0.1)
    localPlayer = Players.LocalPlayer
end
local live = workspace:WaitForChild("Live")
local events = ReplicatedStorage:WaitForChild("EVENTS")
local blockRemote = events:WaitForChild("Block")
assert(live and blockRemote and blockRemote:IsA("RemoteEvent"), "Auto parry: game combat objects unavailable")

-- BEGIN SHARED PARTY FILTER
-- BEGIN PARTY MEMBERS
local function readPartyMembers(parties,selfName)
    local members,ids={},{}
    if not parties then return members,ids end
    for _,party in ipairs(parties:GetChildren()) do
        local folder=party:FindFirstChild("Members")
        if folder and folder:FindFirstChild(selfName) then
            ids[#ids+1]=party.Name
            for _,member in ipairs(folder:GetChildren()) do members[member.Name]=true end
        end
    end
    return members,ids
end
-- END PARTY MEMBERS
local function acquirePartyFilter()
    local shared=getgenv()
    local service=shared.__PotassiumPartyFilter
    if not service or service.Version~=1 or service.Stopped then
        if service and service.Stop then service:Stop() end
        local storage=game:GetService("ReplicatedStorage")
        local players=game:GetService("Players")
        service={Version=1,References=0,Members={},PartyIds={},RootConnections={},Dirty=true}
        shared.__PotassiumPartyFilter=service
        function service:Refresh()
            if self.Stopped then return end
            local state=storage:FindFirstChild("State")
            local root=state and state:FindFirstChild("Parties")
            if root~=self.Root then
                for _,connection in ipairs(self.RootConnections) do connection:Disconnect() end
                table.clear(self.RootConnections)
                self.Root=root
                if root then
                    local function changed() self.Dirty=true end
                    self.RootConnections[1]=root.DescendantAdded:Connect(changed)
                    self.RootConnections[2]=root.DescendantRemoving:Connect(changed)
                end
            end
            local mine=players.LocalPlayer
            self.Members,self.PartyIds=readPartyMembers(root,mine and mine.Name or "")
            self.Ready=root~=nil
            self.Dirty=false
        end
        function service:IsPlayer(who)
            if self.Stopped or not who then return false end
            if self.Dirty then self:Refresh() end
            return self.Members[who.Name]==true
        end
        function service:IsCharacter(character)
            return character~=nil and self:IsPlayer(players:GetPlayerFromCharacter(character)) or false
        end
        function service:Stop()
            if self.Stopped then return end
            self.Stopped=true
            if self.Heartbeat then self.Heartbeat:Disconnect() end
            for _,connection in ipairs(self.RootConnections) do connection:Disconnect() end
            table.clear(self.RootConnections)
            if shared.__PotassiumPartyFilter==self then shared.__PotassiumPartyFilter=nil end
        end
        local elapsed=0
        service.Heartbeat=game:GetService("RunService").Heartbeat:Connect(function(dt)
            elapsed+=dt
            if service.Dirty or elapsed>=0.5 then elapsed=0;service:Refresh() end
        end)
        service:Refresh()
    end
    service.References+=1
    local released=false
    local function release()
        if released then return end
        released=true
        service.References-=1
        if service.References<=0 then service:Stop() end
    end
    return service,release
end
local partyFilter,releasePartyFilter=acquirePartyFilter()
-- END SHARED PARTY FILTER

local controller = {
    Build = "specter-combat-ranged-arrival-v2",
    PartyFilter = partyFilter,
    Running = true,
    Enabled = config.Enabled,
    AlwaysOn = config.AlwaysOn,
    AutoDashEnabled = true,
    Connections = {},
    Pending = {},
    LastParry = -math.huge,
    LastDash = -math.huge,
    HandledCasts = setmetatable({}, { __mode = "k" }),
    CancelledAt = setmetatable({}, { __mode = "k" }),
    ConfirmedFeints = setmetatable({}, { __mode = "k" }),
    FeintSoundWatches = {},
    DashJobs = {},
    LastOrbitTurn = -1,
    LastGunCue = setmetatable({}, { __mode = "k" }),
    Attempts = {},
    RecentSkillTracks = {},
    RecentSwings = {},
    SampledTracks = setmetatable({}, { __mode = "k" }),
    PlayTokens = setmetatable({}, { __mode = "k" }),
    Learned = {},
    LearningRejections = {Counts={},Recent={}},
    -- Verified markers for the base assets; other style variants load once.
    ApproachWindows = {
        ["137849748189124"] = {Start = 0.316666663, End = 0.533333361},
        ["110459686571998"] = {Start = 0.300000012, End = 0.633333325},
    },
    LearningDirty = false,
    LastLearningSave = os.clock(),
    LearningSaveQueued = false,
    LastTrackSample = -math.huge,
    PingSeconds = 0.10,
    PingJitterSeconds = 0,
    Latency = {},
    LastInputAt = -math.huge,
    LastOwnAttackAt = -math.huge,
    ObserverWatches = {},
    SoundWatches = {},
    BdaCueWatches = {},
    FleshSlamRetreats = setmetatable({}, { __mode = "k" }),
    PerilousCues = setmetatable({}, { __mode = "k" }),
    TimingHistory = {},
    LastPingRead = -math.huge,
    Stats = { mappedSkills = 0, mappedAttackAnimations = 0, mappedGuns = 0, mappedDashMoves = 0, learningSamples = 0, learnedReady = 0, learnedDash = 0, learnedCues = 0, learnedConfirmed = 0, learningRejected = 0, dashRequests = 0, dashStarts = 0, wouldDash = 0, cues = 0, componentCues = 0, gunCues = 0, blockSends = 0, componentBlockSends = 0, gunBlockSends = 0, confirmedParries = 0, confirmedAfterSend = 0, confirmedGunParries = 0, wouldParry = 0, cancelled = 0, skipped = {} },
    LastAttempt = nil,
}
controller.Version=AP_VERSION
controller.ResponseArbiter=newResponseArbiter()
controller.ResponseDiagnostics={Counts={},Recent={}}
global.__PotassiumAutoParry = controller
controller.Stats.timingCalibrations = 0
controller.Stats.npcTempoSamples = 0
controller.Stats.fleshSlamImmediateRequests = 0
controller.Stats.ambiguousParryEvents = 0
controller.Stats.pingSamples = 0
controller.Stats.pingReads = 0
controller.Stats.observerSamples = 0
controller.Stats.observerReady = 0
controller.Stats.observerRejected = 0
controller.Stats.perilousCues = 0
controller.Stats.perilousOverrides = 0
controller.Stats.orbitCompleted = 0
controller.Stats.lungeSamples = 0
controller.Stats.liveLearningUpdates = 0
controller.Stats.predictiveDodgeRequests = 0
controller.Stats.predictiveDodgeStarts = 0
controller.Stats.airSwingsFiltered = 0
controller.Stats.feintsCancelled = 0
controller.Stats.dashFailures = 0
controller.Stats.movementFaults = 0
controller.Stats.temariRequests = 0
controller.Stats.temariRedirects = 0
controller.Stats.temariParryEvents = 0
controller.Stats.temariErrors = 0
controller.Stats.temariRetries = 0

-- BEGIN NATIVE SETTINGS CACHE
local function ensureNativeSettings(folder,loader)
    if not folder then return false,"native helper folder unavailable"end
    local ok,shared=pcall(loader,folder)
    if not ok or type(shared)~="table"then return false,"native helper table unavailable"end
    local current=rawget(shared,"GetSetting")
    if type(current)=="function"then return true,shared end
    -- SharedFunctions.__index caches {} when a nested require fails while
    -- the game is loading. Load the real child directly and validate it;
    -- never replace a valid function or install a fabricated fallback.
    local module=folder:FindFirstChild("GetSetting")
    if not module then return false,"native bind reader unavailable"end
    local loaded,value=pcall(loader,module)
    if not loaded or type(value)~="function"then return false,"native bind reader not ready"end
    if type(rawget(shared,"GetSetting"))~="function"then rawset(shared,"GetSetting",value)end
    return true,shared
end
-- END NATIVE SETTINGS CACHE


function controller:RepairNativeSettings()
    local folder=ReplicatedStorage:FindFirstChild("SharedFunctions")
    local ok,shared=ensureNativeSettings(folder,require)
    self.NativeSettingsReady=ok
    self.NativeSettingsError=not ok and shared or nil
    return ok
end
controller:RepairNativeSettings()
local nativeSettingsElapsed=0
table.insert(controller.Connections,RunService.Heartbeat:Connect(function(dt)
    nativeSettingsElapsed+=dt
    if nativeSettingsElapsed<1 or controller.NativeSettingsBusy then return end
    nativeSettingsElapsed=0
    controller.NativeSettingsBusy=true
    task.spawn(function()
        if controller.Running then pcall(controller.RepairNativeSettings,controller)end
        controller.NativeSettingsBusy=false
    end)
end))

-- BEGIN MOVEMENT HELPERS
local function prepareMovementHelpers(folder, loader)
    local ok, shared = pcall(loader, folder)
    if not ok or type(shared) ~= "table" then return false, "movement helper table unavailable" end
    local replacements = {}
    for _, name in ipairs({"IsDead", "IsNotStunned", "IsProp", "CanBeHit", "GetCombatTags", "GetActualMaxHealth"}) do
        if type(rawget(shared, name)) ~= "function" then
            local module = folder:FindFirstChild(name)
            if not module then return false, "missing movement helper: " .. name end
            local loaded, value = pcall(loader, module)
            if not loaded or type(value) ~= "function" then
                return false, "could not load movement helper: " .. name
            end
            replacements[name] = value
        end
    end
    -- Require direct children before entering the game's lazy __index loader.
    -- That loader caches {} if a nested require fails inside a frame callback.
    for name, value in pairs(replacements) do
        if type(rawget(shared, name)) ~= "function" then rawset(shared, name, value) end
    end
    return true
end
-- END MOVEMENT HELPERS

controller.MovementHelpersReady, controller.MovementError = prepareMovementHelpers(
    ReplicatedStorage:WaitForChild("SharedFunctions"), require)
if not controller.MovementHelpersReady then warn("Auto dash paused:", controller.MovementError) end

function controller:Stop()
    if self.ResponseArbiter then self.ResponseArbiter:Clear()end
    self.Running = false
    if self.SettingsRelease then self.SettingsRelease() end
    if self.FinishOrbit then self:FinishOrbit("controller stopped", false) end
    for _, watch in pairs(self.ObserverWatches) do
        for _, connection in ipairs(watch.Connections) do connection:Disconnect() end
    end
    table.clear(self.ObserverWatches)
    for _, watch in pairs(self.SoundWatches) do
        for _, connection in ipairs(watch.Connections) do connection:Disconnect() end
    end
    table.clear(self.SoundWatches)
    for _,watch in pairs(self.FeintSoundWatches) do
        for _,connection in ipairs(watch.Connections) do connection:Disconnect() end
    end
    table.clear(self.FeintSoundWatches)
    table.clear(self.ConfirmedFeints)
    for _,watch in pairs(self.BdaCueWatches) do
        for _,connection in ipairs(watch.Connections) do connection:Disconnect() end
    end
    table.clear(self.BdaCueWatches)
    table.clear(self.FleshSlamRetreats)
    table.clear(self.PerilousCues)
    if type(self.SaveLearning) == "function" then
        self:SaveLearning()
    end
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    table.clear(self.Connections)
    table.clear(self.Pending)
    table.clear(self.HandledCasts)
    table.clear(self.CancelledAt)
    self.TemariState = nil
    if self.ReleaseRangedSources then self.ReleaseRangedSources() end
    if self.ClearRanged then self.ClearRanged() end
    if global.__PotassiumAutoParry == self then
        global.__PotassiumAutoParry = nil
    end
    releasePartyFilter()
    print("Auto parry stopped")
end


controller.Config=config
if suiteSettings then
    controller.SettingsRelease=suiteSettings:Subscribe("combat",function(v)
        applySuiteCombat(v)
        controller.Enabled=v.CombatEnabled
        controller.AutoDashEnabled=v.AutoDash and not controller.LastDashError
        controller.AlwaysOn=false
        if not controller.Enabled then
            table.clear(controller.Pending)
            if controller.FinishOrbit then controller:FinishOrbit("disabled",false) end
        elseif not v.AutoDash and controller.FinishOrbit then controller:FinishOrbit("dodging disabled",false) end
    end)
end

-- These times come from the current skill animation assets' StartTrail markers.
-- Charged Strike is omitted: the game's component data says it breaks parries.
local componentStart = {
    ["Rising Vertical Slash"] = 0.233,
    ["Low Sweep"] = 0.117,
    ["Blade Screen"] = 0.283,
    ["Razor Slash"] = 0.267,
    ["Surface Slash"] = 0.300,
    ["Vertical Slash"] = 0.267,
    ["Thrust"] = 0.100,
    ["Right Blade Sweep"] = 0.233,
    ["Dashing Strike"] = 0.200,
    ["Reverse Deflecting Slash"] = 0.200,
    ["Deflecting Slash"] = 0.200,
    ["Shifting Thrust"] = 0.117,
    ["Right Ascending Slash"] = 0.150,
    ["Left Ascending Slash"] = 0.150,
    ["Horizontal Cut"] = 0.317,
    ["Leap Cut"] = 0.117,
    ["Dashing Vertical Strike"] = 0.267,
    ["Bisection"] = 0.167,
    ["Left Blade Sweep"] = 0.200,
    ["Dashing Draw"] = 0.317,
    ["Fancy Draw"] = 0.000,
    ["Wheelcut"] = 0.017,
    ["Skyscraper"] = 0.283,
    ["Whirling Rising Slash"] = 0.033,
    ["360° Slash"] = 0.367,
    ["Cleave"] = 0.250,
}
-- BEGIN COMPONENT MOVEMENT DATA
local componentGeometry = {}
do
    local info = ReplicatedStorage:FindFirstChild("Info")
    local module = info and info:FindFirstChild("Components")
    local ok, definitions = false, nil
    if module then ok, definitions = pcall(require, module) end
    if ok and type(definitions) == "table" then
        for name, definition in pairs(definitions) do
            if type(definition) == "table" and typeof(definition.Hitbox) == "Vector3" then
                componentGeometry[name] = definition.Hitbox
                movementComponents[name] = definition.Movement == true
            end
        end
    end
end

-- END COMPONENT MOVEMENT DATA

-- These assets have no hit marker. Times are observed track positions when
-- nearby damage or a parry registered; the controller applies ping lead below.
local observedAttackTime = {
    -- Blood Grab opening: three isolated NPC samples at phase 0.450,
    -- then a confirmed parry on this exact animation (123848808479074).
    -- ScytheGrab's later damage phase is a separate animation/profile.
    ["ScytheGrab1"] = 0.450,
    ["Kick"] = 0.372,
    ["PuncturingStab"] = 0.312,
    ["Scratch1"] = 0.304,
    ["Scratch2"] = 0.308,
    ["Smash"] = 0.395,
    ["Sweep1"] = 0.316,
    ["Sweep2"] = 0.316,
    ["Sweep3"] = 0.316,
}
-- BEGIN RETREAT RESPONSE
-- Response preferences, not claims that these moves are unparryable.
local function retreatResponse(name, group)
    if group ~= "Skills" and group ~= "NPCAnimPacks" then return nil end
    -- Obi Spike's ground-start cue gives time to create distance before its
    -- delayed slam. This is movement away from the area, not an iframe claim.
    if group == "Skills" and (name == "ObiGroundStart" or name == "Obi Spike") then
        return {Name = name, StartTrail = 0, Retreat = true, RetreatOnCue = true,
            Range = config.LearningDistance or 25}
    end
    -- Dream/Enmu Flesh Slam: both attacker phases use retreat. EnmuGrabbed
    -- belongs to the victim and is deliberately absent from this override.
    if group == "Skills" and (name == "EnmuGrab1" or name == "EnmuGrab2"
        or name == "Flesh Slam" or name == "FleshSlam") then
        return {Name = name, StartTrail = 0, Retreat = true, RetreatOnCue = true,
            FleshSlam = true, Range = config.LearningDistance or 25}
    end
    if name == "Smash" then
        return {Name = name, StartTrail = 0.395, Retreat = true, RetreatOnCue = false,
            Range = config.LearningDistance or 25}
    end
    if name == "ChargeRoar" or name == "ChargeRoarUseSpinMoveAnim"
        or name == "ChargeFocusedRoar" or name == "Full AOE Roar"
        or name == "Roar" or name == "FocusedRoar" then
        return {Name = name, StartTrail = 0, Retreat = true, RetreatOnCue = true,
            Range = config.LearningDistance or 25}
    end
end
-- END RETREAT RESPONSE
-- The component description explicitly says this move breaks ordinary parries.
local knownDashTime = {
    ["Charged Strike"] = 0.583,
}
local knownDashIdTime = {
    ["93768214650846"] = 0.617, -- Whip Blade Charged Strike marker.
    ["84790596028656"] = 0.650, -- Axe and Flail Charged Strike marker.
}
-- Game move data says this skill cannot be manually parried. Its timing has
-- no animation marker, so the learner gathers clean hit timings before dashing.
local knownUnparryable = {
    ["Shadow Strike"] = true,
    ["Charged Strike"] = true,
    ["Charged Stike"] = true, -- Asset typo; this override has no hit marker.
}
local learningNameExclusions = {
    "reload", "idle", "walk", "block", "parry", "victim",
    "pose", "heal", "equip", "sheath",
}
local function canLearnName(name)
    if name == "Obi Spike" then
        return false
    end
    local lower = name:lower()
    if lower == "run" or lower == "dash" or lower == "hold" then
        return false
    end
    for _, fragment in ipairs(learningNameExclusions) do
        if lower:find(fragment, 1, true) then
            return false
        end
    end
    return true
end
local componentById = {}
local gunShootIds = {}
local knownDashById = {}
local animationNamesById = {}
local function learningKey(id, name)
    return id .. "|" .. name
end
local function resolvedAnimationName(id, animation)
    local names = id and animationNamesById[id]
    if not names then
        return nil
    end
    if animation and names[animation.Name] then
        return animation.Name, names[animation.Name]
    end
    return names._unique, names._unique and names[names._unique] or nil
end
function controller:GetLearningStatus(id,name)
    local names=animationNamesById[id]
    local resolved=resolvedAnimationName(id,name and {Name=name} or nil)
    local entry=resolved and self.Learned[learningKey(id,resolved)]
    return {Id=id,Name=resolved,Recognized=resolved~=nil,Ambiguous=names~=nil and not resolved,
        Active=entry and entry.Active==true or false,Samples=entry and #entry.Samples or 0,
        Observed=entry and #(entry.ObservedSamples or {}) or 0,Source=entry and entry.Source,
        LearningEnabled=config.LearningEnabled,UseLearnedTimings=config.UseLearnedTimings~=false,
        TemporaryRetreat=adaptiveRetreatActive(entry,os.clock(),config.AdaptiveDodgeFallback and config.LearningEnabled),
        RetreatSeconds=entry and math.max(0,(entry.RetreatUntil or 0)-os.clock()) or 0}
end
local refreshSavedSkill
local syncPendingLearning
local animationsRoot = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animations")
local skills = animationsRoot:WaitForChild("Skills")
local learningGroups = {
    Skills = true, NPCAnimPacks = true, Combat = true,
    StyleAnimOverrides = true, Boss = true, Yoriichi_Doll = true,
    Enmu = true, Wolf = true, Dragons = true, ["Dream Demon"] = true,
    ["Dream Demon Arm"] = true, ShoulderBash = true, FinalForms = true,
    GyokkoFish = true,
}
local watchedSkillAnimations = setmetatable({}, { __mode = "k" })
-- BEGIN ANIMATION ID ALIASES
local function animationLearningIds(animation)
    local ids,seen={},{}
    local function add(value)
        if type(value)~="string" and type(value)~="number" then return end
        local id=tostring(value):match("%d+")
        if id and #id<=18 and not seen[id] then seen[id]=true;ids[#ids+1]=id end
    end
    add(animation.AnimationId)
    add(animation:GetAttribute("ID"))
    add(animation:GetAttribute("ID2"))
    return ids
end
-- END ANIMATION ID ALIASES
local function mapSkill(animation)
    if not animation:IsA("Animation") then
        return
    end
    local group = animation
    while group.Parent and group.Parent ~= animationsRoot do
        group = group.Parent
    end
    if group.Parent ~= animationsRoot or not learningGroups[group.Name] then
        return
    end
    local groupName = group.Name
    local name = animation.Name
    local isSkillAsset = groupName == "Skills"
    local markerComponent = (groupName == "StyleAnimOverrides" or isSkillAsset)
        and (componentStart[name] ~= nil or movementComponents[name] == true)
    local primaryId = animation.AnimationId:match("%d+")
    local retreat = retreatResponse(name, groupName)
    local startTime = isSkillAsset and (componentStart[name] or observedAttackTime[name]) or nil
    if retreat then startTime = retreat.StartTrail end
    local dashTime = (isSkillAsset and knownDashTime[name]) or (primaryId and knownDashIdTime[primaryId])
    local isGun = isSkillAsset and (name == "BreathlessShoot1" or name == "BreathlessShoot2")
    if startTime == nil and dashTime == nil and not isGun
        and not canLearnName(name) then
        return
    end
    if not watchedSkillAnimations[animation] then
        watchedSkillAnimations[animation] = true
        table.insert(controller.Connections, animation:GetPropertyChangedSignal("AnimationId"):Connect(function()
            mapSkill(animation)
        end))
        table.insert(controller.Connections, animation.AttributeChanged:Connect(function(attribute)
            if attribute=="ID" or attribute=="ID2" then mapSkill(animation) end
        end))
    end
    for _,id in ipairs(animationLearningIds(animation)) do
    local names = animationNamesById[id]
    if not names then
        names = { _count = 0 }
        animationNamesById[id] = names
        controller.Stats.mappedAttackAnimations += 1
    end
    if not names[name] then
        names[name] = groupName
        names._count += 1
        names._unique = names._count == 1 and name or nil
    end
    if (startTime ~= nil or markerComponent) and id==primaryId then
        if not componentById[id] then
            controller.Stats.mappedSkills += 1
        end
        -- A style variant must use its own markers, never the base clip's time.
        componentById[id] = retreat or { Name = name, StartTrail = startTime,
            MarkerComponent = markerComponent }
    elseif isGun then
        if not gunShootIds[id] then
            controller.Stats.mappedGuns += 1
        end
        gunShootIds[id] = true
    elseif dashTime and id==primaryId then
        if not knownDashById[id] then
            controller.Stats.mappedDashMoves += 1
        end
        knownDashById[id] = { Name = name, StartTrail = dashTime, Range = 17 }
    end
    if refreshSavedSkill then
        refreshSavedSkill(id)
    end
    end
end
for _, animation in ipairs(skills:GetDescendants()) do
    mapSkill(animation)
end
for _, animation in ipairs(animationsRoot:GetDescendants()) do
    if not animation:IsDescendantOf(skills) then
        mapSkill(animation)
    end
end
table.insert(controller.Connections, animationsRoot.DescendantAdded:Connect(mapSkill))

local function log(...)
    if config.Debug then
        print("[Auto parry]", ...)
    end
end

local function timingDiagnostic(kind, attack, fields)
    local row = fields or {}
    row.At, row.Kind = os.clock(), kind
    if attack then
        row.Id = attack.Id
        row.Name = attack.Name
        row.Enemy = attack.Character and attack.Character.Name
    end
    local history = controller.TimingHistory
    history[#history + 1] = row
    if #history > 128 then table.remove(history, 1) end
end

-- BEGIN LEARNING REJECTION DIAGNOSTICS
function controller:NoteResponseMiss(attack,reason,attempt,kind)
    local diagnostics=self.ResponseDiagnostics
    local category=missCategory(reason,attempt)
    diagnostics.Counts[category]=(diagnostics.Counts[category] or 0)+1
    local row={At=os.clock(),Kind=kind or "expired cue",Category=category,Reason=reason,
        Name=attack and attack.Name or attempt and attempt.MoveName,
        Id=attack and attack.Id,Enemy=attack and attack.Character and attack.Character.Name or attempt and attempt.Enemy}
    diagnostics.Recent[#diagnostics.Recent+1]=row
    if #diagnostics.Recent>64 then table.remove(diagnostics.Recent,1)end
    timingDiagnostic("response diagnosis",attack,table.clone(row))
    return category
end

local function recordLearningRejection(reason,info,position)
    local diagnostics=controller.LearningRejections
    diagnostics.Counts[reason]=math.min((diagnostics.Counts[reason] or 0)+1,1000000000)
    local row={At=os.time(),Reason=reason,Name=info and info.Name,Id=info and info.Id}
    if type(position)=="number" and position==position and math.abs(position)<math.huge then row.Position=position end
    local recent=diagnostics.Recent
    if #recent>=64 then table.remove(recent,1) end
    recent[#recent+1]=row
    controller.Stats.learningRejected+=1
    controller.LearningDirty=true
    if config.Debug then print("Auto parry LEARNING SKIPPED",row.Name or "unknown attack",reason) end
end
local function restoreLearningRejections(saved)
    if type(saved)~="table" then return end
    if type(saved.Counts)=="table" then
        local count=0
        for reason,value in pairs(saved.Counts) do
            if count>=32 then break end
            if type(reason)=="string" and #reason<=96 and type(value)=="number" and value==value and value>=0 and value<math.huge then
                controller.LearningRejections.Counts[reason]=math.min(math.floor(value),1000000000);count+=1
            end
        end
    end
    if type(saved.Recent)=="table" then
        for index=math.max(1,#saved.Recent-63),#saved.Recent do
            local raw=saved.Recent[index]
            if type(raw)=="table" and type(raw.Reason)=="string" and #raw.Reason<=96 then
                local row={Reason=raw.Reason}
                for _,key in ipairs({"Name","Id"}) do
                    if type(raw[key])=="string" and #raw[key]<=96 then row[key]=raw[key] end
                end
                for _,key in ipairs({"At","Position"}) do
                    if type(raw[key])=="number" and raw[key]==raw[key] and math.abs(raw[key])<math.huge then row[key]=raw[key] end
                end
                controller.LearningRejections.Recent[#controller.LearningRejections.Recent+1]=row
            end
        end
    end
end
-- END LEARNING REJECTION DIAGNOSTICS

local learningFile = "potassium_auto_parry_learning_universe_" .. tostring(game.GameId) .. ".json"
controller.LearningFile = learningFile
local function finite(number, minimum, maximum)
    return type(number) == "number" and number == number
        and number >= minimum and number <= maximum
end

local function refreshLearned(id, entry)
    local wasActive = entry.Active == true
    entry.Active = false
    entry.Source = nil
    local names = animationNamesById[id]
    local mapped = componentById[id] and componentById[id].Name == entry.Name
    local knownDash = knownDashById[id] and knownDashById[id].Name == entry.Name
    if not entry.Disabled and names and names[entry.Name]
        and not mapped and not gunShootIds[id] and not knownDash then
        local choice = chooseLearningTiming(entry.Samples, entry.ObservedSamples,
            config.LearningMinSamples, config.ObserverMinSamples,
            config.LearningMaxSpread, config.ObserverMaxSpread)
        if choice then
            entry.Impact, entry.Source = choice.Impact, choice.Source
            entry.Range = choice.Source == "observed" and config.ParryDistance
                or math.clamp(math.max(choice.MaxDistance + 2.5,
                    config.ParryDistance), config.ParryDistance, 28)
            entry.Active = true
        end
    end
    if entry.Active and not wasActive then
        controller.Stats.learnedReady += 1
        print("Auto parry LEARNED", entry.Group or "ATTACK", entry.Name,
            "at", entry.Impact, "range", entry.Range,
            "response", entry.Mode == "dash" and "DASH" or "PARRY",
            "source", entry.Source)
    elseif wasActive and not entry.Active then
        controller.Stats.learnedReady -= 1
    end
    local dashCount, observerCount = 0, 0
    for _, learned in pairs(controller.Learned) do
        if learned.Active and learned.Source == "observed" then observerCount += 1 end
        local known = componentById[learned.Id]
        if (learned.Active or (known and known.Name == learned.Name))
            and learned.Mode == "dash" then
            dashCount += 1
        end
    end
    controller.Stats.learnedDash = dashCount
    controller.Stats.observerReady = observerCount
    if syncPendingLearning then syncPendingLearning(entry) end
end
refreshSavedSkill = function(id)
    for _, entry in pairs(controller.Learned) do
        if entry.Id == id then
            refreshLearned(id, entry)
        end
    end
end

local function ensureLearningEntry(id, name)
    local key = learningKey(id, name)
    local entry = controller.Learned[key]
    if entry then
        return entry
    end
    local count = 0
    for _ in pairs(controller.Learned) do
        count += 1
    end
    if count >= 1000 then
        return nil
    end
    entry = {
        Id = id, Name = name, Samples = {}, ObservedSamples = {}, Confirmed = 0,
        Failures = 0, Disabled = false,
        Mode = knownUnparryable[name] and "dash" or "parry",
    }
    controller.Learned[key] = entry
    return entry
end

function controller:SaveLearning()
    if not self.LearningDirty then
        return
    end
    self.LastLearningSave = os.clock()
    if type(writefile) ~= "function" then
        return
    end
    local moves = {}
    for key, entry in pairs(self.Learned) do
        moves[key] = {
            id = entry.Id,
            name = entry.Name,
            group = entry.Group,
            samples = entry.Samples,
            observed = entry.ObservedSamples,
            movement = entry.MovementSamples,
            approach_end = entry.ApproachContactEnd,
            confirmed = entry.Confirmed,
            failures = entry.Failures,
            timing = entry.Timing,
            npc_tempo = entry.NpcTempo,
            timing_miss_bias = entry.TimingMissBias,
            disabled = entry.Disabled,
            mode = entry.Mode,
        }
    end
    local ok, err = pcall(function()
        writefile(learningFile, HttpService:JSONEncode({ version = 5,
            universeId = game.GameId, moves = moves, diagnostics = self.LearningRejections }))
    end)
    if ok then
        self.LearningDirty = false
        self.LastLearningSave = os.clock()
    else
        warn("Auto parry learning save failed:", err)
    end
end

if config.LearningEnabled and type(readfile) == "function"
    and type(isfile) == "function" then
    local sources = {}
    local migrated = false
    if isfile(learningFile) then
        table.insert(sources, learningFile)
    else
        migrated = true
        local found = {}
        if type(listfiles) == "function" then
            local okList, paths = pcall(listfiles, ".")
            if okList and type(paths) == "table" then
                for _, path in ipairs(paths) do
                    local name = tostring(path):match("[^/\\]+$")
                    if name and name:match("^potassium_auto_parry_learning_%d+%.json$")
                        and not found[name] then
                        found[name] = true
                        table.insert(sources, name)
                    end
                end
            end
        end
        local currentPlaceFile = "potassium_auto_parry_learning_"
            .. tostring(game.PlaceId) .. ".json"
        if not found[currentPlaceFile] and isfile(currentPlaceFile) then
            table.insert(sources, currentPlaceFile)
        end
    end
    local count = 0
    for _, source in ipairs(sources) do
        local ok, saved = pcall(function()
            return HttpService:JSONDecode(readfile(source))
        end)
        local valid = ok and type(saved) == "table" and type(saved.moves) == "table"
            and (((saved.version == 3 or saved.version == 4 or saved.version == 5)
                    and saved.universeId == game.GameId)
                or ((saved.version == 1 or saved.version == 2)
                    and type(saved.placeId) == "number"))
        if valid then
            if source==learningFile then restoreLearningRejections(saved.diagnostics) end
            for key, raw in pairs(saved.moves) do
                local id = saved.version == 1 and key
                    or (type(raw) == "table" and raw.id)
                if type(id) == "string" and id:match("^%d+$") and #id <= 18
                    and type(raw) == "table" and type(raw.name) == "string"
                    and #raw.name <= 80 and type(raw.samples) == "table"
                    and (saved.version == 1 or key == learningKey(id, raw.name)) then
                    local moveKey = learningKey(id, raw.name)
                    local entry = controller.Learned[moveKey]
                    if not entry and count < 1000 then
                        entry = {
                            Id = id, Name = raw.name, Samples = {}, ObservedSamples = {}, Confirmed = 0,
                            Failures = 0, Disabled = false, Mode = "parry",
                        }
                        controller.Learned[moveKey] = entry
                        count += 1
                    end
                    if entry then
                        local names = animationNamesById[id]
                        entry.Group = type(raw.group) == "string" and #raw.group <= 40
                            and raw.group or (names and names[raw.name] or entry.Group)
                        entry.Confirmed = math.clamp(entry.Confirmed
                            + (tonumber(raw.confirmed) or 0), 0, 1000)
                        entry.Failures = math.clamp(entry.Failures
                            + (tonumber(raw.failures) or 0), 0, 1000)
                        entry.Disabled = entry.Disabled or raw.disabled == true
                        if raw.mode == "dash" then
                            entry.Mode = "dash"
                        end
                        if finite(raw.timing_miss_bias,0,0.035)then entry.TimingMissBias=raw.timing_miss_bias end
                        local timing = raw.timing
                        local tempo=raw.npc_tempo
                        if entry.Group=="NPCAnimPacks" and entry.Name:match("^Swing %d+$")
                            and type(tempo)=="table" and finite(tempo.Phase,0.08,0.7)
                            and finite(tempo.Windup,0.05,5) and finite(tempo.Release,0.05,10)
                            and tempo.Release>tempo.Windup*1.2 and finite(tempo.Samples,1,100000) then
                            entry.NpcTempo={Phase=tempo.Phase,Windup=tempo.Windup,
                                Release=tempo.Release,Samples=math.floor(tempo.Samples)}
                        end
                        if type(timing) == "table" and timing.Version == 2 and finite(timing.Extra, -0.06, 0.10)
                            and finite(timing.Anchor, 0, 3)
                            and finite(timing.Samples, 1, 100000) then
                            entry.Timing = { Version = 2, Extra = timing.Extra, Anchor = timing.Anchor,
                                Samples = math.floor(timing.Samples) }
                        elseif timing ~= nil then
                            -- Old calibration included accumulating frame overshoot.
                            controller.LearningDirty = true
                        end
                        for _, sample in ipairs(raw.samples) do
                            if type(sample) == "table" and finite(sample.p, 0.05, 2.5)
                                and finite(sample.d, 0, config.LearningDistance)
                                and (sample.k == "hit" or sample.k == "manual" or sample.k == "parry") then
                                if #entry.Samples >= 12 then
                                    table.remove(entry.Samples, 1)
                                    controller.Stats.learningSamples -= 1
                                end
                                table.insert(entry.Samples, { p = sample.p, d = sample.d,
                                    k = sample.k,
                                    r = finite(sample.r, 0.001, 2) and sample.r or nil,
                                    v = finite(sample.v, 0.01, 10) and sample.v or nil })
                                controller.Stats.learningSamples += 1
                            end
                        end
                        if type(raw.observed) == "table" then
                            for _, sample in ipairs(raw.observed) do
                                if type(sample) == "table" and finite(sample.p, 0.08, 2.5)
                                    and finite(sample.d, 0, config.LearningDistance)
                                    and (sample.k == "observer_hit" or sample.k == "observer_parry") then
                                    if #entry.ObservedSamples >= 12 then table.remove(entry.ObservedSamples, 1) end
                                    table.insert(entry.ObservedSamples, {p=sample.p,d=sample.d,k=sample.k,
                                        r=finite(sample.r,0.001,2) and sample.r or nil,
                                        v=finite(sample.v,0.01,10) and sample.v or nil})
                                    controller.Stats.observerSamples += 1
                                end
                            end
                        end
                        if type(raw.movement) == "table" then
                            entry.MovementSamples = entry.MovementSamples or {}
                            for _, moving in ipairs(raw.movement) do
                                if type(moving) == "boolean" then
                                    if #entry.MovementSamples >= 8 then table.remove(entry.MovementSamples,1) end
                                    entry.MovementSamples[#entry.MovementSamples+1] = moving
                                end
                            end
                            entry.Approach = hasLungeEvidence(entry.MovementSamples)
                        end
                        if finite(raw.approach_end,0.05,2.5) then
                            entry.ApproachContactEnd = math.max(entry.ApproachContactEnd or 0,raw.approach_end)
                        end
                    end
                end
            end
        end
    end
    for _, entry in pairs(controller.Learned) do
        local previousMode = entry.Mode
        if entry.Confirmed > 0 then
            entry.Mode = "parry"
        elseif knownUnparryable[entry.Name] then
            entry.Mode = "dash"
        else
            -- A missed block does not prove that a move cannot be parried.
            entry.Mode = "parry"
        end
        if entry.Mode ~= previousMode then controller.LearningDirty = true end
        refreshLearned(entry.Id, entry)
    end
    if migrated and count > 0 then
        controller.LearningDirty = true
        controller:SaveLearning()
        print("Auto parry migrated", count, "learned moves across places")
    end
end

local okTeleport, teleportSignal = pcall(function()
    return localPlayer.OnTeleport
end)
if okTeleport and teleportSignal then
    table.insert(controller.Connections, teleportSignal:Connect(function()
        controller:SaveLearning()
    end))
end

local observeUnknown
-- BEGIN LUNGE EVIDENCE
local function recordApproachEvidence(info, entry, position)
    local motion = info.Motion
    if info.MotionRecorded or not motion or motion.Invalid
        or (motion.ObservedTime or 0) < 0.12 then return end
    info.MotionRecorded = true
    local samples = entry.MovementSamples or {}
    entry.MovementSamples = samples
    if #samples>=8 then table.remove(samples,1) end
    samples[#samples+1] = motion.Lunged == true
    local before = entry.Approach == true
    entry.Approach = hasLungeEvidence(samples)
    if motion.Lunged and finite(position,0.05,2.5) then
        entry.ApproachContactEnd = math.max(entry.ApproachContactEnd or 0,position)
    end
    controller.Stats.lungeSamples += 1
    controller.LearningDirty = true
    if entry.Approach and not before then
        print("Auto parry LEARNED LUNGE", entry.Name, "approach tracking enabled")
    end
    if syncPendingLearning then syncPendingLearning(entry) end
end
-- END LUNGE EVIDENCE

local localAnimators = setmetatable({}, {__mode="k"})
local function watchOwnAnimator(animator)
    if localAnimators[animator] then return end
    localAnimators[animator] = true
    table.insert(controller.Connections, animator.AnimationPlayed:Connect(function(track)
        local animation = track.Animation
        local id = animation and animation.AnimationId:match("%d+")
        -- RANGED SOURCE ATTRIBUTION: keep own launch evidence so an ownerless
        -- native ball cannot be misassigned to a nearby enemy's simultaneous swing.
        local name=resolvedAnimationName(id,animation)
        if name then
            controller.LastOwnAttackAt=os.clock()
            local character=localPlayer.Character
            local root=character and character:FindFirstChild("HumanoidRootPart")
            if root and controller.RegisterRangedCast then
                controller.RegisterRangedCast(character,root,id,name,track,track,os.clock())
            end
        end
    end))
end
local watchedLocalCharacters = setmetatable({}, { __mode = "k" })
local watchedLocalHumanoids = setmetatable({}, { __mode = "k" })
local function watchLocalHealth(humanoid)
    if watchedLocalHumanoids[humanoid] then
        return
    end
    watchedLocalHumanoids[humanoid] = true
    local previous = humanoid.Health
    table.insert(controller.Connections, humanoid.HealthChanged:Connect(function(health)
        local damage = previous - health
        previous = health
        if controller.Running and damage > 0 then
            timingDiagnostic("damage observed", nil, { Damage = damage, Health = health })
        end
        if controller.Running and config.LearningEnabled and damage >= 5 and observeUnknown then
            observeUnknown("hit")
        end
    end))
end
local function watchLocalParries(character)
    if watchedLocalCharacters[character] then
        return
    end
    watchedLocalCharacters[character] = true
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("Animator") then watchOwnAnimator(descendant) end
    end
    table.insert(controller.Connections, character.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("Animator") then watchOwnAnimator(descendant) end
    end))
    table.insert(controller.Connections, character.ChildAdded:Connect(function(child)
        if child:IsA("Humanoid") then
            watchLocalHealth(child)
        end
        if child.Name ~= "DidParry" then
            return
        end
        if workspace:GetAttribute("ActiveBladeBall") == true then
            controller.Stats.temariParryEvents += 1
            local state = controller.TemariState
            if state and state.Sent then state.Confirmed = true end
            return
        end
        controller.Stats.confirmedParries += 1
        local now = os.clock()
        local attempt, reason = selectParryAttempt(controller.Attempts, now,
            character, controller.LastInputAt)
        if attempt and partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(attempt.EnemyCharacter)) then
            attempt, reason = nil, "party member"
        end
        if character:FindFirstChild("MoveParry") or character:FindFirstChild("MinorMoveParry") then
            attempt, reason = nil, "game move parry frames"
        end
        if attempt then
                attempt.Confirmed = true
                controller.Stats.confirmedAfterSend += 1
                if attempt.Gun then
                    controller.Stats.confirmedGunParries += 1
                end
                if attempt.LearnedKey then
                    local learned = controller.Learned[attempt.LearnedKey]
                    if learned then
                        for _, info in ipairs(controller.RecentSkillTracks) do
                            if info.Track == attempt.Track and info.PlayToken == attempt.PlayToken then
                                recordApproachEvidence(info,learned,info.Track.TimePosition)
                                break
                            end
                        end
                        if learned.RetreatUntil or learned.RetreatFailures then clearAdaptiveRetreat(learned) end
                        learned.Confirmed += 1
                        learned.Failures = 0
                        controller.LearningDirty = true
                        controller.Stats.learnedConfirmed += 1
                        if learned.Source == "observed" and attempt.Track.IsPlaying
                            and attempt.PlayToken == controller.PlayTokens[attempt.Track]
                            and not controller.SampledTracks[attempt.Track] then
                            local position = attempt.Track.TimePosition
                            if validLearningPosition(position,attempt.Track.Length) then
                                if #learned.Samples >= 12 then table.remove(learned.Samples, 1) end
                                table.insert(learned.Samples, {p=position,d=attempt.Distance,k="parry",
                                    r=controller.PingSeconds,v=attempt.Track.Speed})
                                controller.SampledTracks[attempt.Track] = true
                                controller.Stats.learningSamples += 1
                                refreshLearned(learned.Id, learned)
                            end
                        end
                        local timing = confirmedTiming(learned.Timing, attempt)
                        if timing then
                            learned.Timing = timing
                            learned.TimingMissBias=nil;learned.LateFailureStreak=nil
                            controller.Stats.timingCalibrations += 1
                        end
                    end
                end
                timingDiagnostic("parry match", nil, { Id = attempt.LearnedKey,
                    Enemy = attempt.Enemy, PingMs = attempt.Ping * 1000 })
                print("Auto parry PARRY MATCH", attempt.Kind, attempt.MoveName or "attack",
                    "from", attempt.Enemy, "at", attempt.Distance, "studs")
                return
        end
        controller.Stats.ambiguousParryEvents += 1
        timingDiagnostic("unassigned parry event", nil, { Reason = reason })
        if config.LearningEnabled and observeUnknown
            and now - controller.LastInputAt < 0.25
            and reason ~= "game move parry frames" then
            observeUnknown("manual")
        end
        log("parry without matching script send")
    end))
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        watchLocalHealth(humanoid)
    end
end
table.insert(controller.Connections, localPlayer.CharacterAdded:Connect(watchLocalParries))
if localPlayer.Character then
    watchLocalParries(localPlayer.Character)
end

local function readPing()
    -- Data Ping includes replication queues, which matter for a remote parry.
    local ok, milliseconds = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    local seconds, source
    if ok and type(milliseconds) == "number" and milliseconds > 0 then
        seconds, source = milliseconds / 1000, "Data Ping"
    else
        local okNetwork, network = pcall(function()
            return localPlayer:GetNetworkPing()
        end)
        if okNetwork then seconds, source = network, "Network Ping" end
    end
    local now = os.clock()
    if updateLatencyEstimate(controller.Latency, seconds, now, source) then
        controller.Stats.pingSamples += 1
    end
    controller.PingSeconds = latestLatency(controller.Latency)
    controller.PingJitterSeconds = liveJitter(controller.Latency, now)
    if config.PingCompensation==false then controller.PingSeconds,controller.PingJitterSeconds=0,0 end
    controller.LastPingRead = now
    controller.Stats.pingReads += 1
end

local function firstTime(value)
    if type(value) == "number" then
        return value
    end
    if type(value) == "table" then
        for _, entry in ipairs(value) do
            if type(entry) == "number" then
                return entry
            end
        end
    end
    return nil
end

local function findTrack(attack)
    local humanoid = attack.Character:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        return nil
    end
    local newest
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        local animation = track.Animation
        local id = animation and animation.AnimationId:match("%d+")
        if id == attack.Id and track.IsPlaying then
            if not newest or track.TimePosition < newest.TimePosition then
                newest = track
            end
        end
    end
    return newest
end

-- BEGIN PERILOUS CUES
-- Captured on both NPC heavy variants: Perilious (8649690928) starts with
-- SwingHeavy. Pair it to this play only; never rewrite the learned move mode.
local perilousHeavyIds = { ["12471770267"] = true, ["12934568935"] = true }

local function applyPerilousCue(attack)
    if config.GuardbreakDodge==false then return false end
    if not controller.Running or not controller.Enabled or not attack.Component
        or not perilousHeavyIds[attack.Id] or attack.Name ~= "SwingHeavy"
        or not attack.Track then return false end
    local token = attack.PlayToken
    if token ~= controller.PlayTokens[attack.Track] then return false end
    local cue = controller.PerilousCues[attack.Character]
    if not perilousCueMatches(cue, attack.FirstSeen, token, os.clock()) then return false end
    cue.Token = token
    if attack.Perilous then return true end
    attack.Dash, attack.Perilous = true, true
    controller.Stats.perilousOverrides += 1
    timingDiagnostic("perilous heavy", attack, { SoundId = "8649690928" })
    if config.AnnounceTracking then
        print("Auto dash PERILOUS HEAVY", attack.Name, "from", attack.Character.Name)
    end
    return true
end

local function watchPerilousSound(sound)
    if not sound:IsA("Sound") or sound.SoundId:match("%d+") ~= "8649690928"
        or not sound:IsDescendantOf(live) or controller.SoundWatches[sound] then return end
    local watch = { Connections = {}, LastPlay = -math.huge }
    controller.SoundWatches[sound] = watch
    local function onPlayed()
        if not controller.Running or not controller.Enabled then return end
        local now = os.clock()
        if now - watch.LastPlay < 0.05 then return end
        watch.LastPlay = now
        local character = sound.Parent
        while character and character ~= live do
            if character:IsA("Model") and character:FindFirstChildOfClass("Humanoid") then break end
            character = character.Parent
        end
        if not character or character == live or character == localPlayer.Character
            or (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(character)))
            or not character:IsDescendantOf(live) then return end
        local root = character:FindFirstChild("HumanoidRootPart")
        local mine = localPlayer.Character
        local myRoot = mine and mine:FindFirstChild("HumanoidRootPart")
        if not root or not myRoot or (root.Position - myRoot.Position).Magnitude > config.WatchDistance then return end
        local elapsed = sound.TimePosition / math.max(sound.PlaybackSpeed, 0.01)
        if elapsed > 0.25 then return end
        -- The sound arrived one event before AnimationPlayed in both captures.
        -- Retain it briefly so either replication order produces the same result.
        controller.PerilousCues[character] = { At = now - elapsed }
        controller.Stats.perilousCues += 1
        for _, attack in pairs(controller.Pending) do
            if attack.Character == character then applyPerilousCue(attack) end
        end
    end
    watch.Connections[1] = sound.Played:Connect(onPlayed)
    watch.Connections[2] = sound.AncestryChanged:Connect(function()
        if not sound:IsDescendantOf(live) then
            for _, connection in ipairs(watch.Connections) do connection:Disconnect() end
            controller.SoundWatches[sound] = nil
        end
    end)
    if sound.IsPlaying then onPlayed() end
end
-- END PERILOUS CUES

-- BEGIN APPROACH MARKERS
local function requestApproachWindow(id)
    local cached = controller.ApproachWindows[id]
    if cached then return cached end
    cached = { Loading = true }
    controller.ApproachWindows[id] = cached
    task.spawn(function()
        local ok, sequence = pcall(KeyframeSequenceProvider.GetKeyframeSequenceAsync,
            KeyframeSequenceProvider, "rbxassetid://" .. id)
        if ok then
            local starts, ends = {}, {}
            for _, frame in ipairs(sequence:GetKeyframes()) do
                for _, marker in ipairs(frame:GetMarkers()) do
                    if marker.Name == "StartTrail" then starts[#starts + 1] = frame.Time end
                    if marker.Name == "EndTrail" then ends[#ends + 1] = frame.Time end
                end
            end
            table.sort(starts)
            table.sort(ends)
            if starts[1] then
                for _, finish in ipairs(ends) do
                    if finish > starts[1] then
                        cached.Start, cached.End = starts[1], finish
                        break
                    end
                end
            end
            sequence:Destroy()
        end
        cached.Loading = false
    end)
    return cached
end
-- END APPROACH MARKERS

-- BEGIN OBSERVER CONTEXT
local function getObserverContext()
    local mine = localPlayer.Character
    local camera = workspace.CurrentCamera
    local subject = camera and camera.CameraSubject
    local target
    if subject and subject:IsA("Humanoid") then
        target = subject.Parent
    elseif subject and subject:IsA("BasePart") then
        target = subject:FindFirstAncestorOfClass("Model")
    end
    if target and target ~= mine and target:IsDescendantOf(live) then
        if config.SpectatorLearning==false then return nil,true end
        local root = target:FindFirstChild("HumanoidRootPart")
        if root then return root.Position, true end
        return camera.CFrame.Position, true
    end
    local root = mine and mine:FindFirstChild("HumanoidRootPart")
    local humanoid = mine and mine:FindFirstChildOfClass("Humanoid")
    local spectatorTagged = false
    if mine and mine:FindFirstChild("Disabled") then
        for _, child in ipairs(mine:GetChildren()) do
            if child.Name == "Disabled" and child:GetAttribute("Spectator") then
                spectatorTagged = true
                break
            end
        end
    end
    if root and humanoid and humanoid.Health > 0 and not spectatorTagged then
        return root.Position, false
    end
    if config.SpectatorLearning==false then return nil,true end
    return camera and camera.CFrame.Position or nil, true
end
controller.GetObserverContext = getObserverContext
-- END OBSERVER CONTEXT

-- BEGIN LIVE LEARNING UPDATES
syncPendingLearning = function(entry)
    if not controller.Running then return end
    local key=learningKey(entry.Id,entry.Name)
    local mapped=componentById[entry.Id]
    if mapped and mapped.Name~=entry.Name then mapped=nil end
    mapped=mapped or retreatResponse(entry.Name,entry.Group)
    local knownDash=knownDashById[entry.Id]
    if knownDash and knownDash.Name~=entry.Name then knownDash=nil end
    for binding,attack in pairs(controller.Pending) do
        if attack.Component and attack.LearnKey==key then
            local fallback=adaptiveRetreatActive(entry,os.clock(),config.AdaptiveDodgeFallback and config.LearningEnabled)
            if (entry.Disabled or not entry.Active) and not mapped and not knownDash and not attack.Perilous and not fallback then
                controller.Pending[binding]=nil
            else
                local oldImpact,oldRange,oldDash,oldApproach,oldEnd=attack.StartTrail,
                    attack.MaxDistance,attack.Dash,attack.Approach,attack.EndTrail
                -- Curated markers remain authoritative. Learned timings are
                -- refreshed in place without creating another cast or send.
                if entry.Active and not mapped and not knownDash then attack.StartTrail=entry.Impact end
                attack.AdaptiveFallbackOnly=not entry.Active and not mapped and not knownDash and fallback or false
                if attack.AdaptiveFallbackOnly then attack.StartTrail=entry.RetreatImpact end
                attack.Learned=entry.Active==true
                attack.SideDodge=isSideDodgeMove(entry.Name)
                attack.Dash=attack.SideDodge or attack.Perilous==true or knownDash~=nil or entry.Mode=="dash"
                    or (mapped and mapped.Retreat==true) or false
                attack.Retreat=not attack.SideDodge and mapped and mapped.Retreat==true or false
                attack.RetreatOnCue=mapped and mapped.RetreatOnCue==true or false
                attack.Approach=isApproachMove(entry.Name,entry.Approach)
                attack.MarkerComponent=mapped and mapped.MarkerComponent==true or false
                local _,range=getMoveRanges(entry.Name,
                    knownDash and knownDash.Range or (entry.Active and entry.Range),entry.Approach)
                if attack.Retreat then range=math.max(range,mapped.Range or config.ParryDistance) end
                attack.MaxDistance=range
                local window=(attack.Approach or attack.MarkerComponent) and requestApproachWindow(entry.Id)
                if window and window.Start then attack.StartTrail=window.Start
                elseif attack.MarkerComponent then
                    attack.StartTrail=mapped.StartTrail or (entry.Active and entry.Impact or nil)
                end
                attack.EndTrail=window and window.End or (attack.Approach and entry.ApproachContactEnd or nil)
                if attack.StartTrail~=oldImpact or attack.MaxDistance~=oldRange
                    or attack.Dash~=oldDash or attack.Approach~=oldApproach or attack.EndTrail~=oldEnd then
                    controller.Stats.liveLearningUpdates+=1
                end
            end
        end
    end
end
-- END LIVE LEARNING UPDATES

local watchedAnimators = setmetatable({}, { __mode = "k" })
local triggerGun
local triggerFleshSlamRetreat
local function watchAnimator(animator)
    if watchedAnimators[animator] then
        return
    end
    local humanoid = animator.Parent
    local character = humanoid and humanoid.Parent
    if not character or character == localPlayer.Character
        or not character:IsDescendantOf(live) then
        return
    end
    watchedAnimators[animator] = true
    table.insert(controller.Connections, animator.AnimationPlayed:Connect(function(track)
        if not controller.Running or character == localPlayer.Character
            or not character:IsDescendantOf(live) then
            return
        end
        local animation = track.Animation
        local id = animation and animation.AnimationId:match("%d+")
        local name, group = resolvedAnimationName(id, animation)
        local npcMelee=group=="NPCAnimPacks" and name and name:match("^Swing %d+$")~=nil
            and Players:GetPlayerFromCharacter(character)==nil
        local playToken = {}
        controller.PlayTokens[track] = playToken
        controller.SampledTracks[track] = nil
        local myCharacter = localPlayer.Character
        local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
        local root = character:FindFirstChild("HumanoidRootPart")
        if not root then
            return
        end
        if controller.RegisterRangedCast then
            controller.RegisterRangedCast(character,root,id,name,track,playToken,os.clock())
        end
        -- Ally launches are retained for ownership only; combat/learning still ignore them.
        if partyFilter and config.PartyCheck~=false and partyFilter:IsCharacter(character)then return end
        local observerPosition, spectating = getObserverContext()
        local distance = myRoot and (root.Position - myRoot.Position).Magnitude or math.huge
        local observerDistance = observerPosition and (root.Position - observerPosition).Magnitude or math.huge
        if config.LearningEnabled and name
            and observerDistance <= math.max(config.LearningStartDistance, config.ObserverDistance) then
            local recent = controller.RecentSkillTracks
            local info = {
                Track = track, Character = character, Root = root,
                Id = id, Name = name, Key = learningKey(id, name),
                PlayToken = playToken,
                Group = group, IsNPC = Players:GetPlayerFromCharacter(character) == nil,
                Started = os.clock(),
                LastPosition = 0,
                NpcTempoTrack = npcMelee and {} or nil,
                HadSkillState = character:FindFirstChild("UsingSkill") ~= nil
                    or character:FindFirstChild("MoveKey") ~= nil
                    or character:FindFirstChild("BDAMove") ~= nil,
            }
            if canLearnName(name) and motionNameEligible(name) then
                info.Motion = { Samples = {}, Started = info.Started,
                    StartPosition = root.Position, Forward = root.CFrame.LookVector,
                    AllowFastStart = info.HadSkillState }
            end
            table.insert(recent, info)
            track.Stopped:Once(function()
                if controller.Running then
                    info.StoppedAt = os.clock()
                    info.StoppedPosition = math.max(track.TimePosition, info.LastPosition)
                end
            end)
            if #recent > 192 then
                table.remove(recent, 1)
            end
        end
        if not controller.Enabled or spectating or not myRoot
            or not responseEnabled(name) or not responseActorAllowed(character,Players,localPlayer.Character) then
            return
        end
        if controller.IsRangedAnimation and controller.IsRangedAnimation(id,name) then
            return -- Its release is not its impact; native projectile arrival owns the response.
        end
        if id and claimMeleeCue(controller.Pending, character, id, track, playToken, os.clock()) then
            return -- The matching FX cue owns this cast regardless of arrival order.
        end
        if id and gunShootIds[id] then
            triggerGun(character, track)
            return
        end
        local key = name and learningKey(id, name)
        local learned = key and controller.Learned[key]
        local learnedActive = config.UseLearnedTimings~=false and learned and learned.Active
        local knownDash = id and knownDashById[id]
        if knownDash and knownDash.Name ~= name then
            knownDash = nil
        end
        local mapped = id and componentById[id]
        if mapped and mapped.Name ~= name then
            mapped = nil
        end
        mapped = mapped or retreatResponse(name, group)
        local dashOverride = learned and learned.Mode == "dash"
            and (learnedActive or mapped)
        local component = id and (mapped or knownDash or (learnedActive and {
            Name = learned.Name, StartTrail = learned.Impact,
        }))
        local fallbackOnly=false
        if not component and adaptiveRetreatActive(learned,os.clock(),config.AdaptiveDodgeFallback and config.LearningEnabled) then
            component={Name=learned.Name,StartTrail=learned.RetreatImpact}
            fallbackOnly=true
        end
        if not component then
            return
        end
        local watchDistance, parryDistance = getMoveRanges(component.Name,
            knownDash and knownDash.Range or (learnedActive and learned.Range or nil),
            learned and learned.Approach)
        if component.Retreat then
            parryDistance = math.max(parryDistance, component.Range or config.ParryDistance)
        end
        if distance > watchDistance then
            return
        end
        local approach = isApproachMove(component.Name, learned and learned.Approach)
        local approachWindow = (approach or component.MarkerComponent) and requestApproachWindow(id)
        controller.Stats.componentCues += 1
        if learnedActive then
            controller.Stats.learnedCues += 1
        end
        controller.Pending[track] = {
            Character = character,
            Root = root,
            Id = id,
            LearnKey = key,
            PlayToken = playToken,
            Name = component.Name,
            StartTrail = approachWindow and approachWindow.Start or component.StartTrail
                or (learnedActive and learned.Impact or nil),
            Approach = approach,
            MarkerComponent = component.MarkerComponent == true,
            EndTrail = approachWindow and approachWindow.End
                or (approach and learned and learned.ApproachContactEnd or nil),
            FirstSeen = os.clock(),
            Track = track,
            Component = true,
            Learned = learnedActive or false,
            AdaptiveFallbackOnly = fallbackOnly,
            NpcMelee = npcMelee == true,
            Dash = isSideDodgeMove(component.Name) or component.Retreat == true or knownDash ~= nil or dashOverride or false,
            SideDodge = isSideDodgeMove(component.Name),
            Retreat = not isSideDodgeMove(component.Name) and component.Retreat == true,
            RetreatOnCue = component.RetreatOnCue == true,
            MaxDistance = parryDistance,
        }
        applyPerilousCue(controller.Pending[track])
        if component.FleshSlam and triggerFleshSlamRetreat
            and triggerFleshSlamRetreat(character,"animation") then
            controller.HandledCasts[track]=playToken
            controller.Pending[track]=nil
        end
        if config.AnnounceTracking then
            local category = knownDash and "AUTO DASH"
                or mapped and "COMP"
                or group == "Combat" and "M1/ATTACK"
                or group == "Skills" and "BDA/SKILL"
                or "NPC/BOSS ATTACK"
            print("Auto parry TRACKED", category, component.Name,
                "from", character.Name, "at", math.floor(distance * 10) / 10, "studs")
        end
        log(knownDash and "known dash cue" or "component cue", character.Name, component.Name)
    end))
end

-- BEGIN PARRY READINESS
local function canParry()
    local character = localPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not root or not humanoid or humanoid.Health <= 0 then
        return nil, "no character"
    end
    -- Match PlayerControls.GetCombatTool and its ToggleEquip state. The combat
    -- Tool can remain in the Backpack while the actual weapon is drawn.
    local backpack = localPlayer:FindFirstChildOfClass("Backpack")
    local combat = (backpack and backpack:FindFirstChild("Combat"))
        or character:FindFirstChild("Combat")
    if config.ParryWhileSheathed~=true and (not combat or combat:GetAttribute("ToolEquipped") ~= true) then
        return nil, "weapon sheathed"
    end
    if controller.NativeCanAct then
        local ok,allowed=pcall(controller.NativeCanAct)
        if ok and allowed==false then return nil,"native combat unavailable" end
    end
    -- Native PlayerControls.Block checks CanAct (an alive character), not
    -- Stun/Disabled tags. Let the server decide whether this input succeeds.
    return root
end
-- END PARRY READINESS

-- Reuse the game's actual readiness method. A missing client-side cooldown
-- is unknown, not an invented fixed lockout after an M1 or dash.
do
    local nativeControls,lastProbe=nil,-math.huge
    controller.NativeCanAct=function()
        local now=os.clock()
        if not nativeControls and now-lastProbe>=0.5 then
            lastProbe=now
            local folder=ReplicatedStorage.Assets.Misc:FindFirstChild("PlayerScriptsAutoLoad")
            local module=folder and folder:FindFirstChild("PlayerControls")
            if module then
                local ok,value=pcall(require,module)
                if ok and type(value)=="table"then nativeControls=value end
            end
        end
        if nativeControls and nativeControls.player==localPlayer
            and nativeControls.character==localPlayer.Character and type(nativeControls.CanAct)=="function" then
            return nativeControls:CanAct()
        end
        return nil
    end
    local sharedFunctions
    controller.IsManualParryInput=function(input)
        if not sharedFunctions then
            local module=ReplicatedStorage:FindFirstChild("SharedFunctions")
            if module then
                local ok,value=pcall(require,module)
                if ok and type(value)=="table"then sharedFunctions=value end
            end
        end
        local shared=sharedFunctions
        if shared and type(shared.GetSetting)=="function" and type(shared.HotkeyHandler)=="table"
            and type(shared.HotkeyHandler.Matches)=="function"then
            local ok,value=pcall(function()
                return shared.HotkeyHandler.Matches(input,shared.GetSetting(localPlayer,"Block/Parry"))
            end)
            if ok and type(value)=="boolean"then return value end
        end
        return input.KeyCode==Enum.KeyCode.F or input.KeyCode==Enum.KeyCode.ButtonL1
    end
    controller.CaptureReadiness=function()
        local character=localPlayer.Character
        local snapshot={}
        if not character then return snapshot end
        for _,name in ipairs({"Stun","NoStun","Disabled","PauseCharacter","isDashing","Blocking","MoveParry","MinorMoveParry"})do
            snapshot[name]=character:FindFirstChild(name)~=nil
        end
        snapshot.Uncertain=(snapshot.Stun and not snapshot.NoStun)or snapshot.Disabled or snapshot.PauseCharacter
        return snapshot
    end
end

-- BEGIN ORBIT DASH
local function flatUnit(vector, fallback)
    local flat = Vector3.new(vector.X, 0, vector.Z)
    return flat.Magnitude > 0.001 and flat.Unit or fallback
end

local function orbitDirection(offset, radius, turn)
    local radial = flatUnit(offset, Vector3.new(0, 0, -1))
    local tangent = Vector3.new(-radial.Z, 0, radial.X) * turn
    local distance = Vector3.new(offset.X, 0, offset.Z).Magnitude
    -- Spiral inward when starting farther away; never add to native speed.
    local correction = math.clamp((radius - distance) / math.max(radius, 1), -0.9, 0.75)
    return (tangent + radial * correction).Unit
end

local function preferredOrbitTurn(offset, enemyForward, previous)
    local radial = flatUnit(offset, Vector3.new(0, 0, -1))
    local rear = -flatUnit(enemyForward, Vector3.new(0, 0, -1))
    local tangent = Vector3.new(-radial.Z, 0, radial.X)
    local score = tangent:Dot(rear)
    if math.abs(score) < 0.05 then return -previous end
    return score > 0 and 1 or -1
end

local function orbitLook(direction, nativeSide)
    if nativeSide == "Back" then return -direction end
    if nativeSide == "Front" then return direction end
    local look = Vector3.new(direction.Z, 0, -direction.X)
    return nativeSide == "Right" and look or -look
end

local function reachedRear(offset, enemyForward, radius)
    local distance = Vector3.new(offset.X, 0, offset.Z).Magnitude
    return distance > 0.01 and distance <= radius + 1.5
        and flatUnit(offset, Vector3.new(0, 0, -1)):Dot(
            -flatUnit(enemyForward, Vector3.new(0, 0, -1))) >= math.cos(math.rad(30))
end

function controller:FinishOrbit(reason, stopMotion)
    local state = self.ActiveDash
    if not state then return end
    self.ActiveDash = nil
    if stopMotion and state.Velocity and state.Velocity.Parent == state.Root then
        state.Velocity:Destroy()
    end
    if state.Humanoid.Parent == state.Character then
        state.Humanoid.AutoRotate = state.AutoRotate
    end
    state.RotationOwned = false
    self.Stats.lastOrbitReason = reason
    if reason == "reached rear" then self.Stats.orbitCompleted += 1 end
end

local function stepOrbit(deltaTime)
    local state = controller.ActiveDash
    if not state then return end
    local root, enemy = state.Root, state.EnemyRoot
    if not controller.Running or not controller.Enabled
        or localPlayer.Character ~= state.Character or not root.Parent
        or not enemy.Parent or not enemy:IsDescendantOf(live)
        or (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(enemy.Parent)))
        or state.Humanoid.Health <= 0 or os.clock() - state.Started > 1.5 then
        controller:FinishOrbit("interrupted", false)
        return
    end
    local velocity = root:FindFirstChild("dashvelocity")
    if not velocity then
        if state.Velocity or os.clock() - state.Started > 0.15 then
            controller:FinishOrbit("native dash ended", false)
        end
        return
    end
    if not velocity:IsA("BodyVelocity") or (state.Velocity and state.Velocity ~= velocity) then
        controller:FinishOrbit("dash replaced", false)
        return
    end
    state.Velocity = velocity
    state.Travelled += (root.Position - state.LastPosition).Magnitude
    state.LastPosition = root.Position
    local offset = root.Position - enemy.Position
    if offset.Magnitude > 35 then
        controller:FinishOrbit("target moved away", false)
        return
    end
    if not state.Retreat and not state.FixedDirection and state.Travelled >= 1
        and reachedRear(offset, enemy.CFrame.LookVector, state.Radius) then
        controller:FinishOrbit("reached rear", true)
        return
    end
    local speed = Vector3.new(velocity.Velocity.X, 0, velocity.Velocity.Z).Magnitude
    if speed <= 0.01 then return end
    local direction = (state.Retreat or state.FixedDirection) and state.Direction
        or orbitDirection(offset, state.Radius, state.Turn)
    if workspace:Raycast(root.Position, direction * math.max(2, speed * deltaTime + 1), state.RayParams) then
        controller:FinishOrbit("wall", true)
        return
    end
    -- The game's dash already follows character yaw. Keep its side animation,
    -- speed, lifetime, and cooldown, steering only this script's own dash.
    root.CFrame = CFrame.lookAt(root.Position, root.Position + orbitLook(direction, state.Side))
    velocity.Velocity = direction * speed + Vector3.new(0, velocity.Velocity.Y, 0)
end
-- END ORBIT DASH

-- BEGIN DASH DISPATCH
local function captureDashObjects(job)
    if job.Done then return end
    for _, parent in ipairs({job.Character, job.Root}) do
        for _, child in ipairs(parent:GetChildren()) do
            if not job.Before[child] and not job.Owned[child.Name]
                and ((parent == job.Character and (child.Name == "isDashing" or child.Name == "NoFootsteps"))
                    or (parent == job.Root and child.Name == "dashvelocity")) then
                job.Owned[child.Name] = child
            end
        end
    end
end

local function closeDashJob(job, failed)
    for _, connection in ipairs(job.Connections) do connection:Disconnect() end
    table.clear(job.Connections)
    if failed then
        -- Only remove objects captured from this call, never a later manual dash.
        for _, name in ipairs({"isDashing", "NoFootsteps", "dashvelocity"}) do
            local object = job.Owned[name]
            local parent = name == "dashvelocity" and job.Root or job.Character
            if object and object.Parent == parent then object:Destroy() end
        end
        if controller.ActiveDash == job then controller:FinishOrbit("dash failed", false) end
        if job.RotationOwned and job.Humanoid.Parent == job.Character then
            job.Humanoid.AutoRotate = job.AutoRotate
            job.RotationOwned = false
        end
    end
    job.Done = true
    controller.DashJobs[job] = nil
end

-- BEGIN MOVEMENT FAULT BARRIER
local function pauseAutomaticDash(reason)
    controller.AutoDashEnabled = false
    controller.LastDashError = tostring(reason)
    controller.Stats.movementFaults += 1
    if controller.FinishOrbit then pcall(controller.FinishOrbit, controller, "movement fault", false) end
    for job in pairs(controller.DashJobs) do
        if not job.Dispatched then pcall(closeDashJob, job, true) end
    end
    warn("Automatic dash paused; parry remains active:", reason)
end
-- END MOVEMENT FAULT BARRIER

local function dashAway(attack, myRoot)
    if partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(attack.Character)) then return false, "party member" end
    if controller.AutoDashEnabled == false then return false, "automatic dash paused" end
    if controller.MovementHelpersReady == false then
        return false, controller.MovementError or "movement helpers unavailable"
    end
    local controlsFolder = ReplicatedStorage.Assets.Misc:FindFirstChild("PlayerScriptsAutoLoad")
    local controlsModule = controlsFolder and controlsFolder:FindFirstChild("PlayerControls")
    if not controlsModule then
        return false, "dash controls unavailable"
    end
    local ok, controls = pcall(require, controlsModule)
    if not ok or type(controls) ~= "table" or controls.player ~= localPlayer
        or controls.character ~= localPlayer.Character or not controls.movement
        or not controls.movement.controller then
        return false, "dash controls unready"
    end
    local movement = controls.movement
    local canCheck, allowed = pcall(movement.controller.CanDash, movement.controller)
    if not canCheck then
        controller.MovementHelpersReady = false
        controller.MovementError = "native dash check error: " .. tostring(allowed)
        warn("Auto dash paused:", controller.MovementError)
        return false, controller.MovementError
    end
    if not allowed then
        -- NATIVE DASH READINESS SNAPSHOT: observe blockers without changing native readiness.
        if controller.TimingHistory then
            local character=localPlayer.Character
            local fields={}
            local signature={}
            for _,name in ipairs({"Stun","NoStun","Disabled","PauseCharacter","Floating","MovementImpaired","NoDash","isDashing","dashcdreset"}) do
                fields[name]=character and character:FindFirstChild(name)~=nil or false
                if fields[name] then signature[#signature+1]=name end
            end
            local states=character and character:FindFirstChild("States")
            local swingName=_G.MySwingingState
            local swing=type(swingName)=="string" and states and states:FindFirstChild(swingName)
            fields.Swinging=swing~=nil and swing~=false and swing.Value==true or false
            if fields.Swinging then signature[#signature+1]="Swinging"end
            local hum=character and character:FindFirstChildOfClass("Humanoid")
            fields.Seated=hum~=nil and hum.Sit==true
            if fields.Seated then signature[#signature+1]="Seated"end
            fields.ConfigPresent=character and character:FindFirstChild("Config")~=nil or false
            fields.StatesPresent=states~=nil
            local key=table.concat(signature,",")
            if attack.NativeReadinessSignature~=key then
                attack.NativeReadinessSignature=key
                controller.LastNativeDashBlockers=fields
                timingDiagnostic("native dash unavailable",attack,fields)
            end
        end
        return false, "dash unavailable"
    end
    if controller.ActiveDash or myRoot:FindFirstChild("dashvelocity") then
        return false, "dash already active"
    end
    local instant = localPlayer.Character:FindFirstChild("LightningDash") ~= nil
    local fixedLeft = attack.FixedSide == "Left"
    local retreat = attack.Retreat == true
    local offset = myRoot.Position - attack.Root.Position
    local radius = math.clamp(Vector3.new(offset.X, 0, offset.Z).Magnitude, 3.5, 5)
    local turn = preferredOrbitTurn(offset, attack.Root.CFrame.LookVector, controller.LastOrbitTurn)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local ignored = { live }
    for _, name in ipairs({ "Thrown", "Heads" }) do
        local folder = workspace:FindFirstChild(name)
        if folder then ignored[#ignored + 1] = folder end
    end
    rayParams.FilterDescendantsInstances = ignored
    rayParams.RespectCanCollide = true
    local function directionFor(selectedTurn)
        if fixedLeft then
            local camera=workspace.CurrentCamera
            return -flatUnit(camera and camera.CFrame.RightVector or myRoot.CFrame.RightVector,Vector3.new(1,0,0))
        end
        local direction = retreat and flatUnit(offset, -myRoot.CFrame.LookVector)
            or orbitDirection(offset, radius, selectedTurn)
        -- Instant lightning movement has no steerable interval. Preserve its
        -- normal camera-relative side dash instead of suppressing evasion.
        if instant and not retreat then
            local camera = workspace.CurrentCamera
            local right = flatUnit(camera and camera.CFrame.RightVector or myRoot.CFrame.RightVector,
                Vector3.new(1, 0, 0))
            direction = right * (right:Dot(direction) >= 0 and 1 or -1)
        end
        return direction
    end
    local direction = directionFor(turn)
    local camera = workspace.CurrentCamera
    local side = fixedLeft and "Left" or nil
    if retreat then
        side = "Back"
        if instant then
            -- Lightning dash uses camera-relative cardinal directions. Select
            -- the native direction that increases distance from this attacker.
            local frame = camera and camera.CFrame or myRoot.CFrame
            local forward = camera and flatUnit(myRoot.Position - frame.Position,
                flatUnit(frame.LookVector, myRoot.CFrame.LookVector)) or myRoot.CFrame.LookVector
            local right = flatUnit(frame.RightVector, myRoot.CFrame.RightVector)
            local best = -math.huge
            for _, candidate in ipairs({{"Back", -forward}, {"Front", forward},
                {"Left", -right}, {"Right", right}}) do
                local score = candidate[2]:Dot(direction)
                if score > best then best, side = score, candidate[1] end
            end
            direction = ({Back=-forward,Front=forward,Left=-right,Right=right})[side]
        end
    end
    if workspace:Raycast(myRoot.Position, direction * 6, rayParams) then
        if fixedLeft then return false, "left path blocked" end
        if retreat then return false, "retreat path blocked" end
        turn = -turn
        direction = directionFor(turn)
        if workspace:Raycast(myRoot.Position, direction * 6, rayParams) then
            return false, "both sides blocked"
        end
    end
    local sideBasis = instant and camera and camera.CFrame.RightVector or myRoot.CFrame.RightVector
    side = side or (sideBasis:Dot(direction) >= 0 and "Right" or "Left")
    local humanoid = localPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false, "no humanoid" end
    controller.LastOrbitTurn = turn
    local character = localPlayer.Character
    local state = { Character = character, Root = myRoot, Humanoid = humanoid,
        AutoRotate = humanoid.AutoRotate, Owned = {}, Connections = {},
        Before = {}, Started = os.clock(), Done = false, CaptureOpen = true,
        Predictive = attack.Predictive == true, Retreat = retreat, FixedDirection = fixedLeft, Direction = direction }
    for _, parent in ipairs({character, myRoot}) do
        for _, child in ipairs(parent:GetChildren()) do state.Before[child] = true end
    end
    controller.DashJobs[state] = true
    state.Connections[#state.Connections + 1] = character.ChildAdded:Connect(function(child)
        if state.CaptureOpen and (child.Name == "isDashing" or child.Name == "NoFootsteps") and not state.Owned[child.Name] then
            state.Owned[child.Name] = child
        end
    end)
    state.Connections[#state.Connections + 1] = myRoot.ChildAdded:Connect(function(child)
        if state.CaptureOpen and child.Name == "dashvelocity" and not state.Owned.dashvelocity then
            state.Owned.dashvelocity = child
        end
    end)
    if not instant then
        state.EnemyRoot, state.Radius, state.Turn, state.Side = attack.Root, radius, turn, side
        state.LastPosition, state.Travelled, state.RayParams = myRoot.Position, 0, rayParams
        state.RotationOwned = true
        controller.ActiveDash = state
        humanoid.AutoRotate = false
        myRoot.CFrame = CFrame.lookAt(myRoot.Position, myRoot.Position + orbitLook(direction, side))
    end
    controller.LastDash = os.clock()
    controller.Stats.dashRequests += 1
    if retreat then controller.Stats.retreatRequests = (controller.Stats.retreatRequests or 0) + 1 end
    state.Dispatched = true
    task.spawn(function()
        local success, err = pcall(movement.Dash, movement, side)
        if not success then
            state.Failed = true
            task.defer(function() closeDashJob(state, true) end)
            controller.Stats.dashFailures += 1
            controller.LastDashError = tostring(err)
            controller.MovementHelpersReady = false
            controller.MovementError = "native dash failed; automatic dash paused"
            pauseAutomaticDash(err)
            -- Restore any known lazy helper that failed during this native call.
            -- Keep automatic movement paused even if repair succeeds.
            prepareMovementHelpers(ReplicatedStorage:FindFirstChild("SharedFunctions"), require)
            warn("Auto dash failed:", err)
        else
            closeDashJob(state, false)
        end
    end)
    -- Snapshot before returning to the input loop, including deferred ChildAdded signals.
    captureDashObjects(state)
    state.CaptureOpen = false
    task.delay(0.06, function()
        if controller.Running and localPlayer.Character == character
            and not state.Failed and state.Owned.isDashing and state.Owned.isDashing.Parent == character then
            controller.Stats.dashStarts += 1
            if retreat then controller.Stats.retreatStarts = (controller.Stats.retreatStarts or 0) + 1 end
            if attack.Predictive then controller.Stats.predictiveDodgeStarts += 1 end
            print("Auto dash STARTED for", attack.Name, "from", attack.Character.Name,
                "direction", side, fixedLeft and "fixed left" or (retreat and "retreat away" or (instant and "instant side dash" or "arc toward rear")))
        end
    end)
    return true, side .. (fixedLeft and " fixed" or (retreat and " retreat" or (instant and " instant" or " arc")))
end
-- END DASH DISPATCH

-- BEGIN FLESH SLAM IMMEDIATE
triggerFleshSlamRetreat = function(character, cue)
    if config.FleshSlamDodge==false or not responseActorAllowed(character,Players,localPlayer.Character) then return false end
    if not controller.Running or not controller.Enabled or controller.AutoDashEnabled==false
        or not character or character==localPlayer.Character or not character:IsDescendantOf(live)
        or (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(character))) then return false end
    local _,spectating=getObserverContext()
    if spectating then return false end
    local mine=localPlayer.Character
    local myRoot=mine and mine:FindFirstChild("HumanoidRootPart")
    local humanoid=mine and mine:FindFirstChildOfClass("Humanoid")
    local root=character:FindFirstChild("HumanoidRootPart")
    if not myRoot or not root or not humanoid or humanoid.Health<=0 then return false end
    local distance=(myRoot.Position-root.Position).Magnitude
    if distance>config.LearningDistance then return false end
    local now=os.clock()
    local last=controller.FleshSlamRetreats[character]
    -- The use event and animation can describe the same cast. Suppress the
    -- second notification only inside the existing native dispatch gap.
    if last and now-last<config.MinDashGap then return true end
    if now-controller.LastDash<config.MinDashGap then return false end
    local attack={Character=character,Root=root,Name="Flesh Slam",Retreat=true,StartTrail=0,FirstSeen=now}
    local result={At=now,Enemy=character.Name,Cue=cue,Requested=false}
    controller.LastFleshSlamCue=result
    local function respond(proposal)
        local at=os.clock()
        if not controller.Running or not controller.Enabled or localPlayer.Character~=mine
            or at-now>0.25 or not root.Parent then return false end
        local fresh=mine:FindFirstChild("HumanoidRootPart")
        local hum=mine:FindFirstChildOfClass("Humanoid")
        if not fresh or not hum or hum.Health<=0
            or (fresh.Position-root.Position).Magnitude>config.LearningDistance then return false end
        if at-controller.LastDash<config.MinDashGap then return false end
        if config.DryRun then
            controller.Stats.wouldDash+=1;controller.LastDash=at;result.Requested=true;return true
        end
        local ok,dashed,reason=pcall(dashAway,attack,fresh)
        if not ok then pauseAutomaticDash(dashed);reason="automatic dash fault";dashed=false end
        if dashed and proposal then proposal.Committed=true end
        result.Requested=dashed==true;result.Reason=reason
        if not dashed then return false end
        controller.FleshSlamRetreats[character]=at
        controller.Stats.fleshSlamImmediateRequests+=1
        timingDiagnostic("Flesh Slam immediate retreat",attack,{Cue=cue,Distance=distance})
        return true
    end
    if controller.ResponseArbiter then
        controller.FleshSlamRetreats[character]=now
        result.Queued=true
        controller.ResponseArbiter:Offer({Key=attack,Source="Flesh Slam cue",Name=attack.Name,
            Persistent=true,ContactAt=now,DeadlineAt=now+0.25,Execute=respond})
        return true
    end
    return respond()
end
-- END FLESH SLAM IMMEDIATE

-- BEGIN PREDICTIVE DODGE
local function predictiveDodgeReason(now, position, speed, parryDeadline, attack)
    if controller.AutoDashEnabled == false or attack.Dash then return nil end
    local adaptive=adaptiveRetreatActive(controller.Learned[attack.LearnKey],now,
        config.AdaptiveDodgeFallback and config.LearningEnabled)
    if not config.PredictiveDodge and not adaptive then return nil end
    if type(speed) ~= "number" or speed <= 0 then return nil end
    local character = localPlayer.Character
    if not character then return nil end
    -- Existing protection is not a reason to spend a dash on a second response.
    for _, name in ipairs({"Parry", "PingParry", "MoveParry", "MinorMoveParry", "IFrames"}) do
        if character:FindFirstChild(name) then return nil end
    end
    local ready, reason = canParry()
    -- Sheathing is an intentional pause, not a failed parry that needs a dodge.
    if reason == "weapon sheathed" then return nil end
    if adaptive then return "temporary retreat after 3 unresolved attacks" end
    if not ready then return reason or "parry unavailable" end
    -- These tags can make a parry fail server-side, so try a native dodge if
    -- available; they must never suppress the normal F input as a fallback.
    for _, state in ipairs({"Stun", "Disabled"}) do
        if character:FindFirstChild(state) and not (state == "Stun" and character:FindFirstChild("NoStun")) then
            return state
        end
    end
    -- The script's send guard is not a game cooldown and must not spend a dash.
    return nil
end
-- END PREDICTIVE DODGE

local threatRay = RaycastParams.new()
threatRay.FilterType = Enum.RaycastFilterType.Exclude
threatRay.FilterDescendantsInstances = { live }
threatRay.RespectCanCollide = true
for _, name in ipairs({"Thrown", "Heads"}) do
    local folder = workspace:FindFirstChild(name)
    if folder then
        local ignored = threatRay.FilterDescendantsInstances
        ignored[#ignored + 1] = folder
        threatRay.FilterDescendantsInstances = ignored
    end
end

-- BEGIN THREAT FILTER
local function projectedThreat(offset, velocity, forward, horizon, reach, halfWidth, halfHeight, omni)
    local predicted = offset + velocity * horizon
    if math.abs(predicted.Y) > halfHeight then return false, "height" end
    local flat = Vector3.new(predicted.X, 0, predicted.Z)
    if flat.Magnitude > reach then return false, "range" end
    if omni then return true end
    local facing = Vector3.new(forward.X, 0, forward.Z)
    if facing.Magnitude < 0.01 then return false, "direction" end
    facing = facing.Unit
    if flat:Dot(facing) < -2.5 then return false, "facing away" end
    local side = Vector3.new(-facing.Z, 0, facing.X)
    if math.abs(flat:Dot(side)) > halfWidth then return false, "wide of target" end
    return true
end

-- Intersect the actual active animation window with the approaching hitbox.
-- Unlike an endpoint-only check this also catches a fast lunge that would
-- cross the player and pass beyond them within one network lead interval.
local function approachThreat(attack, myRoot, position, speed, reach)
    local root=attack.Root
    local offset=myRoot.Position-root.Position
    local motion=attack.MotionState
    if motion and motion.Discontinuous then return false,"unstable approach motion" end
    local enemyVelocity=motion and motion.Velocity or root.AssemblyLinearVelocity or Vector3.zero
    local velocity=(myRoot.AssemblyLinearVelocity or Vector3.zero)-enemyVelocity
    local horizon=math.min(attack.LeadSeconds or 0,config.ApproachPredictionMax or 0.25)
    local first=math.max(0,(attack.StartTrail-position)/speed)
    local last=math.min(horizon,((attack.EndTrail or attack.StartTrail)-position)/speed)
    if first>last then return false,"outside active approach window" end
    -- Reject discontinuities rather than extrapolating a teleport or fling.
    if velocity.Magnitude>240 then return false,"unstable approach velocity" end
    local flat=Vector3.new(offset.X,0,offset.Z)
    local travel=Vector3.new(velocity.X,0,velocity.Z)
    if flat:Dot(travel)>0 and flat.Magnitude>reach then return false,"moving away" end
    local aa=travel:Dot(travel)
    local bb=flat:Dot(travel)
    local cc=flat:Dot(flat)-reach*reach
    if aa<0.0001 then
        if cc>0 then return false,"range" end
    else
        local discriminant=bb*bb-aa*cc
        if discriminant<0 then return false,"trajectory misses" end
        local span=math.sqrt(discriminant)
        first=math.max(first,(-bb-span)/aa)
        last=math.min(last,(-bb+span)/aa)
    end
    local facing=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
    if facing.Magnitude<0.01 then return false,"direction" end
    facing=facing.Unit
    local side=Vector3.new(-facing.Z,0,facing.X)
    local known=componentGeometry and componentGeometry[attack.Name]
    local width=known and known.X/2+2 or reach
    local height=known and known.Y/2+2 or reach
    local function slab(at,rate,minimum,maximum)
        if math.abs(rate)<0.0001 then return at>=minimum and at<=maximum end
        local enter,leave=(minimum-at)/rate,(maximum-at)/rate
        if enter>leave then enter,leave=leave,enter end
        first,last=math.max(first,enter),math.min(last,leave)
        return first<=last
    end
    if first>last or not slab(offset.Y,velocity.Y,-height,height)
        or not slab(flat:Dot(side),travel:Dot(side),-width,width)
        or not slab(flat:Dot(facing),travel:Dot(facing),-2.5,reach) then
        return false,"trajectory misses"
    end
    if workspace:Raycast(root.Position,offset,threatRay) then return false,"wall" end
    return true,nil,first
end

local function cancelEnemyCasts(character, reason, confirmed)
    if (config.FilterFeints==false and not confirmed) or not character or character == localPlayer.Character then return end
    controller.CancelledAt[character] = os.clock()
    for binding, attack in pairs(controller.Pending) do
        if attack.Character == character then
            if confirmed and attack.Track then
                controller.HandledCasts[attack.Track]=attack.PlayToken or controller.PlayTokens[attack.Track] or attack.Track
            end
            controller.Pending[binding] = nil
            controller.Stats.cancelled += 1
            controller.Stats.feintsCancelled += 1
            timingDiagnostic("cancelled attack", attack, { Reason = reason })
        end
    end
end

local function cancelledCast(attack)
    local character = attack.Character
    local when = controller.CancelledAt[character]
    local feint=controller.ConfirmedFeints and controller.ConfirmedFeints[character]
    if feint and attack.FirstSeen<=feint then return true end
    -- feintMove/feintTrigger advertise a feint opportunity, not a cancelled cast.
    if config.FilterFeints~=false and (character:FindFirstChild("ForceMoveCancel")
        or (when and attack.FirstSeen <= when)) then return true end
    local track = attack.Track
    if track and attack.PlayToken and controller.PlayTokens[track] ~= attack.PlayToken then return true end
    -- Stop(fadeTime) may leave an animation visible while its weight fades out.
    return config.FilterFeints~=false and track ~= nil and type(track.WeightTarget) == "number" and track.WeightTarget <= 0
        and os.clock() - attack.FirstSeen > 0.04
end

local function threatensPlayer(attack, myRoot, position, speed, maxDistance)
    if attack.Approach and not attack.Dash then
        return approachThreat(attack,myRoot,position,speed,maxDistance)
    end
    if not config.FilterAirSwings then return true end
    local root = attack.Root
    local melee = attack.Melee or not attack.Component and not attack.Gun
        or attack.Name and attack.Name:match("^Swing") ~= nil
    local known = componentGeometry and componentGeometry[attack.Name]
    local omni = attack.Name == "360° Slash" or attack.Name == "Charged Strike"
    -- Weapon visuals do not define the server's hitbox. Keep the established
    -- range instead of rejecting real hits using an estimated blade length.
    local reach = maxDistance
    local halfWidth = known and known.X / 2 + 2 or reach
    local halfHeight = known and known.Y / 2 + 2 or reach
    -- Unknown skills retain their broad area; directional checks apply only where known.
    omni = omni or not (melee or known or attack.Gun or attack.Approach)
    if attack.Gun then halfWidth, halfHeight = 5, 7 end
    local horizon = math.clamp((attack.StartTrail - position) / speed, 0, config.ThreatPredictionMax)
    local velocity = (myRoot.AssemblyLinearVelocity or Vector3.zero)
        - (root.AssemblyLinearVelocity or Vector3.zero)
    if velocity.Magnitude > 120 then velocity = velocity.Unit * 120 end
    local valid, reason = projectedThreat(myRoot.Position - root.Position, velocity,
        root.CFrame.LookVector, horizon, reach, halfWidth, halfHeight, omni)
    if not valid then return false, reason end
    if melee and workspace:Raycast(root.Position, myRoot.Position - root.Position, threatRay) then
        return false, "wall"
    end
    return true
end
-- END THREAT FILTER

-- BEGIN CONFIRMED FEINT RESPONSE
-- The native Feint sound is distinct from feintMove/feintTrigger opportunities,
-- ForceMoveCancel, and normal animation fades. Never infer a feint from a miss.
local function confirmedFeint(character, elapsed)
    if not controller.Running or not controller.Enabled
        or (config.FilterFeints==false and config.FeintLeftDodge==false)
        or not character or character==localPlayer.Character or not character:IsDescendantOf(live)
        or not responseActorAllowed(character,Players,localPlayer.Character)
        or (partyFilter and config.PartyCheck~=false and partyFilter:IsCharacter(character)) then return false end
    local now=os.clock()
    if elapsed<0 or elapsed>0.25 then return false end
    local last=controller.ConfirmedFeints[character]
    if last and now-last<0.25 then return false end
    controller.ConfirmedFeints[character]=now
    -- This cast must stay cancelled even when the optional fade filter is off.
    cancelEnemyCasts(character,"confirmed feint sound",true)
    for _,info in ipairs(controller.RecentSkillTracks) do
        if info.Character==character and now-info.Started<=3
            and info.PlayToken==controller.PlayTokens[info.Track] then
            controller.HandledCasts[info.Track]=info.PlayToken
        end
    end
    controller.Stats.confirmedFeints=(controller.Stats.confirmedFeints or 0)+1
    local result={At=now,Enemy=character.Name,Requested=false}
    controller.LastFeintResponse=result
    if config.FeintLeftDodge==false then result.Reason="left dodge disabled";return true end
    local _,spectating=getObserverContext()
    if spectating then result.Reason="spectating";return true end
    local myRoot,reason=canParry()
    if not myRoot then result.Reason=reason;return true end
    local root=character:FindFirstChild("HumanoidRootPart")
    local humanoid=character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health<=0 then result.Reason="no living attacker";return true end
    local distance=(myRoot.Position-root.Position).Magnitude
    if distance>config.ParryDistance then result.Reason="outside melee range";return true end
    if controller.AutoDashEnabled==false then result.Reason="automatic dash paused";return true end
    if now-controller.LastDash<config.MinDashGap then result.Reason="dash send gap";return true end
    local attack={Character=character,Root=root,Name="Feint",FirstSeen=now,FixedSide="Left"}
    local mine=localPlayer.Character
    local function respond(proposal)
        local at=os.clock()
        if not controller.Running or not controller.Enabled or localPlayer.Character~=mine
            or at-now>0.25 or not root.Parent then return false end
        local fresh=canParry()
        if not fresh or (fresh.Position-root.Position).Magnitude>config.ParryDistance then return false end
        if controller.AutoDashEnabled==false or at-controller.LastDash<config.MinDashGap then return false end
        if config.DryRun then
            controller.LastDash=at;controller.Stats.wouldDash+=1;result.Reason="dry run";return true
        end
        local ok,dashed,dashReason=pcall(dashAway,attack,fresh)
        if not ok then pauseAutomaticDash(dashed);dashed=false;dashReason="automatic dash fault"end
        if dashed and proposal then proposal.Committed=true end
        result.Requested=dashed==true;result.Reason=dashReason
        if dashed then controller.Stats.feintDodgeRequests=(controller.Stats.feintDodgeRequests or 0)+1 end
        timingDiagnostic("confirmed feint response",attack,{Requested=result.Requested,Reason=dashReason,Distance=distance})
        return dashed==true
    end
    if controller.ResponseArbiter then
        result.Queued=true
        controller.ResponseArbiter:Offer({Key=attack,Source="confirmed feint",Name=attack.Name,
            Persistent=true,ContactAt=now,DeadlineAt=now+0.25,Execute=respond})
    else respond()end
    return true
end

local function watchFeintSound(sound,existing)
    if not sound:IsA("Sound") or sound.SoundId:match("%d+")~="5763723309"
        or not sound:IsDescendantOf(live) or controller.FeintSoundWatches[sound] then return end
    local watch={Connections={}}
    controller.FeintSoundWatches[sound]=watch
    local function onPlayed()
        local character=sound.Parent
        while character and character~=live do
            if character:IsA("Model") and character:FindFirstChildOfClass("Humanoid") then break end
            character=character.Parent
        end
        if character and character~=live then
            confirmedFeint(character,sound.TimePosition/math.max(sound.PlaybackSpeed,0.01))
        end
    end
    watch.Connections[1]=sound.Played:Connect(onPlayed)
    watch.Connections[2]=sound.AncestryChanged:Connect(function()
        if not sound:IsDescendantOf(live) then
            for _,connection in ipairs(watch.Connections) do connection:Disconnect() end
            controller.FeintSoundWatches[sound]=nil
        end
    end)
    -- Do not react retroactively to a sound already playing when the hub loads.
    if not existing and sound.IsPlaying then onPlayed() end
end
-- END CONFIRMED FEINT RESPONSE

local function skip(attack, reason)
    if controller.NoteResponseMiss then controller:NoteResponseMiss(attack,reason,nil,"expired cue")end
    local skipped = controller.Stats.skipped
    skipped[reason] = (skipped[reason] or 0) + 1
    local myCharacter = localPlayer.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    timingDiagnostic("skip", attack, { Reason = reason,
        PingMs = controller.PingSeconds * 1000,
        Distance = myRoot and attack.Root and attack.Root.Parent
            and (myRoot.Position - attack.Root.Position).Magnitude or nil,
        Position = attack.Track and attack.Track.TimePosition or nil,
        Trigger = attack.TriggerPosition, Deadline = attack.Deadline })
    log("skipped", reason, attack.Character.Name, attack.Id)
end

local function recordAttempt(attack, distance, position)
    if config.LearningEnabled and attack.LearnKey and attack.Name then
        ensureLearningEntry(attack.Id, attack.Name)
    end
    local attempts = controller.Attempts
    local now = os.clock()
    local speed = attack.Track.Speed
    local readiness=controller.CaptureReadiness and controller.CaptureReadiness()or nil
    local onTime=position-attack.TriggerPosition<=speed*0.025
    if attack.Approach then
        local margin=math.clamp(controller.PingJitterSeconds or 0,0,config.MaxJitterMarginMs/1000)
        onTime=attack.TimeToImpact~=nil
            and attack.TimeToImpact>=math.max(0,controller.PingSeconds*0.5+margin-0.015)
    end
    table.insert(attempts, {
        At = now,
        Kind = attack.Gun and "gun" or (attack.Component and "skill" or "swing"),
        Gun = attack.Gun or false,
        LearnedKey = attack.LearnKey,
        Track = attack.Track,
        PlayToken = attack.PlayToken or controller.PlayTokens[attack.Track],
        Character = localPlayer.Character,
        EnemyCharacter = attack.Character,
        Impact = attack.StartTrail,
        Approach = attack.Approach == true,
        ReadinessUncertain = readiness and readiness.Uncertain or false,
        LeadSeconds = attack.LeadSeconds,
        Readiness = readiness,
        Speed = speed,
        TimingSpeed = attack.TimingSpeed,
        Ping = controller.PingSeconds,
        Jitter = controller.PingJitterSeconds,
        ExpectedAt = now + math.max(0, attack.TimeToImpact or (attack.StartTrail - position) / speed),
        OnTime = onTime,
        Enemy = attack.Character.Name,
        MoveName = attack.Name,
        Distance = math.floor(distance * 10) / 10,
        Position = position,
        TargetPosition = attack.TriggerPosition,
        Confirmed = false,
    })
    timingDiagnostic("block sent", attack, { Position = position,
        Impact = attack.StartTrail, Speed = speed,
        Approach = attack.Approach == true, ContactIn = attack.TimeToImpact,
        PingMs = controller.PingSeconds * 1000,
        LeadMs = attack.LeadSeconds * 1000, Distance = distance,
        TargetPosition = attack.TriggerPosition, FrameOvershoot = position - attack.TriggerPosition,
        StunTag = localPlayer.Character:FindFirstChild("Stun") ~= nil,
        DisabledTag = localPlayer.Character:FindFirstChild("Disabled") ~= nil,
        FallbackReason = attack.LastDodgeReason,
        MeleeFX = attack.Melee == true,
        NpcTempo = attack.NpcTempo ~= nil,
        RecoveryTag = localPlayer.Character:FindFirstChild("PauseCharacter") ~= nil,
        BlockingTag = localPlayer.Character:FindFirstChild("Blocking") ~= nil,
        MoveParryTag = localPlayer.Character:FindFirstChild("MoveParry") ~= nil
            or localPlayer.Character:FindFirstChild("MinorMoveParry") ~= nil })
    if #attempts > 50 then
        table.remove(attempts, 1)
    end
end

triggerGun = function(character, track)
    if not controller.Running or not controller.Enabled or not character
        or (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(character)))
        or character == localPlayer.Character or not character:IsDescendantOf(live) then
        return
    end
    if not track then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        if animator then
            for _, playing in ipairs(animator:GetPlayingAnimationTracks()) do
                local animation = playing.Animation
                local id = animation and animation.AnimationId:match("%d+")
                if id and gunShootIds[id] and playing.TimePosition < config.GunImpactPosition then
                    track = playing
                    break
                end
            end
        end
    end
    if not track then
        return
    end
    local now = os.clock()
    if now - (controller.LastGunCue[character] or -math.huge) < 0.35 then
        return
    end
    local attack = { Character = character, Id = "Breathless Shoot" }
    local myCharacter = localPlayer.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not myRoot or not root then
        skip(attack, "gun root")
        return
    end
    local distance = (myRoot.Position - root.Position).Magnitude
    if distance > config.WatchDistance then
        return
    end
    controller.LastGunCue[character] = now
    controller.Stats.gunCues += 1
    local gunAnimation = track.Animation
    local gunId = gunAnimation and gunAnimation.AnimationId:match("%d+")
    local gunName = resolvedAnimationName(gunId, gunAnimation) or "Breathless Shoot"
    controller.Pending[track] = {
        Character = character,
        Root = root,
        Id = gunId or "Breathless Shoot",
        Name = gunName,
        LearnKey = gunId and learningKey(gunId, gunName) or nil,
        StartTrail = config.GunImpactPosition,
        FirstSeen = now,
        Track = track,
        Gun = true,
    }
    if config.AnnounceTracking then
        print("Auto parry TRACKED BDA Breathless Shoot from", character.Name,
            "at", math.floor(distance * 10) / 10, "studs")
    end
    log("gun cue", character.Name, "distance", math.floor(distance))
end

-- BEGIN BDA USE CUES
local function addBdaCue(value,existing)
    if controller.BdaCueWatches[value] then return end
    local watch={Connections={}}
    controller.BdaCueWatches[value]=watch
    local function changed()
        if not controller.Running or not controller.Enabled or not value.Parent then return end
        if isFleshSlamUse(value.Value) then triggerFleshSlamRetreat(value.Parent,"BDAMove") end
        if value.Value:sub(1,5)=="Shoot" and value.Parent:GetAttribute("Breath")=="Breathless" then
            triggerGun(value.Parent)
        end
    end
    watch.Connections[1]=value:GetPropertyChangedSignal("Value"):Connect(changed)
    watch.Connections[2]=value.Destroying:Connect(function()
        for _,connection in ipairs(watch.Connections) do connection:Disconnect() end
        controller.BdaCueWatches[value]=nil
    end)
    -- An already-present use tag may be stale when the script is loaded.
    if not existing or not isFleshSlamUse(value.Value) then changed() end
end
-- END BDA USE CUES

local function addCue(value,existing)
    if not controller.Running or not value:IsA("StringValue") then
        return
    end
    if value.Name == "BDAMove" then
        if controller.Enabled then
            addBdaCue(value,existing)
        end
        return
    end
    if value.Name:sub(1, 12) ~= "AnimationFX_" then
        return
    end
    local character = value.Parent
    local myCharacter = localPlayer.Character
    if character == myCharacter or not character or not character:IsDescendantOf(live)
        or (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(character))) then
        return
    end
    local id = value.Name:match("^AnimationFX_(%d+)$")
    if controller.IsRangedAnimation and controller.IsRangedAnimation(id) then return end
    local enemyRoot = character:FindFirstChild("HumanoidRootPart")
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    if not id or not enemyRoot or not myRoot then
        return
    end
    local moveName=resolvedAnimationName(id)
    local key=moveName and learningKey(id,moveName)
    local profile=key and controller.Learned[key]
    local watchDistance,parryDistance=meleeCueRanges(profile,config.UseLearnedTimings~=false)
    if (enemyRoot.Position - myRoot.Position).Magnitude > watchDistance then
        return
    end

    local ok, payload = pcall(HttpService.JSONDecode, HttpService, value.Value)
    if not ok or type(payload) ~= "table" or type(payload.Events) ~= "table" then
        return
    end
    -- The game labels normal weapon swings with this exact FX event.
    if payload.Events.StartTrail ~= "Swing" then
        return
    end
    if config.LearningEnabled then
        local swings = controller.RecentSwings
        table.insert(swings, { Character = character, Id = id, At = os.clock() })
        if #swings > 64 then
            table.remove(swings, 1)
        end
    end
    if not controller.Enabled then
        return
    end
    local startTrail = firstTime(payload.Times and payload.Times.StartTrail)
        or firstTime(payload.Fallback and payload.Fallback.StartTrail)
    if not startTrail then
        log("ignored swing without a timing value", id)
        return
    end

    for binding, attack in pairs(controller.Pending) do
        if attack.Character == character and attack.Id == id then
            if attack.Component and (not attack.Learned or attack.Perilous) then
                return -- Keep a curated skill or known dash on its own timing.
            end
            if attack.Learned then
                controller.Pending[binding] = nil
            end
        end
    end

    controller.Stats.cues += 1
    controller.Pending[value] = {
        Character = character,
        Root = enemyRoot,
        Id = id,
        StartTrail = startTrail,
        FirstSeen = os.clock(),
        Track = nil,
        Melee = true,
        Name = moveName,
        LearnKey = key,
        MaxDistance = parryDistance,
    }
    if config.AnnounceTracking then
        local distance = (enemyRoot.Position - myRoot.Position).Magnitude
        print("Auto parry TRACKED M1 from", character.Name,
            "at", math.floor(distance * 10) / 10, "studs")
    end
end

observeUnknown = function(kind)
    if not controller.Running or not config.LearningEnabled
        or config.TemariBall and workspace:GetAttribute("ActiveBladeBall") == true then
        return
    end
    local recent = controller.RecentSkillTracks
    if #recent == 0 then
        recordLearningRejection("no tracked attack animations")
        return
    end
    local myCharacter = localPlayer.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        return
    end
    local now = os.clock()
    local candidate, position, nearbyDistance
    local rejectedInfo,rejectedPosition,rejectedReason
    for index = #recent, 1, -1 do
        local info = recent[index]
        if now - info.Started > 3 then
            table.remove(recent, index)
        elseif info.PlayToken == controller.PlayTokens[info.Track]
            and not (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(info.Character)))
            and info.Character:IsDescendantOf(live) and info.Root.Parent then
            local current
            if info.Track.IsPlaying and info.Track.Speed > 0 then
                current = info.Track.TimePosition
            elseif info.StoppedAt and now - info.StoppedAt <= 0.20 then
                current = info.StoppedPosition
            end
            local distance = (info.Root.Position - myRoot.Position).Magnitude
            if current and distance <= config.LearningDistance
                and validLearningPosition(current,info.Track.Length) then
                if candidate and candidate.Track ~= info.Track then
                    recordLearningRejection("multiple active attack animations",candidate,position)
                    return -- Two active skill animations.
                end
                candidate, position, nearbyDistance = info, current, distance
            elseif current then
                rejectedInfo,rejectedPosition=info,current
                rejectedReason=distance>config.LearningDistance and "attacker outside learning distance" or "outside animation phase bounds"
            end
        end
    end
    if not candidate then
        recordLearningRejection(rejectedReason or "no current named attack",rejectedInfo,rejectedPosition)
        return
    end
    local nearby = candidate.Character
    local mapped = candidate and componentById[candidate.Id]
    if mapped and mapped.Name ~= candidate.Name then
        mapped = nil
    end
    local knownDash = candidate and knownDashById[candidate.Id]
    if not candidate or gunShootIds[candidate.Id]
        or (knownDash and knownDash.Name == candidate.Name)
        or (not mapped and not canLearnName(candidate.Name))
        or controller.SampledTracks[candidate.Track] then
        recordLearningRejection(controller.SampledTracks[candidate.Track] and "cast already sampled" or "excluded attack type",candidate,position)
        return
    end
    local matchedMeleeCue = false
    for _, swing in ipairs(controller.RecentSwings) do
        local swingRoot = swing.Character:FindFirstChild("HumanoidRootPart")
        if now - swing.At < 0.8 and swingRoot
            and not (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(swing.Character)))
            and (swingRoot.Position - myRoot.Position).Magnitude <= config.LearningDistance then
            if swing.Character == candidate.Character and swing.Id == candidate.Id
                and math.abs(swing.At - candidate.Started) <= 0.25 then
                matchedMeleeCue = true
            else
                recordLearningRejection("another melee swing could explain hit",candidate,position)
                return -- A different normal swing can explain this outcome.
            end
        end
    end
    local lastRelatedAttempt
    for index = #controller.Attempts, 1, -1 do
        local attempt = controller.Attempts[index]
        if now - attempt.At > 0.8 then
            break
        end
        if attempt.LearnedKey == candidate.Key and attempt.Track == candidate.Track
            and attempt.PlayToken == candidate.PlayToken then
            lastRelatedAttempt = attempt
        elseif kind == "hit" then
            recordLearningRejection("another parry attempt makes hit ambiguous",candidate,position)
            return -- Another scripted block makes the hit ambiguous.
        end
    end

    if kind == "hit" then
        if mapped then
            if not lastRelatedAttempt
                or math.abs(position-(lastRelatedAttempt.Impact or mapped.StartTrail or position))>0.22
                    and not lastRelatedAttempt.Approach then
                recordLearningRejection("hit outside verified attempt window",candidate,position)
                return
            end
        elseif not (matchedMeleeCue or candidate.HadSkillState or candidate.IsNPC
            or candidate.Group == "Combat" or nearby:FindFirstChild("UsingSkill")
            or nearby:FindFirstChild("MoveKey")) then
            recordLearningRejection("no attack state evidence",candidate,position)
            return
        end
    end

    local entry = ensureLearningEntry(candidate.Id, candidate.Name)
    if not entry then
        recordLearningRejection("learning profile limit reached",candidate,position)
        return
    end
    entry.Group = candidate.Group
    if kind == "hit" and lastRelatedAttempt and entry.Active
        and math.abs(position - entry.Impact) > 0.22 then
        recordLearningRejection("hit outside learned impact window",candidate,position)
        return -- Too far from this move's learned impact window.
    end
    if entry.Disabled then
        if kind ~= "manual" then
            recordLearningRejection("profile disabled pending manual confirmation",candidate,position)
            return
        end
        entry.Disabled = false
        entry.Failures = 0
        table.clear(entry.Samples)
    end

    controller.SampledTracks[candidate.Track] = true
    recordApproachEvidence(candidate, entry, position)
    if not mapped then
        if #entry.Samples >= 12 then
            table.remove(entry.Samples, 1)
        end
        table.insert(entry.Samples, {
            p = math.floor(position * 1000 + 0.5) / 1000,
            d = math.floor(nearbyDistance * 10 + 0.5) / 10,
            k = kind,
            r = controller.PingSeconds,
            v = candidate.Track.Speed > 0 and candidate.Track.Speed or nil,
        })
        controller.Stats.learningSamples += 1
        controller.LearningDirty = true
        if not entry.Active then
            print("Auto parry OBSERVED", candidate.IsNPC and "NPC" or "PLAYER",
                candidate.Group, candidate.Name, kind,
                "sample", #entry.Samples .. "/" .. config.LearningMinSamples)
        end
    end
    local wasActive = entry.Active == true
    local failedAttempt=false
    if kind == "manual" then
        clearAdaptiveRetreat(entry)
        entry.Confirmed += 1
        entry.Failures = 0
        entry.Mode = "parry"
        controller.LearningDirty = true
    end
    if kind=="hit" and lastRelatedAttempt and not lastRelatedAttempt.Confirmed then
        local category=classifyDamageAttempt(lastRelatedAttempt,position)
        if category and controller.NoteResponseMiss then
            controller:NoteResponseMiss({Name=candidate.Name,Id=candidate.Id,Character=nearby},
                category,lastRelatedAttempt,"damage after attempt")
            if applyTimingFailureEvidence(entry,category,lastRelatedAttempt)then
                controller.LearningDirty=true
                timingDiagnostic("bounded timing correction",nil,{Id=candidate.Key,ExtraMs=entry.TimingMissBias*1000})
            end
        end
    end
    if kind == "hit" and lastRelatedAttempt and lastRelatedAttempt.OnTime
        and not lastRelatedAttempt.ReadinessUncertain
        and not lastRelatedAttempt.FailureCounted
        and not lastRelatedAttempt.Confirmed then
        lastRelatedAttempt.FailureCounted = true
        failedAttempt=true
        entry.Failures += 1
        controller.LearningDirty = true
        timingDiagnostic("damage after send", nil, { Id = candidate.Key,
            Enemy = nearby.Name, Position = position,
            SentPosition = lastRelatedAttempt.Position,
            PingMs = lastRelatedAttempt.Ping * 1000 })
        print("Auto parry UNCONFIRMED BLOCK", entry.Name, "observed failures", entry.Failures)
    end
    refreshLearned(candidate.Id, entry)
    if entry.Active and not wasActive and (entry.RetreatUntil or entry.RetreatFailures) then clearAdaptiveRetreat(entry) end
    local unresolved=failedAttempt or (not mapped and not entry.Active)
    if noteAdaptiveRetreat(entry,kind,now,config.AdaptiveDodgeFallback and unresolved,position) then
        if syncPendingLearning then syncPendingLearning(entry) end
        timingDiagnostic("temporary retreat enabled",nil,{Id=candidate.Key,Move=entry.Name,Seconds=30})
        print("Auto dodge TEMPORARY BACKWARD FALLBACK",entry.Name,"for 30 seconds; parryability remains unconfirmed")
    end
    log("learning sample", entry.Name, kind, "time", position, "distance", nearbyDistance,
        "count", #entry.Samples)
    if (entry.Active and not wasActive) or entry.Mode == "dash" then
        controller:SaveLearning()
    end
end

local observerRay = RaycastParams.new()
observerRay.FilterType = Enum.RaycastFilterType.Exclude
observerRay.FilterDescendantsInstances = {live}
observerRay.RespectCanCollide = true

-- BEGIN PASSIVE OBSERVER
local function observeOther(character, kind)
    if not controller.Running or not config.LearningEnabled or not config.ObserveOtherFights then return end
    if config.TemariBall and workspace:GetAttribute("ActiveBladeBall") == true then return end
    local mine = localPlayer.Character
    if character == mine or not character:IsDescendantOf(live)
        or (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(character))) then return end
    local observerPosition, spectating = getObserverContext()
    local victimRoot = character:FindFirstChild("HumanoidRootPart")
    if not observerPosition or not victimRoot
        or (observerPosition-victimRoot.Position).Magnitude > config.ObserverDistance then return end
    local now = os.clock()
    if not spectating and (now-controller.LastOwnAttackAt < 1.2
        or (mine and (mine:FindFirstChild("Attacking") or mine:FindFirstChild("UsingSkill")
        or mine:FindFirstChild("MoveKey") or mine:FindFirstChild("BDAMove")))) then return end
    local rows = {}
    for _, info in ipairs(controller.RecentSkillTracks) do
        if info.Character ~= character and info.Root.Parent and info.Character:IsDescendantOf(live)
            and not (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(info.Character))) then
            local delta = victimRoot.Position-info.Root.Position
            local distance = delta.Magnitude
            local active = info.Track.IsPlaying and info.Track.Speed > 0
            local position = active and info.Track.TimePosition
                or (info.StoppedAt and now-info.StoppedAt <= 0.1 and info.StoppedPosition)
            if position then
                rows[#rows+1] = {Info=info,Position=position,Distance=distance,
                    Facing=distance>0.01 and info.Root.CFrame.LookVector:Dot(delta.Unit) or 1,
                    Length=info.Track.Length,
                    Current=info.PlayToken==controller.PlayTokens[info.Track],
                    Active=active or (info.StoppedAt and now-info.StoppedAt<=0.1),
                    Age=now-info.Started}
            end
        end
    end
    local selected = selectObservedAttack(rows, config.LearningDistance)
    if not selected then
        controller.Stats.observerRejected += 1
        return
    end
    local info = selected.Info
    if info.ObserverSampled or gunShootIds[info.Id]
        or knownDashById[info.Id] or not canLearnName(info.Name) then return end
    if selected.Distance>0.01
        and workspace:Raycast(info.Root.Position, victimRoot.Position-info.Root.Position, observerRay) then
        controller.Stats.observerRejected += 1
        return
    end
    local entry = ensureLearningEntry(info.Id, info.Name)
    if not entry or entry.Disabled then return end
    recordApproachEvidence(info, entry, selected.Position)
    if componentById[info.Id] then return end
    -- One sample per cast, including attacks that damage several targets.
    info.ObserverSampled = true
    entry.Group = info.Group
    entry.ObservedSamples = entry.ObservedSamples or {}
    if #entry.ObservedSamples>=12 then table.remove(entry.ObservedSamples,1) end
    table.insert(entry.ObservedSamples,{
        p=math.floor(selected.Position*1000+0.5)/1000,
        d=math.floor(selected.Distance*10+0.5)/10,k=kind,
        r=controller.PingSeconds,v=info.Track.Speed>0 and info.Track.Speed or nil,
    })
    controller.Stats.observerSamples += 1
    controller.LearningDirty = true
    local wasActive = entry.Active
    refreshLearned(info.Id,entry)
    if entry.Active and not wasActive and (entry.RetreatUntil or entry.RetreatFailures) then clearAdaptiveRetreat(entry) end
    timingDiagnostic("observed fight",nil,{Id=info.Key,Enemy=info.Character.Name,
        Victim=character.Name,Outcome=kind,Position=selected.Position})
    if not wasActive then
        print("Auto parry WATCHED",info.Name,"sample",#entry.ObservedSamples.."/"..config.ObserverMinSamples)
    end
    if entry.Active and not wasActive then controller:SaveLearning() end
end

local function watchObservedCombatant(character, humanoid)
    if not config.ObserveOtherFights or not character or not humanoid
        or humanoid.Parent~=character or not character:IsDescendantOf(live)
        or character==localPlayer.Character
        or not character:IsA("Model") or controller.ObserverWatches[character] then return end
    local watch = {Connections={}}
    controller.ObserverWatches[character] = watch
    local lastHealth, lastMaxChange = humanoid.Health,-math.huge
    local function add(signal, callback)
        watch.Connections[#watch.Connections+1] = signal:Connect(callback)
    end
    add(humanoid:GetPropertyChangedSignal("MaxHealth"),function() lastMaxChange=os.clock() end)
    add(humanoid.HealthChanged,function(health)
        local damage=lastHealth-health
        lastHealth=health
        if damage>=5 and os.clock()-lastMaxChange>0.25 then observeOther(character,"observer_hit") end
    end)
    add(character.ChildAdded,function(child)
        if child.Name=="DidParry" then observeOther(character,"observer_parry") end
    end)
    add(character.AncestryChanged,function()
        if not character:IsDescendantOf(live) then
            for _,connection in ipairs(watch.Connections) do connection:Disconnect() end
            controller.ObserverWatches[character]=nil
        end
    end)
end
-- END PASSIVE OBSERVER

-- BEGIN RANGED PROJECTILES
-- Read the game's effect stream and native projectile state. Animation release
-- is not projectile impact; attacker distance is not projectile distance.
do
    -- BEGIN RANGED CORE
    local function validVector(value)
        return typeof(value)=="Vector3" and value.X==value.X and value.Y==value.Y and value.Z==value.Z
            and math.abs(value.X)<1000000 and math.abs(value.Y)<1000000 and math.abs(value.Z)<1000000
    end
    local function projectileContact(position,velocity,target,targetVelocity,radius)
        if not validVector(position) or not validVector(velocity) or not validVector(target)
            or not validVector(targetVelocity) or type(radius)~="number" or radius<=0 or radius>40 then return nil end
        local offset=position-target
        local relative=velocity-targetVelocity
        local approach=offset:Dot(relative)
        if approach>=0 then return nil end
        local c=offset:Dot(offset)-radius*radius
        if c<=0 then return 0 end
        local a=relative:Dot(relative)
        if a<1 then return nil end
        local discriminant=approach*approach-a*c
        if discriminant<0 then return nil end
        local time=(-approach-math.sqrt(discriminant))/a
        if time<0 or time~=time then return nil end
        return time
    end
    local function moveLabel(name)
        local label=type(name)=="string" and name:lower():gsub("[^a-z0-9]","") or ""
        return label=="fanpush" and "windpush" or label
    end
    local function selectProjectileCast(casts,origin,name,isBall,owner,now)
        local selected
        for _,cast in ipairs(casts) do
            local matches=isBall and cast.ProjectileMelee or not isBall and moveLabel(cast.Name)==moveLabel(name)
            local label=moveLabel(name)
            local lifetime=(label=="playball"or label=="sixfoldtemari")and 5 or 1.5
            if matches and now>=cast.Started and now-cast.Started<=lifetime
                and (not owner or cast.Character==owner)
                and (owner or validVector(origin) and validVector(cast.Origin) and (origin-cast.Origin).Magnitude<=20) then
                if selected and selected.Character~=cast.Character then return nil,"ambiguous caster" end
                if not selected or cast.Started>selected.Started then selected=cast end
            end
        end
        return selected,selected and "matched cast" or "no matching cast"
    end
    local function collectProjectileFields(payload)
        local found,visited,seen={},{},{}
        local nodes=0
        local function visit(value,depth,projectileField,owner)
            nodes+=1
            if #found>=32 or depth>4 or nodes>256 then return end
            local kind=typeof(value)
            if projectileField and (kind=="Instance" or type(value)=="table" and type(value.__EffectObjectReference)=="string") then
                if not seen[value] then found[#found+1]={Value=value,Owner=owner};seen[value]=true end
                return
            end
            if type(value)~="table" or visited[value] then return end
            visited[value]=true
            owner=value.character or value.Character or owner
            local budget=0
            for key,child in pairs(value) do
                budget+=1;if budget>64 then break end
                local label=type(key)=="string" and key:lower() or ""
                local isProjectile=label=="projectile" or label=="projectiles"
                    or label=="cosmeticbullet" or label=="cosmeticbullets"
                visit(child,depth+1,isProjectile or projectileField and type(key)=="number",owner)
            end
        end
        visit(payload,0,false,nil)
        return found
    end
    local function selectOwnerCast(casts,owner,now)
        local selected
        for _,cast in ipairs(casts) do
            if cast.Character==owner and now>=cast.Started and now-cast.Started<=1.5 then
                if selected and selected.Name~=cast.Name then return nil,true end
                if not selected or cast.Started>selected.Started then selected=cast end
            end
        end
        return selected,false
    end
    -- END RANGED CORE
    local knownProjectiles={playball="Play Ball",sixfoldtemari="Sixfold Temari",temaribarrage="Temari Barrage",logthrow="Log Throw",windpush="Wind Push"}
    local shots,casts={},{}
    local sentParts=setmetatable({},{__mode="k"})
    local seenNativeBalls=setmetatable({},{__mode="k"})
    local lastVolleys=setmetatable({},{__mode="k"})
    controller.RangedProjectiles=shots
    controller.RangedMeleeIds={}
    controller.Stats.rangedCues=0;controller.Stats.rangedBlockSends=0
    controller.Stats.rangedErrors=0;controller.Stats.rangedRejected=0
    controller.Stats.nativeRangedCues=0;controller.Stats.nativeBallDiscoveries=0
    local combatAnimations=animationsRoot:FindFirstChild("Combat")
    local temariAnimations=combatAnimations and combatAnimations:FindFirstChild("Hiasobi Temari")
    if temariAnimations then
        for _,animation in ipairs(temariAnimations:GetChildren()) do
            if animation:IsA("Animation") and animation.Name:match("^Swing %d+$") then
                for _,value in pairs({animation.AnimationId,animation:GetAttribute("ID"),animation:GetAttribute("ID2")})do
                    if type(value)=="string"or type(value)=="number"then
                        local id=tostring(value):match("%d+")
                        if id then controller.RangedMeleeIds[id]=true end
                    end
                end
            end
        end
    end
    local function tryModule(parent,name)
        local module=parent and parent:FindFirstChild(name)
        if module and module:IsA("ModuleScript") then
            local ok,value=pcall(require,module)
            if ok and type(value)=="table" then return value end
        end
    end
    local assets=ReplicatedStorage:FindFirstChild("Assets")
    local misc=assets and assets:FindFirstChild("Misc")
    local modules=misc and misc:FindFirstChild("LocalEffectModules")
    local nativeBalls=tryModule(modules,"RenderBall")
    local references=tryModule(ReplicatedStorage:FindFirstChild("Modules"),"EffectObjectReference")
    local localEffects=assets and assets:FindFirstChild("LocalEffects")
    local windAssets=localEffects and localEffects:FindFirstChild("WindBDA")
    local hasWindWave=windAssets and windAssets:FindFirstChild("Rock2")~=nil
    local effectRemote=events:FindFirstChild("Effects")
    local effectLocal=events:FindFirstChild("EffectLocal")
    local hasEffectStream=effectRemote and effectRemote:IsA("RemoteEvent")
        or effectLocal and effectLocal:IsA("BindableEvent")
    local function rangedAvailable()
        return config.RangedParry~=false and not controller.RangedFaulted
    end
    controller.IsRangedAnimation=function(id,name)
        if not rangedAvailable() or not hasEffectStream then return false end
        -- Only replace the old animation route when its native backend exists.
        if moveLabel(name)=="windpush" then return hasWindWave==true end
        return controller.RangedMeleeIds[id]==true and nativeBalls and type(nativeBalls.Balls)=="table"
            or knownProjectiles[moveLabel(name)]~=nil
    end
    controller.RegisterRangedCast=function(character,root,id,name,track,token,now)
        if not rangedAvailable() or not name then return end
        if not controller.RangedMeleeIds[id] and not canLearnName(name) then return end
        casts[#casts+1]={Character=character,Root=root,Id=id,Name=name,Track=track,PlayToken=token,
            Origin=root.Position,Started=now,ProjectileMelee=controller.RangedMeleeIds[id]==true}
        while #casts>128 do table.remove(casts,1) end
    end
    local function permitted(cast)
        local character=cast and cast.Character
        if not character or character==localPlayer.Character or not character:IsDescendantOf(live)
            or not responseActorAllowed(character,Players,localPlayer.Character)
            or (partyFilter and config.PartyCheck~=false and partyFilter:IsCharacter(character)) then return false end
        local entry=cast.Id and controller.Learned[learningKey(cast.Id,cast.Name)]
        if knownUnparryable[cast.Name] or entry and entry.Mode=="dash" then return false end
        return true
    end
    local function resolvePayload(payload)
        if references and type(references.Resolve)=="function" then
            local ok,value=pcall(references.Resolve,payload,0)
            if ok and type(value)=="table" then return value end
        end
        return payload
    end
    local function ownerOf(payload)
        local owner=payload.character or payload.Character
        if typeof(owner)=="Instance" and owner:IsA("Model") then return owner end
    end
    local function matchWindPart(shot,part)
        if not shot.WindWave or shot.Part or part.Parent~=workspace or part.Name~="Rock2" or not part:IsA("BasePart")
            or typeof(shot.Payload.rootCF)~="CFrame" then return end
        local rootCF=shot.Payload.rootCF
        local start=rootCF.Position+rootCF.LookVector*5
        if (part.Position-start).Magnitude<=4 and part.CFrame.LookVector:Dot(rootCF.LookVector)>=0.9 then
            shot.Part=part
        end
    end
    local function acceptSingle(name,payload)
        if not controller.Running or not controller.Enabled or not rangedAvailable() or type(payload)~="table" then return end
        local isBall=name=="RenderBall"
        local isWind=name=="windPush" and typeof(payload.rootCF)=="CFrame"
        local base=type(name)=="string" and (name:match("^(.-) Projectile$") or name)
        if isWind then base="Wind Push" end
        if not base then return end
        if isBall and (payload.Action=="Update" or not payload.ballInfo or not payload.Name) then return end
        local now=os.clock()
        local resolved=resolvePayload(payload)
        local projectile=resolved.Projectile
        if typeof(projectile)=="Instance" and projectile:IsA("ObjectValue") then projectile=projectile.Value end
        local isPart=typeof(projectile)=="Instance" and projectile:IsA("BasePart")
        if not isBall and not isWind and not isPart then
            -- A reference can arrive before its part. Retry resolution briefly
            -- from the frame loop without yielding the combat scheduler.
            if not (type(payload.Projectile)=="table" and payload.Projectile.__EffectObjectReference) then return end
        end
        local reference=type(payload.Projectile)=="table" and payload.Projectile.__EffectObjectReference
        local key=isBall and ("ball:"..tostring(payload.Name)) or isWind and payload or reference or projectile
        if shots[key] then return end
        local total=0;for _ in pairs(shots) do total+=1 end
        if total>=96 then controller.Stats.rangedRejected+=1;return end
        local mine=localPlayer.Character
        local root=mine and mine:FindFirstChild("HumanoidRootPart")
        local origin=isBall and payload.ballInfo.start or isWind and payload.rootCF.Position or isPart and projectile.Position
        if not root then return end
        shots[key]={Key=key,Name=isBall and "Temari M1" or base,BallName=isBall and payload.Name,
            Payload=payload,Part=not isBall and isPart and projectile or nil,Created=now,Mine=mine,WindWave=isWind,
            Expires=now+math.clamp(tonumber(payload.destroyAfter) or (isBall and 5 or 12),0.1,12),
            Origin=origin,Owner=ownerOf(resolved),IsBall=isBall,Known=isBall or knownProjectiles[moveLabel(base)]~=nil}
        if isWind then
            -- Rock2 is the moving wave in the saved windPush client module.
            -- Its visual size/path are an estimate, not the server hitbox.
            shots[key].Expires=now+0.6
            for _,part in ipairs(workspace:GetChildren()) do matchWindPart(shots[key],part) end
        end
        controller.Stats.rangedCues+=1
    end
    local function acceptEffect(name,payload)
        if type(name)~="string" or type(payload)~="table" then return end
        if payload.State=="Cancel" or payload.State=="End" or payload.Action=="Remove" then return end
        if name=="Temari Barrage"then
            if payload.State~="Volley"then return end
            local data=resolvePayload(payload)
            local owner=ownerOf(data)
            if not owner or typeof(data.OriginCFrame)~="CFrame"or typeof(data.ImpactCFrame)~="CFrame"then return end
            local now=os.clock()
            local previous=lastVolleys[owner]
            if previous and now-previous.At<0.08 and previous.Origin==data.OriginCFrame.Position
                and previous.Impact==data.ImpactCFrame.Position then return end
            lastVolleys[owner]={At=now,Origin=data.OriginCFrame.Position,Impact=data.ImpactCFrame.Position}
            local total=0;for _ in pairs(shots)do total+=1 end
            if total>92 then controller.Stats.rangedRejected+=1;return end
            local cast=selectProjectileCast(casts,data.OriginCFrame.Position,name,false,owner,now)
                or {Character=owner,Root=owner:FindFirstChild("HumanoidRootPart"),Name=name}
            if not permitted(cast)then return end
            -- This native effect has decorative tweened balls, not a Projectile field.
            -- Use its explicit volley endpoints and visual duration as an arrival estimate.
            local x,y={-2.25,-0.75,0.75,2.25},{1.15,-0.35,0.45,-1.05}
            for i=1,4 do
                local origin,impact=data.OriginCFrame,data.ImpactCFrame
                local start=origin.Position+origin.RightVector*x[i]+origin.UpVector*y[i]+origin.LookVector*3
                local finish=impact.Position+impact.RightVector*x[i]+impact.UpVector*y[i]
                local key=payload
                local volleyKey=tostring(key)..":volley:"..i
                if not shots[volleyKey]then
                    shots[volleyKey]={Key=volleyKey,Name=name,Payload=payload,Cast=cast,Owner=owner,
                        Mine=localPlayer.Character,Created=now,Expires=now+(i-1)*0.04+0.28,
                        Volley=true,FireAt=now+(i-1)*0.04,Origin=start,
                        Velocity=(finish-start)/0.16,Radius=1}
                    controller.Stats.rangedCues+=1
                end
            end
            return
        end
        if name=="RenderBall" or name=="windPush" then acceptSingle(name,payload);return end
        -- Native parts can be sent by any effect name, including multi-shot
        -- batches and CosmeticBullet effects. Decorative arbitrary parts are
        -- never scanned as projectiles.
        for _,reference in ipairs(collectProjectileFields(payload)) do
            acceptSingle(name,{Projectile=reference.Value,character=reference.Owner,
                destroyAfter=payload.destroyAfter})
        end
    end
    local function sample(shot,now)
        if shot.Volley then
            if now<shot.FireAt then return nil end
            shot.NativeSeen=true
            return shot.Origin+shot.Velocity*(now-shot.FireAt),shot.Velocity,shot.Radius
        end
        if shot.IsBall then
            local ball=nativeBalls and nativeBalls.Balls and nativeBalls.Balls[shot.BallName]
            if not ball then return nil end
            shot.NativeSeen=true
            return ball.CFrame and ball.CFrame.Position,ball.Velocity,ball.Radius
        end
        local part=shot.Part
        if shot.WindWave and not part then return nil end
        if not part then
            local resolved=resolvePayload(shot.Payload)
            part=resolved.Projectile
            if typeof(part)=="Instance" and part:IsA("ObjectValue") then part=part.Value end
            if not (typeof(part)=="Instance" and part:IsA("BasePart")) then return nil end
            shot.Part=part;shot.Owner=shot.Owner or ownerOf(resolved);shot.Origin=shot.Origin or part.Position
        end
        if not part.Parent or part:GetAttribute("RayHit") or part:GetAttribute("RayTerminated") then return nil end
        shot.NativeSeen=true
        local position=part.Position
        local velocity=part.AssemblyLinearVelocity
        if not validVector(velocity) or velocity.Magnitude<1 then
            if shot.LastPosition and position~=shot.LastPosition and now>shot.MotionAt then
                shot.MeasuredVelocity=(position-shot.LastPosition)/(now-shot.MotionAt)
            end
            velocity=shot.MeasuredVelocity
        end
        return position,velocity,math.max(part.Size.X,part.Size.Y,part.Size.Z)/2
    end
    -- BEGIN NATIVE RANGED SOURCES
    -- Effects can reach these native renderers without the legacy Effects announcement.
    -- Observe their public Init methods and keep the original arguments/results/lifetime.
    local sourceHooks={}
    for _,name in ipairs({"RenderBall","Play Ball","Play Ball Projectile","Sixfold Temari","Sixfold Temari Projectile","Temari Barrage"})do
        local native=tryModule(modules,name)
        if native and type(native.Init)=="function"then
            local original=native.Init
            local wrapper
            wrapper=function(payload,...)
                if controller.Running and controller.Enabled and rangedAvailable()then
                    local ok,err=pcall(function()
                        controller.Stats.nativeRangedCues+=1
                        if name=="Play Ball"or name=="Sixfold Temari"then
                            local resolved=type(payload)=="table"and resolvePayload(payload)
                            local owner=resolved and ownerOf(resolved)
                            local root=owner and owner:FindFirstChild("HumanoidRootPart")
                            if root then
                                casts[#casts+1]={Character=owner,Root=root,Name=name,Origin=root.Position,Started=os.clock()}
                                while #casts>128 do table.remove(casts,1)end
                            end
                        else acceptEffect(name,payload)end
                    end)
                    if not ok then controller.Stats.rangedErrors+=1;controller.LastRangedError=tostring(err)end
                end
                return original(payload,...)
            end
            local installed,reason=pcall(function()native.Init=wrapper end)
            if installed then
                sourceHooks[#sourceHooks+1]={Native=native,Original=original,Wrapper=wrapper,Name=name}
            else
                controller.Stats.rangedErrors+=1;controller.LastRangedError="native source unavailable: "..name..": "..tostring(reason)
            end
        end
    end
    controller.NativeRangedSources=sourceHooks
    controller.ReleaseRangedSources=function()
        for _,hook in ipairs(sourceHooks)do
            if hook.Native.Init==hook.Wrapper then pcall(function()hook.Native.Init=hook.Original end)end
        end
        table.clear(sourceHooks)
    end
    local function discoverNativeBalls(now)
        if not nativeBalls or type(nativeBalls.Balls)~="table"then return end
        for name,ball in pairs(nativeBalls.Balls)do
            if type(ball)=="table"and not seenNativeBalls[ball] and ball.CFrame then
                seenNativeBalls[ball]=true
                local key="ball:"..tostring(name)
                local shot=shots[key]
                if shot and shot.NativeBall and shot.NativeBall~=ball then shots[key]=nil;shot=nil end
                if not shot then
                    acceptSingle("RenderBall",{Name=name,ballInfo={start=ball.CFrame.Position},destroyAfter=5})
                    shot=shots[key]
                end
                if shot then
                    shot.NativeBall=ball
                    controller.Stats.nativeBallDiscoveries+=1
                end
            end
        end
    end
    -- END NATIVE RANGED SOURCES
    controller.ClearRanged=function()
        table.clear(shots);table.clear(casts);table.clear(sentParts);table.clear(lastVolleys)
        -- Existing native balls are not fresh launches after combat is paused.
        if nativeBalls and type(nativeBalls.Balls)=="table"then
            for _,ball in pairs(nativeBalls.Balls)do if type(ball)=="table"then seenNativeBalls[ball]=true end end
        end
    end
    controller.StepRanged=function(now,spectating)
        for i=#casts,1,-1 do if now-casts[i].Started>5 then table.remove(casts,i) end end
        if not rangedAvailable() or not controller.Enabled or spectating then table.clear(shots);return end
        local mine=localPlayer.Character
        local myRoot=mine and mine:FindFirstChild("HumanoidRootPart")
        if not myRoot then table.clear(shots);return end
        discoverNativeBalls(now)
        local candidates={}
        for key,shot in pairs(shots) do
            if shot.Mine~=mine or now>shot.Expires then shots[key]=nil;continue end
            local position,velocity,radius=sample(shot,now)
            if not validVector(position) then
                if shot.NativeSeen or now-shot.Created>0.75 then shots[key]=nil end
                continue
            end
            if not shot.LastPosition or position~=shot.LastPosition then shot.MotionAt=now;shot.LastPosition=position end
            if not shot.Cast then
                if not shot.Owner and shot.Payload.character then shot.Owner=ownerOf(resolvePayload(shot.Payload)) end
                shot.Cast=selectProjectileCast(casts,shot.Origin,shot.Name,shot.IsBall,shot.Owner,now)
                if not shot.Cast and shot.Owner then
                    local ambiguous
                    shot.Cast,ambiguous=selectOwnerCast(casts,shot.Owner,now)
                    if not shot.Cast and not ambiguous then
                        shot.Cast={Character=shot.Owner,Name=shot.Name,Root=shot.Owner:FindFirstChild("HumanoidRootPart")}
                    end
                end
                if not shot.Cast then
                    if now-shot.Created>0.35 then shots[key]=nil;controller.Stats.rangedRejected+=1 end
                    continue
                end
            end
            if not permitted(shot.Cast) then shots[key]=nil;continue end
            local cast=shot.Cast
            if cast.Track and cast.PlayToken and controller.PlayTokens and controller.HandledCasts
                and controller.PlayTokens[cast.Track]==cast.PlayToken then
                -- A real projectile owns this cast now. Suppress its old
                -- animation-phase parry without suppressing the arrival check.
                controller.HandledCasts[cast.Track]=cast.PlayToken
            end
            if shot.Sent or shot.Part and sentParts[shot.Part] or shot.NextSend and now<shot.NextSend
                or not validVector(velocity) or now-(shot.MotionAt or now)>0.15 then continue end
            if (position-myRoot.Position).Magnitude>config.RangedWatchDistance then continue end
            if type(radius)~="number" or radius<=0 or radius>20 then continue end
            local contact=projectileContact(position,velocity,myRoot.Position,
                myRoot.AssemblyLinearVelocity or Vector3.zero,radius+config.RangedContactMargin)
            if not contact then continue end
            local lead=getTimingLead(controller.PingSeconds,controller.PingJitterSeconds,config.ExtraLeadMs/1000)
            lead=math.clamp(lead+1/120,0.02,0.35)
            if contact>lead then continue end
            local destination=myRoot.Position+(myRoot.AssemblyLinearVelocity or Vector3.zero)*contact
            if workspace:Raycast(position,destination-position,threatRay) then continue end
            candidates[#candidates+1]={Shot=shot,Position=position,Contact=contact,Lead=lead}
        end
        if #candidates==0 then return end
        table.sort(candidates,function(a,b) return a.Contact<b.Contact end)
        local candidate=candidates[1]
        local shot,position,contact,lead=candidate.Shot,candidate.Position,candidate.Contact,candidate.Lead
        local cast=shot.Cast
        local function respond(proposal)
            if not controller.Running or not controller.Enabled or shot.Sent
                or localPlayer.Character~=mine or not permitted(cast) then return false end
            if now-controller.LastParry<config.MinParryGap or not canParry() then return false end
        if config.DryRun then
            shot.Sent=true;controller.LastParry=now;controller.Stats.wouldParry+=1
            if shot.Part then sentParts[shot.Part]=true end
            return true
        end
        local ok,err=pcall(function() blockRemote:FireServer() end)
        if not ok then
            shot.NextSend=now+0.025;controller.LastRangedError=tostring(err)
            return
        end
        if proposal then proposal.Committed=true end
        shot.Sent=true;controller.LastParry=now
        if shot.Part then sentParts[shot.Part]=true end
        controller.Stats.blockSends+=1;controller.Stats.rangedBlockSends+=1
        -- Projectile travel is distance-dependent. Never feed these
        -- outcomes into a static animation-phase timing calibration.
        local attempts=controller.Attempts
        attempts[#attempts+1]={At=now,Kind="projectile",Projectile=true,Character=mine,
            EnemyCharacter=cast.Character,Enemy=cast.Character.Name,MoveName=shot.Name,
            ExpectedAt=now+contact,OnTime=true,Confirmed=false,Distance=(position-myRoot.Position).Magnitude,
            Ping=controller.PingSeconds}
        if #attempts>50 then table.remove(attempts,1) end
        timingDiagnostic("ranged block sent",cast,{ContactSeconds=contact,LeadSeconds=lead,
            ProjectileDistance=(position-myRoot.Position).Magnitude,
            AttackerDistance=cast.Root and (cast.Root.Position-myRoot.Position).Magnitude})
        if config.AnnounceTracking then print("Auto parry PROJECTILE",shot.Name,"approaching from",cast.Character.Name) end
        return true
        end
        if controller.ResponseArbiter then
            controller.ResponseArbiter:Offer({Key=shot,Source="projectile",Name=shot.Name,
                ContactAt=now+contact,DeadlineAt=now+math.max(0,contact),Execute=respond})
        else respond()end
    end
    local function onEffect(name,payload)
        local ok,err=pcall(acceptEffect,name,payload)
        if not ok then
            controller.Stats.rangedErrors+=1;controller.LastRangedError=tostring(err)
        end
    end
    table.insert(controller.Connections,workspace.ChildAdded:Connect(function(part)
        if part.Name~="Rock2" then return end
        -- windPush parents Rock2 before setting its launch CFrame.
        task.defer(function()
            if not controller.Running then return end
            for _,shot in pairs(shots) do matchWindPart(shot,part) end
        end)
    end))
    if effectRemote and effectRemote:IsA("RemoteEvent") then
        table.insert(controller.Connections,effectRemote.OnClientEvent:Connect(onEffect))
    end
    if effectLocal and effectLocal:IsA("BindableEvent") then
        table.insert(controller.Connections,effectLocal.Event:Connect(onEffect))
    end
end
-- END RANGED PROJECTILES


-- BEGIN TEMARI BALL
local function ballContactTime(ballPosition, ballVelocity, targetPosition, targetVelocity, radius, retainedSpeed)
    local offset = targetPosition - ballPosition
    local distance = offset.Magnitude
    if not ballVelocity then
        if retainedSpeed and retainedSpeed > 1 then
            return math.max(0, (distance - radius) / retainedSpeed), distance, retainedSpeed, retainedSpeed
        end
        if distance <= radius then return 0, distance, 0 end
        return nil, distance, 0
    end
    local relative = ballVelocity - targetVelocity
    local closing = distance > 0.001 and relative:Dot(offset / distance) or relative.Magnitude
    if closing <= 1 then return nil, distance, closing end
    -- Homing can turn a fast sideways flight inward before the next packet.
    -- Its full speed is a safer arrival bound than radial closing speed alone.
    local speed = math.max(ballVelocity.Magnitude, retainedSpeed or 0, closing)
    return math.max(0, (distance - radius) / speed), distance, closing, speed
end

local function stepTemari(now, spectating)
    local state = controller.TemariState
    if not state or not state.Model.Parent or not state.Part.Parent then
        if now < (controller.NextTemariSearch or 0) then return end
        controller.NextTemariSearch = now + 0.5
        local model = workspace:FindFirstChild("EventBall_Live", true)
        local part = model and (model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true))
        if not model or not part then controller.TemariState = nil;return end
        state = { Model = model, Part = part, Sent = false, Target = 0, Attempts = 0 }
        controller.TemariState = state
    end
    local character = localPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if state.Character ~= character then
        state.Character, state.Sent, state.Confirmed, state.Attempts = character, false, false, 0
    end
    local target = tonumber(state.Model:GetAttribute("BladeBallTargetUserId")) or 0
    if target ~= state.Target then
        if not config.DryRun and state.Target == localPlayer.UserId and state.Sent and target > 0 and target ~= localPlayer.UserId
            and now - state.LastSent < 1.5 and humanoid and humanoid.Health >= state.SentHealth - 0.1 then
            controller.Stats.temariRedirects += 1
            timingDiagnostic("temari redirected", nil, { NewTarget = target })
            print("Temari ball redirected after parry request")
        end
        state.Target, state.Sent = target, false
        state.Confirmed, state.Attempts = false, 0
        state.TargetChangedAt = now
        -- Keep the packet anchor: the first packet after a deflection can
        -- already reveal its increased speed. Its old direction is invalid.
        state.Velocity = nil
    end
    local position = state.Model:GetAttribute("NetPos")
    local netTime = state.Model:GetAttribute("NetT")
    if typeof(position) ~= "Vector3" or type(netTime) ~= "number" then return end
    if netTime ~= state.NetT then
        if state.NetT and netTime > state.NetT and netTime - state.NetT <= 0.5 then
            local velocity = (position - state.Position) / (netTime - state.NetT)
            if velocity.Magnitude == velocity.Magnitude and velocity.Magnitude < 10000 then
                state.Speed = math.max(state.Speed or 0, velocity.Magnitude)
                state.Velocity = state.SampleTarget == target and velocity or nil
            end
        else
            state.Velocity = nil
            if state.NetT and netTime < state.NetT then state.Speed = nil end
        end
        state.Position, state.NetT, state.ReceivedAt = position, netTime, now
        state.SampleTarget = target
    end
    local frame = math.clamp(now - (state.LastStep or now), 1 / 360, 1 / 30)
    state.LastStep = now
    if not config.TemariBall or not controller.Enabled or spectating or not root or not humanoid
        or humanoid.Health <= 0 or localPlayer:GetAttribute("BladeBallParticipant") ~= true
        or target ~= localPlayer.UserId or state.Confirmed then return end
    local age = now - (state.ReceivedAt or now)
    if age > 0.35 then return end
    local contact, distance, closing, speed = ballContactTime(state.Position, state.Velocity,
        root.Position, root.AssemblyLinearVelocity, config.TemariContactRadius, state.Speed)
    if not contact then return end
    local lead = math.clamp(controller.PingSeconds + age
        + math.min(controller.PingJitterSeconds or 0, 0.012) + config.TemariLeadSeconds + frame, 0.025, 2.4)
    if contact > lead or now - (controller.LastTemariParry or -math.huge) < config.TemariMinParryGap then return end
    if state.Sent then
        local retryDelay = math.max(config.TemariRetryDelay, controller.PingSeconds + 0.02)
        if (state.Attempts or 0) >= config.TemariMaxAttempts or now - state.LastSent < retryDelay then return end
        for _, name in ipairs({"Parry", "PingParry", "MoveParry", "MinorMoveParry"}) do
            if character:FindFirstChild(name) then return end
        end
    end
    if not canParry() then return end
    if config.DryRun then
        state.Sent, state.LastSent, state.SentHealth = true, now, humanoid.Health
        state.Attempts = config.TemariMaxAttempts
        controller.Stats.wouldParry += 1
        return
    end
    local ok, err = pcall(function() blockRemote:FireServer() end)
    if not ok then error(err) end
    state.Sent, state.LastSent, state.SentHealth = true, now, humanoid.Health
    state.Attempts = (state.Attempts or 0) + 1
    if state.Attempts > 1 then controller.Stats.temariRetries += 1 end
    controller.LastTemariParry, controller.LastParry = now, now
    controller.Stats.blockSends += 1
    controller.Stats.temariRequests += 1
    timingDiagnostic("temari parry sent", nil, { Distance = distance, ClosingSpeed = closing,
        ContactSeconds = contact, LeadSeconds = lead, Target = target,
        BallSpeed = speed, SampleAge = age, TargetAge = now - (state.TargetChangedAt or now),
        Attempt = state.Attempts })
    print("Temari ball parry sent", math.floor(distance * 10) / 10, "studs")
end
-- END TEMARI BALL

-- BEGIN PARRY STEP
local function step()
    if not controller.Running then
        return
    end
    if controller.AlwaysOn then controller.Enabled = true end
    local now = os.clock()
    if controller.ResponseArbiter then controller.ResponseArbiter:Begin(now)end
    readPing()
    if controller.LearningDirty and now - controller.LastLearningSave >= 10 then
        if not controller.LearningSaveQueued then
            controller.LearningSaveQueued = true
            task.defer(function()
                controller.LearningSaveQueued = false
                controller:SaveLearning()
            end)
        end
    end
    if config.TemariBall ~= nil and workspace:GetAttribute("ActiveBladeBall") == true then
        if controller.ResponseArbiter then controller.ResponseArbiter:Clear()end
        table.clear(controller.Pending)
        if controller.ClearRanged then controller.ClearRanged() end
        if controller.ActiveDash then controller:FinishOrbit("Temari ball mode", false) end
        if not controller.TemariFaulted then
            local _, spectating = getObserverContext()
            local ok, err = pcall(stepTemari, now, spectating)
            if not ok then
                controller.TemariFaulted = true
                controller.Stats.temariErrors += 1
                controller.LastTemariError = tostring(err)
                warn("Temari ball handler paused:", err)
            end
        end
        return
    end
    controller.TemariState, controller.TemariFaulted = nil, nil
    if config.LearningEnabled and now - controller.LastTrackSample >= 0.03 then
        controller.LastTrackSample = now
        local recent = controller.RecentSkillTracks
        for index = #recent, 1, -1 do
            local info = recent[index]
            if now - info.Started > 3 then
                table.remove(recent, index)
            elseif info.Track.IsPlaying then
                info.LastPosition = info.Track.TimePosition
                if info.NpcTempoTrack and info.PlayToken==controller.PlayTokens[info.Track]
                    and info.Root.Parent and not (partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(info.Character))) then
                    local tempo=sampleNpcTempo(info.NpcTempoTrack,info.Track.TimePosition,info.Track.Speed)
                    if tempo then
                        local entry=ensureLearningEntry(info.Id,info.Name)
                        if entry then
                            entry.Group=info.Group
                            entry.NpcTempo=updateNpcTempo(entry.NpcTempo,tempo)
                            controller.LearningDirty=true
                            controller.Stats.npcTempoSamples+=1
                            if entry.NpcTempo.Samples==2 then
                                print("Auto parry LEARNED NPC TEMPO",entry.Name,
                                    entry.NpcTempo.Windup,"to",entry.NpcTempo.Release,
                                    "at phase",entry.NpcTempo.Phase)
                            end
                        end
                    end
                end
                if info.Motion and info.PlayToken == controller.PlayTokens[info.Track]
                    and info.Root.Parent and now - info.Started <= 1.5 then
                    local character = info.Character
                    local blocked = character:FindFirstChild("isDashing")
                        or character:FindFirstChild("Stun") or character:FindFirstChild("Disabled")
                        or character:FindFirstChild("ForceMoveCancel")
                    sampleLungeMotion(info.Motion,now,info.Root.Position,info.Motion.Forward,blocked ~= nil)
                end
            end
        end
    end
    local _, spectating = getObserverContext()
    if controller.StepRanged and not controller.RangedFaulted then
        local ok,err=pcall(controller.StepRanged,now,spectating)
        if not ok then
            controller.RangedFaulted=true
            controller.Stats.rangedErrors+=1
            controller.LastRangedError=tostring(err)
            if controller.ClearRanged then controller.ClearRanged() end
            warn("Ranged projectile handler paused; melee remains active:",err)
        end
    end
    if spectating or not controller.Enabled then
        if controller.ResponseArbiter then controller.ResponseArbiter:Clear()end
        if controller.FinishOrbit then controller:FinishOrbit("spectating", false) end
        table.clear(controller.Pending)
        return
    end
    local function flushResponses()
        if controller.ResponseArbiter then
            controller.ResponseArbiter:Flush(now,function(row,err)
                controller.Stats.responseErrors=(controller.Stats.responseErrors or 0)+1
                timingDiagnostic("response callback failed",nil,{Source=row.Source,Reason=tostring(err)})
            end)
        end
    end
    if not next(controller.Pending) then flushResponses();return end

    local myCharacter = localPlayer.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    for binding, attack in pairs(controller.Pending) do
        local character = attack.Character
        local root = attack.Root
        if not responseEnabled(attack.Name) or not responseActorAllowed(character,Players,localPlayer.Character) then controller.Pending[binding]=nil;continue end
        if partyFilter and (config.PartyCheck~=false and partyFilter:IsCharacter(character)) then
            controller.Pending[binding] = nil
            continue
        end
        local cancelled = cancelledCast(attack)
        if not controller.Enabled
            or not myRoot
            or (not attack.Component and not attack.Gun and binding.Parent ~= character)
            or not character:IsDescendantOf(live)
            or not root.Parent
            or cancelled then
            controller.Pending[binding] = nil
            controller.Stats.cancelled += 1
            if cancelled then
                controller.Stats.feintsCancelled += 1
                timingDiagnostic("cancelled attack", attack, { Reason = "feint, fade or replayed track" })
            end
            continue
        end

        if attack.Approach then
            attack.MotionState=attack.MotionState or {}
            sampleApproachMotion(attack.MotionState,now,root.Position,root.AssemblyLinearVelocity)
        end
        local track = attack.Track
        if not track then
            track = findTrack(attack)
            attack.Track = track
            if not track and now - attack.FirstSeen > 0.45 then
                controller.Pending[binding] = nil
                skip(attack, "no track")
            end
            if not track then
                continue
            end
        end
        if cancelledCast(attack) then
            controller.Pending[binding] = nil
            controller.Stats.cancelled += 1
            controller.Stats.feintsCancelled += 1
            continue
        end
        if not attack.PlayToken then attack.PlayToken = controller.PlayTokens[track] end
        if attack.Component and attack.Learned
            and claimMeleeCue(controller.Pending, character, attack.Id, track, attack.PlayToken, now) then
            controller.Pending[binding] = nil
            continue
        end
        local castToken = attack.PlayToken or track
        if controller.HandledCasts[track] == castToken then
            controller.Pending[binding] = nil
            continue
        end
        if not track.IsPlaying or track.Speed <= 0 then
            -- A paused lunge has not finished; retain it for a bounded windup.
            local keepPaused = attack.Approach and track.IsPlaying
                and now - attack.FirstSeen <= 3
            if not keepPaused and now - attack.FirstSeen > 0.10 then
                controller.Pending[binding] = nil
            end
            continue
        end

        local position = track.TimePosition
        local speed = track.Speed
        if not attack.Name then
            attack.Name = resolvedAnimationName(attack.Id, track.Animation) or "M1"
        end
        if not attack.LearnKey then
            attack.LearnKey = learningKey(attack.Id, attack.Name)
        end
        if attack.SideDodge or attack.Name=="Charged Strike" or attack.Name=="Charged Stike" then
            attack.SideDodge,attack.Dash,attack.Retreat=true,true,false
        end
        local approachWindow = (attack.Approach or attack.MarkerComponent) and controller.ApproachWindows[attack.Id]
        if approachWindow and approachWindow.End then
            attack.StartTrail, attack.EndTrail = approachWindow.Start, approachWindow.End
        end
        if not attack.StartTrail then
            if approachWindow and approachWindow.Loading and now-attack.FirstSeen<2 then continue end
            controller.Pending[binding]=nil
            skip(attack,"no verified trail markers")
            continue
        end
        local leadMs = attack.Dash and config.DashExtraLeadMs or config.ExtraLeadMs
        local extra = leadMs / 1000
        local learned = controller.Learned[attack.LearnKey]
        if attack.AdaptiveFallbackOnly and not adaptiveRetreatActive(learned,now,config.AdaptiveDodgeFallback and config.LearningEnabled) then
            controller.Pending[binding]=nil
            continue
        end
        local calibration = learned and learned.Timing
        local npcTempo=attack.NpcMelee and learned and resolveNpcTempo(learned.NpcTempo,position,speed)
        if not attack.Dash and not attack.Approach and calibration
            and calibration.Samples >= config.TimingCalibrationSamples then
            local shift=npcTempo and npcPhaseDuration(npcTempo,calibration.Anchor,attack.StartTrail)
                or (attack.StartTrail-calibration.Anchor)/speed
            extra = math.clamp(calibration.Extra + shift, -0.06, 0.10)
        end
        if not attack.Approach and not attack.Dash and learned then
            extra=math.clamp(extra+(learned.TimingMissBias or 0),-0.06,0.10)
        end
        local trigger, deadline, lead = getTimingWindow(attack.StartTrail, speed,
            controller.PingSeconds, controller.PingJitterSeconds, extra, attack.EndTrail)
        attack.NpcTempo=npcTempo or nil
        attack.TimeToImpact,attack.TimingSpeed,attack.TimeToParryDeadline=nil,nil,nil
        if npcTempo then
            trigger,deadline,lead=getNpcTimingWindow(npcTempo,attack.StartTrail,speed,
                controller.PingSeconds,controller.PingJitterSeconds,extra,attack.EndTrail)
            attack.TimeToImpact=npcPhaseDuration(npcTempo,position,attack.StartTrail)
            attack.TimeToParryDeadline=npcPhaseDuration(npcTempo,position,deadline)
            local targetLead=npcPhaseDuration(npcTempo,trigger,attack.StartTrail)
            if targetLead>0 then attack.TimingSpeed=(attack.StartTrail-trigger)/targetLead end
        end
        local parryTrigger, parryDeadline, parryLead = trigger, deadline, lead
        local dodgeTrigger, dodgeDeadline
        local predictiveReason
        if (config.PredictiveDodge or config.AdaptiveDodgeFallback) and controller.AutoDashEnabled ~= false and not attack.Dash then
            local ok, reason = pcall(predictiveDodgeReason, now, position, speed, deadline, attack)
            if not ok then
                pauseAutomaticDash(reason)
            else
                predictiveReason = reason
            end
        end
        if predictiveReason then
            dodgeTrigger, dodgeDeadline = getTimingWindow(attack.StartTrail, speed,
                controller.PingSeconds, controller.PingJitterSeconds, config.DashExtraLeadMs / 1000, attack.EndTrail)
            if npcTempo then
                dodgeTrigger,dodgeDeadline=getNpcTimingWindow(npcTempo,attack.StartTrail,speed,
                    controller.PingSeconds,controller.PingJitterSeconds,config.DashExtraLeadMs/1000,attack.EndTrail)
            end
            -- A failed dodge must not shorten or consume the parry window.
            trigger = math.min(parryTrigger, dodgeTrigger)
            deadline = math.max(parryDeadline, dodgeDeadline)
        end
        attack.Predictive = predictiveReason ~= nil
        if attack.RetreatOnCue then
            -- Escape a roar's charge immediately, even when the replicated
            -- track arrives partway through. Never fire a stale queued charge.
            if now - attack.FirstSeen > 0.25 then
                controller.Pending[binding] = nil
                skip(attack, attack.LastBlockReason or "retreat cue expired")
                continue
            end
            trigger, deadline = 0, position + speed * 0.25
        end
        if attack.Approach and not attack.Dash and attack.EndTrail then
            -- A moving hitbox can reach us after the preferred marker send phase.
            -- Keep the cast only through its verified active trail interval;
            -- approachThreat below still requires an imminent swept collision.
            trigger, deadline = 0, attack.EndTrail
            parryTrigger, parryDeadline = trigger, deadline
        end
        attack.TriggerPosition, attack.LeadSeconds = trigger, lead
        attack.Deadline = deadline
        if position < trigger then
            continue
        end
        if position > deadline then
            -- A first-seen style variant may still be fetching its real trail
            -- markers. Retain the cue, but never extend firing into recovery
            -- using an assumed marker time.
            if approachWindow and approachWindow.Loading and now - attack.FirstSeen < 2 then
                continue
            end
            controller.Pending[binding] = nil
            local maxDistance = attack.Gun and config.GunDistance
                or attack.MaxDistance or config.ParryDistance
            local reason = (root.Position - myRoot.Position).Magnitude > maxDistance
                and "range" or (attack.LastBlockReason or "late")
            skip(attack, reason)
            continue
        end

        local distance = (root.Position - myRoot.Position).Magnitude
        local maxDistance = attack.Gun and config.GunDistance
            or attack.MaxDistance or config.ParryDistance
        if distance > maxDistance and not (attack.Approach and not attack.Dash) then
            continue
        end
        local threatens, threatReason, contact = threatensPlayer(attack, myRoot, position, speed, maxDistance)
        if not threatens then
            if not attack.AirSwingCounted then
                attack.AirSwingCounted = true
                controller.Stats.airSwingsFiltered += 1
            end
            attack.LastBlockReason = "air swing: " .. threatReason
            continue
        end
        if contact then attack.TimeToImpact=contact end
        if attack.Gun and distance > 0 then
            local direction = (myRoot.Position - root.Position).Unit
            if root.CFrame.LookVector:Dot(direction) < config.GunFacingDot then
                controller.Pending[binding] = nil
                skip(attack, "gun aim")
                continue
            end
        end
        if attack.Perilous and distance > 0 then
            local direction = myRoot.Position - root.Position
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            rayParams.FilterDescendantsInstances = { live }
            rayParams.RespectCanCollide = true
            if root.CFrame.LookVector:Dot(direction.Unit) < 0
                or workspace:Raycast(root.Position, direction, rayParams) then
                attack.LastBlockReason = "perilous not directed at player"
                continue
            end
        end
        local function respond(proposal)
            if not controller.Running or not controller.Enabled or controller.Pending[binding]~=attack
                or not root.Parent or cancelledCast(attack) then return false end
            if attack.Dash or (predictiveReason and position>=dodgeTrigger and position<=dodgeDeadline) then
                local dashFailure
                if controller.AutoDashEnabled==false then dashFailure="automatic dash paused"
                elseif now-controller.LastDash<config.MinDashGap then dashFailure="dash overlap"
                elseif config.DryRun then
                    controller.Pending[binding]=nil;controller.HandledCasts[track]=castToken
                    controller.LastDash=now;controller.Stats.wouldDash+=1
                    return true
                else
                    local responseAttack=attack
                    if predictiveReason=="temporary retreat after 3 unresolved attacks" then
                        responseAttack=table.clone(attack);responseAttack.Retreat=true;responseAttack.SideDodge=false
                    end
                    local ok,dashed,dashReason=pcall(dashAway,responseAttack,myRoot)
                    if not ok then pauseAutomaticDash(dashed);dashFailure="automatic dash fault"
                    elseif dashed then
                        if proposal then proposal.Committed=true end
                        controller.Pending[binding]=nil;controller.HandledCasts[track]=castToken
                        if predictiveReason then controller.Stats.predictiveDodgeRequests+=1 end
                        timingDiagnostic("coordinated dodge requested",attack,{Reason=predictiveReason,
                            Direction=dashReason,Distance=distance,ContactIn=attack.TimeToImpact})
                        return true
                    else dashFailure=dashReason end
                end
                attack.LastDodgeReason=dashFailure
                if attack.Dash then attack.LastBlockReason=dashFailure;return false end
            end
            if attack.AdaptiveFallbackOnly or position<parryTrigger or position>parryDeadline then return false end
            attack.Predictive=false
            attack.TriggerPosition,attack.Deadline,attack.LeadSeconds=parryTrigger,parryDeadline,parryLead
            if now-controller.LastParry<config.MinParryGap then
                attack.LastBlockReason="parry send gap";return false
            end
            if attack.NextSend and now<attack.NextSend then return false end
            local ready,reason=canParry()
            if not ready then attack.LastBlockReason=reason;return false end
            attack.LastBlockReason=nil
            if config.DryRun then
                controller.Pending[binding]=nil;controller.HandledCasts[track]=castToken
                controller.LastParry=now;controller.Stats.wouldParry+=1
                return true
            end
            local success,err=pcall(function()blockRemote:FireServer()end)
            if not success then
                attack.NextSend=now+0.025;attack.LastBlockReason="block send failed"
                timingDiagnostic("block send failed",attack,{Reason=tostring(err)})
                return false
            end
            if proposal then proposal.Committed=true end
            controller.Pending[binding]=nil;controller.HandledCasts[track]=castToken
            controller.LastParry=now;controller.Stats.blockSends+=1
            if attack.Component then controller.Stats.componentBlockSends+=1
            elseif attack.Gun then controller.Stats.gunBlockSends+=1 end
            recordAttempt(attack,distance,position)
            return true
        end
        local eta=attack.TimeToImpact or math.max(0,(attack.StartTrail-position)/speed)
        if attack.RetreatOnCue then eta=0 end
        if controller.ResponseArbiter then
            controller.ResponseArbiter:Offer({Key=attack,Source=attack.Dash and "dodge" or "melee",
                Name=attack.Name,ContactAt=now+eta,
                DeadlineAt=now+math.max(0,(deadline-position)/speed),Execute=respond})
        else respond()end
    end
    flushResponses()
end

-- END PARRY STEP
table.insert(controller.Connections, live.DescendantAdded:Connect(function(descendant)
    if descendant.Name == "ForceMoveCancel" then
        cancelEnemyCasts(descendant.Parent, descendant.Name)
    end
    if descendant:IsA("Sound") then watchPerilousSound(descendant);watchFeintSound(descendant) end
    if descendant:IsA("Humanoid") then watchObservedCombatant(descendant.Parent,descendant) end
    if descendant:IsA("Animator") then
        watchAnimator(descendant)
    else
        addCue(descendant)
    end
end))
table.insert(controller.Connections, RunService.RenderStepped:Connect(step))
table.insert(controller.Connections, RunService.PreSimulation:Connect(function(deltaTime)
    if controller.AutoDashEnabled ~= false then
        local ok, err = pcall(stepOrbit, deltaTime)
        if not ok then pauseAutomaticDash(err) end
    end
end))
table.insert(controller.Connections, UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and controller.IsManualParryInput and controller.IsManualParryInput(input) then
        controller.LastInputAt=os.clock()
    end
    if suiteSettings or processed or input.KeyCode ~= config.ToggleKey then
        return
    end
    if controller.AlwaysOn then
        controller.Enabled = true
        print("Auto parry stays ON (always-on mode)")
        return
    end
    controller.Enabled = not controller.Enabled
    if not controller.Enabled then
        controller:FinishOrbit("disabled", false)
        table.clear(controller.Pending)
        table.clear(controller.PerilousCues)
        table.clear(controller.HandledCasts)
    end
    print("Auto parry", controller.Enabled and "ON" or "OFF")
end))

for _, descendant in ipairs(live:GetDescendants()) do
    if descendant:IsA("Sound") then watchPerilousSound(descendant);watchFeintSound(descendant,true) end
    if descendant:IsA("Humanoid") then watchObservedCombatant(descendant.Parent,descendant) end
    if descendant:IsA("Animator") then
        watchAnimator(descendant)
    else
        addCue(descendant,true)
    end
end

if not suiteSettings and config.RequeueOnTeleport and type(queue_on_teleport) == "function"
    and type(isfile) == "function" and isfile("potassium_auto_parry.lua")
    and not global.__PotassiumAutoParryQueued then
    local bootstrap = [[
        local ok, source = pcall(readfile, "potassium_auto_parry.lua")
        if ok and source then
            local compiled, err = loadstring(source)
            if compiled then compiled() else warn("Auto parry reload failed:", err) end
        end
    ]]
    local ok = pcall(queue_on_teleport, bootstrap)
    if ok then
        global.__PotassiumAutoParryQueued = true
    end
end

print("Auto parry", controller.Enabled and "ON" or "OFF",
    config.DryRun and "(dry run)" or "(M1, BDA, components, adaptive dash)",
    controller.AlwaysOn and "- always ON" or "- F3 toggles")
]=]
modules[ [=[potassium_native_health_bars.lua]=] ] = [=[-- Native spectator-style bars during normal play. Always enabled by default.
-- Uses the game's bar templates; it does not enable spectator/STW mode.
if game.GameId ~= 4127666953 then return end
local config = { Enabled = true, AlwaysOn = true, Distance = 500, AlwaysOnTop = true,
    HealthColor = Color3.fromRGB(55,185,85), BloodColor = Color3.fromRGB(190,40,45),
    PostureColor = Color3.fromRGB(255,185,45), SurgeColor = Color3.fromRGB(49,184,255) }
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
while not player do task.wait(0.1);player=Players.LocalPlayer end
local live = workspace:WaitForChild("Live")
local templates = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("LocalEffects")
    :WaitForChild("TransparentWorldFX")
for _,name in ipairs({"MainHealth2","MainHealth","LimbHealth"}) do
    assert(templates:FindFirstChild(name),"Native bars: missing template "..name)
end
local rig, playerData, uiLibrary
pcall(function() rig=require(ReplicatedStorage.Modules.Rig) end)
pcall(function() playerData=require(ReplicatedStorage.Modules.PlayerData) end)
pcall(function() uiLibrary=require(ReplicatedStorage.Modules.UI_Library) end)
local global = getgenv()
local suiteSettings=global.__PotassiumSuiteSettings
local previous = global.__PotassiumNativeHealthBars
if previous and previous.Stop then previous:Stop() end
-- BEGIN SHARED PARTY FILTER
-- BEGIN PARTY MEMBERS
local function readPartyMembers(parties,selfName)
    local members,ids={},{}
    if not parties then return members,ids end
    for _,party in ipairs(parties:GetChildren()) do
        local folder=party:FindFirstChild("Members")
        if folder and folder:FindFirstChild(selfName) then
            ids[#ids+1]=party.Name
            for _,member in ipairs(folder:GetChildren()) do members[member.Name]=true end
        end
    end
    return members,ids
end
-- END PARTY MEMBERS
local function acquirePartyFilter()
    local shared=getgenv()
    local service=shared.__PotassiumPartyFilter
    if not service or service.Version~=1 or service.Stopped then
        if service and service.Stop then service:Stop() end
        local storage=game:GetService("ReplicatedStorage")
        local players=game:GetService("Players")
        service={Version=1,References=0,Members={},PartyIds={},RootConnections={},Dirty=true}
        shared.__PotassiumPartyFilter=service
        function service:Refresh()
            if self.Stopped then return end
            local state=storage:FindFirstChild("State")
            local root=state and state:FindFirstChild("Parties")
            if root~=self.Root then
                for _,connection in ipairs(self.RootConnections) do connection:Disconnect() end
                table.clear(self.RootConnections)
                self.Root=root
                if root then
                    local function changed() self.Dirty=true end
                    self.RootConnections[1]=root.DescendantAdded:Connect(changed)
                    self.RootConnections[2]=root.DescendantRemoving:Connect(changed)
                end
            end
            local mine=players.LocalPlayer
            self.Members,self.PartyIds=readPartyMembers(root,mine and mine.Name or "")
            self.Ready=root~=nil
            self.Dirty=false
        end
        function service:IsPlayer(who)
            if self.Stopped or not who then return false end
            if self.Dirty then self:Refresh() end
            return self.Members[who.Name]==true
        end
        function service:IsCharacter(character)
            return character~=nil and self:IsPlayer(players:GetPlayerFromCharacter(character)) or false
        end
        function service:Stop()
            if self.Stopped then return end
            self.Stopped=true
            if self.Heartbeat then self.Heartbeat:Disconnect() end
            for _,connection in ipairs(self.RootConnections) do connection:Disconnect() end
            table.clear(self.RootConnections)
            if shared.__PotassiumPartyFilter==self then shared.__PotassiumPartyFilter=nil end
        end
        local elapsed=0
        service.Heartbeat=game:GetService("RunService").Heartbeat:Connect(function(dt)
            elapsed+=dt
            if service.Dirty or elapsed>=0.5 then elapsed=0;service:Refresh() end
        end)
        service:Refresh()
    end
    service.References+=1
    local released=false
    local function release()
        if released then return end
        released=true
        service.References-=1
        if service.References<=0 then service:Stop() end
    end
    return service,release
end
local partyFilter,releasePartyFilter=acquirePartyFilter()
-- END SHARED PARTY FILTER

type LocalSurgeState = {
    Character: Model?, Bar: any, NextProfile: number?, Profile: {[string]: any}?,
    CharacterKey: (number | string)?, ObservedUnlock: boolean?, OwnedFlow: Instance?,
}
local controller = {Build="specter-native-bars-v1",Running=true,Enabled=config.Enabled,AlwaysOn=config.AlwaysOn,
    PartyFilter=partyFilter,
    Distance=config.Distance,Views={},Connections={},HudLabels={},BossHudLabels={},Recolored=setmetatable({},{__mode="k"}),
    LocalSurgeState=nil :: LocalSurgeState?,
    Stats={Players=0,Bars=0,Updates=0,EnemyPosture=0,EnemySurge=0,HudValues=0,BossHudValues=0}}
global.__PotassiumNativeHealthBars=controller
local limbs={"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg",
    "UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","LeftHand",
    "RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg",
    "LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"}

-- BEGIN NATIVE BAR HELPERS
local function barRatio(value,maximum)
    if type(value)~="number" or type(maximum)~="number"
        or value~=value or maximum~=maximum or maximum<=0
        or math.abs(value)==math.huge or maximum==math.huge then return nil end
    return math.clamp(value/maximum,0,1)
end

local function visibleTarget(enabled,distance,limit,isSelf,alive)
    return enabled and not isSelf and alive and distance<=limit
end

local function fillPart(gui)
    local part=gui:FindFirstChild("Content")
    for _,name in ipairs({"HealthBar","Health","FullHealth"}) do
        part=part and part:FindFirstChild(name)
    end
    return part
end

local function barColor(template)
    if template=="MainHealth" then return config.BloodColor end
    if template=="MainHealth2" or template=="LimbHealth" then return config.HealthColor end
end

local function surgeUnlocked(data,observed,level)
    if observed then return true end
    if type(data)=="table" then
        if data.UpgradedSurge==true or data.DemonicSurge==true then return true end
        local marker=type(data.ProgressionMarkers)=="table" and data.ProgressionMarkers.Surge
        if marker~=nil then return type(marker)=="table" and marker[1]=="Unlocked" or false end
    end
    return type(level)=="number" and level==level and level>=100 and level<10000
end

local function surgeRatio(flow,maximum,started,duration,now,active)
    if active then
        if type(started)~="number" or type(duration)~="number" or duration<=0
            or started~=started or duration~=duration or duration==math.huge then return nil end
        return barRatio(duration-(now-started),duration)
    end
    return barRatio(flow,maximum)
end
-- END NATIVE BAR HELPERS

local function restoreNativeColors()
    for fill,color in pairs(controller.Recolored) do
        if fill.Parent then fill.ImageColor3=color end
    end
    table.clear(controller.Recolored)
end

local function removeRow(row)
    for _,connection in ipairs(row.Connections) do connection:Disconnect() end
    row.Gui:Destroy()
end

local function removeView(character)
    local view=controller.Views[character]
    if not view then return end
    for _,row in pairs(view.Rows) do removeRow(row) end
    for _,connection in ipairs(view.Connections or {}) do connection:Disconnect() end
    for _,connection in ipairs(view.PostureConnections or {}) do connection:Disconnect() end
    for _,connection in ipairs(view.FlowConnections or {}) do connection:Disconnect() end
    if view.PostureGui then view.PostureGui:Destroy() end
    if view.SurgeGui then view.SurgeGui:Destroy() end
    if view.LevelGui then view.LevelGui:Destroy() end
    controller.Views[character]=nil
end

function controller:Stop()
    self.Running=false
    if self.SettingsRelease then self.SettingsRelease() end
    for _,connection in ipairs(self.Connections) do connection:Disconnect() end
    for character in pairs(self.Views) do removeView(character) end
    for _,entry in pairs(self.HudLabels) do entry.Label:Destroy() end
    table.clear(self.HudLabels)
    for _,entry in pairs(self.BossHudLabels) do entry.Label:Destroy() end
    table.clear(self.BossHudLabels)
    restoreNativeColors()
    if self.ReleaseLocalSurge then self:ReleaseLocalSurge() end
    if global.__PotassiumNativeHealthBars==self then global.__PotassiumNativeHealthBars=nil end
    releasePartyFilter()
end

local function originPosition()
    local camera=workspace.CurrentCamera
    local subject=camera and camera.CameraSubject
    if subject and subject:IsA("Humanoid") and subject.Parent~=player.Character then
        local root=subject.Parent and subject.Parent:FindFirstChild("HumanoidRootPart")
        if root then return root.Position end
    end
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    return root and root.Position or (camera and camera.CFrame.Position)
end

local function rowEnabled(template)
    if not suiteSettings then return controller.Enabled end
    local v=suiteSettings.Values
    return controller.Enabled and ((template=="MainHealth2" and v.HealthBar)
        or (template=="MainHealth" and v.BloodBar) or (template=="LimbHealth" and v.LimbBars))
end

local function nativeVisible(parent,name)
    for _,child in ipairs(parent:GetChildren()) do
        if child.Name==name and child:IsA("BillboardGui") and child.Enabled then
            local fill=fillPart(child)
            local color=barColor(name)
            if fill and color then
                if not controller.Recolored[fill] then controller.Recolored[fill]=fill.ImageColor3 end
                fill.ImageColor3=color
            end
            return true
        end
    end
    return false
end

local function createRow(source,descriptor)
    local gui=templates[descriptor.Template]:Clone()
    local fill=fillPart(gui)
    if not fill then gui:Destroy();return nil end
    local color=barColor(descriptor.Template)
    if color then
        fill.ImageColor3=color
        fill.ImageTransparency=0
    end
    local maximum=source:IsA("Humanoid") and "MaxHealth" or "MaxValue"
    local ok=pcall(function() return source[descriptor.Property],source[maximum] end)
    if not ok then gui:Destroy();return nil end
    gui.Name="PotassiumNative_"..descriptor.Template
    gui.Active=false
    gui.Adornee=nil
    gui.MaxDistance=math.huge
    gui.AlwaysOnTop=config.AlwaysOnTop
    gui.Parent=descriptor.Parent
    local row={Gui=gui,Parent=descriptor.Parent,Template=descriptor.Template,
        Source=source,Connections={},Suppressed=false}
    local function update()
        if not controller.Running or not gui.Parent then return end
        local valid,value,max=pcall(function() return source[descriptor.Property],source[maximum] end)
        local ratio=valid and barRatio(value,max) or nil
        row.Ratio=ratio
        if ratio then fill.Size=UDim2.new(ratio,0,1,0) end
        gui.Enabled=rowEnabled(descriptor.Template) and ratio~=nil and not row.Suppressed
        controller.Stats.Updates+=1
    end
    row.Update=update
    row.Connections[1]=source:GetPropertyChangedSignal(descriptor.Property):Connect(update)
    row.Connections[2]=source:GetPropertyChangedSignal(maximum):Connect(update)
    update()
    return row
end

local function valueOf(object,property)
    if not object then return nil end
    local ok,value=pcall(function() return object[property or "Value"] end)
    return ok and type(value)=="number" and value or nil
end

local function profileData(who,state)
    local now=os.clock()
    if now<(state.NextProfile or 0) then return state.Profile end
    state.NextProfile=now+0.5
    local ok,profile=pcall(function() return playerData and playerData:GetProfile(who) end)
    local data=ok and profile and profile.Data
    if type(data)~="table" then state.Profile=nil;return nil end
    if state.CharacterKey and data.CharacterKey and state.CharacterKey~=data.CharacterKey then
        state.ObservedUnlock=nil
    end
    state.CharacterKey=data.CharacterKey
    state.Profile=data
    return data
end

local function updateEnemyPosture(view)
    if not controller.Running then return end
    local character=view.Character
    local posture=character:FindFirstChild("Posture")
    if view.PostureValue~=posture then
        for _,connection in ipairs(view.PostureConnections) do connection:Disconnect() end
        table.clear(view.PostureConnections)
        view.PostureValue=posture
        if posture then
            view.PostureConnections[1]=posture:GetPropertyChangedSignal("Value"):Connect(function() updateEnemyPosture(view) end)
            local ok,signal=pcall(posture.GetPropertyChangedSignal,posture,"MaxValue")
            if ok then view.PostureConnections[#view.PostureConnections+1]=signal:Connect(function() updateEnemyPosture(view) end) end
        end
    end
    local ratio=barRatio(valueOf(posture),valueOf(posture,"MaxValue"))
    if ratio~=nil and not view.PostureGui then
        local gui=templates.MainHealth2:Clone()
        gui.Name="PotassiumNative_Posture"
        gui.Active=false;gui.Adornee=nil;gui.MaxDistance=math.huge
        gui.AlwaysOnTop=config.AlwaysOnTop
        gui.StudsOffsetWorldSpace-=Vector3.new(0,character:GetAttribute("Race")=="Demon" and 0.8 or 0.4,0)
        local fill=fillPart(gui)
        fill.ImageColor3=config.PostureColor
        gui.Parent=view.Root
        view.PostureGui,view.PostureFill=gui,fill
    end
    if view.PostureGui then
        view.PostureGui.Enabled=controller.Enabled and (not suiteSettings or suiteSettings.Values.PostureBar) and ratio~=nil
        if ratio~=nil then view.PostureFill.Size=UDim2.new(ratio,0,1,0) end
    end
    view.PostureRatio=ratio
end

local function updateEnemySurge(view)
    if not controller.Running then return end
    local character=view.Character
    local flow=character:FindFirstChild("Flow")
    if view.Flow~=flow then
        for _,connection in ipairs(view.FlowConnections) do connection:Disconnect() end
        table.clear(view.FlowConnections)
        view.Flow=flow
        if flow then
            view.FlowConnections[1]=flow:GetPropertyChangedSignal("Value"):Connect(function() updateEnemySurge(view) end)
            local ok,signal=pcall(flow.GetPropertyChangedSignal,flow,"MaxValue")
            if ok then view.FlowConnections[#view.FlowConnections+1]=signal:Connect(function() updateEnemySurge(view) end) end
        end
    end
    local data=profileData(view.Player,view)
    local surged=character:FindFirstChild("Surged")
    if surged or character:GetAttribute("CanSurge")==true then view.ObservedUnlock=true end
    local level=character:GetAttribute("LVL") or view.Player:GetAttribute("LVL")
    local unlocked=surgeUnlocked(data,view.ObservedUnlock,level)
    local ratio
    if unlocked then
        ratio=surgeRatio(valueOf(flow),valueOf(flow,"MaxValue"),
            surged and valueOf(surged:FindFirstChild("__StartedAt")),
            surged and valueOf(surged:FindFirstChild("__Length")),workspace:GetServerTimeNow(),surged~=nil)
    end
    if ratio~=nil and not view.SurgeGui then
        local gui=templates.MainHealth2:Clone()
        gui.Name="PotassiumNative_Surge"
        gui.Active=false;gui.Adornee=nil;gui.MaxDistance=math.huge
        gui.AlwaysOnTop=config.AlwaysOnTop
        gui.StudsOffsetWorldSpace-=Vector3.new(0,character:GetAttribute("Race")=="Demon" and 1.2 or 0.8,0)
        local fill=fillPart(gui)
        fill.ImageColor3=config.SurgeColor
        gui.Parent=view.Root
        view.SurgeGui,view.SurgeFill=gui,fill
    end
    if view.SurgeGui then
        view.SurgeGui.Enabled=controller.Enabled and (not suiteSettings or suiteSettings.Values.EnemySurgeBar) and ratio~=nil
        if ratio~=nil then view.SurgeFill.Size=UDim2.new(ratio,0,1,0) end
    end
    view.SurgeRatio=ratio
    view.SurgeActive=surged~=nil
end

function controller:ReleaseLocalSurge()
    local state=self.LocalSurgeState
    local bar=state and state.Bar
    if not bar or bar.Destroyed or not bar.page or not bar.page.Parent then return end
    local character=player.Character
    local surged=character and character:FindFirstChild("Surged")
    if surged then
        bar:BindToTimedInstance(surged)
        bar:Toggle(true)
    elseif state.OwnedFlow and bar.instance==state.OwnedFlow then
        bar:UnbindInstance()
        bar:Toggle(false)
    end
    state.OwnedFlow=nil
end

local function refreshLocalSurge()
    local character=player.Character
    local tops=uiLibrary and uiLibrary.loadedUI and uiLibrary.loadedUI.TopBars
    local bar=tops and tops.bars and tops.bars.Surge
    if not bar or bar.Destroyed or not bar.page or not bar.page.Parent then return end
    local state: LocalSurgeState?=controller.LocalSurgeState
    if not state or state.Character~=character or state.Bar~=bar then
        controller:ReleaseLocalSurge()
        local newState: LocalSurgeState={Character=character,Bar=bar}
        state=newState
        controller.LocalSurgeState=newState
    end
    assert(state)
    if not character then return end
    local data=profileData(player,state)
    local surged=character:FindFirstChild("Surged")
    if surged or character:GetAttribute("CanSurge")==true then state.ObservedUnlock=true end
    local flow=character:FindFirstChild("Flow")
    local v=suiteSettings and suiteSettings.Values
    if v and (not v.OwnSurgeBar or (surged and v.HideActiveSurge)) then
        controller:ReleaseLocalSurge();bar:Toggle(false);controller.Stats.LocalSurge=false;return
    end
    if surged then
        local started=surged:FindFirstChild("__StartedAt")
        local length=surged:FindFirstChild("__Length")
        if started and length then
            if bar.StartedAtValue~=started then bar:BindToTimedInstance(surged) end
            if not bar.page.Visible then bar:Toggle(true) end
            state.OwnedFlow=nil
        end
    elseif (not v or v.PreSurgeMeter) and (suiteSettings~=nil or controller.Enabled) and surgeUnlocked(data,state.ObservedUnlock,character:GetAttribute("LVL"))
        and barRatio(valueOf(flow),valueOf(flow,"MaxValue"))~=nil then
        if bar.instance~=flow then bar:BindToInstance(flow,"Value","MaxValue","Changed") end
        if not bar.page.Visible then bar:Toggle(true) end
        state.OwnedFlow=flow
    else
        controller:ReleaseLocalSurge()
        if bar.page.Visible then bar:Toggle(false) end
    end
    controller.Stats.LocalSurge=bar.page.Visible
end

-- BEGIN HUD VALUES
local function hudValueText(value,maximum,timed)
    if barRatio(value,maximum)==nil then return nil end
    local function numberText(number)
        return string.format("%.0f",number)
    end
    value=math.clamp(value,0,maximum)
    return numberText(value).."/"..numberText(maximum)..(timed and "s" or "")
end

local function refreshHudValues()
    local tops=uiLibrary and uiLibrary.loadedUI and uiLibrary.loadedUI.TopBars
    local bars=tops and tops.bars
    local seen={}
    local count=0
    for _,name in ipairs({"Health","Lifeforce","Posture","Surge"}) do
        local bar=bars and bars[name]
        local page=bar and bar.page
        if page and page.Parent and not bar.Destroyed then
            seen[name]=true
            local entry=controller.HudLabels[name]
            if entry and entry.Page~=page then entry.Label:Destroy();entry=nil end
            if not entry then
                local label=Instance.new("TextLabel")
                label.Name="PotassiumCurrentMax"
                label.BackgroundTransparency=1
                label.Size=UDim2.fromScale(1,1)
                label.Position=UDim2.fromScale(0,0)
                label.Font=Enum.Font.GothamBold
                label.TextSize=12
                label.TextColor3=Color3.fromRGB(245,245,245)
                label.TextStrokeColor3=Color3.new(0,0,0)
                label.TextStrokeTransparency=0.15
                label.ZIndex=math.max(page.ZIndex,bar.Bar and bar.Bar.ZIndex or 1,bar.Lag and bar.Lag.ZIndex or 1)+10
                label.Parent=page
                entry={Page=page,Label=label}
                controller.HudLabels[name]=entry
            end
            local text
            if bar.StartedAtValue and bar.LengthValue then
                local started=valueOf(bar.StartedAtValue)
                local duration=valueOf(bar.LengthValue)
                if started and duration then
                    text=hudValueText(duration-(workspace:GetServerTimeNow()-started),duration,true)
                end
            elseif bar.instance and bar.instance.Parent then
                text=hudValueText(valueOf(bar.instance,bar.valueProperty),valueOf(bar.instance,bar.maxValueProperty),false)
            elseif bar.valueInstance and bar.maxValueInstance then
                text=hudValueText(valueOf(bar.valueInstance),valueOf(bar.maxValueInstance),false)
            end
            local display=text or ""
            if entry.Label.Text~=display then entry.Label.Text=display end
            entry.Label.Visible=(suiteSettings and suiteSettings.Values.OwnHudValues or not suiteSettings and controller.Enabled) and page.Visible and text~=nil
            if entry.Label.Visible then count+=1 end
        end
    end
    for name,entry in pairs(controller.HudLabels) do
        if not seen[name] then entry.Label:Destroy();controller.HudLabels[name]=nil end
    end
    controller.Stats.HudValues=count
end
-- END HUD VALUES

-- BEGIN BOSS HUD VALUES
local function refreshBossHudValues()
    local bosses=uiLibrary and uiLibrary.loadedUI and uiLibrary.loadedUI.BossBars
    local seen,count={},0
    for bar in pairs(bosses and bosses.activeBars or {}) do
        local page=bar.page
        if page and page.Parent and not bar.Destroyed and not bar.dismissing then
            seen[bar]=true
            local entry=controller.BossHudLabels[bar]
            if entry and entry.Page~=page then entry.Label:Destroy();entry=nil end
            if not entry then
                local label=Instance.new("TextLabel")
                label.Name="PotassiumBossCurrentMax"
                label.BackgroundTransparency=1
                label.Size=UDim2.fromScale(1,1)
                label.Font=Enum.Font.GothamBold
                label.TextSize=12
                label.TextColor3=Color3.fromRGB(245,245,245)
                label.TextStrokeColor3=Color3.new(0,0,0)
                label.TextStrokeTransparency=0.15
                local fill=page:FindFirstChild("Fill")
                label.ZIndex=math.max(page.ZIndex,fill and fill.ZIndex or 1)+10
                label.Parent=page
                entry={Page=page,Label=label}
                controller.BossHudLabels[bar]=entry
            end
            local character=bar.character
            local humanoid=character and character:FindFirstChildOfClass("Humanoid")
            local text
            if humanoid then
                local shield=character:FindFirstChild("HealthShield")
                local maximum=character:GetAttribute("HealthShieldMax")
                local current=valueOf(shield)
                if current and current>0 and barRatio(current,maximum)~=nil then
                    text="Shield "..hudValueText(current,maximum,false)
                else
                    text=hudValueText(humanoid.Health,humanoid.MaxHealth,false)
                end
            end
            local display=text or ""
            if entry.Label.Text~=display then entry.Label.Text=display end
            entry.Label.Visible=(suiteSettings and suiteSettings.Values.BossHudValues or not suiteSettings and controller.Enabled) and page.Visible and text~=nil
            if entry.Label.Visible then count+=1 end
        end
    end
    for bar,entry in pairs(controller.BossHudLabels) do
        if not seen[bar] then entry.Label:Destroy();controller.BossHudLabels[bar]=nil end
    end
    controller.Stats.BossHudValues=count
end
-- END BOSS HUD VALUES

local function updateLevel(view)
    -- LVL matches invested skill-tree nodes in the game's level display.
    -- trueLVL can include progression that has not been invested yet.
    local level=view.Character:GetAttribute("LVL")
    if type(level)~="number" then level=view.Player:GetAttribute("LVL") end
    local valid=type(level)=="number" and level==level and level>=0 and level<10000
    if valid and not view.LevelGui then
        local gui=Instance.new("BillboardGui")
        gui.Name="PotassiumNative_Level"
        gui.Size=UDim2.fromOffset(90,16)
        gui.StudsOffsetWorldSpace=Vector3.new(0,4.5,0)
        gui.AlwaysOnTop=config.AlwaysOnTop
        gui.MaxDistance=math.huge
        gui.Active=false
        local label=Instance.new("TextLabel")
        label.Name="Level"
        label.Size=UDim2.fromScale(1,1)
        label.BackgroundTransparency=1
        label.Font=Enum.Font.GothamBold
        label.TextSize=12
        label.TextColor3=Color3.fromRGB(235,240,245)
        label.TextStrokeColor3=Color3.new(0,0,0)
        label.TextStrokeTransparency=0.15
        label.Parent=gui
        gui.Parent=view.Root
        view.LevelGui,view.LevelLabel=gui,label
    end
    if view.LevelGui then
        view.LevelGui.Enabled=controller.Enabled and (not suiteSettings or suiteSettings.Values.LevelLabels) and valid
        if valid and view.Level~=level then
            view.LevelLabel.Text="Lv. "..math.floor(level)
            view.Level=level
        end
    end
end

local function reconcile(character,root,humanoid,who)
    local view=controller.Views[character]
    if not view then
        view={Rows={},Connections={},PostureConnections={},FlowConnections={},Character=character,Root=root,Player=who}
        controller.Views[character]=view
        local function changed(child)
            if child.Name=="Posture" then updateEnemyPosture(view) end
            if child.Name=="Flow" or child.Name=="Surged" then updateEnemySurge(view) end
        end
        view.Connections[1]=character.ChildAdded:Connect(changed)
        view.Connections[2]=character.ChildRemoved:Connect(changed)
        view.Connections[3]=who:GetAttributeChangedSignal("LVL"):Connect(function() updateLevel(view) end)
        view.Connections[4]=character:GetAttributeChangedSignal("LVL"):Connect(function() updateLevel(view) end)
        view.Connections[5]=character:GetAttributeChangedSignal("CanSurge"):Connect(function() updateEnemySurge(view) end)
    end
    local wanted={[humanoid]={Template="MainHealth2",Parent=root,Property="Health"}}
    if character:GetAttribute("Race")=="Demon" then
        local lifeforce=character:FindFirstChild("Lifeforce")
        if lifeforce then wanted[lifeforce]={Template="MainHealth",Parent=root,Property="Value"} end
        for _,name in ipairs(limbs) do
            local part=character:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                local health=part:FindFirstChild("LIMB_HEALTH")
                if health then
                    local parent=part
                    if rig and type(rig.GetLimbMarkerParent)=="function" then
                        local ok,result=pcall(rig.GetLimbMarkerParent,character,part)
                        if ok and result then parent=result end
                    end
                    wanted[health]={Template="LimbHealth",Parent=parent,Property="Value"}
                end
            end
        end
    end
    for source,row in pairs(view.Rows) do
        local descriptor=wanted[source]
        if not descriptor or row.Parent~=descriptor.Parent or not row.Gui.Parent then
            removeRow(row);view.Rows[source]=nil
        end
    end
    for source,descriptor in pairs(wanted) do
        local row=view.Rows[source]
        if not row then row=createRow(source,descriptor);view.Rows[source]=row end
        if row then
            row.Suppressed=nativeVisible(row.Parent,row.Template)
            row.Gui.Enabled=rowEnabled(row.Template) and row.Ratio~=nil and not row.Suppressed
        end
    end
    updateEnemyPosture(view)
    updateEnemySurge(view)
    updateLevel(view)
end

local function refresh()
    if not controller.Running then return end
    if controller.AlwaysOn then controller.Enabled=true end
    if not controller.Enabled then restoreNativeColors() end
    local origin=originPosition()
    local present={}
    if origin and controller.Enabled then
        for _,other in ipairs(Players:GetPlayers()) do
            local character=other.Character
            local root=character and character:FindFirstChild("HumanoidRootPart")
            local humanoid=character and character:FindFirstChildOfClass("Humanoid")
            if root and humanoid and character:IsDescendantOf(live)
                and (not suiteSettings or suiteSettings:ShowEspTarget(character:GetAttribute("Race"),partyFilter:IsPlayer(other)))
                and visibleTarget(controller.Enabled,(root.Position-origin).Magnitude,
                    controller.Distance,other==player,humanoid.Health>0) then
                present[character]=true
                reconcile(character,root,humanoid,other)
            end
        end
    end
    local count,bars,postureBars,surgeBars=0,0,0,0
    for character,view in pairs(controller.Views) do
        if not present[character] then removeView(character)
        else
            count+=1
            for _ in pairs(view.Rows) do bars+=1 end
            if view.PostureGui and view.PostureGui.Enabled then postureBars+=1 end
            if view.SurgeGui and view.SurgeGui.Enabled then surgeBars+=1 end
        end
    end
    controller.Stats.Players=count
    controller.Stats.Bars=bars
    controller.Stats.EnemyPosture=postureBars
    controller.Stats.EnemySurge=surgeBars
    refreshLocalSurge()
end

local elapsed=0
controller.Connections[#controller.Connections+1]=RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt
    if elapsed>=0.2 then elapsed=0;refresh() end
    for _,view in pairs(controller.Views) do if view.SurgeActive then updateEnemySurge(view) end end
    refreshHudValues()
    refreshBossHudValues()
end)
controller.Connections[#controller.Connections+1]=UserInputService.InputBegan:Connect(function(input,processed)
    if not suiteSettings and not processed and input.KeyCode==Enum.KeyCode.F4 then
        if controller.AlwaysOn then controller.Enabled=true;refresh();return end
        controller.Enabled=not controller.Enabled
        refresh()
        print("Native health bars",controller.Enabled and "ON" or "OFF")
    end
end)

if suiteSettings then
    controller.SettingsRelease=suiteSettings:Subscribe("native-bars",function(v)
        controller.AlwaysOn=false;controller.Enabled=v.ESPEnabled;controller.Distance=v.ESPDistance
        config.AlwaysOnTop=v.ThroughWalls
        for _,view in pairs(controller.Views) do
            for _,row in pairs(view.Rows) do row.Gui.AlwaysOnTop=v.ThroughWalls;row.Update() end
            for _,name in ipairs({"PostureGui","SurgeGui","LevelGui"}) do
                if view[name] then view[name].AlwaysOnTop=v.ThroughWalls end
            end
        end
        refresh();refreshHudValues();refreshBossHudValues()
    end)
end

refresh()
refreshHudValues()
refreshBossHudValues()
if not suiteSettings and type(queue_on_teleport)=="function" and type(isfile)=="function"
    and isfile("potassium_native_health_bars.lua") and not global.__NativeHealthBarsQueued then
    local ok=pcall(queue_on_teleport,[[
        if isfile("potassium_native_health_bars.lua") then
            local fn=loadstring(readfile("potassium_native_health_bars.lua"))
            if fn then fn() end
        end
    ]])
    if ok then global.__NativeHealthBarsQueued=true end
end
print("Native spectator-style health bars loaded.",controller.AlwaysOn and "Always ON; range" or "F4 toggles; range",controller.Distance)
]=]
modules[ [=[potassium_bda_cooldowns.lua]=] ] = [=[-- Nearest demon's normal move cooldowns on the left, BDA cooldowns on the right.
-- F5 toggles both panels together, independently of the vitals ESP.
-- Reads replicated Tool/Cooldown state; never sends combat input.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
while not player do task.wait(0.1);player=Players.LocalPlayer end
local global=getgenv()
local suiteSettings=global.__PotassiumSuiteSettings
local previous=global.__PotassiumBdaCooldowns
local inheritedStarts={}
if previous and previous.Starts then
    for object,mark in pairs(previous.Starts) do
        if object.Parent then inheritedStarts[object]=mark.At and {At=mark.At} or {} end
    end
end
if previous and previous.Stop then previous:Stop() end
-- BEGIN SHARED PARTY FILTER
-- BEGIN PARTY MEMBERS
local function readPartyMembers(parties,selfName)
    local members,ids={},{}
    if not parties then return members,ids end
    for _,party in ipairs(parties:GetChildren()) do
        local folder=party:FindFirstChild("Members")
        if folder and folder:FindFirstChild(selfName) then
            ids[#ids+1]=party.Name
            for _,member in ipairs(folder:GetChildren()) do members[member.Name]=true end
        end
    end
    return members,ids
end
-- END PARTY MEMBERS
local function acquirePartyFilter()
    local shared=getgenv()
    local service=shared.__PotassiumPartyFilter
    if not service or service.Version~=1 or service.Stopped then
        if service and service.Stop then service:Stop() end
        local storage=game:GetService("ReplicatedStorage")
        local players=game:GetService("Players")
        service={Version=1,References=0,Members={},PartyIds={},RootConnections={},Dirty=true}
        shared.__PotassiumPartyFilter=service
        function service:Refresh()
            if self.Stopped then return end
            local state=storage:FindFirstChild("State")
            local root=state and state:FindFirstChild("Parties")
            if root~=self.Root then
                for _,connection in ipairs(self.RootConnections) do connection:Disconnect() end
                table.clear(self.RootConnections)
                self.Root=root
                if root then
                    local function changed() self.Dirty=true end
                    self.RootConnections[1]=root.DescendantAdded:Connect(changed)
                    self.RootConnections[2]=root.DescendantRemoving:Connect(changed)
                end
            end
            local mine=players.LocalPlayer
            self.Members,self.PartyIds=readPartyMembers(root,mine and mine.Name or "")
            self.Ready=root~=nil
            self.Dirty=false
        end
        function service:IsPlayer(who)
            if self.Stopped or not who then return false end
            if self.Dirty then self:Refresh() end
            return self.Members[who.Name]==true
        end
        function service:IsCharacter(character)
            return character~=nil and self:IsPlayer(players:GetPlayerFromCharacter(character)) or false
        end
        function service:Stop()
            if self.Stopped then return end
            self.Stopped=true
            if self.Heartbeat then self.Heartbeat:Disconnect() end
            for _,connection in ipairs(self.RootConnections) do connection:Disconnect() end
            table.clear(self.RootConnections)
            if shared.__PotassiumPartyFilter==self then shared.__PotassiumPartyFilter=nil end
        end
        local elapsed=0
        service.Heartbeat=game:GetService("RunService").Heartbeat:Connect(function(dt)
            elapsed+=dt
            if service.Dirty or elapsed>=0.5 then elapsed=0;service:Refresh() end
        end)
        service:Refresh()
    end
    service.References+=1
    local released=false
    local function release()
        if released then return end
        released=true
        service.References-=1
        if service.References<=0 then service:Stop() end
    end
    return service,release
end
local partyFilter,releasePartyFilter=acquirePartyFilter()
-- END SHARED PARTY FILTER

local controller={Build="specter-cooldowns-v1",Running=true,Enabled=true,Distance=500,
    PartyFilter=partyFilter,
    Connections={},Tools={},Starts=inheritedStarts,Rows={},NextOrdinal=0,
    Stats={WatchedTools=0,Active=0,Timed=0,Unknown=0},LastRows={},DemonLastRows={}}
global.__PotassiumBdaCooldowns=controller

-- BEGIN BDA HELPERS
local normalDemonMoves={
    clawstrike="Claw Strike",kickcourse="Kick Course",leapkick="Leap Kick",
    demonroar="Demon Roar",focusedroar="Focused Roar",smash="Smash",
    shadowstrike="Shadow Strike",lungebite="Lunge Bite",
}

local function demonMoveName(tool)
    if not tool:IsA("Tool") then return nil end
    for _,name in ipairs({tool:GetAttribute("ToolName") or "",
        tool:GetAttribute("LoadoutName") or "",tool.Name}) do
        if type(name)=="string" then
            local move=normalDemonMoves[name:lower():gsub("[^a-z]","")]
            if move then return move end
        end
    end
end

local function isDemonTool(tool)
    return demonMoveName(tool)~=nil
end

local function isBdaTool(tool)
    return tool:IsA("Tool") and tool:GetAttribute("BDA")==true and not isDemonTool(tool)
end

local function isSlayerTool(tool)
    if not tool:IsA("Tool") or isDemonTool(tool) or tool:GetAttribute("BDA")==true then return false end
    local name=tool:GetAttribute("ToolName") or tool:GetAttribute("LoadoutName") or tool.Name
    local utility={Chase=true,Disguise=true,Dash=true,Configure=true,["Swap Style"]=true,Feast=true}
    if utility[name] then return false end
    local composition=tool:GetAttribute("Composition")
    return tool:GetAttribute("Move")==true or (type(composition)=="string" and composition~="" and composition~="[]")
end

local function cooldownCategory(tool,race)
    if isDemonTool(tool) then return "Demon" end
    if isBdaTool(tool) then return "BDA" end
    if (race=="Human" or race=="Hybrid") and isSlayerTool(tool) then return "Slayer" end
end

local function isCooldown(object)
    return object.Name=="Cooldown" or object.Name=="SuperCooldown"
end

local function cooldownRow(tool,starts,now,category)
    category=category or "BDA"
    if cooldownCategory(tool,category=="Slayer" and "Human" or nil)~=category then return nil end
    local count,unknown,remaining,ratio=0,false,0,nil
    for _,object in ipairs(tool:GetChildren()) do
        if isCooldown(object) then
            count+=1
            local length=object:GetAttribute("Length")
            if type(length)~="number" then length=object:GetAttribute("CooldownLength") end
            local start=starts[object]
            if not start or not start.At or type(length)~="number" or length~=length
                or length<=0 or length==math.huge then
                unknown=true
            else
                local left=math.max(0,length-math.max(0,now-start.At))
                if left>=remaining then remaining,ratio=left,math.clamp(left/length,0,1) end
            end
        end
    end
    if count==0 then return nil end
    local name=category=="Demon" and demonMoveName(tool)
        or tool:GetAttribute("ToolName") or tool:GetAttribute("LoadoutName") or tool.Name
    name=tostring(name):gsub("[\r\n]"," "):sub(1,60)
    local timed=not unknown and remaining>0
    return {Name=name,Text=timed and ("~"..math.ceil(remaining).."s") or "Active",
        Remaining=timed and remaining or nil,Ratio=timed and ratio or nil,
        Timed=timed,Count=count,Category=category}
end

local function eligibleTarget(isSelf,alive,distance,limit,isParty)
    return not isSelf and not isParty and alive and distance<=limit
end
-- END BDA HELPERS

-- BEGIN BDA WATCHERS
local function unwatchTool(tool)
    local watch=controller.Tools[tool]
    if not watch then return end
    for _,connection in ipairs(watch.Connections) do connection:Disconnect() end
    controller.Tools[tool]=nil
end

local function watchTool(tool,owner)
    if controller.Tools[tool] then controller.Tools[tool].Owner=owner;return end
    controller.NextOrdinal+=1
    local watch={Connections={},Ordinal=controller.NextOrdinal,Owner=owner}
    controller.Tools[tool]=watch
    -- Existing objects may already be partway through their cooldown.
    for _,object in ipairs(tool:GetChildren()) do
        if isCooldown(object) and not controller.Starts[object] then controller.Starts[object]={} end
    end
    watch.Connections[1]=tool.ChildAdded:Connect(function(object)
        if controller.Running and isCooldown(object) and not controller.Starts[object] then
            controller.Starts[object]={At=os.clock()}
        end
    end)
    -- Keep timing entries through reparenting; moving an existing tag
    -- between containers must not restart its countdown.
end
-- END BDA WATCHERS

-- NATIVE COOLDOWN SKIN
local artwork=game.ReplicatedStorage.Assets.UI
local inkArtwork=artwork:WaitForChild("InfoFrameTemplate")
local goldArtwork=artwork:WaitForChild("PartyTemplate"):FindFirstChild("BG")
local nativeGold=Color3.fromRGB(232,211,148)
local function skinImage(template,parent)
    local image=Instance.new("ImageLabel")
    image.BackgroundTransparency=1;image.BorderSizePixel=0
    image.Image=template.Image;image.ImageColor3=template.ImageColor3
    image.ScaleType=template.ScaleType;image.SliceCenter=template.SliceCenter;image.SliceScale=template.SliceScale
    image.Parent=parent
    return image
end
controller.Theme="native-gold-ink-v1"

local screen=Instance.new("ScreenGui")
screen.Name="Potassium_BDA_Cooldowns"
screen.ResetOnSpawn=false
screen.IgnoreGuiInset=true
screen.DisplayOrder=50
screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
local panels={}
-- BEGIN COOLDOWN POSITION MATH
local function cooldownPanelBounds(sw,sh,w,h)
    local mx=math.min(8,math.max(0,(sw-w)/2))
    local my=math.min(8,math.max(0,(sh-h)/2))
    return mx,my,math.max(0,sw-w-2*mx),math.max(0,sh-h-2*my)
end
local function cooldownPanelPlacement(position,sw,sh,w,h)
    local mx,my,tx,ty=cooldownPanelBounds(sw,sh,w,h)
    return mx+tx*position.X,my+ty*position.Y
end
local function cooldownPanelFraction(x,y,sw,sh,w,h)
    local mx,my,tx,ty=cooldownPanelBounds(sw,sh,w,h)
    return {X=math.clamp((x-mx)/math.max(1,tx),0,1),Y=math.clamp((y-my)/math.max(1,ty),0,1)}
end
-- END COOLDOWN POSITION MATH

-- BEGIN DRAGGABLE COOLDOWN PANELS
local layoutFile="potassium_cooldown_positions_4127666953.json"
local HttpService=game:GetService("HttpService")
controller.PanelPositions={}
controller.DragHandles={}
if not suiteSettings and type(readfile)=="function" then
    local ok,data=pcall(function() return HttpService:JSONDecode(readfile(layoutFile)) end)
    if ok and type(data)=="table" and data.version==1 then
        for _,category in ipairs({"BDA","Demon","Slayer"}) do
            local p=type(data.positions)=="table" and data.positions[category]
            if type(p)=="table" and type(p.X)=="number" and type(p.Y)=="number"
                and p.X==p.X and p.Y==p.Y and math.abs(p.X)<math.huge and math.abs(p.Y)<math.huge then
                controller.PanelPositions[category]={X=math.clamp(p.X,0,1),Y=math.clamp(p.Y,0,1)}
            end
        end
    end
end
local function panelPositions()
    return suiteSettings and suiteSettings.CooldownPositions or controller.PanelPositions
end
local function placePanel(frame,position)
    local size,extent=frame.AbsoluteSize,screen.AbsoluteSize
    local x,y=cooldownPanelPlacement(position,extent.X,extent.Y,size.X,size.Y)
    frame.AnchorPoint=Vector2.zero
    frame.Position=UDim2.fromOffset(x,y)
end
local function finishPanelDrag()
    local drag=controller.PanelDrag
    if not drag then return end
    controller.PanelDrag=nil
    if not drag.Moved then return end
    local frame=panels[drag.Category].Frame
    local extent,size=screen.AbsoluteSize,frame.AbsoluteSize
    local p=cooldownPanelFraction(frame.Position.X.Offset,frame.Position.Y.Offset,extent.X,extent.Y,size.X,size.Y)
    if suiteSettings then
        suiteSettings:SetCooldownPosition(drag.Category,p.X,p.Y)
        local ok,reason=suiteSettings:Save()
        if not ok then warn("Could not save cooldown panel position:",reason) end
    else
        controller.PanelPositions[drag.Category]=p
        local ok,reason=pcall(function()
            assert(type(writefile)=="function","File saving unavailable")
            writefile(layoutFile,HttpService:JSONEncode({version=1,positions=controller.PanelPositions}))
        end)
        if not ok then warn("Could not save cooldown panel position:",reason) end
    end
    placePanel(frame,p)
end
local function movePanelDrag(input)
    local drag=controller.PanelDrag
    if not drag then return end
    if drag.Input.UserInputType==Enum.UserInputType.Touch then
        if input~=drag.Input then return end
    elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
    local dx,dy=input.Position.X-drag.Pointer.X,input.Position.Y-drag.Pointer.Y
    if not drag.Moved and dx*dx+dy*dy<4 then return end
    drag.Moved=true
    local frame=panels[drag.Category].Frame
    local extent,size=screen.AbsoluteSize,frame.AbsoluteSize
    local p=cooldownPanelFraction(drag.Start.X+dx,drag.Start.Y+dy,extent.X,extent.Y,size.X,size.Y)
    placePanel(frame,p)
end
local function attachPanelDrag(category,frame)
    local handle=Instance.new("TextButton")
    handle.Name="DragHandle";handle.BackgroundTransparency=1;handle.BorderSizePixel=0
    handle.Text="";handle.AutoButtonColor=false;handle.Active=true;handle.Selectable=false
    handle.Size=UDim2.new(1,0,0,32);handle.ZIndex=5;handle.Parent=frame
    controller.DragHandles[category]=handle
    controller.Connections[#controller.Connections+1]=handle.InputBegan:Connect(function(input)
        if not controller.Running or not screen.Enabled or not frame.Visible then return end
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        if controller.PanelDrag then return end
        local origin=frame.AbsolutePosition-screen.AbsolutePosition
        controller.PanelDrag={Category=category,Input=input,Pointer=input.Position,Start=origin,Moved=false}
    end)
end
local function layoutCooldownPanels()
    local positions=panelPositions()
    for category,group in pairs(panels) do
        local frame=group.Frame
        if not controller.PanelDrag or controller.PanelDrag.Category~=category then
            local p=positions[category]
            if p then placePanel(frame,p)
            else
                local left=category~="BDA"
                local offset=0
                if left and panels.Slayer.Frame.Visible and panels.Demon.Frame.Visible then
                    offset=category=="Demon" and -(panels.Slayer.Frame.Size.Y.Offset+12)/2
                        or (panels.Demon.Frame.Size.Y.Offset+12)/2
                end
                frame.AnchorPoint=Vector2.new(left and 0 or 1,0.5)
                frame.Position=UDim2.new(left and 0 or 1,left and 20 or -20,0.5,offset)
            end
        end
    end
end
controller.Connections[#controller.Connections+1]=UserInputService.InputChanged:Connect(movePanelDrag)
controller.Connections[#controller.Connections+1]=UserInputService.InputEnded:Connect(function(input)
    local drag=controller.PanelDrag
    if drag and (input==drag.Input or (drag.Input.UserInputType==Enum.UserInputType.MouseButton1
        and input.UserInputType==Enum.UserInputType.MouseButton1)) then finishPanelDrag() end
end)
controller.Connections[#controller.Connections+1]=UserInputService.WindowFocusReleased:Connect(finishPanelDrag)
controller.Connections[#controller.Connections+1]=screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    finishPanelDrag()
    if panels.Slayer then layoutCooldownPanels() end
end)
-- END DRAGGABLE COOLDOWN PANELS

local function createPanel(category,left,titleText,color)
    color=nativeGold
    local panel=skinImage(inkArtwork,screen)
    panel.Name=left and "DemonPanel" or "Panel"
    panel.AnchorPoint=Vector2.new(left and 0 or 1,0.5)
    panel.Position=UDim2.new(left and 0 or 1,left and 20 or -20,0.5,0)
    panel.Size=UDim2.fromOffset(264,116)
    panel.ImageTransparency=0.08
    if goldArtwork then
        local header=skinImage(goldArtwork,panel)
        header.Name="NativeGoldHeader"
        header.Position=UDim2.fromOffset(-3,-2)
        header.Size=UDim2.new(1,6,0,43)
        header.ZIndex=2
    end
    local title=Instance.new("TextLabel")
    title.Name="Title";title.BackgroundTransparency=1
    title.Position=UDim2.fromOffset(12,9);title.Size=UDim2.new(1,-24,0,20)
    title.Font=Enum.Font.Garamond;title.TextSize=18
    title.TextXAlignment=Enum.TextXAlignment.Left;title.TextColor3=color
    title.TextStrokeColor3=Color3.new(0,0,0);title.TextStrokeTransparency=0.2
    title.Text=titleText;title.ZIndex=3;title.Parent=panel
    local targetLabel=title:Clone()
    targetLabel.Name="Target";targetLabel.Position=UDim2.fromOffset(12,34)
    targetLabel.TextSize=15;targetLabel.TextColor3=Color3.fromRGB(226,220,204)
    targetLabel.TextTruncate=Enum.TextTruncate.AtEnd;targetLabel.Text="No nearby demon";targetLabel.Parent=panel
    local list=Instance.new("ScrollingFrame")
    list.Name="Cooldowns";list.Position=UDim2.fromOffset(12,62);list.Size=UDim2.new(1,-24,0,36)
    list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=2
    list.ScrollBarImageColor3=color;list.CanvasSize=UDim2.fromOffset(0,0);list.Parent=panel
    local layout=Instance.new("UIListLayout")
    layout.Padding=UDim.new(0,5);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=list
    local empty=Instance.new("TextLabel")
    empty.Name="Empty";empty.BackgroundTransparency=1;empty.Size=UDim2.new(1,-4,0,30)
    empty.Font=Enum.Font.Garamond;empty.TextSize=15;empty.TextXAlignment=Enum.TextXAlignment.Left
    empty.TextColor3=Color3.fromRGB(175,168,151);empty.TextStrokeColor3=Color3.new(0,0,0);empty.TextStrokeTransparency=0.3
    empty.Text="No nearby demon";empty.Parent=list
    panels[category]={Frame=panel,Target=targetLabel,List=list,Empty=empty,Color=color}
    attachPanelDrag(category,panel)
end
createPanel("BDA",false,"BDA COOLDOWNS  [F5]",Color3.fromRGB(108,192,232))
createPanel("Demon",true,"DEMON COOLDOWNS  [F5]",Color3.fromRGB(236,161,96))
screen.Parent=player:WaitForChild("PlayerGui")
controller.Gui=screen
createPanel("Slayer",true,"SLAYER COOLDOWNS  [F5]",Color3.fromRGB(119,218,162))
panels.Slayer.Frame.Name="SlayerPanel"
controller.Panels={BDA=panels.BDA.Frame,Demon=panels.Demon.Frame,Slayer=panels.Slayer.Frame}

local function removeRow(tool)
    local row=controller.Rows[tool]
    if row then row.Frame:Destroy();controller.Rows[tool]=nil end
end

local function createRow(tool,category)
    local group=panels[category]
    local frame=skinImage(inkArtwork,nil)
    frame.Name="Cooldown";frame.Size=UDim2.new(1,-4,0,29);frame.ImageTransparency=0.3
    local name=Instance.new("TextLabel")
    name.BackgroundTransparency=1;name.Position=UDim2.fromOffset(8,0);name.Size=UDim2.new(1,-68,1,-2)
    name.Font=Enum.Font.Garamond;name.TextSize=16;name.TextTruncate=Enum.TextTruncate.AtEnd
    name.TextXAlignment=Enum.TextXAlignment.Left;name.TextColor3=Color3.fromRGB(239,234,217)
    name.TextStrokeColor3=Color3.new(0,0,0);name.TextStrokeTransparency=0.2;name.Parent=frame
    local timer=name:Clone()
    timer.Position=UDim2.new(1,-61,0,0);timer.Size=UDim2.new(0,53,1,-2)
    timer.TextXAlignment=Enum.TextXAlignment.Right;timer.Font=Enum.Font.GothamBold;timer.TextSize=11;timer.Parent=frame
    local fill=Instance.new("Frame")
    fill.Name="Progress";fill.AnchorPoint=Vector2.new(0,1);fill.Position=UDim2.fromScale(0,1)
    fill.Size=UDim2.new(1,0,0,2);fill.BorderSizePixel=0;fill.BackgroundColor3=group.Color;fill.Parent=frame
    local gradient=Instance.new("UIGradient")
    gradient.Color=ColorSequence.new(Color3.fromRGB(100,77,34),nativeGold);gradient.Parent=fill
    frame.Parent=group.List
    local row={Frame=frame,Name=name,Timer=timer,Fill=fill,Category=category}
    controller.Rows[tool]=row
    return row
end

local function originPosition()
    local camera=workspace.CurrentCamera
    local subject=camera and camera.CameraSubject
    if subject and subject:IsA("Humanoid") and subject.Parent~=player.Character then
        local root=subject.Parent and subject.Parent:FindFirstChild("HumanoidRootPart")
        if root then return root.Position end
    end
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    return root and root.Position or (camera and camera.CFrame.Position)
end

-- BEGIN BDA SELECTION
local function clearTarget()
    for tool in pairs(controller.Rows) do removeRow(tool) end
    controller.Target,controller.Character=nil,nil
end

local function refreshTarget()
    local native=global.__PotassiumNativeHealthBars
    screen.Enabled=controller.Enabled
    local origin=originPosition()
    local limit=suiteSettings and suiteSettings.Values.CooldownDistance or (native and native.Distance or controller.Distance)
    local closest,character,distance
    local wanted={}
    if origin then
        for _,other in ipairs(Players:GetPlayers()) do
            local ch=other.Character
            local root=ch and ch:FindFirstChild("HumanoidRootPart")
            local hum=ch and ch:FindFirstChildOfClass("Humanoid")
            local d=root and (root.Position-origin).Magnitude
            if root and hum and ch:IsDescendantOf(workspace)
                and ch:GetAttribute("Race")=="Demon"
                and eligibleTarget(other==player,hum.Health>0,d,limit,((not suiteSettings or suiteSettings.Values.PartyCheck) and partyFilter:IsPlayer(other))) then
                if not distance or d<distance then closest,character,distance=other,ch,d end
                -- Observe both categories for every nearby eligible demon. Changing
                -- the displayed target or hiding ESP must not reset clocks.
                for _,container in ipairs({ch,other:FindFirstChildOfClass("Backpack")}) do
                    for _,tool in ipairs(container:GetChildren()) do
                        if cooldownCategory(tool) then wanted[tool]=true;watchTool(tool,other) end
                    end
                end
            end
        end
    end
    local nearestSlayer,slayerCharacter,slayerDistance
    if origin and (not suiteSettings or suiteSettings.Values.SlayerCooldowns) then
        for _,other in ipairs(Players:GetPlayers()) do
            local ch=other.Character
            local race=ch and ch:GetAttribute("Race")
            local root=ch and ch:FindFirstChild("HumanoidRootPart")
            local hum=ch and ch:FindFirstChildOfClass("Humanoid")
            local d=root and (root.Position-origin).Magnitude
            local ally=partyFilter and (not suiteSettings or suiteSettings.Values.PartyCheck) and partyFilter:IsPlayer(other)
            if (race=="Human" or race=="Hybrid") and root and hum and ch:IsDescendantOf(workspace)
                and eligibleTarget(other==player,hum.Health>0,d,limit,ally) then
                if not slayerDistance or d<slayerDistance then nearestSlayer,slayerCharacter,slayerDistance=other,ch,d end
                for _,container in ipairs({ch,other:FindFirstChildOfClass("Backpack")}) do
                    for _,tool in ipairs(container:GetChildren()) do
                        if cooldownCategory(tool,race)=="Slayer" then wanted[tool]=true;watchTool(tool,other) end
                    end
                end
            end
        end
    end
    controller.SlayerTarget,controller.SlayerCharacter,controller.SlayerDistance=nearestSlayer,slayerCharacter,slayerDistance
    local observed=0
    for tool in pairs(controller.Tools) do
        if not wanted[tool] then unwatchTool(tool);removeRow(tool) else observed+=1 end
    end
    controller.Stats.ObservedTools=observed
    local now=os.clock()
    for object,mark in pairs(controller.Starts) do
        if object.Parent then mark.GoneAt=nil
        else
            mark.GoneAt=mark.GoneAt or now
            if now-mark.GoneAt>=2 then controller.Starts[object]=nil end
        end
    end
    if closest~=controller.Target or character~=controller.Character then
        clearTarget()
        controller.Target,controller.Character=closest,character
    end
    controller.TargetDistance=distance
end
-- END BDA SELECTION

-- BEGIN COOLDOWN RENDER
local function renderPanel(category,active,toolCount,header)
    local group=panels[category]
    group.Frame.Visible=not suiteSettings or (category=="BDA" and suiteSettings.Values.BdaCooldowns) or (category=="Demon" and suiteSettings.Values.DemonCooldowns) or (category=="Slayer" and suiteSettings.Values.SlayerCooldowns)
    if group.Target.Text~=header then group.Target.Text=header end
    table.sort(active,function(a,b)
        if a.Name==b.Name then return a.Ordinal<b.Ordinal end
        return a.Name<b.Name
    end)
    local timed,rows=0,{}
    for index,data in ipairs(active) do
        local row=controller.Rows[data.Tool]
        if row and row.Category~=category then removeRow(data.Tool);row=nil end
        row=row or createRow(data.Tool,category)
        row.Frame.LayoutOrder=index
        if row.Name.Text~=data.Name then row.Name.Text=data.Name end
        if row.Timer.Text~=data.Text then row.Timer.Text=data.Text end
        row.Timer.TextColor3=data.Timed and group.Color or Color3.fromRGB(225,183,103)
        row.Fill.Visible=data.Timed
        if data.Ratio then row.Fill.Size=UDim2.new(data.Ratio,0,0,2) end
        if data.Timed then timed+=1 end
        rows[index]={Name=data.Name,Text=data.Text,Remaining=data.Remaining,Timed=data.Timed}
    end
    local label=category=="BDA" and "BDA skills" or category=="Slayer" and "Slayer abilities" or "demon moves"
    local panelTarget=controller.Target
    if category=="Slayer" then panelTarget=controller.SlayerTarget end
    local title=group.Frame:FindFirstChild("Title")
    if title then
        local key=suiteSettings and suiteSettings.Keys.CooldownsEnabled or "F5"
        title.Text=(category=="BDA" and "BDA" or category=="Slayer" and "SLAYER" or "DEMON").." COOLDOWNS  ["..key.."]"
    end
    group.Empty.Visible=#active==0
    group.Empty.Text=not panelTarget and (category=="Slayer" and "No Slayer player in range." or "No demon player in range.")
        or (toolCount==0 and ("No "..label.." visible.") or ("No active "..label.." cooldowns."))
    local height=math.max(30,math.min(#active,8)*34-5)
    group.List.Size=UDim2.new(1,-24,0,height)
    group.List.CanvasSize=UDim2.fromOffset(0,math.max(30,#active*34-5))
    group.Frame.Size=UDim2.fromOffset(264,height+76)
    return rows,timed
end

local function render(now)
    if not screen.Enabled then return end
    if controller.Target and ((not suiteSettings or suiteSettings.Values.PartyCheck) and partyFilter:IsPlayer(controller.Target)) then refreshTarget() end
    local target=controller.Target
    local header=target and ((target.DisplayName or target.Name).."  ·  "..math.floor(controller.TargetDistance or 0).." studs")
        or "No nearby demon"
    local active={BDA={},Demon={},Slayer={}}
    local counts={BDA=0,Demon=0,Slayer=0}
    for tool,watch in pairs(controller.Tools) do
        local category=watch.Owner==controller.SlayerTarget and cooldownCategory(tool,"Human")
            or watch.Owner==target and cooldownCategory(tool)
        local data
        if category then
            counts[category]+=1
            data=tool.Parent and cooldownRow(tool,controller.Starts,now,category)
        end
        if data then
            data.Tool,data.Ordinal=tool,watch.Ordinal
            active[category][#active[category]+1]=data
        else removeRow(tool) end
    end
    local bdaRows,bdaTimed=renderPanel("BDA",active.BDA,counts.BDA,header)
    local demonRows,demonTimed=renderPanel("Demon",active.Demon,counts.Demon,header)
    local slayer=controller.SlayerTarget
    local slayerHeader=slayer and ((slayer.DisplayName or slayer.Name).."  ·  "..math.floor(controller.SlayerDistance or 0).." studs") or "No nearby Slayer"
    local slayerRows,slayerTimed=renderPanel("Slayer",active.Slayer,counts.Slayer,slayerHeader)
    controller.SlayerLastRows=slayerRows
    controller.Stats.SlayerWatchedTools=counts.Slayer
    controller.Stats.SlayerActive=#active.Slayer
    controller.Stats.SlayerTimed=slayerTimed
    layoutCooldownPanels()
    controller.LastRows,controller.DemonLastRows=bdaRows,demonRows
    controller.Stats.WatchedTools=counts.BDA
    controller.Stats.Active=#active.BDA
    controller.Stats.Timed=bdaTimed
    controller.Stats.Unknown=#active.BDA-bdaTimed
    controller.Stats.DemonWatchedTools=counts.Demon
    controller.Stats.DemonActive=#active.Demon
    controller.Stats.DemonTimed=demonTimed
    controller.Stats.DemonUnknown=#active.Demon-demonTimed
end
-- END COOLDOWN RENDER

-- BEGIN COOLDOWN TOGGLE
function controller:SetEnabled(enabled)
    if not enabled then finishPanelDrag() end
    self.Enabled=enabled==true
    refreshTarget()
    render(os.clock())
end

function controller:Toggle()
    self:SetEnabled(not self.Enabled)
end
-- END COOLDOWN TOGGLE


function controller:GetSnapshot()
    return {Build=self.Build,Enabled=screen.Enabled,Target=self.Target and self.Target.Name,
        Distance=self.TargetDistance,Stats=self.Stats,Rows=self.LastRows,DemonRows=self.DemonLastRows,
        SlayerTarget=self.SlayerTarget and self.SlayerTarget.Name,SlayerRows=self.SlayerLastRows}
end

function controller:Stop()
    finishPanelDrag()
    self.Running=false
    if self.SettingsRelease then self.SettingsRelease() end
    for _,connection in ipairs(self.Connections) do connection:Disconnect() end
    for tool in pairs(self.Tools) do unwatchTool(tool) end
    clearTarget()
    table.clear(self.Starts)
    screen:Destroy()
    if global.__PotassiumBdaCooldowns==self then global.__PotassiumBdaCooldowns=nil end
    releasePartyFilter()
end

local scanElapsed,renderElapsed=0,0
controller.Connections[#controller.Connections+1]=RunService.Heartbeat:Connect(function(dt)
    if not controller.Running then return end
    scanElapsed+=dt;renderElapsed+=dt
    if scanElapsed>=0.2 then scanElapsed=0;refreshTarget() end
    if renderElapsed>=0.1 then renderElapsed=0;render(os.clock()) end
end)
controller.Connections[#controller.Connections+1]=UserInputService.InputBegan:Connect(function(input,processed)
    if not suiteSettings and not processed and input.KeyCode==Enum.KeyCode.F5 then
        controller:Toggle()
    end
end)
if suiteSettings then
    controller.SettingsRelease=suiteSettings:Subscribe("cooldowns",function(v)
        controller:SetEnabled(v.CooldownsEnabled)
    end)
end
refreshTarget();render(os.clock())
if not suiteSettings and type(queue_on_teleport)=="function" and type(isfile)=="function"
    and isfile("potassium_bda_cooldowns.lua") and not global.__BdaCooldownsQueued then
    local ok=pcall(queue_on_teleport,[[
        if isfile("potassium_bda_cooldowns.lua") then
            local fn=loadstring(readfile("potassium_bda_cooldowns.lua"))
            if fn then fn() end
        end
    ]])
    if ok then global.__BdaCooldownsQueued=true end
end
print("Demon moves LEFT, BDA RIGHT. Nearest non-party demon; F5 toggles both panels.")
]=]
modules[ [=[potassium_vitals_esp.lua]=] ] = [=[-- Potassium native GUI ESP. F1 settings, F2 visibility. No text on characters.
-- getgenv().__PotassiumVitalsESP:Stop() removes the overlay.
-- Geometry follows each render frame after the camera. It does not set the FPS cap.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local localPlayer = Players.LocalPlayer
while not localPlayer do
    task.wait(0.1)
    localPlayer = Players.LocalPlayer
end
if not game:IsLoaded() then game.Loaded:Wait() end
local global = getgenv()
local suiteSettings=global.__PotassiumSuiteSettings
local previous = global.__PotassiumVitalsESP
local saved = previous and { Enabled = previous.Enabled, Distance = previous.Distance }
local RENDER_NAME = "PotassiumVitalsESP_Render"

local C = {
    Box = Color3.fromRGB(240, 244, 250), Black = Color3.new(0, 0, 0),
    Track = Color3.fromRGB(24, 28, 33), Health = Color3.fromRGB(67, 229, 104),
    Blood = Color3.fromRGB(242, 64, 71), Posture = Color3.fromRGB(255, 215, 54),
    Surge = Color3.fromRGB(49, 184, 255), Panel = Color3.fromRGB(17, 22, 30),
    Card = Color3.fromRGB(28, 35, 46), Text = Color3.fromRGB(234, 239, 247),
    Muted = Color3.fromRGB(145, 158, 177),
}
local BODY = {
    Head = true, Torso = true, UpperTorso = true, LowerTorso = true,
    ["Left Arm"] = true, ["Right Arm"] = true,
    ["Left Leg"] = true, ["Right Leg"] = true,
    LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
    RightUpperArm = true, RightLowerArm = true, RightHand = true,
    LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
    RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
}
-- BEGIN ESP PURE HELPERS
local function ratio(value, maximum)
    if type(value) ~= "number" or value ~= value or type(maximum) ~= "number"
        or maximum ~= maximum or maximum <= 0 or math.abs(value) == math.huge
        or maximum == math.huge then return nil end
    return math.clamp(value / maximum, 0, 1)
end

local function profileSurgeUnlocked(data)
    if type(data) ~= "table" then return nil end
    local markers = data.ProgressionMarkers
    local marker
    if type(markers) == "table" then marker = markers.Surge end
    if type(marker) == "table" and marker[1] == "Unlocked" then return true end
    if data.UpgradedSurge == true or data.DemonicSurge == true then return true end
    if marker ~= nil then return false end
    return nil
end

local function timerRatio(now, started, duration)
    if type(started) ~= "number" or type(duration) ~= "number"
        or started ~= started or duration ~= duration or duration <= 0 then return nil end
    local elapsed = now - started
    if elapsed < -2 or elapsed > duration + 5 then return nil end
    return math.clamp(1 - elapsed / duration, 0, 1)
end

local function projectBox(position, width, height, offsetY, inverseCamera, focal, halfW, halfH)
    local center = inverseCamera:PointToWorldSpace(position + Vector3.new(0, offsetY, 0))
    local depth = -center.Z
    if depth <= 0.08 or width <= 0 or height <= 0 then return nil end
    local scale = focal / depth
    local x, y = halfW + center.X * scale, halfH - center.Y * scale
    local halfWidth, halfHeight = width * scale * 0.5, height * scale * 0.5
    return x-halfWidth, y-halfHeight, x+halfWidth, y+halfHeight
end
-- END ESP PURE HELPERS

local gui = Instance.new("ScreenGui")
gui.Name = "PotassiumVitalsESP"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
-- Native visuals stay in the player's GUI so later script threads can clean them up.
gui.Parent = localPlayer:WaitForChild("PlayerGui")

if previous and type(previous.Stop) == "function" then previous:Stop() end
for _, oldGui in ipairs(gui.Parent:GetChildren()) do
    if oldGui ~= gui and oldGui.Name == gui.Name and oldGui:IsA("ScreenGui") then oldGui:Destroy() end
end
local state = {
    Build = "specter-upright-boxes-v1", Running = true,
    Enabled = not saved or saved.Enabled ~= false,
    Distance = saved and saved.Distance or 500, MaxTargets = 8,
    Gui = gui, Connections = {}, Entries = {}, Nearby = {},
    MenuOpen = false, Dirty = true, NextCollect = 0, NextProfile = 0,
    NextToolbar = 0, LastErrorAt = -math.huge,
    Stats = { Frames = 0, RenderSeconds = 0, MaxRenderSeconds = 0,
        Visible = 0, Errors = 0 },
}
global.__PotassiumVitalsESP = state

local function connect(signal, callback, collection)
    local connection = signal:Connect(callback)
    table.insert(collection or state.Connections, connection)
    return connection
end
local function frame(parent, name, color, z)
    local object = Instance.new("Frame")
    object.Name, object.BorderSizePixel = name, 0
    object.BackgroundColor3, object.ZIndex = color or C.Track, z or 1
    object.Parent = parent
    return object
end
local overlay = frame(gui, "Bars", C.Black)
overlay.BackgroundTransparency = 1
overlay.Size = UDim2.fromScale(1, 1)

function state:Stop()
    if not self.Running then return end
    self.Running = false
    if self.SettingsRelease then self.SettingsRelease() end
    RunService:UnbindFromRenderStep(RENDER_NAME)
    for _, connection in ipairs(self.Connections) do connection:Disconnect() end
    for _, entry in pairs(self.Entries) do
        for _, connection in ipairs(entry.Connections) do connection:Disconnect() end
    end
    if self.LocalEntry then
        for _, connection in ipairs(self.LocalEntry.Connections) do connection:Disconnect() end
    end
    table.clear(self.Connections)
    table.clear(self.Entries)
    table.clear(self.Nearby)
    self.Gui:Destroy()
    if global.__PotassiumVitalsESP == self then global.__PotassiumVitalsESP = nil end
end

local function setVisible(object, visible)
    if object.Visible ~= visible then object.Visible = visible end
end
local function bar(parent, name, color, horizontal)
    local track = frame(parent, name, C.Track, 3)
    track.BorderSizePixel = 1
    track.BorderColor3 = C.Black
    track.BorderMode = Enum.BorderMode.Outline
    track.ClipsDescendants = true
    local fill = frame(track, "Fill", color, 4)
    if not horizontal then
        fill.AnchorPoint = Vector2.new(0, 1)
        fill.Position = UDim2.fromScale(0, 1)
    end
    return { Track = track, Fill = fill, Horizontal = horizontal, Ratio = -1 }
end
local function setBar(object, value)
    setVisible(object.Track, value ~= nil)
    if value == nil then return end
    setVisible(object.Fill, value > 0)
    if object.Ratio ~= value then
        object.Fill.Size = object.Horizontal and UDim2.fromScale(value, 1)
            or UDim2.fromScale(1, value)
        object.Ratio = value
    end
end
local function valueOf(object)
    if not object or not object.Parent then return nil end
    local value = object.Value
    return type(value) == "number" and value == value and value or nil
end
local function maxOf(object)
    if not object then return nil end
    local ok, value = pcall(function() return object.MaxValue end)
    return ok and type(value) == "number" and value > 0 and value or nil
end
local playerData
do
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local module = modules and modules:FindFirstChild("PlayerData")
    if module then
        local ok, data = pcall(require, module)
        if ok and type(data) == "table" then playerData = data end
    end
end
local useRenderedParts = false
do
    local character = localPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root then
        local ok, result = pcall(function() return root:GetRenderCFrame() end)
        useRenderedParts = ok and typeof(result) == "CFrame"
    end
end
local function partFrame(part)
    if useRenderedParts then return part:GetRenderCFrame() end
    return part.CFrame
end

local function addEntry(player)
    local host = frame(overlay, "Player_" .. player.UserId, C.Black, 1)
    host.BackgroundTransparency = 1
    host.Visible = false
    local box = frame(host, "Box", C.Box, 2)
    box.BackgroundTransparency = 1
    box.Size = UDim2.fromScale(1, 1)
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness = C.Box, 1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = box
    local entry = { Player = player, Host = host, Box = box, Parts = {}, Connections = {},
        Health = bar(host, "Health", C.Health),
        Blood = bar(host, "Blood", C.Blood, true),
        Posture = bar(host, "Posture", C.Posture),
        Surge = bar(host, "Surge", C.Surge),
    }
    state.Entries[player.UserId] = entry
    return entry
end
local function removeEntry(id)
    local entry = state.Entries[id]
    if not entry then return end
    for _, connection in ipairs(entry.Connections) do connection:Disconnect() end
    entry.Host:Destroy()
    state.Entries[id] = nil
end
local function refreshBody(entry)
    local parts = {}
    for _, child in ipairs(entry.Character:GetChildren()) do
        if BODY[child.Name] and child:IsA("BasePart") then parts[#parts + 1] = child end
    end
    entry.Parts = parts
    local character = entry.Character
    local function dimension(name, axis)
        local part = character:FindFirstChild(name)
        return part and part:IsA("BasePart") and part.Size[axis] or 0
    end
    local torsoWidth = math.max(dimension("Torso", "X"),
        dimension("UpperTorso", "X"), dimension("LowerTorso", "X"))
    local torsoHeight = dimension("Torso", "Y")
    if torsoHeight == 0 then
        torsoHeight = dimension("UpperTorso", "Y") + dimension("LowerTorso", "Y")
    end
    local headHeight = dimension("Head", "Y")
    local leftLeg = dimension("Left Leg", "Y")
    local rightLeg = dimension("Right Leg", "Y")
    if leftLeg == 0 then
        leftLeg = dimension("LeftUpperLeg", "Y")
            + dimension("LeftLowerLeg", "Y") + dimension("LeftFoot", "Y")
    end
    if rightLeg == 0 then
        rightLeg = dimension("RightUpperLeg", "Y")
            + dimension("RightLowerLeg", "Y") + dimension("RightFoot", "Y")
    end
    local legs = math.max(leftLeg, rightLeg)
    local leftArm = math.max(dimension("Left Arm", "X"), dimension("LeftUpperArm", "X"),
        dimension("LeftLowerArm", "X"), dimension("LeftHand", "X"))
    local rightArm = math.max(dimension("Right Arm", "X"), dimension("RightUpperArm", "X"),
        dimension("RightLowerArm", "X"), dimension("RightHand", "X"))
    entry.RigWidth = math.max(2, dimension("Head", "X"), torsoWidth + leftArm + rightArm)
    entry.RigHeight = math.max(3, headHeight + torsoHeight + legs)
    entry.CenterOffsetY = (headHeight - legs) * 0.5
    entry.BodyDirty = false
    entry.NextBodySize = os.clock() + 1
end
local function bindCharacter(entry, character)
    if entry.Character == character then return end
    for _, connection in ipairs(entry.Connections) do connection:Disconnect() end
    table.clear(entry.Connections)
    entry.Character, entry.ObservedSurge, entry.ProfileUnlock = character, nil, nil
    entry.CharacterKey = nil
    entry.Host.Visible = false
    refreshBody(entry)
    local function onChild(child)
        if BODY[child.Name] then entry.BodyDirty = true end
    end
    connect(character.ChildAdded, onChild, entry.Connections)
    connect(character.ChildRemoved, onChild, entry.Connections)
end
local function refreshReferences(entry)
    local character = entry.Character
    entry.Root = character:FindFirstChild("HumanoidRootPart")
    entry.Humanoid = character:FindFirstChildOfClass("Humanoid")
    entry.BloodValue = character:FindFirstChild("Lifeforce")
    entry.PostureValue = character:FindFirstChild("Posture")
    entry.FlowValue = character:FindFirstChild("Flow")
    entry.MaxBlood, entry.MaxPosture = maxOf(entry.BloodValue), maxOf(entry.PostureValue)
    entry.MaxFlow = maxOf(entry.FlowValue) or 100
    if entry.BodyDirty or os.clock() >= entry.NextBodySize then refreshBody(entry) end
end
local function refreshProfile(entry)
    if not playerData then return end
    local ok, profile = pcall(playerData.GetProfile, playerData, entry.Player)
    local data = ok and profile and profile.Data
    if type(data) ~= "table" then entry.ProfileUnlock = nil; return end
    if entry.CharacterKey and data.CharacterKey and entry.CharacterKey ~= data.CharacterKey then
        entry.ObservedSurge = nil
    end
    entry.CharacterKey = data.CharacterKey
    entry.ProfileUnlock = profileSurgeUnlocked(data)
end
local function surgeState(entry, now)
    local character = entry.Character
    local surged = character:FindFirstChild("Surged")
    local ready = character:GetAttribute("CanSurge") == true
    if surged or ready then entry.ObservedSurge = true end
    local unlocked = entry.ProfileUnlock == true or entry.ObservedSurge == true
    if not unlocked then return nil, surged ~= nil end
    if surged then
        local remaining = timerRatio(now, valueOf(surged:FindFirstChild("__StartedAt")),
            valueOf(surged:FindFirstChild("__Length")))
        return remaining, true
    end
    return ratio(valueOf(entry.FlowValue), entry.MaxFlow), false
end

local localEntry = { Player = localPlayer, Connections = {}, Parts = {}, Character = nil }
state.LocalEntry = localEntry
local meter = bar(overlay, "LocalFlow", C.Surge, true)
meter.Track.Size = UDim2.fromOffset(310, 9)
meter.Track.Visible = false
for index = 1, 9 do
    local tick = frame(meter.Track, "Tick", C.Track, 5)
    tick.Size = UDim2.new(0, 1, 1, 0)
    tick.Position = UDim2.fromScale(index / 10, 0)
end
local function refreshLocal()
    local character = localPlayer.Character
    if not character then localEntry.Character = nil; return end
    bindCharacter(localEntry, character)
    refreshReferences(localEntry)
end

-- Local entry has no character box. Keep its lifecycle separate from targets.
localEntry.Host = Instance.new("Frame")
localEntry.Host.Visible = false
localEntry.Host.Parent = gui

local function collect()
    local character = localPlayer.Character
    local localRoot = character and character:FindFirstChild("HumanoidRootPart")
    local camera = workspace.CurrentCamera
    local origin = localRoot and localRoot.Position or camera and camera.CFrame.Position
    local selected, candidates, seen = {}, {}, {}
    if origin and state.Enabled then
        local limit = state.Distance * state.Distance
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= localPlayer then
                local model = player.Character
                local root = model and model:FindFirstChild("HumanoidRootPart")
                local humanoid = model and model:FindFirstChildOfClass("Humanoid")
                if root and humanoid and humanoid.Health > 0 then
                    if suiteSettings then
        local party=global.__PotassiumPartyFilter
        if not suiteSettings:ShowEspTarget(entry.Character:GetAttribute("Race"),party and party:IsPlayer(entry.Player)) then setVisible(entry.Host,false);return end
    end
    if suiteSettings and not suiteSettings.Values.ThroughWalls then
        local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={localPlayer.Character,entry.Character}
        local camera=workspace.CurrentCamera
        if camera and workspace:Raycast(camera.CFrame.Position,root.Position-camera.CFrame.Position,params) then
            setVisible(entry.Host,false);return
        end
    end
    local delta = root.Position - origin
                    local distance = delta:Dot(delta)
                    if distance <= limit then
                        candidates[#candidates + 1] = { Player = player, Character = model, Distance = distance }
                    end
                end
            end
        end
        table.sort(candidates, function(a, b) return a.Distance < b.Distance end)
        for index = 1, math.min(state.MaxTargets, #candidates) do
            local candidate = candidates[index]
            local id = candidate.Player.UserId
            local entry = state.Entries[id] or addEntry(candidate.Player)
            bindCharacter(entry, candidate.Character)
            refreshReferences(entry)
            selected[#selected + 1] = entry
            seen[id] = true
        end
    end
    for id in pairs(state.Entries) do if not seen[id] then removeEntry(id) end end
    state.Nearby = selected
    refreshLocal()
end

local function layoutBars(entry, width)
    local thickness = math.clamp(math.floor(width * 0.045 + 0.5), 3, 6)
    local gap = math.clamp(math.floor(width * 0.025 + 0.5), 2, 4)
    if entry.Thickness == thickness and entry.Gap == gap then return end
    entry.Thickness, entry.Gap = thickness, gap
    entry.Health.Track.Position = UDim2.fromOffset(-thickness-gap, 0)
    entry.Health.Track.Size = UDim2.new(0, thickness, 1, 0)
    entry.Blood.Track.Position = UDim2.fromOffset(0, -thickness-gap)
    entry.Blood.Track.Size = UDim2.new(1, 0, 0, thickness)
    entry.Posture.Track.Position = UDim2.new(1, gap, 0, 0)
    entry.Posture.Track.Size = UDim2.new(0, thickness, 1, 0)
    entry.Surge.Track.Position = UDim2.new(1, gap*2+thickness, 0, 0)
    entry.Surge.Track.Size = UDim2.new(0, thickness, 1, 0)
end
local function drawEntry(entry, inverse, focal, viewport, origin, now)
    local root, humanoid = entry.Root, entry.Humanoid
    if not root or not root.Parent or not humanoid or humanoid.Health <= 0 then
        setVisible(entry.Host, false); return
    end
    local delta = root.Position - origin
    if delta:Dot(delta) > state.Distance * state.Distance then setVisible(entry.Host, false); return end
    local minX, minY, maxX, maxY = projectBox(partFrame(root).Position,
        entry.RigWidth, entry.RigHeight, entry.CenterOffsetY, inverse,
        focal, viewport.X * 0.5, viewport.Y * 0.5)
    if not minX or maxX < 0 or maxY < 0 or minX > viewport.X or minY > viewport.Y then
        setVisible(entry.Host, false); return
    end
    local width, height = maxX - minX + 2, maxY - minY + 2
    if width < 2 or height < 3 or width > viewport.X * 2 or height > viewport.Y * 3 then
        setVisible(entry.Host, false); return
    end
    local x, y = minX - 1, minY - 1
    if entry.X ~= x or entry.Y ~= y then
        entry.Host.Position = UDim2.fromOffset(x, y); entry.X, entry.Y = x, y
    end
    if entry.Width ~= width or entry.Height ~= height then
        entry.Host.Size = UDim2.fromOffset(width, height)
        entry.Width, entry.Height = width, height
    end
    layoutBars(entry, width)
    setBar(entry.Health, ratio(humanoid.Health, humanoid.MaxHealth))
    setBar(entry.Blood, entry.Character:GetAttribute("Race") == "Demon"
        and ratio(valueOf(entry.BloodValue), entry.MaxBlood) or nil)
    setBar(entry.Posture, ratio(valueOf(entry.PostureValue), entry.MaxPosture))
    setBar(entry.Surge, surgeState(entry, now))
    if suiteSettings then
        for _,name in ipairs({"Health","Blood","Posture","Surge"}) do setVisible(entry[name].Track,false) end
    end
    setVisible(entry.Host, true)
    state.Stats.Visible += 1
end

local function toolbar(viewport)
    local pg = localPlayer:FindFirstChild("PlayerGui")
    local hud = pg and pg:FindFirstChild("HUD_Stay_Inset")
    local gameplay = hud and hud:FindFirstChild("Gameplay")
    local inventory = gameplay and gameplay:FindFirstChild("Inventory")
    local slots = inventory and inventory:FindFirstChild("Slots")
    local x, y, width = viewport.X * 0.5, viewport.Y - 25, 310
    if slots and slots:IsA("GuiObject") and slots.AbsoluteSize.X > 50 then
        local position, size = slots.AbsolutePosition, slots.AbsoluteSize
        x, y, width = position.X + size.X * 0.5,
            math.min(viewport.Y - 15, position.Y + size.Y + 8), math.clamp(size.X, 180, 400)
    end
    meter.Track.Position = UDim2.fromOffset(x - width * 0.5, y)
    meter.Track.Size = UDim2.fromOffset(width, 9)
end

-- Settings text is confined to this hidden-by-default panel.
local menu = frame(gui, "Settings", C.Panel, 20)
menu.Position, menu.Size = UDim2.fromOffset(24, 72), UDim2.fromOffset(320, 205)
menu.Visible = false
menu.Active = true
local corner = Instance.new("UICorner")
corner.CornerRadius, corner.Parent = UDim.new(0, 9), menu
local function label(parent, text, x, y, width, size, color)
    local object = Instance.new("TextLabel")
    object.BackgroundTransparency = 1
    object.Text, object.TextColor3 = text, color or C.Text
    object.Font, object.TextSize = Enum.Font.Gotham, size or 13
    object.TextXAlignment = Enum.TextXAlignment.Left
    object.Position, object.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(width, 24)
    object.ZIndex, object.Parent = 23, parent
    return object
end
label(menu, "VITALS", 20, 13, 260, 17)
label(menu, "F1 settings    F2 overlay", 20, 38, 270, 11, C.Muted)
local toggle = Instance.new("TextButton")
toggle.Position, toggle.Size = UDim2.fromOffset(20, 77), UDim2.fromOffset(280, 34)
toggle.BackgroundColor3, toggle.BorderSizePixel = C.Card, 0
toggle.Font, toggle.TextSize, toggle.TextColor3 = Enum.Font.Gotham, 13, C.Text
toggle.ZIndex, toggle.Parent = 22, menu
local distanceLabel = label(menu, "", 20, 120, 280, 13)
local slider = frame(menu, "DistanceSlider", C.Card, 22)
slider.Position, slider.Size = UDim2.fromOffset(20, 165), UDim2.fromOffset(280, 6)
local sliderFill = frame(slider, "Fill", C.Surge, 23)
sliderFill.Size = UDim2.fromScale(0, 1)
local thumb = frame(slider, "Thumb", C.Text, 24)
thumb.AnchorPoint = Vector2.new(0.5, 0.5)
thumb.Size = UDim2.fromOffset(10, 16)
local sliderHit = Instance.new("TextButton")
sliderHit.Name, sliderHit.Text = "SliderInput", ""
sliderHit.BackgroundTransparency, sliderHit.AutoButtonColor = 1, false
sliderHit.Position, sliderHit.Size = UDim2.fromOffset(-8, -10), UDim2.new(1, 16, 0, 26)
sliderHit.ZIndex, sliderHit.Parent = 25, slider
local function updateMenu()
    toggle.Text = state.Enabled and "ESP enabled" or "ESP disabled"
    toggle.TextColor3 = state.Enabled and C.Health or C.Muted
    distanceLabel.Text = "Distance  " .. state.Distance .. " studs"
    local t = math.clamp((state.Distance - 100) / 1900, 0, 1)
    sliderFill.Size, thumb.Position = UDim2.fromScale(t, 1), UDim2.fromScale(t, 0.5)
end
local function toggleEnabled()
    state.Enabled = not state.Enabled
    overlay.Visible = state.Enabled
    state.Dirty = true
    updateMenu()
end
connect(toggle.Activated, toggleEnabled)
local dragging = false
local function drag(x)
    local t = math.clamp((x - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
    state.Distance = math.floor((100 + t * 1900) / 25 + 0.5) * 25
    state.Dirty = true
    updateMenu()
end
connect(UserInputService.InputBegan, function(input, processed)
    if processed or suiteSettings then return end
    if input.KeyCode == Enum.KeyCode.F1 then
        state.MenuOpen = not state.MenuOpen
        menu.Visible = state.MenuOpen
    elseif input.KeyCode == Enum.KeyCode.F2 then toggleEnabled() end
end)
connect(sliderHit.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        drag(UserInputService:GetMouseLocation().X)
    end
end)
connect(UserInputService.InputChanged, function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        drag(UserInputService:GetMouseLocation().X)
    end
end)
connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
connect(UserInputService.WindowFocusReleased, function() dragging = false end)
connect(Players.PlayerAdded, function() state.Dirty = true end)
connect(Players.PlayerRemoving, function(player)
    removeEntry(player.UserId); state.Dirty = true
end)
connect(localPlayer.CharacterAdded, function() state.Dirty = true end)
updateMenu()
overlay.Visible = state.Enabled

connect(RunService.Heartbeat, function()
    if not state.Running then return end
    local now = os.clock()
    if state.Dirty or now >= state.NextCollect then
        state.Dirty, state.NextCollect = false, now + 0.10
        collect()
    end
    if now >= state.NextProfile then
        state.NextProfile = now + 0.5
        for _, entry in ipairs(state.Nearby) do refreshProfile(entry) end
        if localEntry.Character then refreshProfile(localEntry) end
    end
end)

local function render()
    state.Stats.Visible = 0
    if not state.Running or not state.Enabled then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local cameraFrame = camera:GetRenderCFrame()
    local inverse = cameraFrame:Inverse()
    local focal = viewport.Y / (2 * math.tan(math.rad(camera.FieldOfView) * 0.5))
    local character = localPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local origin = root and root.Position or cameraFrame.Position
    local serverNow = workspace:GetServerTimeNow()
    for _, entry in ipairs(state.Nearby) do
        drawEntry(entry, inverse, focal, viewport, origin, serverNow)
    end
    if not suiteSettings and localEntry.Character == character and character then
        local amount, active = surgeState(localEntry, serverNow)
        setBar(meter, not active and amount or nil)
    else setVisible(meter.Track, false) end
    local now = os.clock()
    if now >= state.NextToolbar then
        state.NextToolbar = now + 0.2
        toolbar(viewport)
    end
end
RunService:BindToRenderStep(RENDER_NAME, Enum.RenderPriority.Last.Value - 1, function()
    local start = os.clock()
    local ok, err = pcall(render)
    local elapsed = os.clock() - start
    state.Stats.Frames += 1
    state.Stats.RenderSeconds += elapsed
    state.Stats.MaxRenderSeconds = math.max(state.Stats.MaxRenderSeconds, elapsed)
    if not ok then
        state.Stats.Errors += 1
        for _, entry in ipairs(state.Nearby) do entry.Host.Visible = false end
        meter.Track.Visible = false
        if start - state.LastErrorAt > 5 then
            state.LastErrorAt = start
            warn("Potassium ESP render error", err)
        end
    end
end)

if not suiteSettings and type(queue_on_teleport) == "function" and type(isfile) == "function"
    and isfile("potassium_vitals_esp.lua") and not global.__PotassiumVitalsESPQueued then
    local ok = pcall(queue_on_teleport, [[
        local source = readfile("potassium_vitals_esp.lua")
        local compiled, err = loadstring(source)
        if compiled then compiled() else warn("ESP reload failed", err) end
    ]])
    if ok then global.__PotassiumVitalsESPQueued = true end
end
if suiteSettings then
    state.SettingsRelease=suiteSettings:Subscribe("upright-boxes",function(v)
        state.Enabled=v.ESPEnabled and v.BoxESP;state.Distance=v.ESPDistance
        state.MaxTargets=32;state.Dirty=true;overlay.Visible=state.Enabled;menu.Visible=false
    end)
end
print("Potassium vitals ESP loaded. F1 settings, F2 visibility. Character overlays contain no text.")
]=]
modules[ [=[potassium_breath_hud.lua]=] ] = [=[-- Read-only breath meter, using the game's own gold/black bar artwork.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local global=getgenv()
local previous=global.__PotassiumBreathHud
if previous and previous.Stop then previous:Stop() end
local ui=require(game.ReplicatedStorage.Modules.UI_Library)
local settings=global.__PotassiumSuiteSettings

-- BEGIN BREATH HUD HELPERS
local function breathRatio(value,maximum)
    if type(value)~="number" or type(maximum)~="number" or value~=value or maximum~=maximum
        or math.abs(value)==math.huge or maximum==math.huge or maximum<=0 then return nil end
    return math.clamp(value/maximum,0,1)
end
local function breathLayout(x,y,width,height,screenWidth,screenHeight,barHeight,originX,originY)
    if screenWidth<64 or screenHeight<64 or width<=0 or height<=0 then return nil end
    -- AbsolutePosition is shared across GUI roots; local offsets are not.
    x=x-(originX or 0);y=y-(originY or 0)
    local meterWidth=math.min(math.max(width*0.66,160),540,screenWidth-32)
    local hotbarBottom=y+height
    local available=screenHeight-hotbarBottom
    local meterHeight=math.min(math.clamp(barHeight*0.7,8,12),available/3.2)
    if meterHeight<8 then return nil end
    local center=math.clamp(x+width/2,meterWidth/2+8,screenWidth-meterWidth/2-8)
    return center,hotbarBottom+available/2,meterWidth,meterHeight
end
-- END BREATH HUD HELPERS

local gui=Instance.new("ScreenGui")
gui.Name="GibberBreathHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=91
local host=Instance.new("Frame")
host.Name="BreathMeter";host.AnchorPoint=Vector2.new(0.5,0.5)
host.BackgroundTransparency=1;host.Visible=false;host.Active=false;host.Parent=gui
gui.Parent=player:WaitForChild("PlayerGui")
local controller={Running=true,Gui=gui,Host=host,Connections={},CharacterConnections={},BreathConnections={},
    Stats={Visible=false},Enabled=not settings or settings.Values.OwnBreathBar}
global.__PotassiumBreathHud=controller
local function disconnect(list)
    for _,connection in ipairs(list) do connection:Disconnect() end
    table.clear(list)
end
local function connect(list,signal,fn)list[#list+1]=signal:Connect(fn)end
local function visible(object)
    while object do
        if object:IsA("GuiObject") and not object.Visible then return false end
        if object:IsA("ScreenGui") then return object.Enabled end
        object=object.Parent
    end
    return false
end
local function updateValue()
    local breath=controller.Breath
    local value,maximum
    if breath and breath.Parent then
        local ok=pcall(function()value=breath.Value;maximum=breath.MaxValue end)
        if not ok then maximum=breath:GetAttribute("MaxValue") end
    end
    local ratio=breathRatio(value,maximum)
    local stats=controller.Stats
    stats.Value,stats.Maximum,stats.Ratio=value,maximum,ratio
    if controller.Fill then
        controller.Fill.Size=UDim2.fromScale(ratio or 0,1)
        controller.Fill.Visible=true
    end
    if controller.Lag then controller.Lag.Visible=false end
    if controller.Label then
        controller.Label.Text=ratio and string.format("%.0f/%.0f",math.clamp(value,0,maximum),maximum) or ""
        controller.Label.Visible=not settings or settings.Values.OwnHudValues
    end
end
local function bindBreath()
    local character=controller.Character
    local breath=character and character:FindFirstChild("Breath")
    if breath~=controller.Breath then
        disconnect(controller.BreathConnections)
        controller.Breath=breath
        if breath and breath:IsA("ValueBase") then
            connect(controller.BreathConnections,breath:GetPropertyChangedSignal("Value"),updateValue)
            local ok,signal=pcall(function()return breath:GetPropertyChangedSignal("MaxValue")end)
            if ok then connect(controller.BreathConnections,signal,updateValue)
            else connect(controller.BreathConnections,breath:GetAttributeChangedSignal("MaxValue"),updateValue) end
        end
    end
    updateValue()
end
local function bindCharacter(character)
    disconnect(controller.CharacterConnections)
    controller.Character=character
    if character then
        connect(controller.CharacterConnections,character.ChildAdded,function(child)if child.Name=="Breath" then bindBreath() end end)
        connect(controller.CharacterConnections,character.ChildRemoved,function(child)if child==controller.Breath then bindBreath() end end)
    end
    bindBreath()
end
local function refreshTemplate()
    local loaded=ui.loadedUI
    local top=loaded and loaded.TopBars
    local source=top and top.bars and top.bars.Surge and top.bars.Surge.page
    local inventory=loaded and loaded.Inventory
    controller.Slots=inventory and inventory.page and inventory.page:FindFirstChild("Slots")
    if not source or not source.Parent then return end
    if source==controller.Template and controller.Bar and controller.Bar.Parent then return end
    host:ClearAllChildren()
    local background=source.Parent:FindFirstChild(source.Name.."_BG")
    if background then
        background=background:Clone();background.Name="Breath_BG";background.AnchorPoint=Vector2.new(0.5,0.5)
        background.Position=UDim2.fromScale(0.5,0.5);background.Size=UDim2.fromScale(1.06,3.2)
        background.Visible=true;background.Parent=host
    end
    local bar=source:Clone()
    for _,object in ipairs(bar:GetDescendants()) do
        if object:IsA("LuaSourceContainer") or object.Name=="Wisp" or object.Name=="PotassiumCurrentMax" then object:Destroy() end
    end
    bar.Name="Breath";bar.AnchorPoint=Vector2.new(0.5,0.5)
    bar.Size=UDim2.fromScale(1,1);bar.Position=UDim2.fromScale(0.5,0.5);bar.Visible=true;bar.Parent=host
    local label=Instance.new("TextLabel")
    label.Name="BreathValue";label.BackgroundTransparency=1;label.Size=UDim2.fromScale(1,1)
    label.Font=Enum.Font.GothamBold;label.TextSize=10;label.TextColor3=Color3.fromRGB(245,245,245)
    label.TextStrokeColor3=Color3.new(0,0,0);label.TextStrokeTransparency=0.15;label.ZIndex=20;label.Parent=bar
    controller.Template,controller.Bar,controller.Background=source,bar,background
    controller.Fill,controller.Lag,controller.Label=bar:FindFirstChild("Bar"),bar:FindFirstChild("Lag"),label
    updateValue()
end
function controller:Stop()
    if not self.Running then return end
    self.Running=false
    if self.ReleaseSettings then self.ReleaseSettings() end
    disconnect(self.Connections);disconnect(self.CharacterConnections);disconnect(self.BreathConnections)
    self.Gui:Destroy()
    if global.__PotassiumBreathHud==self then global.__PotassiumBreathHud=nil end
end
connect(controller.Connections,player.CharacterAdded,bindCharacter)
connect(controller.Connections,player.CharacterRemoving,function(character)if character==controller.Character then bindCharacter(nil) end end)
bindCharacter(player.Character)
refreshTemplate()
local nextRefresh=0
connect(controller.Connections,RunService.RenderStepped,function()
    if not controller.Running then return end
    if os.clock()>=nextRefresh then nextRefresh=os.clock()+0.25;refreshTemplate() end
    local slots,character=controller.Slots,controller.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    local race=character and character:GetAttribute("Race")
    local shown=controller.Enabled and controller.Stats.Ratio~=nil and controller.Fill~=nil
        and character and character==player.Character and character:IsDescendantOf(workspace)
        and humanoid and humanoid.Health>0 and (race~="Demon" or character:GetAttribute("Hybrid")==true)
        and slots and slots.Parent and visible(slots)
    if shown then
        local position,size=slots.AbsolutePosition,slots.AbsoluteSize
        local screen=gui.AbsoluteSize
        local origin=gui.AbsolutePosition
        local templateHeight=controller.Template.AbsoluteSize.Y
        local x,y,width,height=breathLayout(position.X,position.Y,size.X,size.Y,screen.X,screen.Y,templateHeight,origin.X,origin.Y)
        shown=x~=nil
        if shown then
            host.Position=UDim2.fromOffset(x,y);host.Size=UDim2.fromOffset(width,height)
            controller.Stats.Top=y-height/2+origin.Y;controller.Stats.HotbarBottom=position.Y+size.Y
            controller.Stats.Width=width;controller.Stats.Height=height
        end
    end
    host.Visible=shown==true;controller.Stats.Visible=host.Visible
end)
if settings then
    controller.ReleaseSettings=settings:Subscribe("breath-hud",function(values)
        controller.Enabled=values.OwnBreathBar;updateValue()
    end)
end
print("Breath HUD loaded: native artwork, below hotbar, bound to character.Breath")
return controller
]=]
modules[ [=[potassium_global_chat.lua]=] ] = [=[-- Restore the normal Roblox chat window; message delivery and input remain native.
local TextChatService=game:GetService("TextChatService")
local StarterGui=game:GetService("StarterGui")
local global=getgenv()
local previous=global.__PotassiumGlobalChat
if previous and previous.Stop then previous:Stop() end
local settings=global.__PotassiumSuiteSettings
local controller={Running=true,Connections={},Stats={}}
global.__PotassiumGlobalChat=controller
pcall(function()controller.OriginalCore=StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)end)
local function apply()
    if not controller.Running then return end
    local window=controller.Window
    if window and window.Parent then
        if window.Enabled~=controller.Enabled then window.Enabled=controller.Enabled end
        controller.Stats.WindowEnabled=window.Enabled
    end
end
function controller:SetEnabled(enabled)
    local changed=self.Enabled~=(enabled==true)
    self.Enabled=enabled==true;self.Stats.Enabled=self.Enabled
    apply()
    if changed and self.Enabled then
        pcall(function()StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,true)end)
        pcall(function()StarterGui:SetCore("ChatActive",true)end)
    end
end
local function bind(window)
    if controller.WindowConnection then controller.WindowConnection:Disconnect() end
    controller.Window=window;controller.OriginalWindow=window.Enabled
    controller.WindowConnection=window:GetPropertyChangedSignal("Enabled"):Connect(function()
        if not controller.Running or controller.PendingApply then return end
        controller.PendingApply=true
        task.defer(function()controller.PendingApply=false;apply()end)
    end)
    apply()
end
function controller:Stop()
    if not self.Running then return end
    self.Running=false
    if self.ReleaseSettings then self.ReleaseSettings() end
    if self.WindowConnection then self.WindowConnection:Disconnect() end
    for _,connection in ipairs(self.Connections) do connection:Disconnect() end
    local window=self.Window
    if window and window.Parent and window.Enabled==self.Enabled then window.Enabled=self.OriginalWindow end
    if self.OriginalCore==false then pcall(function()StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)end) end
    if global.__PotassiumGlobalChat==self then global.__PotassiumGlobalChat=nil end
end
controller.Enabled=not settings or settings.Values.GlobalChatVisible
local window=TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
if window then bind(window) end
controller.Connections[#controller.Connections+1]=TextChatService.ChildAdded:Connect(function(object)
    if object:IsA("ChatWindowConfiguration") then bind(object) end
end)
if settings then
    -- Trigger initial visibility/opening once; other option changes do not reopen chat.
    controller.Enabled=nil
    controller.ReleaseSettings=settings:Subscribe("global-chat",function(values)controller:SetEnabled(values.GlobalChatVisible)end)
else controller.Enabled=nil;controller:SetEnabled(true)end
print("Global chat visibility loaded")
return controller
]=]
modules[ [=[potassium_training.lua]=] ] = [=[-- Weight, gourd, limb and Dream minigame input automation. Native physics and scoring stay in charge.
if game.GameId~=4127666953 then return end
-- BEGIN TRAINING CONTROL
local function finiteTrainingNumber(value)
    return type(value)=="number" and value==value and math.abs(value)<math.huge
end
local function trainingShouldHold(native)
    if not finiteTrainingNumber(native.barPosition) or not finiteTrainingNumber(native.markerPosition)
        or not finiteTrainingNumber(native.barVelocity) or not finiteTrainingNumber(native.barSize) then return nil end
    local markerVelocity=native.markerIsWaiting and native.markerDriftVelocity or native.markerVelocity
    markerVelocity=finiteTrainingNumber(markerVelocity) and math.clamp(markerVelocity,-1.5,1.5) or 0
    local half=math.clamp(native.barSize/2,0.01,0.49)
    local target=math.clamp(native.markerPosition+markerVelocity*0.015,half,1-half)
    local desiredVelocity=markerVelocity+9*(target-native.barPosition)
    return native.barVelocity<desiredVelocity
end
local function trainingModeEnabled(mode,values)
    return (mode=="Weight" and values.AutoWeightTraining==true)
        or (mode=="Gourd" and values.AutoGourdTraining==true)
        or (mode=="Limb" and values.AutoLimbTraining==true)
        or (mode=="Dream" and values.AutoDreamMinigame==true)
end
local function trainingContextAllowed(mode,values,active,continuous,fishing,visible,alive)
    return trainingModeEnabled(mode,values) and active==true and not continuous and not fishing
        and visible==true and alive==true
end
-- END TRAINING CONTROL

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local global=getgenv()
local previous=global.__PotassiumTraining
if previous and previous.Stop then previous:Stop()end
local ui=require(ReplicatedStorage.Modules.UI_Library)
local settings=global.__PotassiumSuiteSettings
local controller={Running=true,Connections={},Values={},Stats={Runs=0,Completed=0,ControlFrames=0,Faults=0}}
global.__PotassiumTraining=controller
local modeIds={}
local function addAnimation(animation,mode)
    if not animation then return end
    local function add(value)
        if type(value)=="string"then local id=value:match("%d+");if id then modeIds[id]=mode end end
    end
    add(animation.AnimationId);add(animation:GetAttribute("ID"));add(animation:GetAttribute("ID2"))
end
local animations=ReplicatedStorage.Assets.Animations
local training=animations:FindFirstChild("Training")
addAnimation(training and training:FindFirstChild("Weight"),"Weight")
addAnimation(training and training:FindFirstChild("WeightIdle"),"Weight")
addAnimation(animations:FindFirstChild("GourdStart"),"Gourd")
addAnimation(animations:FindFirstChild("GourdLoop"),"Gourd")
local function visible(object)
    while object do
        if object:IsA("GuiObject") and not object.Visible then return false end
        if object:IsA("ScreenGui")then return object.Enabled end
        object=object.Parent
    end
    return false
end
local function manualHolding()
    return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        or UserInputService:IsKeyDown(Enum.KeyCode.ButtonA) or UserInputService:IsKeyDown(Enum.KeyCode.ButtonR2)
end
function controller:Release()
    local native=self.HeldNative
    if native and native.isMinigameActive and native.isPlayerHolding==self.HeldValue then
        native.isPlayerHolding=manualHolding()
    end
    self.HeldNative,self.HeldValue=nil,nil
    self.ActiveMode=nil
end
function controller:FindMode(character,now)
    if self.ModeCharacter==character and now<(self.NextModeRead or 0)then return self.CachedMode end
    self.ModeCharacter=character;self.NextModeRead=now+0.05
    local mode
    if character:GetAttribute("DreamRealm")==true then mode="Dream"
    elseif character:FindFirstChild("TrainingInProgress")and character:FindFirstChild("LimbTrainingForceCombat")then
        mode="Limb"
    else
        local hum=character:FindFirstChildOfClass("Humanoid")
        local animator=hum and hum:FindFirstChildOfClass("Animator")
        if animator then
            for _,track in ipairs(animator:GetPlayingAnimationTracks())do
                local animation=track.Animation
                local id=animation and animation.AnimationId:match("%d+")
                local matched=id and modeIds[id]
                if matched then
                    if mode and mode~=matched then mode=nil;break end
                    mode=matched
                end
            end
        end
    end
    self.CachedMode=mode
    return mode
end
function controller:FinishSession(native)
    local session=self.Session
    if not session or session.Native~=native then return end
    local progress=native.currentProgress or 0
    local completed=native.gameFailed~=true and progress>=1
    self.LastRun={Mode=session.Mode,Completed=completed,Progress=progress,
        SuccessFraction=(native.totalFrames or 0)>0 and (native.successFrames or 0)/native.totalFrames or 0,
        Duration=native.timeElapsed or (os.clock()-session.Started),AutomationInterrupted=session.Interrupted==true}
    if completed and not session.Interrupted then self.Stats.Completed+=1 end
    self.Session=nil
    self:Release()
    print("Auto minigame finished",self.LastRun.Mode,completed and "complete" or "ended")
end
function controller:Control(native,binding)
    if not self.Running or self.Faulted then self:Release();return end
    local character=player.Character
    local hum=character and character:FindFirstChildOfClass("Humanoid")
    local alive=hum~=nil and hum.Health>0 and native.character==character
    local mode=alive and self:FindMode(character,os.clock())
    local params=binding.Parameters or {}
    local allowed=trainingContextAllowed(mode,self.Values,native.isMinigameActive,
        native.isContinuousRun==true or params.Continuous==true,params.FromFishing==true,
        native.page and visible(native.page) and not native.Destroyed and not native.cancelled,alive)
    if not allowed then
        if self.Session then self.Session.Interrupted=true end
        self:Release();return
    end
    local hold=trainingShouldHold(native)
    if hold==nil then self:Release();return end
    local token=native._runToken or native.runVersion
    if not self.Session or self.Session.Token~=token or self.Session.Native~=native then
        self.Session={Token=token,Native=native,Mode=mode,Started=os.clock()}
        self.Stats.Runs+=1
        print("Auto minigame controlling",mode)
    end
    native.isPlayerHolding=hold
    self.HeldNative,self.HeldValue=native,hold
    self.ActiveMode=mode
    self.Stats.ControlFrames+=1
end
local function detachBinding(binding)
    if not binding then return end
    if binding.Native.UpdateBarMovement==binding.UpdateWrapper then binding.Native.UpdateBarMovement=binding.UpdateRaw end
    if binding.Native.StartMinigame==binding.StartWrapper then binding.Native.StartMinigame=binding.StartRaw end
end
function controller:Refresh()
    local native=ui.loadedUI and ui.loadedUI.KeepBarOverLine
    if self.Binding and self.Binding.Native~=native then
        self:Release();detachBinding(self.Binding);self.Binding=nil;self.Session=nil
    end
    if not self.Binding and type(native)=="table" and not native.Destroyed
        and type(native.UpdateBarMovement)=="function" and type(native.StartMinigame)=="function"then
        local binding={Native=native,UpdateOriginal=native.UpdateBarMovement,StartOriginal=native.StartMinigame,
            UpdateRaw=rawget(native,"UpdateBarMovement"),StartRaw=rawget(native,"StartMinigame")}
        binding.UpdateWrapper=function(self,dt,...)
            local ok,reason=pcall(controller.Control,controller,self,binding)
            if not ok and not controller.Faulted then
                controller.Faulted=true;controller.Stats.Faults+=1;controller.LastError=tostring(reason)
                controller:Release();warn("Auto minigames paused:",reason)
            end
            return binding.UpdateOriginal(self,dt,...)
        end
        binding.StartWrapper=function(self,params,...)
            binding.Parameters=type(params)=="table" and params or {}
            local results=table.pack(binding.StartOriginal(self,params,...))
            if not self.isMinigameActive then controller:FinishSession(self)end
            return table.unpack(results,1,results.n)
        end
        native.UpdateBarMovement=binding.UpdateWrapper;native.StartMinigame=binding.StartWrapper
        self.Binding=binding
    end
    if self.Session and not self.Session.Native.isMinigameActive then self:FinishSession(self.Session.Native)end
end
function controller:SetValues(values)
    local was=self.Values
    if (values.AutoWeightTraining and not was.AutoWeightTraining) or (values.AutoGourdTraining and not was.AutoGourdTraining)
        or (values.AutoLimbTraining and not was.AutoLimbTraining)
        or (values.AutoDreamMinigame and not was.AutoDreamMinigame)then self.Faulted=false end
    self.Values={AutoWeightTraining=values.AutoWeightTraining,AutoGourdTraining=values.AutoGourdTraining,
        AutoLimbTraining=values.AutoLimbTraining,AutoDreamMinigame=values.AutoDreamMinigame}
    if self.ActiveMode and not trainingModeEnabled(self.ActiveMode,self.Values)then
        if self.Session then self.Session.Interrupted=true end
        self:Release()
    end
end
function controller:GetSnapshot()
    return {Running=self.Running,Hooked=self.Binding~=nil,ActiveMode=self.ActiveMode,Values=self.Values,
        Stats=self.Stats,LastRun=self.LastRun,LastError=self.LastError}
end
function controller:Stop()
    if not self.Running then return end
    self.Running=false;self:Release();detachBinding(self.Binding);self.Binding=nil
    if self.SettingsRelease then self.SettingsRelease()end
    for _,connection in ipairs(self.Connections)do connection:Disconnect()end
    if global.__PotassiumTraining==self then global.__PotassiumTraining=nil end
end
if settings then
    controller.SettingsRelease=settings:Subscribe("auto-minigames",function(values)controller:SetValues(values)end)
else controller:SetValues({AutoWeightTraining=true,AutoGourdTraining=true,AutoLimbTraining=true,AutoDreamMinigame=true})end
controller.Connections[#controller.Connections+1]=player.CharacterRemoving:Connect(function()
    controller:Release();controller.Session=nil;controller.ModeCharacter=nil;controller.CachedMode=nil
end)
local elapsed=0
controller.Connections[#controller.Connections+1]=RunService.Heartbeat:Connect(function(dt)
    elapsed+=dt
    if elapsed>=0.25 then elapsed=0;controller:Refresh()end
end)
controller:Refresh()
print("Auto minigames ready: weight, gourd, limb, and Dream; start the activity normally.")
]=]
modules[ [=[potassium_lock_on.lua]=] ] = [=[-- GHUB camera lock: select once per activation; never replace a lost target.
if game.GameId~=4127666953 then return end

-- BEGIN STICKY TARGET SELECTION
local function chooseLockTarget(hovered,candidates,eligible,distance)
    if hovered and eligible(hovered) then return hovered,"mouse" end
    local selected,nearest
    for _,candidate in ipairs(candidates)do
        if eligible(candidate)then
            local value=distance(candidate)
            if not nearest or value<nearest then selected,nearest=candidate,value end
        end
    end
    return selected,selected and "nearest" or "none"
end
-- END STICKY TARGET SELECTION

-- BEGIN LOCK CAMERA PITCH
local function lockDirection(offset,pitchY)
    local horizontal=math.sqrt(offset.X*offset.X+offset.Z*offset.Z)
    if horizontal<0.001 then return nil end
    local y=math.clamp(pitchY,-0.995,0.995)
    local scale=math.sqrt(1-y*y)/horizontal
    return Vector3.new(offset.X*scale,y,offset.Z*scale)
end
-- END LOCK CAMERA PITCH

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local global=getgenv()
local previous=global.__PotassiumLockOn
local inheritedTarget=previous and previous.Enabled and previous.Target
local inheritedSource=previous and previous.Source
local inheritedPitch=previous and previous.PitchY
if previous and previous.Stop then previous:Stop()end
local settings=global.__PotassiumSuiteSettings
local mouse=player:GetMouse()
local controller={Running=true,Enabled=false,Connections={},Stats={Acquisitions=0,Frames=0},
    Values=settings and settings.Values or {LockOnEnabled=false,LockOnDistance=500,PartyCheck=true,RaceCheck=false}}
global.__PotassiumLockOn=controller
local renderName="GHUB_CameraLockOn"
local function ownRoot()
    local character=player.Character
    local hum=character and character:FindFirstChildOfClass("Humanoid")
    local root=character and character:FindFirstChild("HumanoidRootPart")
    if hum and hum.Health>0 then return root,character,hum end
end
local function targetRoot(character)
    return character and character:FindFirstChild("HumanoidRootPart")
end
local function normalizedRace(character)
    local race=character and character:GetAttribute("Race")
    return race=="Slayer" and "Human" or race
end
function controller:Eligible(character,acquiring)
    local root,mine=ownRoot()
    local live=workspace:FindFirstChild("Live")
    if not root or not character or character==mine or not live or not character:IsDescendantOf(live)then return false end
    local hum=character:FindFirstChildOfClass("Humanoid")
    local enemyRoot=targetRoot(character)
    if not hum or hum.Health<=0 or not enemyRoot then return false end
    local v=self.Values
    local party=global.__PotassiumPartyFilter
    if v.PartyCheck and party and party:IsCharacter(character)then return false end
    local ownRace=normalizedRace(mine)
    if v.RaceCheck and type(ownRace)=="string" and ownRace~="" and ownRace==normalizedRace(character)then return false end
    if acquiring and (enemyRoot.Position-root.Position).Magnitude>(v.LockOnDistance or 500)then return false end
    return true
end
function controller:HoveredCharacter()
    local hit=mouse.Target
    local live=workspace:FindFirstChild("Live")
    while hit and hit~=live and hit~=workspace do
        if hit:IsA("Model") and hit:FindFirstChildOfClass("Humanoid")then return hit end
        hit=hit.Parent
    end
end
function controller:PreviewTarget()
    local live=workspace:FindFirstChild("Live")
    local root=ownRoot()
    if not live or not root then return nil,"no character" end
    return chooseLockTarget(self:HoveredCharacter(),live:GetChildren(),
        function(character)return self:Eligible(character,true)end,
        function(character)return (targetRoot(character).Position-root.Position).Magnitude end)
end
function controller:SuppressCameraInput()
    local value=UserInputService.MouseDeltaSensitivity
    if type(value)~="number" then return end
    if not self.InputOwned or value~=0 then self.InputBaseline=value end
    self.InputOwned=true
    if value~=0 then UserInputService.MouseDeltaSensitivity=0 end
end
function controller:RestoreCameraInput()
    if not self.InputOwned then return end
    if UserInputService.MouseDeltaSensitivity==0 then UserInputService.MouseDeltaSensitivity=self.InputBaseline end
    self.InputOwned=false;self.InputBaseline=nil
end
function controller:Release(reason,updateSetting)
    RunService:UnbindFromRenderStep(renderName)
    self:RestoreCameraInput()
    self.Enabled=false;self.Target=nil;self.Source=nil;self.LastReason=reason
    self.PitchY=nil
    if updateSetting and settings and settings.Values.LockOnEnabled then settings:Set("LockOnEnabled",false)end
end
function controller:Step()
    if not self.Running or not self.Enabled then return end
    if not self:Eligible(self.Target,false)then self:Release("target lost",true);return end
    local camera=workspace.CurrentCamera
    local _,_,hum=ownRoot()
    if not camera or camera.CameraType==Enum.CameraType.Scriptable then self:RestoreCameraInput();return end
    -- Let spectating and scripted camera sequences control their own view.
    local subject=camera.CameraSubject
    if subject and subject~=hum and subject:IsA("Humanoid")then self:RestoreCameraInput();return end
    -- One owner for mouse rotation while locked. Native camera translation and zoom stay active.
    self:SuppressCameraInput()
    local root=targetRoot(self.Target)
    local aim=root.Position+Vector3.new(0,1.5,0)
    local position=camera.CFrame.Position
    local direction=lockDirection(aim-position,self.PitchY or camera.CFrame.LookVector.Y)
    if direction then
        -- Native camera uses the previous orientation for its next orbit position.
        -- Changing pitch to aim directly at a close target lowers that orbit every frame.
        camera.CFrame=CFrame.lookAt(position,position+direction)
        self.Stats.Frames+=1
    end
end
function controller:SetEnabled(enabled)
    enabled=enabled==true
    if not self.Running then return end
    if not enabled then self:Release("toggled off",false);return end
    if self.Enabled then return end -- Changing other settings must not select again.
    local target,source
    if self.ResumeTarget then
        if self:Eligible(self.ResumeTarget,false)then target,source=self.ResumeTarget,self.ResumeSource end
        self.ResumeTarget,self.ResumeSource=nil,nil
    else target,source=self:PreviewTarget()end
    if not target then
        self:Release("no eligible target",true)
        print("GHUB lock-on: no eligible enemy within the acquisition distance")
        return
    end
    self.Enabled=true;self.Target=target;self.Source=source;self.LastReason=nil
    local camera=workspace.CurrentCamera
    self.PitchY=self.ResumePitchY or (camera and camera.CFrame.LookVector.Y) or 0
    self.ResumePitchY=nil
    self.Stats.Acquisitions+=1
    RunService:BindToRenderStep(renderName,Enum.RenderPriority.Last.Value+2,function()
        local ok,reason=pcall(self.Step,self)
        if not ok then self:Release("camera error",true);warn("GHUB lock-on stopped:",reason)end
    end)
end
function controller:GetSnapshot()
    return {Enabled=self.Enabled,Target=self.Target and self.Target.Name,Source=self.Source,
        LastReason=self.LastReason,Acquisitions=self.Stats.Acquisitions,Frames=self.Stats.Frames,
        MouseRotationSuppressed=self.InputOwned==true,PitchY=self.PitchY}
end
function controller:Stop()
    if not self.Running then return end
    self:Release("stopped",true)
    self.Running=false
    if self.SettingsRelease then self.SettingsRelease()end
    for _,connection in ipairs(self.Connections)do connection:Disconnect()end
    if settings and settings.Dirty then settings:Save()end
    if global.__PotassiumLockOn==self then global.__PotassiumLockOn=nil end
end
controller.Connections[#controller.Connections+1]=player.CharacterRemoving:Connect(function()
    controller:Release("character removed",true)
    if settings and settings.Dirty then settings:Save()end
end)
if settings then
    controller.SettingsRelease=settings:Subscribe("camera-lock-on",function(values,_,changed)
        controller.Values=values
        if changed=="LockOnEnabled" or controller.Enabled then controller:SetEnabled(values.LockOnEnabled)
        elseif values.LockOnEnabled then settings:Set("LockOnEnabled",false)end
    end)
else
    controller.Connections[#controller.Connections+1]=UserInputService.InputBegan:Connect(function(input,processed)
        if not processed and not UserInputService:GetFocusedTextBox() and input.KeyCode==Enum.KeyCode.F6 then
            controller:SetEnabled(not controller.Enabled)
        end
    end)
end
-- A component-only update can retain the exact active target without selecting again.
if inheritedTarget and controller:Eligible(inheritedTarget,false)then
    controller.ResumeTarget,controller.ResumeSource=inheritedTarget,inheritedSource
    controller.ResumePitchY=inheritedPitch
    if settings then settings:Set("LockOnEnabled",true)
    else controller:SetEnabled(true)end
end
print("GHUB lock-on ready; mouse target first, nearest enemy otherwise; target stays fixed until unlocked.")
]=]
modules[ [=[potassium_specter_library_loader.lua]=] ] = [==[local cache=[=[potassium_specter_ui_84405c42c1c452414835463bbc726fb7e7f95915_suite6.lua]=]
if type(isfile)=="function" and isfile(cache) then
    local cached=readfile(cache)
    if cached:sub(1,#"-- Potassium Specter UI adaptation v6")=="-- Potassium Specter UI adaptation v6" then
        return assert(loadstring(cached))()
    end
end
local source=game:HttpGet([=[https://raw.githubusercontent.com/Eazvy/UILibs/84405c42c1c452414835463bbc726fb7e7f95915/Librarys/Specter/Example]=])
local ending=assert(source:find("local ScriptProperties =",1,true),"Specter library boundary changed")
source=source:sub(1,ending-1)
local beginning=assert(source:find("local library",1,true),"Specter library header missing")
source=source:sub(beginning)
local replacements={{[=[        local obj = Instance.new(class)]=],[=[        local obj = Instance.new(class)
        -- Container buttons must not show Roblox's default "Button" caption.
        if class=="TextButton" then obj.Text="" end]=]},{[=[local utility = {}]=],[=[local utility = {}
    local ownedConnections={}
    local function connect(signal,fn)
        local connection=signal:Connect(fn)
        ownedConnections[#ownedConnections+1]=connection
        return connection
    end]=]},{[=[                    local togglething = utility.create("TextButton", {
                        ZIndex = 9,]=],[=[                    local togglething = utility.create("TextButton", {
                        ZIndex = 11,
                        Active = true,]=]},{[=[                    local toggletypes = utility.table()]=],[=[                    local toggletypes = utility.table()
                    toggletypes.Hitbox=togglething
                    toggletypes.Row=toggleholder
                    function toggletypes:Get() return toggled end]=]},{[=[                    local keybindtypes = utility.table()]=],[=[                    local keybindtypes = utility.table()
                    keybindtypes.Hitbox=keybindholder
                    keybindtypes.KeyLabel=keytext]=]},{[=[            local pagetypes = utility.table()]=],[=[            local pagetypes = utility.table()
            pagetypes.Frame=tab
            pagetypes.TabButton=tabtoggle
            function pagetypes:Open() opentab() end]=]},{[=[                BackgroundTransparency = first and 1 or 2,]=],[=[                BackgroundTransparency = 1,]=]},{[=[            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true]=],[=[            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                -- Descendant input must not drag the window out from under a checkbox.
                local position=object.AbsolutePosition
                local size=object.AbsoluteSize
                if input.Position.X<position.X or input.Position.X>position.X+size.X
                    or input.Position.Y<position.Y or input.Position.Y>position.Y+size.Y then return end
                dragging = true]=]},{[=[local sizeX = options.sizeX or 550]=],[=[local sizeX = options.sizex or 760]=]},{[=[local sizeY = options.sizeY or 350]=],[=[local sizeY = options.sizey or 510]=]},{[=[local gui = utility.create("ScreenGui", {})]=],[=[local gui = utility.create("ScreenGui", {ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=90})
    gui.Name="PotassiumSpecterSuite"
    library.Gui=gui
    function library:Destroy()
        self.Destroyed=true
        for _,connection in ipairs(ownedConnections) do connection:Disconnect() end
        table.clear(ownedConnections)
        gui:Destroy()
    end]=]},{[=[        local toggling = false

        function library:Toggle()]=],[=[        function library:SetVisible(visible)
            self.toggled=visible==true
            holder.Visible=self.toggled
        end
        local toggling = false

        function library:Toggle()]=]},{[=[local function startbinding()
                        isbinding = true]=],[=[local function startbinding()
                        if library.Binding then return end
                        library.Binding=true
                        isbinding = true]=]},{[=[local function setkey(newkey)]=],[=[local function setkey(newkey)
                        if newkey==nil or newkey=="None" then
                            keychosen=nil;keytext.Text="[NONE]"
                            keytext.Size=UDim2.fromOffset(48,14);keytext.Position=UDim2.new(1,-48,0,0)
                            if flag then library.flags[flag]=nil end
                            return
                        end]=]},{[=[        if gethui then
            gui.Parent = gethui()
        elseif syn and syn.protect_gui then
            syn.protect_gui(gui)
            gui.Parent = services.CoreGui
        end
    end]=],[=[        gui.Parent=services.Players.LocalPlayer:WaitForChild("PlayerGui")
    end]=]},{[=[                    local keybindholder = utility.create("TextButton", {
                        Size = UDim2.new(1, -5, 0, 14),
                        BackgroundTransparency = 1,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        FontSize = Enum.FontSize.Size14,
                        TextSize = 14,
                        TextColor3 = Color3.fromRGB(0, 0, 0),
                        Font = Enum.Font.SourceSans,
                        Parent = sectioncontent
                    })

]=],[=[                    local inline=options.inlineparent
                    local keybindholder = utility.create("TextButton", {
                        ZIndex = inline and 12 or 1,
                        Active = true,
                        Size = inline and UDim2.fromOffset(76,14) or UDim2.new(1,-5,0,14),
                        AnchorPoint = inline and Vector2.new(1,0) or Vector2.new(0,0),
                        Position = inline and UDim2.new(1,0,0,0) or UDim2.fromOffset(0,0),
                        BackgroundTransparency = 1,
                        FontSize = Enum.FontSize.Size14,
                        TextSize = 14,
                        Font = Enum.Font.SourceSans,
                        Parent = inline or sectioncontent
                    })
                    if inline and options.togglehitbox then
                        options.togglehitbox.Size=UDim2.new(1,-80,0,14)
                    end

]=]},{[=[            pagetoggles[tabtoggle] = {}
            pagetoggles[tabtoggle] = function()
                utility.tween(antiborder, { 0.2 }, { BackgroundTransparency = 1 }, function()
                    antiborder.Visible = false
                end)

                utility.tween(selectedglow, { 0.2 }, { BackgroundTransparency = 1 }, function()
                    selectedglow.Visible = false
                end)

                utility.tween(titleholder, { 0.2 }, { Size = UDim2.new(1, 0, 1, -4), Position = UDim2.new(0, 0, 0, 4) })

                utility.tween(title, { 0.2 }, { TextColor3 = Color3.fromRGB(110, 110, 110) })
                if table.find(accentobjects.text, title) then
                    table.remove(accentobjects.text, table.find(accentobjects.text, title))
                end

                tabglowgradient.Color = utility.gradient { Color3.fromRGB(22, 22, 22), Color3.fromRGB(22, 22, 22) }

                if accentobjects.gradient[tabglowgradient] then
                    accentobjects.gradient[tabglowgradient] = function() end
                end
            end

]=],[=[            pagetoggles[tabtoggle] = function(selected)
                antiborder.Visible=selected
                antiborder.BackgroundTransparency=selected and 0 or 1
                selectedglow.Visible=selected
                selectedglow.BackgroundTransparency=selected and 0 or 1
                titleholder.Size=UDim2.new(1,0,1,selected and -1 or -4)
                titleholder.Position=UDim2.new(0,0,0,selected and 1 or 4)
                title.TextColor3=selected and library.accent or Color3.fromRGB(110,110,110)
                local index=table.find(accentobjects.text,title)
                if selected and not index then table.insert(accentobjects.text,title)
                elseif not selected and index then table.remove(accentobjects.text,index) end
                tabglowgradient.Color=selected
                    and utility.gradient {utility.changecolor(library.accent,-30),Color3.fromRGB(30,30,30)}
                    or utility.gradient {Color3.fromRGB(22,22,22),Color3.fromRGB(22,22,22)}
                accentobjects.gradient[tabglowgradient]=selected and function(color)
                    return utility.gradient {utility.changecolor(color,-30),Color3.fromRGB(30,30,30)}
                end or nil
            end

]=]},{[=[            tab.DescendantAdded:Connect(function(descendant)
                if tab ~= currenttab then
                    task.wait()
                    if not descendant.ClassName:find("UI") then
                        if descendant.ClassName:find("Text") then
                            descendant.TextTransparency = descendant.TextTransparency + 1
                            descendant.TextStrokeTransparency = descendant.TextStrokeTransparency + 1
                        end

                        if descendant.ClassName:find("Scrolling") then
                            descendant.ScrollBarImageTransparency = descendant.ScrollBarImageTransparency + 1
                        end

                        descendant.BackgroundTransparency = descendant.BackgroundTransparency + 1
                    end
                end
            end)

]=],[=[]=]},{[=[            local function opentab()
                if not switchingtabs then
                    switchingtabs = true

                    currenttab = tab

                    for toggle, close in next, pagetoggles do
                        if toggle ~= tabtoggle then
                            close()
                        end
                    end

                    for _, obj in next, tabholder:GetChildren() do
                        if obj ~= tab and obj.BackgroundTransparency <= 1 then
                            utility.makevisible(obj, false)
                        end
                    end

                    antiborder.Visible = true
                    utility.tween(antiborder, { 0.2 }, { BackgroundTransparency = 0 })

                    selectedglow.Visible = true
                    utility.tween(selectedglow, { 0.2 }, { BackgroundTransparency = 0 })

                    utility.tween(titleholder, { 0.2 }, { Size = UDim2.new(1, 0, 1, -1), Position = UDim2.new(0, 0, 0, 1) })

                    utility.tween(title, { 0.2 }, { TextColor3 = library.accent })

                    table.insert(accentobjects.text, title)

                    tabglowgradient.Color = utility.gradient { utility.changecolor(library.accent, -30), Color3.fromRGB(30, 30, 30) }

                    accentobjects.gradient[tabglowgradient] = function(color)
                        return utility.gradient { utility.changecolor(color, -30), Color3.fromRGB(30, 30, 30) }
                    end

                    tab.Visible = true
                    if tab.BackgroundTransparency > 1 then
                        task.wait(0.2)

                        local tween = utility.makevisible(tab, true)
                        tween.Completed:Wait()
                    end

                    switchingtabs = false
                end
            end

            tabtoggle.MouseButton1Click:Connect(opentab)

]=],[=[            -- BEGIN INSTANT TAB
            local function opentab()
                currenttab=tab
                library.SelectedPage=name
                for _,page in ipairs(tabholder:GetChildren()) do
                    if page:IsA("GuiObject") then page.Visible=page==tab end
                end
                for button,render in pairs(pagetoggles) do render(button==tabtoggle) end
            end
            connect(tabtoggle.Activated,opentab)
            -- END INSTANT TAB

]=]},{[=[                    local toggled = false

                    if flag then
                        library.flags[flag] = toggled
                    end

                    local function toggle()
                        if not switchingtabs then
                            toggled = not toggled

                            if flag then
                                library.flags[flag] = toggled
                            end

                            callback(toggled)

                            local enabledtransparency = toggled and 0 or 1
                            utility.tween(enablediconholder, { 0.2 }, { Transparency = enabledtransparency })

                            local textcolor = toggled and library.accent or Color3.fromRGB(180, 180, 180)
                            utility.tween(title, { 0.2 }, { TextColor3 = textcolor })

                            if toggled then
                                table.insert(accentobjects.text, title)
                            elseif table.find(accentobjects.text, title) then
                                table.remove(accentobjects.text, table.find(accentobjects.text, title))
                            end
                        end
                    end

                    togglething.MouseButton1Click:Connect(toggle)

                    local function set(bool)
                        if type(bool) == "boolean" and toggled ~= bool then
                            toggle()
                        end
                    end

]=],[=[                    -- BEGIN RELIABLE TOGGLE
                    local toggled = false
                    if flag then library.flags[flag]=toggled end
                    local function set(value)
                        if type(value)~="boolean" or toggled==value then return end
                        toggled=value
                        if flag then library.flags[flag]=toggled end
                        -- Commit the visible state before callbacks; no animation can delay a click.
                        enablediconholder.BackgroundTransparency=toggled and 0 or 1
                        title.TextColor3=toggled and library.accent or Color3.fromRGB(180,180,180)
                        local index=table.find(accentobjects.text,title)
                        if toggled and not index then table.insert(accentobjects.text,title)
                        elseif not toggled and index then table.remove(accentobjects.text,index) end
                        callback(toggled)
                    end
                    local function toggle() set(not toggled) end
                    connect(togglething.Activated,toggle)
                    -- END RELIABLE TOGGLE

]=]},{[=[                    local function slide(input)
                        local sizeX = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                        local newincrement = (slidermax / ((slidermax - min) / (increment * 4)))
                        local newsizeX = math.floor(sizeX * (((slidermax - min) / newincrement) * 4)) / (((slidermax - min) / newincrement) * 4)

                        utility.tween(fill, { newincrement / 80 }, { Size = UDim2.new(newsizeX, 0, 1, 0) })

                        local value = math.floor((newsizeX * (slidermax - min) + min) * 20) / 20
                        valuelabel.Text = valuetext:gsub("%[value%]", tostring(value))

                        if flag then
                            library.flags[flag] = value
                        end

                        callback(value)
                    end

]=],[=[                    local function slide(input)
                        local fraction=math.clamp((input.Position.X-slider.AbsolutePosition.X)/math.max(1,slider.AbsoluteSize.X),0,1)
                        local value=math.clamp(math.floor((fraction*(slidermax-min))/increment+0.5)*increment+min,min,slidermax)
                        fill.Size=UDim2.new((value-min)/(slidermax-min),0,1,0)
                        valuelabel.Text=valuetext:gsub("%[value%]",tostring(value))
                        if flag then library.flags[flag]=value end
                        callback(value)
                    end

]=]},{[=[                    local function set(value)
                        value = math.clamp(value, min, slidermax)

                        local sizeX = ((value - min)) / (slidermax - min)
                        local newincrement = (slidermax / ((slidermax - min) / (increment * 4)))

                        local newsizeX = math.floor(sizeX * (((slidermax - min) / newincrement) * 4)) / (((slidermax - min) / newincrement) * 4)
                        value = math.floor((newsizeX * (slidermax - min) + min) * 20) / 20

                        fill.Size = UDim2.new(newsizeX, 0, 1, 0)
                        valuelabel.Text = valuetext:gsub("%[value%]", tostring(value))

                        if flag then
                            library.flags[flag] = value
                        end

                        callback(value)
                    end

]=],[=[                    local function set(value)
                        value=math.clamp(math.floor((math.clamp(value,min,slidermax)-min)/increment+0.5)*increment+min,min,slidermax)
                        fill.Size=UDim2.new((value-min)/(slidermax-min),0,1,0)
                        valuelabel.Text=valuetext:gsub("%[value%]",tostring(value))
                        if flag then library.flags[flag]=value end
                        callback(value)
                    end

]=]},{[=[                function sectiontypes:Dropdown(options)
                    options = utility.table(options)
                    local name = options.name
                    local content = options["options"]
                    local maxoptions = options.maximum and (options.maximum > 1 and options.maximum)
                    local default = options.default or maxoptions and {}
                    local flag = options.pointer
                    local callback = options.callback or function() end

                    if maxoptions then
                        for i, def in next, default do
                            if not table.find(content, def) then
                                table.remove(default, i)
                            end
                        end
                    else
                        if not table.find(content, default) then
                            default = nil
                        end
                    end

                    local defaulttext = default and ((type(default) == "table" and table.concat(default, ", ")) or default)

                    local opened = false

                    local dropdownholder = utility.create("Frame", {
                        Size = UDim2.new(1, -5, 0, 32),
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 0, 0, 0),
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = sectioncontent
                    })

                    local dropdown = utility.create("TextButton", {
                        ZIndex = 10,
                        Size = UDim2.new(1, -4, 0, 13),
                        BorderColor3 = Color3.fromRGB(40, 40, 40),
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 2, 0, 17),
                        BackgroundColor3 = Color3.fromRGB(25, 25, 25),
                        AutoButtonColor = false,
                        FontSize = Enum.FontSize.Size14,
                        TextStrokeTransparency = 0,
                        TextSize = 13,
                        TextColor3 = default and (defaulttext ~= "" and Color3.fromRGB(210, 210, 210) or Color3.fromRGB(120, 120, 120)) or Color3.fromRGB(120, 120, 120),
                        Text = default and (defaulttext ~= "" and defaulttext or "NONE") or "NONE",
                        Font = Enum.Font.Code,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Parent = dropdownholder
                    })

                    local bg = utility.create("Frame", {
                        ZIndex = 9,
                        Size = UDim2.new(1, 6, 1, 0),
                        BorderColor3 = Color3.fromRGB(40, 40, 40),
                        Position = UDim2.new(0, -6, 0, 0),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = dropdown
                    })

                    local bggradient = utility.create("UIGradient", {
                        Rotation = 90,
                        Color = ColorSequence.new(Color3.fromRGB(35, 35, 35), Color3.fromRGB(25, 25, 25)),
                        Parent = bg
                    })

                    local textpadding = utility.create("UIPadding", {
                        PaddingLeft = UDim.new(0, 6),
                        Parent = dropdown
                    })

                    local grayborder = utility.create("Frame", {
                        ZIndex = 8,
                        Size = UDim2.new(1, 8, 1, 2),
                        Position = UDim2.new(0, -7, 0, -1),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                        Parent = dropdown
                    })

                    utility.create("Frame", {
                        ZIndex = 7,
                        Size = UDim2.new(1, 2, 1, 2),
                        Position = UDim2.new(0, -1, 0, -1),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(10, 10, 10),
                        Parent = grayborder
                    })

                    local icon = utility.create("TextLabel", {
                        ZIndex = 11,
                        Size = UDim2.new(0, 13, 1, 0),
                        BackgroundTransparency = 1,
                        Position = UDim2.new(1, -13, 0, 0),
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        FontSize = Enum.FontSize.Size12,
                        TextStrokeTransparency = 0,
                        TextSize = 12,
                        TextColor3 = Color3.fromRGB(210, 210, 210),
                        Text = "+",
                        Font = Enum.Font.Gotham,
                        Parent = dropdown
                    })

                    utility.create("TextLabel", {
                        ZIndex = 7,
                        Size = UDim2.new(0, 0, 0, 13),
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 1, 0, 0),
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        FontSize = Enum.FontSize.Size14,
                        TextStrokeTransparency = 0,
                        TextSize = 13,
                        TextColor3 = Color3.fromRGB(210, 210, 210),
                        Text = name,
                        Font = Enum.Font.Code,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Parent = dropdownholder
                    })

                    local contentframe = utility.create("Frame", {
                        ZIndex = 9,
                        Size = UDim2.new(1, -4, 1, -38),
                        Position = UDim2.new(0, 2, 0, 36),
                        BorderSizePixel = 0,
                        Visible = false,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = dropdownholder
                    })

                    local opened = false
                    contentframe.DescendantAdded:Connect(function(descendant)
                        if not opened then
                            task.wait()
                            if not descendant.ClassName:find("UI") then
                                if descendant.ClassName:find("Text") then
                                    descendant.TextTransparency = descendant.TextTransparency + 1
                                    descendant.TextStrokeTransparency = descendant.TextStrokeTransparency + 1
                                end

                                descendant.BackgroundTransparency = descendant.BackgroundTransparency + 1
                            end
                        end
                    end)

                    local contentframegradient = utility.create("UIGradient", {
                        Rotation = 90,
                        Color = ColorSequence.new(Color3.fromRGB(35, 35, 35), Color3.fromRGB(25, 25, 25)),
                        Parent = contentframe
                    })

                    local grayborder = utility.create("Frame", {
                        ZIndex = 8,
                        Size = UDim2.new(1, 2, 1, 2),
                        Position = UDim2.new(0, -1, 0, -1),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                        Parent = contentframe
                    })

                    utility.create("Frame", {
                        ZIndex = 7,
                        Size = UDim2.new(1, 2, 1, 2),
                        Position = UDim2.new(0, -1, 0, -1),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(10, 10, 10),
                        Parent = grayborder
                    })

                    local dropdowncontent = utility.create("Frame", {
                        Size = UDim2.new(1, -2, 1, -2),
                        Position = UDim2.new(0, 1, 0, 1),
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = contentframe
                    })

                    local dropdowncontentlist = utility.create("UIListLayout", {
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 2),
                        Parent = dropdowncontent
                    })

                    local option = utility.create("TextButton", {
                        ZIndex = 12,
                        Size = UDim2.new(1, 0, 0, 16),
                        BorderColor3 = Color3.fromRGB(50, 50, 50),
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 2, 0, 2),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(22, 22, 22),
                        AutoButtonColor = false,
                        FontSize = Enum.FontSize.Size14,
                        TextStrokeTransparency = 0,
                        TextSize = 13,
                        TextColor3 = Color3.fromRGB(150, 150, 150),
                        Text = "",
                        Font = Enum.Font.Code,
                        TextXAlignment = Enum.TextXAlignment.Left
                    })

                    utility.create("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        Parent = option
                    })

                    if #sectioncontent:GetChildren() - 1 <= max then
                        sectionholder.Size = UDim2.new(1, -1, 0, sectionlist.AbsoluteContentSize.Y + 28)
                    end

                    local opening = false

                    local function opendropdown()
                        if not opening then
                            opening = true

                            opened = not opened

                            utility.tween(icon, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                icon.Text = opened and "-" or "+"
                            end)

                            if opened then
                                utility.tween(dropdownholder, { 0.2 }, { Size = UDim2.new(1, -5, 0, dropdowncontentlist.AbsoluteContentSize.Y + 40) })
                            end

                            local tween = utility.makevisible(contentframe, opened)

                            tween.Completed:Wait()

                            if not opened then
                                local tween = utility.tween(dropdownholder, { 0.2 }, { Size = UDim2.new(1, -5, 0, 32) })
                                tween.Completed:Wait()
                            end

                            utility.tween(icon, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0 })

                            opening = false
                        end
                    end

                    dropdown.MouseButton1Click:Connect(opendropdown)

                    local chosen = maxoptions and {}
                    local choseninstances = {}
                    local optioninstances = {}

                    if flag then
                        library.flags[flag] = default
                    end

                    for _, opt in next, content do
                        if not maxoptions then
                            local optionbtn = option:Clone()
                            optionbtn.Parent = dropdowncontent
                            optionbtn.Text = opt

                            optioninstances[opt] = optionbtn

                            if default == opt then
                                chosen = opt
                                optionbtn.BackgroundTransparency = 0
                                optionbtn.TextColor3 = Color3.fromRGB(210, 210, 210)
                            end

                            optionbtn.MouseButton1Click:Connect(function()
                                if chosen ~= opt then
                                    for _, optbtn in next, dropdowncontent:GetChildren() do
                                        if optbtn ~= optionbtn and optbtn:IsA("TextButton") then
                                            utility.tween(optbtn, { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                        end
                                    end

                                    utility.tween(optionbtn, { 0.2 }, { BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                    local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                        dropdown.Text = opt
                                    end)

                                    chosen = opt

                                    tween.Completed:Wait()

                                    utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                    if flag then
                                        library.flags[flag] = opt
                                    end

                                    callback(opt)
                                else
                                    utility.tween(optionbtn, { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })

                                    local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                        dropdown.Text = "NONE"
                                    end)

                                    tween.Completed:Wait()

                                    utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                    chosen = nil

                                    if flag then
                                        library.flags[flag] = nil
                                    end

                                    callback(nil)
                                end
                            end)
                        else
                            local optionbtn = option:Clone()
                            optionbtn.Parent = dropdowncontent
                            optionbtn.Text = opt

                            optioninstances[opt] = optionbtn

                            if table.find(default, opt) then
                                chosen = opt
                                optionbtn.BackgroundTransparency = 0
                                optionbtn.TextColor3 = Color3.fromRGB(210, 210, 210)
                            end

                            optionbtn.MouseButton1Click:Connect(function()
                                if not table.find(chosen, opt) then
                                    if #chosen >= maxoptions then
                                        table.remove(chosen, 1)
                                        utility.tween(choseninstances[1], { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                        table.remove(choseninstances, 1)
                                    end

                                    utility.tween(optionbtn, { 0.2 }, { BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                    table.insert(chosen, opt)
                                    table.insert(choseninstances, optionbtn)

                                    local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                        dropdown.Text = table.concat(chosen, ", ")
                                    end)

                                    tween.Completed:Wait()

                                    utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                    if flag then
                                        library.flags[flag] = chosen
                                    end

                                    callback(chosen)
                                else
                                    utility.tween(optionbtn, { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })

                                    table.remove(chosen, table.find(chosen, opt))
                                    table.remove(choseninstances, table.find(choseninstances, optionbtn))

                                    local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                        dropdown.Text = table.concat(chosen, ", ") ~= "" and table.concat(chosen, ", ") or "NONE"
                                    end)

                                    tween.Completed:Wait()

                                    utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = table.concat(chosen, ", ") ~= "" and Color3.fromRGB(210, 210, 210) or Color3.fromRGB(150, 150, 150) })

                                    if flag then
                                        library.flags[flag] = chosen
                                    end

                                    callback(chosen)
                                end
                            end)
                        end
                    end

                    local function set(opt)
                        if not maxoptions then
                            if optioninstances[opt] then
                                for _, optbtn in next, dropdowncontent:GetChildren() do
                                    if optbtn ~= optioninstances[opt] and optbtn:IsA("TextButton") then
                                        utility.tween(optbtn, { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                    end
                                end

                                utility.tween(optioninstances[opt], { 0.2 }, { BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                    dropdown.Text = opt
                                end)

                                chosen = opt

                                tween.Completed:Wait()

                                utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                if flag then
                                    library.flags[flag] = opt
                                end

                                callback(opt)
                            else
                                for _, optbtn in next, dropdowncontent:GetChildren() do
                                    if optbtn:IsA("TextButton") then
                                        utility.tween(optbtn, { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                    end
                                end

                                local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                    dropdown.Text = "NONE"
                                end)

                                tween.Completed:Wait()

                                utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                chosen = nil

                                if flag then
                                    library.flags[flag] = nil
                                end

                                callback(nil)
                            end
                        else
                            table.clear(chosen)
                            table.clear(choseninstances)

                            if not opt then
                                local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                    dropdown.Text = table.concat(chosen, ", ") ~= "" and table.concat(chosen, ", ") or "NONE"
                                end)

                                tween.Completed:Wait()

                                utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = table.concat(chosen, ", ") ~= "" and Color3.fromRGB(210, 210, 210) or Color3.fromRGB(150, 150, 150) })

                                if flag then
                                    library.flags[flag] = chosen
                                end

                                callback(chosen)
                            else
                                for _, opti in next, opt do
                                    if optioninstances[opti] then
                                        if #chosen >= maxoptions then
                                            table.remove(chosen, 1)
                                            utility.tween(choseninstances[1], { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                            table.remove(choseninstances, 1)
                                        end

                                        utility.tween(optioninstances[opti], { 0.2 }, { BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                        if not table.find(chosen, opti) then
                                            table.insert(chosen, opti)
                                        end

                                        if not table.find(choseninstances, opti) then
                                            table.insert(choseninstances, optioninstances[opti])
                                        end

                                        local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                            dropdown.Text = table.concat(chosen, ", ")
                                        end)

                                        tween.Completed:Wait()

                                        utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                        if flag then
                                            library.flags[flag] = chosen
                                        end

                                        callback(chosen)
                                    end
                                end
                            end
                        end
                    end

                    if flag then
                        flags[flag] = set
                    end

                    local dropdowntypes = utility.table()

                    function dropdowntypes:Set(option)
                        set(option)
                    end

                    function dropdowntypes:Refresh(content)
                        if maxoptions then
                            table.clear(chosen)
                        end

                        table.clear(choseninstances)
                        table.clear(optioninstances)

                        for _, optbtn in next, dropdowncontent:GetChildren() do
                            if optbtn:IsA("TextButton") then
                                optbtn:Destroy()
                            end
                        end

                        set()

                        for _, opt in next, content do
                            if not maxoptions then
                                local optionbtn = option:Clone()
                                optionbtn.Parent = dropdowncontent
                                optionbtn.BackgroundTransparency = 2
                                optionbtn.Text = opt
                                optionbtn.TextTransparency = 1
                                optionbtn.TextStrokeTransparency = 1

                                optioninstances[opt] = optionbtn

                                optionbtn.MouseButton1Click:Connect(function()
                                    if chosen ~= opt then
                                        for _, optbtn in next, dropdowncontent:GetChildren() do
                                            if optbtn ~= optionbtn and optbtn:IsA("TextButton") then
                                                utility.tween(optbtn, { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                            end
                                        end

                                        utility.tween(optionbtn, { 0.2 }, { BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                        local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                            dropdown.Text = opt
                                        end)

                                        chosen = opt

                                        tween.Completed:Wait()

                                        utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                        if flag then
                                            library.flags[flag] = opt
                                        end

                                        callback(opt)
                                    else
                                        utility.tween(optionbtn, { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })

                                        local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                            dropdown.Text = "NONE"
                                        end)

                                        tween.Completed:Wait()

                                        utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                        chosen = nil

                                        if flag then
                                            library.flags[flag] = nil
                                        end

                                        callback(nil)
                                    end
                                end)
                            else
                                local optionbtn = option:Clone()
                                optionbtn.Parent = dropdowncontent
                                optionbtn.Text = opt

                                optioninstances[opt] = optionbtn

                                if table.find(default, opt) then
                                    chosen = opt
                                    optionbtn.BackgroundTransparency = 0
                                    optionbtn.TextColor3 = Color3.fromRGB(210, 210, 210)
                                end

                                optionbtn.MouseButton1Click:Connect(function()
                                    if not table.find(chosen, opt) then
                                        if #chosen >= maxoptions then
                                            table.remove(chosen, 1)
                                            utility.tween(choseninstances[1], { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })
                                            table.remove(choseninstances, 1)
                                        end

                                        utility.tween(optionbtn, { 0.2 }, { BackgroundTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                        table.insert(chosen, opt)
                                        table.insert(choseninstances, optionbtn)

                                        local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                            dropdown.Text = table.concat(chosen, ", ")
                                        end)

                                        tween.Completed:Wait()

                                        utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = Color3.fromRGB(210, 210, 210) })

                                        if flag then
                                            library.flags[flag] = chosen
                                        end

                                        callback(chosen)
                                    else
                                        utility.tween(optionbtn, { 0.2 }, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150, 150, 150) })

                                        table.remove(chosen, table.find(chosen, opt))
                                        table.remove(choseninstances, table.find(choseninstances, optionbtn))

                                        local tween = utility.tween(dropdown, { 0.2 }, { TextTransparency = 1, TextStrokeTransparency = 1 }, function()
                                            dropdown.Text = table.concat(chosen, ", ") ~= "" and table.concat(chosen, ", ") or "NONE"
                                        end)

                                        tween.Completed:Wait()

                                        utility.tween(dropdown, { 0.2 }, { TextTransparency = 0, TextStrokeTransparency = 0, TextColor3 = table.concat(chosen, ", ") ~= "" and Color3.fromRGB(210, 210, 210) or Color3.fromRGB(150, 150, 150) })

                                        if flag then
                                            library.flags[flag] = chosen
                                        end

                                        callback(chosen)
                                    end
                                end)
                            end
                        end
                    end

                    return dropdowntypes
                end

]=],[=[                function sectiontypes:Dropdown(options)
                    -- BEGIN INSTANT DROPDOWN
                    options=utility.table(options)
                    local callback=options.callback or function()end
                    local flag=options.pointer
                    local multi=options.maximum and options.maximum>1 and options.maximum or nil
                    local chosen=multi and {} or nil
                    local content,rows,rowConnections={},{},{}
                    local opened=false
                    local holder=utility.create("Frame",{
                        Name="InstantDropdown",Size=UDim2.new(1,-5,0,36),BackgroundTransparency=1,Parent=sectioncontent})
                    utility.create("TextLabel",{
                        Name="Caption",Text=options.name or "Select",Size=UDim2.new(1,-4,0,14),
                        Position=UDim2.fromOffset(2,0),BackgroundTransparency=1,TextTransparency=0,
                        Font=Enum.Font.Code,TextSize=13,TextColor3=Color3.fromRGB(215,215,215),
                        TextXAlignment=Enum.TextXAlignment.Left,ZIndex=10,Parent=holder})
                    local button=utility.create("TextButton",{
                        Name="Selection",Text="Select...",Size=UDim2.new(1,-4,0,18),Position=UDim2.fromOffset(2,16),
                        BackgroundColor3=Color3.fromRGB(28,28,28),BackgroundTransparency=0,
                        BorderColor3=Color3.fromRGB(65,65,65),AutoButtonColor=false,Active=true,
                        TextTransparency=0,TextStrokeTransparency=1,Font=Enum.Font.Code,TextSize=13,
                        TextColor3=Color3.fromRGB(225,225,225),TextXAlignment=Enum.TextXAlignment.Left,
                        ZIndex=12,Parent=holder})
                    utility.create("UIPadding",{PaddingLeft=UDim.new(0,6),PaddingRight=UDim.new(0,18),Parent=button})
                    local arrow=utility.create("TextLabel",{
                        Text="+",Size=UDim2.fromOffset(16,18),Position=UDim2.new(1,-16,0,0),
                        BackgroundTransparency=1,TextTransparency=0,TextStrokeTransparency=1,
                        Font=Enum.Font.Code,TextSize=14,TextColor3=Color3.fromRGB(225,225,225),ZIndex=13,Parent=button})
                    local list=utility.create("ScrollingFrame",{
                        Name="Options",Size=UDim2.new(1,-4,0,0),Position=UDim2.fromOffset(2,38),
                        BackgroundColor3=Color3.fromRGB(19,19,19),BackgroundTransparency=0,
                        BorderColor3=Color3.fromRGB(65,65,65),CanvasSize=UDim2.fromOffset(0,0),
                        ScrollBarThickness=4,ScrollBarImageColor3=library.accent,Active=true,
                        ClipsDescendants=true,Visible=false,ZIndex=14,Parent=holder})
                    local layout=utility.create("UIListLayout",{
                        SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,1),Parent=list})
                    local function resize()
                        local canvas=#content*23
                        local height=math.min(184,math.max(24,canvas))
                        list.CanvasSize=UDim2.fromOffset(0,canvas)
                        list.Size=UDim2.new(1,-4,0,height)
                        holder.Size=UDim2.new(1,-5,0,opened and height+42 or 36)
                        list.Visible=opened
                        arrow.Text=opened and "-"or "+"
                        if #sectioncontent:GetChildren()-1<=max then
                            sectionholder.Size=UDim2.new(1,-1,0,sectionlist.AbsoluteContentSize.Y+28)
                        end
                    end
                    local function render()
                        local text=multi and table.concat(chosen,", ")or chosen
                        button.Text=text and text~=""and text or (#content>0 and "Select..."or "No NPCs available")
                        for label,row in pairs(rows)do
                            local selected=multi and table.find(chosen,label)~=nil or chosen==label
                            row.BackgroundColor3=selected and Color3.fromRGB(35,65,78)or Color3.fromRGB(24,24,24)
                            row.TextColor3=selected and library.accent or Color3.fromRGB(225,225,225)
                            row.TextTransparency=0;row.TextStrokeTransparency=1
                        end
                        if flag then library.flags[flag]=chosen end
                    end
                    local function set(value)
                        if multi then
                            chosen={}
                            if type(value)=="table"then
                                for _,label in ipairs(value)do
                                    if rows[label]and not table.find(chosen,label)and #chosen<multi then chosen[#chosen+1]=label end
                                end
                            end
                        else chosen=rows[value]and value or nil end
                        render();callback(chosen)
                    end
                    local function refresh(values)
                        for _,connection in ipairs(rowConnections)do connection:Disconnect()end
                        table.clear(rowConnections)
                        for _,row in pairs(rows)do row:Destroy()end
                        table.clear(rows);table.clear(content)
                        for _,label in ipairs(values or {})do
                            if type(label)=="string"and not rows[label]then
                                content[#content+1]=label
                                local row=utility.create("TextButton",{
                                    Name="NPCOption",Text=label,LayoutOrder=#content,Size=UDim2.new(1,-5,0,22),
                                    BackgroundColor3=Color3.fromRGB(24,24,24),BackgroundTransparency=0,
                                    BorderSizePixel=0,AutoButtonColor=false,Active=true,TextTransparency=0,
                                    TextStrokeTransparency=1,Font=Enum.Font.Code,TextSize=13,
                                    TextColor3=Color3.fromRGB(225,225,225),TextXAlignment=Enum.TextXAlignment.Left,
                                    ZIndex=15,Parent=list})
                                utility.create("UIPadding",{PaddingLeft=UDim.new(0,6),Parent=row})
                                rows[label]=row
                                rowConnections[#rowConnections+1]=connect(row.Activated,function()
                                    if multi then
                                        local values=table.clone(chosen)
                                        local index=table.find(values,label)
                                        if index then table.remove(values,index)
                                        else if #values>=multi then table.remove(values,1)end;values[#values+1]=label end
                                        set(values)
                                    else
                                        set(label);opened=false;resize()
                                    end
                                end)
                            end
                        end
                        if multi then
                            local kept={};for _,label in ipairs(chosen)do if rows[label]then kept[#kept+1]=label end end
                            chosen=kept
                        elseif not rows[chosen]then chosen=nil end
                        render();resize()
                    end
                    connect(button.Activated,function()opened=not opened;resize()end)
                    connect(sectionlist:GetPropertyChangedSignal("AbsoluteContentSize"),function()
                        if #sectioncontent:GetChildren()-1<=max then
                            sectionholder.Size=UDim2.new(1,-1,0,sectionlist.AbsoluteContentSize.Y+28)
                        end
                    end)
                    local api=utility.table()
                    api.Hitbox,api.Row,api.List,api.Options=button,holder,list,rows
                    function api:Set(value)set(value)end
                    function api:Get()return chosen end
                    function api:Refresh(values)refresh(values)end
                    function api:Open(value)opened=value~=false;resize()end
                    refresh(options.options or {})
                    if options.default then set(options.default)end
                    return api
                    -- END INSTANT DROPDOWN
                end

]=]}}
local function replacePlain(text,old,new)
    local first,last=text:find(old,1,true)
    assert(first,"Specter compatibility marker missing: "..old)
    return text:sub(1,first-1)..new..text:sub(last+1)
end
for _,pair in ipairs(replacements) do source=replacePlain(source,pair[1],pair[2]) end
for _,event in ipairs({"InputChanged","InputBegan","InputEnded"}) do
    local old="services.InputService."..event..":Connect("
    while source:find(old,1,true) do source=replacePlain(source,old,"connect(services.InputService."..event..",") end
end
local disconnect="binding:Disconnect()"
local replacement=[=[library.Binding=false;isbinding=false
                                    if options.changed then options.changed(keychosen) end
                                    binding:Disconnect()]=]
-- Replace in one pass so the replacement's own Disconnect is not reprocessed.
source=source:gsub("binding:Disconnect%(%)",function() return replacement end)
source="-- Potassium Specter UI adaptation v6; upstream 84405c42c1c452414835463bbc726fb7e7f95915\n"..source.."\nreturn library\n"
local compiled,err=loadstring(source)
assert(compiled,err)
if type(writefile)=="function" then pcall(writefile,cache,source) end
return compiled()
]==]
local function startHub()
-- BEGIN NATIVE SETTINGS CACHE
local function ensureNativeSettings(folder,loader)
    if not folder then return false,"native helper folder unavailable"end
    local ok,shared=pcall(loader,folder)
    if not ok or type(shared)~="table"then return false,"native helper table unavailable"end
    local current=rawget(shared,"GetSetting")
    if type(current)=="function"then return true,shared end
    -- SharedFunctions.__index caches {} when a nested require fails while
    -- the game is loading. Load the real child directly and validate it;
    -- never replace a valid function or install a fabricated fallback.
    local module=folder:FindFirstChild("GetSetting")
    if not module then return false,"native bind reader unavailable"end
    local loaded,value=pcall(loader,module)
    if not loaded or type(value)~="function"then return false,"native bind reader not ready"end
    if type(rawget(shared,"GetSetting"))~="function"then rawset(shared,"GetSetting",value)end
    return true,shared
end
-- END NATIVE SETTINGS CACHE

-- Wait for the game's own control initialization before requiring its client
-- modules from an auto-execute or teleport thread.
-- BEGIN NATIVE SESSION READY
local function nativeSessionReady(player,character,module,loadedModules,loader)
    if not player or not module then return false end
    local seen=false
    for _,loaded in ipairs(loadedModules)do if loaded==module then seen=true;break end end
    if not seen then return false end
    local ok,controls=pcall(loader,module)
    if not ok or type(controls)~="table"or controls.initialized~=true or controls.player~=player then return false end
    if not character then return controls.character==nil end
    return controls.character==character and controls.humanoid~=nil and controls.movement~=nil
end
-- END NATIVE SESSION READY
local readyPlayers=game:GetService("Players")
local readyStorage=game:GetService("ReplicatedStorage")
local readyStarted=os.clock()
repeat
    if tostring(game.JobId)~=hubJob then return end
    local player=readyPlayers.LocalPlayer
    local assets=readyStorage:FindFirstChild("Assets")
    local misc=assets and assets:FindFirstChild("Misc")
    local folder=misc and misc:FindFirstChild("PlayerScriptsAutoLoad")
    local module=folder and folder:FindFirstChild("PlayerControls")
    local ready=false
    if player and type(getloadedmodules)=="function"then
        local ok,loaded=pcall(getloadedmodules)
        ready=ok and nativeSessionReady(player,player.Character,module,loaded,require)
    elseif player and game:IsLoaded()then
        -- Executors without module inventory get a conservative hierarchy-only
        -- gate and never require PlayerControls simply to test readiness.
        local c=player.Character
        ready=c and c:FindFirstChild("Humanoid") and c:FindFirstChild("HumanoidRootPart")
            and c:FindFirstChild("States") and c:FindFirstChild("Loaded") and os.clock()-readyStarted>=3
    end
    if ready then
        local ok=ensureNativeSettings(readyStorage:FindFirstChild("SharedFunctions"),require)
        if ok then break end
    end
    task.wait(0.1)
until false

local global=getgenv()
local previous=global.__PotassiumSpecterSuite
if previous and previous.Stop then
    local stopped,reason=pcall(function() previous:Stop() end)
    if not stopped then warn("Previous hub cleanup:",reason) end
end
local HttpService=game:GetService("HttpService")
-- Release the removed NPC browser if an older standalone copy is still active.
local legacyNPCs=global.__PotassiumNPCs
if legacyNPCs and legacyNPCs.Stop then pcall(function()legacyNPCs:Stop()end)end
local UserInputService=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
-- BEGIN MENU CURSOR
local function newMenuCursor(input,defaultBehavior,cameraHeld)
    local cursor={Active=false}
    function cursor:Step()
        if not self.Active then return end
        -- Roblox's modal cursor also yields to RMB. Leave the camera's lock alone while rotating.
        if cameraHeld and cameraHeld() then return end
        if input.MouseBehavior~=defaultBehavior then input.MouseBehavior=defaultBehavior end
        if not input.MouseIconEnabled then input.MouseIconEnabled=true end
    end
    function cursor:Set(open)
        if open and not self.Active then
            self.Behavior,self.Icon=input.MouseBehavior,input.MouseIconEnabled
            self.Active=true
        elseif not open and self.Active then
            self.Active=false
            if input.MouseBehavior==defaultBehavior then input.MouseBehavior=self.Behavior end
            if input.MouseIconEnabled then input.MouseIconEnabled=self.Icon end
            self.Behavior,self.Icon=nil,nil
        end
        self:Step()
    end
    function cursor:Stop(restore)
        if restore==false then
            self.Active=false;self.Behavior,self.Icon=nil,nil
        else self:Set(false)end
    end
    return cursor
end
-- END MENU CURSOR
local function run(name)
    return assert(loadstring(assert(modules[name],"Missing suite module: "..name)))()
end
local factory=run("potassium_suite_settings.lua")
local settings=factory.New({
    Read=function(path) return readfile(path) end,
    Write=type(writefile)=="function" and function(path,data) writefile(path,data) end or nil,
    Encode=function(v) return HttpService:JSONEncode(v) end,
    Decode=function(v) return HttpService:JSONDecode(v) end,
    ValidKey=function(name)
        local ok,value=pcall(function() return Enum.KeyCode[name] end)
        return ok and value~=nil and name~="Unknown"
    end,
    Defer=function(fn) task.delay(0.35,fn) end,
    Warn=warn,
})
settings:Load()
global.__PotassiumSuiteSettings=settings
local suite={Build="specter-suite-v1",Running=true,Settings=settings,Connections={},Controllers={},Errors={}}
suite.SessionJobId=game.JobId
suite.Version=global.__GHUBVersion or "v1"
suite.Build="ghub-"..suite.Version
suite.Cursor=newMenuCursor(UserInputService,Enum.MouseBehavior.Default,function()
    return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
end)
global.__PotassiumSpecterSuite=suite
local components={
    {"potassium_auto_parry.lua","__PotassiumAutoParry"},
    {"potassium_native_health_bars.lua","__PotassiumNativeHealthBars"},
    {"potassium_bda_cooldowns.lua","__PotassiumBdaCooldowns"},
    {"potassium_vitals_esp.lua","__PotassiumVitalsESP"},
    {"potassium_breath_hud.lua","__PotassiumBreathHud"},
    {"potassium_global_chat.lua","__PotassiumGlobalChat"},
    {"potassium_training.lua","__PotassiumTraining"},
    {"potassium_lock_on.lua","__PotassiumLockOn"},
}
-- BEGIN SESSION REJOIN
local function newRejoinAction(io)
    local action={Busy=false,Generation=0}
    function action:Failed(reason)
        self.Busy=false;self.Generation+=1;self.LastError=reason
    end
    function action:Run()
        if self.Busy then return false,"Rejoin already requested" end
        local saveOk,saved,saveError=pcall(io.Save)
        if not saveOk then self.LastError=tostring(saved);return false,self.LastError end
        if saved==false then self.LastError=tostring(saveError);return false,self.LastError end
        self.Busy=true;self.Generation+=1;self.LastError=nil
        local generation=self.Generation
        local ok,reason=pcall(io.Teleport)
        if not ok then self:Failed(tostring(reason));return false,self.LastError end
        if io.Delay then io.Delay(15,function()
            if self.Generation==generation then self:Failed("Rejoin did not complete; you can retry")end
        end)end
        return true
    end
    return action
end
-- END SESSION REJOIN
local TeleportService=game:GetService("TeleportService")
-- Re-enter through the experience's verified start place so its normal data/session
-- initialization runs, rather than forcing an in-progress area and current JobId.
local rejoinPlaceId=11641576792
suite.RejoinAction=newRejoinAction({
    Save=function()
        settings:Set("LockOnEnabled",false)
        local combat=global.__PotassiumAutoParry
        if combat and combat.SaveLearning then combat:SaveLearning()end
        return settings:Save()
    end,
    Teleport=function()
        local player=game:GetService("Players").LocalPlayer
        TeleportService:Teleport(rejoinPlaceId,player)
    end,
    Delay=function(seconds,fn)task.delay(seconds,fn)end,
})
suite.Connections[#suite.Connections+1]=TeleportService.TeleportInitFailed:Connect(function(player,_,reason,placeId)
    if suite.RejoinAction.Busy and player==game:GetService("Players").LocalPlayer and placeId==rejoinPlaceId then
        suite.RejoinAction:Failed(tostring(reason));warn("GHUB rejoin failed:",reason)
    end
end)
local ok,library=pcall(run,"potassium_specter_library_loader.lua")
if not ok then
    suite.Errors.UI=tostring(library)
    warn("Specter UI failed to load; controllers remain active:",library)
else
    suite.Library=library
    local window=library:New({Name="GHUB "..suite.Version,SizeX=850,SizeY=570,
        Accent=Color3.fromRGB(90,185,235),Outline={Color3.fromRGB(70,150,210),Color3.fromRGB(115,85,200)}})
    local pages,sections,controls,binds={},{},{},{}
    suite.Controls,suite.BindControls,suite.Pages=controls,binds,pages
    local function keyItem(name) return name~="None" and Enum.KeyCode[name] or "None" end
    local syncing=false
    local made,err=pcall(function()
        for _,name in ipairs({"Combat","Events","Training","Learning","ESP","HUD","Settings"}) do
            pages[name]=window:Page({Name=name})
        end
        sections["Settings:Interface"]=pages.Settings:Section({Name="Interface",Side="Left",Max=12})
        for _,d in ipairs(settings.Definitions) do
            local id=d.Id
            local page=pages[d.Page]
            if not page then page=window:Page({Name=d.Page});pages[d.Page]=page end
            local group=d.Page..":"..d.Group
            local section=sections[group]
            if not section then
                section=page:Section({Name=d.Group,Side=d.Side,Max=12})
                sections[group]=section
            end
            if d.Kind=="Toggle" then
                controls[id]=section:Toggle({Name=d.Label,Default=settings.Values[id],Pointer="value:"..id,
                    Callback=function(value) if not syncing then settings:Set(id,value) end end})
                if d.InlineBind then
                    binds[id]=section:Keybind({Name="",InlineParent=controls[id].Row,ToggleHitbox=controls[id].Hitbox,
                    Default=keyItem(settings.Keys[id]),Pointer="bind:"..id,
                    Blacklist={Enum.KeyCode.Backspace,Enum.KeyCode.Delete,Enum.KeyCode.Escape,
                        Enum.UserInputType.MouseButton1,Enum.UserInputType.MouseButton2,Enum.UserInputType.MouseButton3},
                    Changed=function(value)
                        local name=value and value.EnumType==Enum.KeyCode and value.Name or "None"
                        local assigned,reason=settings:Bind(id,name)
                        if not assigned then warn(reason);binds[id]:Set(keyItem(settings.Keys[id])) end
                    end,
                    Callback=function() end})
                end
            else
                controls[id]=section:Slider({Name=d.Label,Default=settings.Values[id],Minimum=d.Min,Maximum=d.Max,
                    Decimals=d.Step,Value="[value]",Pointer="value:"..id,
                    Callback=function(value) if not syncing then settings:Set(id,value) end end})
            end
        end
        local profiles=pages.Settings:Section({Name="Saved settings",Side="Right",Max=12})
        profiles:Label({Name="Toggles, sliders and keys save automatically."})
        profiles:Label({Name="Main switches have editable [key] tags."})
        profiles:Label({Name="Backspace clears optional binds."})
        profiles:Label({Name="Main defaults: F1 menu / F2 ESP / F3 combat"})
        profiles:Label({Name="F4 surge / F5 all cooldown panels"})
        profiles:Button({Name="Save settings now",Callback=function()
            local saved,reason=settings:Save()
            if saved then print("Suite settings saved") else warn("Could not save settings:",reason) end
        end})
        profiles:Button({Name="Reload saved settings",Callback=function()
            local loaded,reason=settings:Load()
            if not loaded then warn(reason) end
        end})
        profiles:Button({Name="Reset settings to defaults",Callback=function() settings:Reset() end})
        profiles:Button({Name="Save learned attacks now",Callback=function()
            local combat=global.__PotassiumAutoParry
            if combat and combat.SaveLearning then combat:SaveLearning();print("Learned attacks saved") end
        end})
        local session=pages.Settings:Section({Name="Session",Side="Left",Max=12})
        session:Label({Name="Rejoin through the game's start place."})
        session:Button({Name="Rejoin server",Callback=function()
            local sent,reason=suite.RejoinAction:Run()
            if not sent then warn("GHUB rejoin:",reason)end
        end})
        suite.SettingsRelease=settings:Subscribe("specter-ui",function(values,keys,changed)
            syncing=true
            for _,d in ipairs(settings.Definitions) do
                if changed==nil or changed==d.Id then
                    if d.Kind=="Toggle" then controls[d.Id]:Toggle(values[d.Id])
                    else controls[d.Id]:Set(values[d.Id]) end
                end
                if binds[d.Id] and (changed==nil or changed=="keys") then binds[d.Id]:Set(keyItem(keys[d.Id])) end
            end
            library:SetVisible(values.MenuVisible)
            if suite.CursorModal then suite.CursorModal.Visible=values.MenuVisible end
            suite.Cursor:Set(values.MenuVisible and library.Gui~=nil and not library.Destroyed)
            syncing=false
        end)
        library:Initialize()
        if library.Gui then
            for _,object in ipairs(library.Gui:GetDescendants())do
                if object:IsA("TextButton") and object.Text=="Rejoin server"then suite.RejoinButton=object;break end
            end
            local modal=Instance.new("TextButton")
            modal.Name="GibberMenuMouseRelease"
            modal.BackgroundTransparency=1;modal.Text="";modal.AutoButtonColor=false
            modal.Selectable=false;modal.Active=false;modal.Modal=true
            modal.Size=UDim2.fromOffset(1,1);modal.Position=UDim2.fromOffset(0,0)
            modal.Visible=settings.Values.MenuVisible;modal.Parent=library.Gui
            suite.CursorModal=modal
        end
    end)
    if not made then suite.Errors.UI=tostring(err);warn("Specter UI setup failed:",err) end
end

suite.Connections[#suite.Connections+1]=UserInputService.InputBegan:Connect(function(input,processed)
    if not suite.Running or processed or UserInputService:GetFocusedTextBox()
        or (suite.Library and suite.Library.Binding) or input.UserInputType~=Enum.UserInputType.Keyboard then return end
    settings:HandleKey(input.KeyCode.Name)
end)
function suite:Stop()
    if not self.Running then return end
    self.Running=false
    RunService:UnbindFromRenderStep("GIBBER_HUB_MenuCursor")
    if self.CursorModal then self.CursorModal:Destroy();self.CursorModal=nil end
    -- A suite left over from another server must not restore that server's
    -- mouse lock into the new server's controls.
    self.Cursor:Stop(self.SessionJobId==game.JobId)
    if settings.Dirty then settings:Save() end
    for _,connection in ipairs(self.Connections) do connection:Disconnect() end
    if self.SettingsRelease then self.SettingsRelease() end
    if self.Library and self.Library.Destroy then self.Library:Destroy() end
    for _,component in ipairs(components) do
        local controller=global[component[2]]
        if controller and controller.Stop then
            local stopped,reason=pcall(function() controller:Stop() end)
            if not stopped then warn("Controller cleanup:",component[1],reason) end
        end
    end
    if global.__PotassiumSpecterSuite==self then global.__PotassiumSpecterSuite=nil end
    if global.__PotassiumSuiteSettings==settings then global.__PotassiumSuiteSettings=nil end
end

-- Show the menu first; native-module waits cannot hold up the other controllers.
RunService:BindToRenderStep("GIBBER_HUB_MenuCursor",Enum.RenderPriority.Last.Value+1,function()
    local shown=suite.Running and settings.Values.MenuVisible and suite.Library and not suite.Library.Destroyed
        and suite.Library.Gui and suite.Library.Gui.Enabled
    suite.Cursor:Set(shown==true)
end)
suite.PendingControllers=#components
for _,item in ipairs(components) do
    local component=item
    task.spawn(function()
        if not suite.Running then return end
        print("Suite starting",component[1])
        local loaded,reason=pcall(run,component[1])
        local controller=global[component[2]]
        if not suite.Running then
            if controller and controller.Stop then controller:Stop() end
            return
        end
        if loaded then suite.Controllers[component[2]]=controller
        else suite.Errors[component[1]]=tostring(reason);warn("Suite module failed:",component[1],reason) end
        suite.PendingControllers-=1
        if suite.PendingControllers==0 then
            print("SPECTER_SUITE_READY "..HttpService:JSONEncode({Build=suite.Build,UI=suite.Library~=nil,
                Errors=suite.Errors,MenuKey=settings.Keys.MenuVisible,SettingsFile=settings.File}))
        end
    end)
end
local queueJob=tostring(game.JobId)
if type(queue_on_teleport)=="function" and type(isfile)=="function"
    and (isfile("ghub.lua") or isfile("gibber_hub.lua")) and global.__PotassiumSpecterSuiteQueued~=queueJob then
    local queued=pcall(queue_on_teleport,[[
        if not game:IsLoaded() then game.Loaded:Wait() end
        local running=getgenv().__PotassiumSpecterSuite
        if running and running.Running and running.SessionJobId==game.JobId then return end
        local hubFile=isfile("ghub.lua") and "ghub.lua" or "gibber_hub.lua"
        if isfile(hubFile) then assert(loadstring(readfile(hubFile)))() end
    ]])
    if queued then global.__PotassiumSpecterSuiteQueued=queueJob end
end
-- Release this server's input and camera owners before Roblox switches jobs.
-- Failed teleport attempts keep the current hub running.
suite.Connections[#suite.Connections+1]=game:GetService("Players").LocalPlayer.OnTeleport:Connect(function(state)
    if state==Enum.TeleportState.InProgress then suite:Stop() end
end)
print("Specter menu key:",settings.Keys.MenuVisible,"· settings save automatically")

end
-- The native GUI may belong to a prior executor thread. Scope its cleanup/startup identity.
local priorIdentity=type(getthreadidentity)=="function" and getthreadidentity() or nil
local guiIdentity=type(setthreadidentity)=="function"
if guiIdentity then setthreadidentity(8) end
local hubOk,hubError=xpcall(startHub,debug.traceback)
if guiIdentity and priorIdentity then setthreadidentity(priorIdentity) end
if hubGlobal.__GibberHubStarting==hubJob then hubGlobal.__GibberHubStarting=nil end
if not hubOk then error(hubError) end
