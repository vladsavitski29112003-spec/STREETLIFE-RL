-- STREETLIFE RL vehicle ownership and garage system for MTA 1.6
-- Vehicle ownership is stored in the player's MTA account data.
local VEHICLE_KEY = "sl:ownedVehicles"
local VEHICLE_LIMIT = 5
local activeVehicles = {}

local CATALOG = {
    [400] = { name = "Landstalker", price = 18000 },
    [401] = { name = "Bravura", price = 9000 },
    [405] = { name = "Sentinel", price = 16000 },
    [410] = { name = "Manana", price = 6500 },
    [411] = { name = "Infernus", price = 95000 },
    [415] = { name = "Cheetah", price = 78000 },
    [421] = { name = "Washington", price = 14000 },
    [426] = { name = "Premier", price = 22000 },
    [445] = { name = "Admiral", price = 19000 },
    [451] = { name = "Turismo", price = 88000 },
    [466] = { name = "Glendale", price = 8500 },
    [492] = { name = "Greenwood", price = 11000 },
    [507] = { name = "Elegant", price = 25000 },
    [516] = { name = "Nebula", price = 17500 },
    [541] = { name = "Bullet", price = 82000 },
    [560] = { name = "Sultan", price = 55000 },
    [562] = { name = "Elegy", price = 62000 },
    [565] = { name = "Flash", price = 28000 },
    [567] = { name = "Savanna", price = 24000 },
    [579] = { name = "Huntley", price = 34000 },
    [580] = { name = "Stafford", price = 47000 },
    [587] = { name = "Euros", price = 39000 },
    [602] = { name = "Alpha", price = 44000 }
}

local function tell(player, text)
    if isElement(player) then
        outputChatBox("#CFF477[ГАРАЖ] #FFFFFF" .. tostring(text), player, 255, 255, 255, true)
    end
end

local function getAccount(player)
    local account = getPlayerAccount(player)
    if account and not isGuestAccount(account) then return account end
    return nil
end

local function getOwned(player)
    local account = getAccount(player)
    if not account then return nil end
    local raw = getAccountData(account, VEHICLE_KEY)
    if not raw or raw == "" then return {} end
    local decoded = fromJSON(raw)
    if type(decoded) ~= "table" then return {} end
    return decoded
end

local function saveOwned(player, vehicles)
    local account = getAccount(player)
    if not account then return false end
    return setAccountData(account, VEHICLE_KEY, toJSON(vehicles))
end

local function hasCharacter(player)
    if not getAccount(player) then
        tell(player, "Сначала войди или создай аккаунт: /register пароль или /login пароль.")
        return false
    end
    if not getElementData(player, "sl:characterName") then
        tell(player, "Сначала создай персонажа: /character Имя_Фамилия возраст.")
        return false
    end
    return true
end

local function destroyActive(player)
    local vehicle = activeVehicles[player]
    if isElement(vehicle) then destroyElement(vehicle) end
    activeVehicles[player] = nil
end

local function vehicleIndex(list, id)
    id = tonumber(id)
    if not id or id % 1 ~= 0 or id < 1 then return nil end
    return list[id], id
end

addCommandHandler("cars", function(player)
    if not hasCharacter(player) then return end
    local list = getOwned(player)
    if not list then tell(player, "Не удалось загрузить гараж.") return end
    if #list == 0 then
        tell(player, "Гараж пуст. Купить машину: /buycar ID модели. Например: /buycar 560")
        return
    end
    tell(player, "Твои автомобили:")
    for index, item in ipairs(list) do
        local model = tonumber(item.model)
        local entry = CATALOG[model]
        tell(player, "#" .. index .. " — " .. (entry and entry.name or ("Модель " .. tostring(model))) .. " (ID модели: " .. tostring(model) .. ")")
    end
    tell(player, "Вызвать: /carspawn номер | Сохранить: /carstore")
end)

