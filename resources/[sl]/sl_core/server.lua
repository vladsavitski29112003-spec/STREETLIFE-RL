-- STREETLIFE RL starter server resource for MTA 1.6
local SERVER_LABEL = "STREETLIFE RL"

addEventHandler("onResourceStart", resourceRoot, function()
    outputServerLog("[" .. SERVER_LABEL .. "] Core resource started.")
end)

addEventHandler("onPlayerJoin", root, function()
    local playerName = getPlayerName(source)
    outputChatBox("#CFF477Добро пожаловать на #FFFFFFSTREETLIFE RL#CFF477, " .. playerName .. "!", source, 255, 255, 255, true)
    outputChatBox(" #D8E1EFИспользуй F1 для ознакомления с правилами сервера.", source, 255, 255, 255, true)
end)

addCommandHandler("slhelp", function(player)
    outputChatBox("#CFF477STREETLIFE RL — команды:", player, 255, 255, 255, true)
    outputChatBox("#FFFFFF/slhelp #D8E1EF— список стартовых команд", player, 255, 255, 255, true)
    outputChatBox("#FFFFFF/slid #D8E1EF— показать свой игровой ID", player, 255, 255, 255, true)
end)

addCommandHandler("slid", function(player)
    outputChatBox("#CFF477Твой игровой ID: #FFFFFF" .. tostring(getElementData(player, "playerid") or getPlayerSerial(player)), player, 255, 255, 255, true)
end)
