-- STREETLIFE RL RolePlay systems for MTA 1.6
-- Starter gamemode foundation. Install only on a server you administer.
local START_MONEY, START_BANK = 2500, 5000
local WORK_REWARD_MIN, WORK_REWARD_MAX = 350, 650
local WORK_COOLDOWN_MS = 10 * 60 * 1000
local nextPlayerId = 0
local workCooldown = {}

local function msg(player, text)
    if isElement(player) then
        outputChatBox("#CFF477[STREETLIFE] #FFFFFF" .. tostring(text), player, 255, 255, 255, true)
    end
end

local function getCash(player) return tonumber(getElementData(player, "sl:cash")) or START_MONEY end
local function getBank(player) return tonumber(getElementData(player, "sl:bank")) or START_BANK end
local function getAccountFor(player)
    local account = getPlayerAccount(player)
    if account and not isGuestAccount(account) then return account end
    return nil
end
local function getCharacterName(player)
    return getElementData(player, "sl:characterName")
end
local function requireAccount(player)
    if not getAccountFor(player) then
        msg(player, "Сначала создай аккаунт: /register пароль")
        return false
    end
    return true
end
local function requireCharacter(player)
    if not requireAccount(player) then return false end
    if not getCharacterName(player) then
        msg(player, "Сначала создай персонажа: /character Имя_Фамилия возраст")
        return false
    end
    return true
end
local function setCash(player, amount)
    amount = math.max(0, math.floor(tonumber(amount) or 0))
    setElementData(player, "sl:cash", amount, true)
    local account = getAccountFor(player)
    if account then setAccountData(account, "sl:cash", amount) end
end
local function setBank(player, amount)
    amount = math.max(0, math.floor(tonumber(amount) or 0))
    setElementData(player, "sl:bank", amount, true)
    local account = getAccountFor(player)
    if account then setAccountData(account, "sl:bank", amount) end
end
local function loadPlayer(player)
    nextPlayerId = nextPlayerId + 1
    setElementData(player, "sl:id", nextPlayerId, true)
    local account = getAccountFor(player)
    if account then
        setCash(player, getAccountData(account, "sl:cash") or START_MONEY)
        setBank(player, getAccountData(account, "sl:bank") or START_BANK)
        local charName = getAccountData(account, "sl:characterName")
        local charAge = getAccountData(account, "sl:characterAge")
        if charName and charAge then
            setElementData(player, "sl:characterName", charName, true)
            setElementData(player, "sl:characterAge", tonumber(charAge), true)
        end
    else
        setCash(player, START_MONEY)
        setBank(player, START_BANK)
        removeElementData(player, "sl:characterName")
        removeElementData(player, "sl:characterAge")
    end
end

addEventHandler("onResourceStart", resourceRoot, function()
    for _, player in ipairs(getElementsByType("player")) do loadPlayer(player) end
    outputServerLog("[STREETLIFE RL] RolePlay, character and economy systems loaded.")
end)
addEventHandler("onPlayerJoin", root, function()
    loadPlayer(source)
    msg(source, "Добро пожаловать! Используй /slhelp для списка команд.")
end)
addEventHandler("onPlayerLogin", root, function(_, currentAccount)
    setCash(source, getAccountData(currentAccount, "sl:cash") or START_MONEY)
    setBank(source, getAccountData(currentAccount, "sl:bank") or START_BANK)
    local charName = getAccountData(currentAccount, "sl:characterName")
    local charAge = getAccountData(currentAccount, "sl:characterAge")
    if charName and charAge then
        setElementData(source, "sl:characterName", charName, true)
        setElementData(source, "sl:characterAge", tonumber(charAge), true)
    end
    msg(source, "Вход выполнен. Прогресс загружен.")
end)
addEventHandler("onPlayerLogout", root, function()
    removeElementData(source, "sl:characterName")
    removeElementData(source, "sl:characterAge")
end)
addEventHandler("onPlayerQuit", root, function() workCooldown[source] = nil end)

local function accountNameFor(player) return "sl_" .. getPlayerSerial(player) end
addCommandHandler("register", function(player, _, password)
    if not password or #password < 8 or #password > 64 then
        msg(player, "Используй /register пароль (от 8 до 64 символов).")
        return
    end
    if not isGuestAccount(getPlayerAccount(player)) then msg(player, "Ты уже вошёл в аккаунт.") return end
    local username = accountNameFor(player)
    if getAccount(username) then msg(player, "Аккаунт уже существует. Используй /login пароль.") return end
    local account = addAccount(username, password)
    if not account or not logIn(player, account, password) then
        msg(player, "Не удалось создать аккаунт. Обратись к администрации.")
        return
    end
    setCash(player, START_MONEY)
    setBank(player, START_BANK)
    msg(player, "Аккаунт создан. Теперь создай персонажа командой /character Имя_Фамилия возраст.")
end)
addCommandHandler("login", function(player, _, password)
    if not password then msg(player, "Используй /login пароль.") return end
    if not isGuestAccount(getPlayerAccount(player)) then msg(player, "Ты уже вошёл.") return end
    local account = getAccount(accountNameFor(player))
    if not account or not logIn(player, account, password) then
        msg(player, "Неверный пароль или аккаунт не найден.")
    end
end)