addCommandHandler("buycar", function(player, _, modelText)
    if not hasCharacter(player) then return end
    local model = tonumber(modelText)
    local entry = model and CATALOG[model]
    if not entry then
        tell(player, "Модель недоступна. Пример: /buycar 560. Список: /carshop")
        return
    end
    local list = getOwned(player)
    if not list then tell(player, "Не удалось загрузить гараж.") return end
    if #list >= VEHICLE_LIMIT then
        tell(player, "Гараж заполнен. Максимум автомобилей: " .. VEHICLE_LIMIT .. ".")
        return
    end
    local cash = tonumber(getElementData(player, "sl:cash")) or 0
    if cash < entry.price then
        tell(player, "Недостаточно наличных. Цена " .. entry.name .. ": $" .. entry.price .. ".")
        return
    end
    setElementData(player, "sl:cash", cash - entry.price, true)
    local account = getAccount(player)
    setAccountData(account, "sl:cash", cash - entry.price)
    list[#list + 1] = { model = model, purchasedAt = getRealTime().timestamp }
    if not saveOwned(player, list) then
        setElementData(player, "sl:cash", cash, true)
        setAccountData(account, "sl:cash", cash)
        tell(player, "Ошибка сохранения покупки. Деньги возвращены.")
        return
    end
    tell(player, "Покупка оформлена: " .. entry.name .. ". Номер в гараже: #" .. #list .. ".")
    tell(player, "Вызвать машину: /carspawn " .. #list)
end)

addCommandHandler("carshop", function(player)
    tell(player, "Автосалон (ID модели — цена):")
    for model, entry in pairs(CATALOG) do
        tell(player, tostring(model) .. " — " .. entry.name .. ": $" .. entry.price)
    end
    tell(player, "Покупка: /buycar ID модели. Лимит гаража: " .. VEHICLE_LIMIT .. " машин.")
end)

addCommandHandler("carspawn", function(player, _, idText)
    if not hasCharacter(player) then return end
    local list = getOwned(player)
    if not list then tell(player, "Не удалось загрузить гараж.") return end
    local item, index = vehicleIndex(list, idText)
    if not item then tell(player, "Укажи номер автомобиля из /cars.") return end
    local model = tonumber(item.model)
    if not CATALOG[model] then tell(player, "Эта модель больше не поддерживается.") return end
    if isElement(activeVehicles[player]) then
        tell(player, "Сначала сохрани текущий автомобиль: /carstore.")
        return
    end
    local x, y, z = getElementPosition(player)
    local _, _, rz = getElementRotation(player)
    local radians = math.rad(rz)
    local spawnX = x - math.sin(radians) * 4
    local spawnY = y + math.cos(radians) * 4
    local vehicle = createVehicle(model, spawnX, spawnY, z + 0.5, 0, 0, rz)
    if not vehicle then tell(player, "Не удалось создать автомобиль. Попробуй на открытой площадке.") return end
    activeVehicles[player] = vehicle
    setElementData(vehicle, "sl:vehicleOwner", getPlayerSerial(player), false)
    setElementData(vehicle, "sl:garageIndex", index, false)
    setVehicleLocked(vehicle, false)
    warpPedIntoVehicle(player, vehicle)
    tell(player, "Автомобиль вызван. Чтобы убрать его в гараж, используй /carstore.")
end)

addCommandHandler("carstore", function(player)
    if not hasCharacter(player) then return end
    local vehicle = getPedOccupiedVehicle(player)
    if not vehicle or getPedOccupiedVehicleSeat(player) ~= 0 or activeVehicles[player] ~= vehicle then
        tell(player, "Сядь на водительское место своего вызванного автомобиля.")
        return
    end
    removePedFromVehicle(player)
    destroyElement(vehicle)
    activeVehicles[player] = nil
    tell(player, "Автомобиль сохранён в гараже.")
end)

addEventHandler("onPlayerQuit", root, function()
    destroyActive(source)
end)

addEventHandler("onVehicleExplode", root, function()
    for player, vehicle in pairs(activeVehicles) do
        if vehicle == source then
            activeVehicles[player] = nil
            break
        end
    end
end)

addEventHandler("onResourceStop", resourceRoot, function()
    for player in pairs(activeVehicles) do destroyActive(player) end
end)

outputServerLog("[STREETLIFE RL] Vehicle ownership and garage system loaded.")
