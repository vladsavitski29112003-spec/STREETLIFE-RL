-- STREETLIFE RL administration commands (MTA 1.6)
local function admin(p)
    local a=getPlayerAccount(p)
    local group=aclGetGroup("Admin")
    return a and not isGuestAccount(a) and group and isObjectInACLGroup("user."..getAccountName(a),group)
end
local function tell(p,s) if isElement(p) then outputChatBox("#FF7777[ADMIN] #FFFFFF"..s,p,255,255,255,true) end end
local function findPlayer(id)
    id=tonumber(id)
    if not id then return nil end
    for _,p in ipairs(getElementsByType("player")) do if tonumber(getElementData(p,"sl:id"))==id then return p end end
end
local function setMoney(p,amount)
    amount=math.floor(tonumber(amount) or -1)
    if amount<0 then return false end
    setElementData(p,"sl:cash",amount,true)
    local a=getPlayerAccount(p)
    if a and not isGuestAccount(a) then setAccountData(a,"sl:cash",amount) end
    return true
end
addCommandHandler("slannounce",function(p,_,...)
    if not admin(p) then tell(p,"Недостаточно прав.") return end
    local message=table.concat({...}," ")
    if message=="" then tell(p,"Используй /slannounce текст.") return end
    outputChatBox("#F5C96A[ОБЪЯВЛЕНИЕ STREETLIFE RL] #FFFFFF"..message,root,255,255,255,true)
end)
addCommandHandler("slkick",function(p,_,id,...)
    if not admin(p) then tell(p,"Недостаточно прав.") return end
    local target=findPlayer(id); if not target then tell(p,"Игрок не найден.") return end
    local reason=table.concat({...}," "); if reason=="" then reason="Нарушение правил" end
    kickPlayer(target,p,reason)
    tell(p,"Игрок исключён с сервера.")
end)
addCommandHandler("slwarn",function(p,_,id,...)
    if not admin(p) then tell(p,"Недостаточно прав.") return end
    local target=findPlayer(id); if not target then tell(p,"Игрок не найден.") return end
    local reason=table.concat({...}," "); if reason=="" then reason="Причина не указана" end
    outputChatBox("#FF7777[ПРЕДУПРЕЖДЕНИЕ] #FFFFFF"..reason,target,255,255,255,true)
    tell(p,"Предупреждение выдано игроку "..getPlayerName(target)..".")
end)
addCommandHandler("slsetcash",function(p,_,id,amount)
    if not admin(p) then tell(p,"Недостаточно прав.") return end
    local target=findPlayer(id)
    if not target or not setMoney(target,amount) then tell(p,"Формат: /slsetcash ID сумма.") return end
    tell(p,"Наличные игрока обновлены.")
    tell(target,"Администратор изменил твой баланс наличных.")
end)
addCommandHandler("sladminhelp",function(p)
    if not admin(p) then tell(p,"Недостаточно прав.") return end
    tell(p,"Команды: /slannounce текст | /slkick ID причина | /slwarn ID причина | /slsetcash ID сумма | /setfaction ID игрока ID организации ранг.")
end)