addCommandHandler("character", function(player, _, rpName, ageText)
    if not requireAccount(player) then return end
    if getCharacterName(player) then msg(player, "Персонаж уже создан. Посмотри данные командой /mychar.") return end
    local age = tonumber(ageText)
    if not rpName or not rpName:match("^[A-Z][a-z]+_[A-Z][a-z]+$") then
        msg(player, "Формат имени: /character Ivan_Ivanov 25 (латиница, Имя_Фамилия).")
        return
    end
    if not age or age % 1 ~= 0 or age < 18 or age > 80 then
        msg(player, "Возраст должен быть целым числом от 18 до 80.")
        return
    end
    local account = getAccountFor(player)
    setAccountData(account, "sl:characterName", rpName)
    setAccountData(account, "sl:characterAge", age)
    setElementData(player, "sl:characterName", rpName, true)
    setElementData(player, "sl:characterAge", age, true)
    msg(player, "Персонаж " .. rpName .. " создан. Добро пожаловать в город!")
end)

addCommandHandler("mychar", function(player)
    if not requireCharacter(player) then return end
    msg(player, "Персонаж: " .. getCharacterName(player) .. " | Возраст: " .. tostring(getElementData(player, "sl:characterAge")))
end)

addCommandHandler("slhelp", function(player)
    msg(player, "Аккаунт: /register пароль, /login пароль. Персонаж: /character Имя_Фамилия возраст, /mychar.")
    msg(player, "RP-чат: /me действие, /do описание, /b текст. Экономика: /balance, /work, /deposit сумма, /withdraw сумма, /pay ID сумма.")
end)

addCommandHandler("balance", function(player)
    if not requireCharacter(player) then return end
    msg(player, "Наличные: $" .. getCash(player) .. " | Банк: $" .. getBank(player))
end)

addCommandHandler("work", function(player)
    if not requireCharacter(player) then return end
    local now = getTickCount()
    local readyAt = workCooldown[player] or 0
    if now < readyAt then msg(player, "Следующая смена через " .. math.ceil((readyAt - now) / 60000) .. " мин.") return end
    local reward = math.random(WORK_REWARD_MIN, WORK_REWARD_MAX)
    setCash(player, getCash(player) + reward)
    workCooldown[player] = now + WORK_COOLDOWN_MS
    msg(player, "Смена завершена. Ты заработал $" .. reward .. ".")
end)

addCommandHandler("deposit", function(player, _, amountText)
    if not requireCharacter(player) then return end
    local amount = tonumber(amountText)
    if not amount or amount < 1 or amount % 1 ~= 0 or amount > getCash(player) then
        msg(player, "Укажи целую сумму в пределах наличных: /deposit сумма.")
        return
    end
    setCash(player, getCash(player) - amount)
    setBank(player, getBank(player) + amount)
    msg(player, "Внесено в банк: $" .. amount)
end)

addCommandHandler("withdraw", function(player, _, amountText)
    if not requireCharacter(player) then return end
    local amount = tonumber(amountText)
    if not amount or amount < 1 or amount % 1 ~= 0 or amount > getBank(player) then
        msg(player, "Укажи целую сумму в пределах баланса: /withdraw сумма.")
        return
    end
    setBank(player, getBank(player) - amount)
    setCash(player, getCash(player) + amount)
    msg(player, "Снято из банка: $" .. amount)
end)

addCommandHandler("pay", function(player, _, idText, amountText)
    if not requireCharacter(player) then return end
    local targetId, amount = tonumber(idText), tonumber(amountText)
    if not targetId or not amount or amount < 1 or amount % 1 ~= 0 or amount > getCash(player) then
        msg(player, "Используй /pay ID сумма. Сумма должна быть целой и доступной.")
        return
    end
    local target
    for _, candidate in ipairs(getElementsByType("player")) do
        if getElementData(candidate, "sl:id") == targetId then target = candidate break end
    end
    if not target or target == player or not getCharacterName(target) then msg(player, "Игрок не найден.") return end
    setCash(player, getCash(player) - amount)
    setCash(target, getCash(target) + amount)
    msg(player, "Ты передал $" .. amount .. " игроку " .. (getCharacterName(target) or getPlayerName(target)) .. ".")
    msg(target, "Ты получил $" .. amount .. " от " .. (getCharacterName(player) or getPlayerName(player)) .. ".")
end)

local function nearbyChat(player, text, colorR, colorG, colorB)
    local x, y, z = getElementPosition(player)
    for _, target in ipairs(getElementsByType("player")) do
        local tx, ty, tz = getElementPosition(target)
        if getDistanceBetweenPoints3D(x, y, z, tx, ty, tz) <= 20 then
            outputChatBox(text, target, colorR, colorG, colorB, true)
        end
    end
end

addCommandHandler("me", function(player, _, ...)
    if not requireCharacter(player) then return end
    local action = table.concat({...}, " ")
    if action == "" then msg(player, "Используй /me действие.") return end
    nearbyChat(player, "* " .. getCharacterName(player) .. " " .. action, 205, 190, 255)
end)

addCommandHandler("do", function(player, _, ...)
    if not requireCharacter(player) then return end
    local description = table.concat({...}, " ")
    if description == "" then msg(player, "Используй /do описание.") return end
    nearbyChat(player, "* " .. description .. " (" .. getCharacterName(player) .. ")", 190, 220, 255)
end)

addCommandHandler("b", function(player, _, ...)
    if not requireCharacter(player) then return end
    local message = table.concat({...}, " ")
    if message == "" then msg(player, "Используй /b текст.") return end
    nearbyChat(player, "(( " .. getCharacterName(player) .. ": " .. message .. " ))", 190, 190, 190)
end)
