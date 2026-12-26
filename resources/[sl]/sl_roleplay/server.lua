-- STREETLIFE RL starter roleplay systems for MTA 1.6
-- Install only on a server you administer. This is a foundation, not a finished RP mode.
local START_MONEY = 2500
local START_BANK = 5000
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

local function setCash(player, amount)
    amount = math.max(0, math.floor(tonumber(amount) or 0))
    setElementData(player, "sl:cash", amount, true)
    local account = getPlayerAccount(player)
    if account and not isGuestAccount(account) then setAccountData(account, "sl:cash", amount) end
end

local function setBank(player, amount)
    amount = math.max(0, math.floor(tonumber(amount) or 0))
    setElementData(player, "sl:bank", amount, true)
    local account = getPlayerAccount(player)
    if account and not isGuestAccount(account) then setAccountData(account, "sl:bank", amount) end
end

local function loadPlayer(player)
    nextPlayerId = nextPlayerId + 1
    setElementData(player, "sl:id", nextPlayerId, true)
    local account = getPlayerAccount(player)
    if account and not isGuestAccount(account) then
        setCash(player, getAccountData(account, "sl:cash") or START_MONEY)
        setBank(player, getAccountData(account, "sl:bank") or START_BANK)
    else
        setCash(player, START_MONEY)
        setBank(player, START_BANK)
    end
end

addEventHandler("onResourceStart", resourceRoot, function()
    for _, player in ipairs(getElementsByType("player")) do loadPlayer(player) end
    outputServerLog("[STREETLIFE RL] Roleplay starter systems loaded.")
end)

addEventHandler("onPlayerJoin", root, function()
    loadPlayer(source)
    msg(source, "Добро пожаловать! Используй /slhelp для списка команд.")
end)

addEventHandler("onPlayerLogin", root, function(_, currentAccount)
    setCash(source, getAccountData(currentAccount, "sl:cash") or START_MONEY)
    setBank(source, getAccountData(currentAccount, "sl:bank") or START_BANK)
    msg(source, "Вход выполнен. Прогресс загружен.")
end)

addEventHandler("onPlayerQuit", root, function() workCooldown[source] = nil end)

addCommandHandler("slhelp", function(player)
    msg(player, "Команды: /register пароль, /login пароль, /balance, /work, /deposit сумма, /withdraw сумма, /pay ID сумма")
end)

local function accountNameFor(player) return "sl_" .. getPlayerSerial(player) end

addCommandHandler("register", function(player, _, password)
    if not password or #password < 8 or #password > 64 then msg(player, "Используй /register пароль (от 8 до 64 символов).") return end
    if not isGuestAccount(getPlayerAccount(player)) then msg(player, "Ты уже вошёл в аккаунт.") return end
    local username = accountNameFor(player)
    if getAccount(username) then msg(player, "Аккаунт уже существует. Используй /login пароль.") return end
    local account = addAccount(username, password)
    if not account or not logIn(player, account, password) then msg(player, "Не удалось создать аккаунт. Обратись к администрации.") return end
    setCash(player, START_MONEY)
    setBank(player, START_BANK)
    msg(player, "Аккаунт создан. Не сообщай пароль другим игрокам.")
end)

addCommandHandler("login", function(player, _, password)
    if not password then msg(player, "Используй /login пароль.") return end
    if not isGuestAccount(getPlayerAccount(player)) then msg(player, "Ты уже вошёл.") return end
    local account = getAccount(accountNameFor(player))
    if not account or not logIn(player, account, password) then msg(player, "Неверный пароль или аккаунт не найден.") end
end)

local function requireAccount(player)
    if isGuestAccount(getPlayerAccount(player)) then msg(player, "Сначала создай аккаунт: /register пароль") return false end
    return true
end

addCommandHandler("balance", function(player)
    msg(player, "Наличные: $" .. getCash(player) .. " | Банк: $" .. getBank(player))
end)

addCommandHandler("work", function(player)
    if not requireAccount(player) then return end
    local now = getTickCount()
    local readyAt = workCooldown[player] or 0
    if now < readyAt then msg(player, "Следующая смена через " .. math.ceil((readyAt - now) / 60000) .. " мин.") return end
    local reward = math.random(WORK_REWARD_MIN, WORK_REWARD_MAX)
    setCash(player, getCash(player) + reward)
    workCooldown[player] = now + WORK_COOLDOWN_MS
    msg(player, "Смена завершена. Ты заработал $" .. reward .. ".")
end)

addCommandHandler("deposit", function(player, _, amountText)
    if not requireAccount(player) then return end
    local amount = tonumber(amountText)
    if not amount or amount < 1 or amount % 1 ~= 0 or amount > getCash(player) then msg(player, "Укажи целую сумму в пределах наличных: /deposit сумма") return end
    setCash(player, getCash(player) - amount)
    setBank(player, getBank(player) + amount)
    msg(player, "Внесено в банк: $" .. amount)
end)

addCommandHandler("withdraw", function(player, _, amountText)
    if not requireAccount(player) then return end
    local amount = tonumber(amountText)
    if not amount or amount < 1 or amount % 1 ~= 0 or amount > getBank(player) then msg(player, "Укажи целую сумму в пределах баланса: /withdraw сумма") return end
    setBank(player, getBank(player) - amount)
    setCash(player, getCash(player) + amount)
    msg(player, "Снято из банка: $" .. amount)
end)

addCommandHandler("pay", function(player, _, idText, amountText)
    if not requireAccount(player) then return end
    local targetId, amount = tonumber(idText), tonumber(amountText)
    if not targetId or not amount or amount < 1 or amount % 1 ~= 0 or amount > getCash(player) then msg(player, "Используй /pay ID сумма. Сумма должна быть целой и доступной.") return end
    local target
    for _, candidate in ipairs(getElementsByType("player")) do
        if getElementData(candidate, "sl:id") == targetId then target = candidate break end
    end
    if not target or target == player then msg(player, "Игрок не найден.") return end
    setCash(player, getCash(player) - amount)
    setCash(target, getCash(target) + amount)
    msg(player, "Ты передал $" .. amount .. " игроку " .. getPlayerName(target) .. ".")
    msg(target, "Ты получил $" .. amount .. " от " .. getPlayerName(player) .. ".")
end)
