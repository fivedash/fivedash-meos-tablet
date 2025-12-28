local isTabletOpen = false
local tabletProp = nil

-- --- CONFIGURATIE ---
-- Zodra je jouw custom prop hebt, verander je "prop_cs_tablet" naar de naam van jouw prop!
local tabletModel = "prop_cs_tablet"
local tabletDict = "amb@world_human_seat_wall_tablet@female@base"
local tabletAnim = "base"

-- Offsets: Hiermee bepaal je hoe de tablet in de hand ligt.
-- Als jouw custom prop scheef zit, pas je deze getallen aan.
-- Volgorde: x, y, z, rotationX, rotationY, rotationZ
local attachOptions = {
    bone = 28422,
    x = 0.0,
    y = 0.0,
    z = 0.03,
    rx = 0.0,
    ry = 0.0,
    rz = 0.0
}

-- Functie om de tablet te openen/sluiten
function ToggleTablet()
    isTabletOpen = not isTabletOpen

    if isTabletOpen then
        -- 1. OPENEN
        OpenTabletAnimation()
        SetNuiFocus(true, true)

        -- HIER STUREN WE DE DATA NAAR JS
        SendNUIMessage({
            type = "ui",
            status = true,
            url = Config.DashboardURL .. "?platform=meos" -- <--- De URL uit config.lua
        })
    else
        -- 2. SLUITEN
        CloseTabletAnimation()
        SetNuiFocus(false, false)
        SendNUIMessage({
            type = "ui",
            status = false
        })
    end
end

RegisterCommand(Config.Command, function()
    ToggleTablet()
end)

-- Optioneel: Keybind toevoegen (draait elke frame, dus in een thread)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        -- Als Config.OpenKey is ingesteld, luister er naar
        if IsControlJustReleased(0, Config.OpenKey) then
            ToggleTablet()
        end
    end
end)

function OpenTabletAnimation()
    -- Animatie laden
    RequestAnimDict(tabletDict)
    while not HasAnimDictLoaded(tabletDict) do
        Citizen.Wait(100)
    end

    -- Model laden (Jouw custom prop)
    RequestModel(tabletModel)
    while not HasModelLoaded(tabletModel) do
        Citizen.Wait(100)
    end

    local ped = PlayerPedId()

    -- Speler animatie laten doen (loop)
    TaskPlayAnim(ped, tabletDict, tabletAnim, 8.0, -8.0, -1, 50, 0, false, false, false)

    -- Prop aanmaken en vastmaken aan hand
    tabletProp = CreateObject(GetHashKey(tabletModel), 0, 0, 0, true, true, true)
    AttachEntityToEntity(tabletProp, ped, GetPedBoneIndex(ped, attachOptions.bone), attachOptions.x, attachOptions.y,
        attachOptions.z, attachOptions.rx, attachOptions.ry, attachOptions.rz, true, true, false, true, 1, true)
end

function CloseTabletAnimation()
    local ped = PlayerPedId()

    -- Stop animatie
    ClearPedTasks(ped)

    -- Verwijder de tablet prop
    if tabletProp ~= nil then
        DeleteEntity(tabletProp)
        tabletProp = nil
    end
end

-- Command /tablet
RegisterCommand("tablet", function()
    ToggleTablet()
end)

-- Callback van JS (Als gebruiker op ESC drukt)
RegisterNUICallback("closeTablet", function(data, cb)
    ToggleTablet() -- Dit zet isTabletOpen op false en runt de sluit logica
    cb("ok")
end)

-- (Optioneel) Zorg dat tablet verdwijnt als resource herstart
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        if tabletProp ~= nil then
            DeleteEntity(tabletProp)
        end
    end
end)
