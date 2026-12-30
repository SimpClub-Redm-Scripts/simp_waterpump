local pumping = false
local washing = false
local group = GetRandomIntInRange(0, 0xffffff)
local drinkPrompt
local washPrompt

local function makePrompt(control, label)
    local prompt = PromptRegisterBegin()
    PromptSetControlAction(prompt, control)
    PromptSetText(prompt, CreateVarString(10, 'LITERAL_STRING', label))
    PromptSetEnabled(prompt, true)
    PromptSetVisible(prompt, true)
    PromptSetStandardMode(prompt, true)
    PromptSetGroup(prompt, group)
    PromptRegisterEnd(prompt)
    return prompt
end

CreateThread(function()
    RequestStreamedTextureDict('generic_textures', false)
    drinkPrompt = makePrompt(Config.DrinkKey, 'Pumpen')
    washPrompt = makePrompt(Config.WashKey, 'Waschen')
end)

local function nearestPump()
    local coords = GetEntityCoords(PlayerPedId())
    local best, bestDist
    for i = 1, #Config.Pumps do
        local obj = GetClosestObjectOfType(coords.x, coords.y, coords.z, Config.Distance + 0.3, Config.Pumps[i], false, false, false)
        if obj and obj ~= 0 then
            local dist = #(coords - GetEntityCoords(obj))
            if dist <= Config.Distance and (not bestDist or dist < bestDist) then
                best = obj
                bestDist = dist
            end
        end
    end
    return best
end

local function showPrompts(show)
    PromptSetEnabled(drinkPrompt, show)
    PromptSetVisible(drinkPrompt, show)
    PromptSetEnabled(washPrompt, show and not pumping)
    PromptSetVisible(washPrompt, show and not pumping)
end

local function playPump(ped)
    local male = IsPedMale(ped)
    local dict = male and 'amb_work@prop_human_pump_water@male_a@idle_a' or 'amb_work@prop_human_pump_water@female_b@idle_a'
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 2500
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do
        Wait(10)
    end
    if HasAnimDictLoaded(dict) then
        TaskPlayAnim(ped, dict, 'idle_a', 1.0, 1.0, -1, 1, 0.0, false, false, false, '', false)
    else
        TaskStartScenarioInPlace(ped, joaat('PROP_HUMAN_PUMP_WATER'), -1, true, false, false, false)
    end
end

local function drawText(text)
    local str = CreateVarString(10, 'LITERAL_STRING', text)
    SetTextScale(0.35, 0.35)
    SetTextFontForCurrentCommand(1)
    SetTextColor(255, 255, 255, 230)
    SetTextCentre(true)
    DisplayText(str, 0.5, 0.82)
end

local function drawFillBar(pct, label)
    if not HasStreamedTextureDictLoaded('generic_textures') then
        RequestStreamedTextureDict('generic_textures', false)
    end
    local x, y = 0.5, 0.88
    local w, h = 0.22, 0.016
    local p = math.max(0.0, math.min(1.0, pct / 100))
    if HasStreamedTextureDictLoaded('generic_textures') then
        DrawSprite('generic_textures', 'hud_menu_4a', x, y, w, h, 0.0, 0, 0, 0, 190, false)
        if p > 0.001 then
            DrawSprite('generic_textures', 'hud_menu_4a', x - (w * (1.0 - p) / 2.0), y, w * p, h * 0.72, 0.0, 243, 239, 228, 245, false)
        end
    else
        Citizen.InvokeNative(0x3A618A217E5154F0, x, y, w, h, 0, 0, 0, 190)
        if p > 0.001 then
            Citizen.InvokeNative(0x3A618A217E5154F0, x - (w * (1.0 - p) / 2.0), y, w * p, h * 0.72, 243, 239, 228, 245)
        end
    end
    drawText(label)
end

local function stopPump(done)
    local kind = pumping
    pumping = false
    SendNUIMessage({ action = 'stop' })
    ClearPedTasks(PlayerPedId())
    if not done then return end
    if kind == 'drink' then
        TriggerEvent('vorpmetabolism:changeValue', 'Thirst', Config.ThirstGain)
    elseif kind == 'wash' then
        TriggerServerEvent('simp_waterpump:setClean')
    end
end

local function startPump(origin, kind)
    if pumping then return end
    local ped = PlayerPedId()
    pumping = kind
    showPrompts(false)
    playPump(ped)
    local started = GetGameTimer()
    local nextReplay = started + 800
    local label = kind == 'wash' and 'Waschen' or 'Pumpen'
    CreateThread(function()
        while pumping do
            Wait(0)
            local pedNow = PlayerPedId()
            local elapsed = GetGameTimer() - started
            local pct = math.min(100, (elapsed / Config.PumpMs) * 100)
            drawFillBar(pct, label)
            local dist = #(GetEntityCoords(pedNow) - origin)
            if IsPedDeadOrDying(pedNow, true) or dist > 4.0 or elapsed >= Config.PumpMs then
                stopPump(elapsed >= Config.PumpMs and not IsPedDeadOrDying(pedNow, true))
                break
            end
            local dict = IsPedMale(pedNow) and 'amb_work@prop_human_pump_water@male_a@idle_a' or 'amb_work@prop_human_pump_water@female_b@idle_a'
            if GetGameTimer() > nextReplay and not IsEntityPlayingAnim(pedNow, dict, 'idle_a', 3) then
                playPump(pedNow)
                nextReplay = GetGameTimer() + 1500
            end
        end
    end)
end

CreateThread(function()
    while not drinkPrompt do Wait(50) end
    while true do
        local ped = PlayerPedId()
        local pump = nearestPump()
        if pump and not pumping and not IsPedDeadOrDying(ped, true) and not IsPedOnMount(ped) then
            showPrompts(true)
            PromptSetActiveGroupThisFrame(group, CreateVarString(10, 'LITERAL_STRING', 'Wasserpumpe'))
            if PromptHasStandardModeCompleted(drinkPrompt) or IsControlJustPressed(0, Config.DrinkKey) then
                startPump(GetEntityCoords(ped), 'drink')
            elseif PromptHasStandardModeCompleted(washPrompt) or IsControlJustPressed(0, Config.WashKey) then
                startPump(GetEntityCoords(ped), 'wash')
            end
            Wait(0)
        else
            if not pumping then
                showPrompts(false)
                if washing then
                    washing = false
                end
            end
            Wait(400)
        end
    end
end)
