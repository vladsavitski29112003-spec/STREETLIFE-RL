-- STREETLIFE RL faction foundation (MTA 1.6)
local FACTIONS = {
    [1] = { name = "Полиция", tag = "LSPD", minRank = 0 },
    [2] = { name = "Медики", tag = "EMS", minRank = 0 },
    [3] = { name = "Механики", tag = "MECH", minRank = 0 },
    [4] = { name = "Правительство", tag = "GOV", minRank = 0 },
    [5] = { name = "Grove Street", tag = "GROVE", minRank = 0 },
    [6] = { name = "Ballas", tag = "BALLAS", minRank = 0 }
}
local function notify(p, s)
    if isElement(p) then outputChatBox("#8EDB72[ФРАКЦИИ] #FFFFFF" .. tostring(s), p, 255,255,255,true) end
end
local function character(p) return getElementData(p,"sl:characterName") end
local function factionData(p)
    return tonumber(getElementData(p,"sl:faction")) or 0, tonumber(getElementData(p,"sl:factionRank")) or 0
end
local function persist(p, factionId, rank)
    local acc=getPlayerAccount(p)
    if not acc or isGuestAccount(acc) then return false end
    setElementData(p,"sl:faction",factionId,true)
    setElementData(p,"sl:factionRank",rank,true)
    setAccountData(acc,"sl:faction",factionId)
    setAccountData(acc,"sl:factionRank",rank)
    return true
end
local function load(p)
    local acc=getPlayerAccount(p)
    if acc and not isGuestAccount(acc) then
        setElementData(p,"sl:faction",tonumber(getAccountData(acc,"sl:faction")) or 0,true)
        setElementData(p,"sl:factionRank",tonumber(getAccountData(acc,"sl:factionRank")) or 0,true)
    else
        setElementData(p,"sl:faction",0,true)
        setElementData(p,"sl:factionRank",0,true)
    end
end
addEventHandler("onResourceStart",resourceRoot,function()
    for _,p in ipairs(getElementsByType("player")) do load(p) end
end)
addEventHandler("onPlayerLogin",root,function(_,acc)
    setElementData(source,"sl:faction",tonumber(getAccountData(acc,"sl:faction")) or 0,true)
    setElementData(source,"sl:factionRank",tonumber(getAccountData(acc,"sl:factionRank")) or 0,true)
end)
addEventHandler("onPlayerLogout",root,function()
    setElementData(source,"sl:faction",0,true)
    setElementData(source,"sl:factionRank",0,true)
end)
addCommandHandler("factions",function(p)
    notify(p,"Список организаций:")
    for id,f in pairs(FACTIONS) do notify(p,id.." — "..f.name.." ["..f.tag.."]") end
    notify(p,"Узнать свою организацию: /myfaction. Назначение — только администрацией.")
end)
addCommandHandler("myfaction",function(p)
    local id,rank=factionData(p); local f=FACTIONS[id]
    if not f then notify(p,"Ты не состоишь в организации.") return end
    notify(p,f.name.." | Ранг: "..rank.." | Тег: "..f.tag)
end)
addCommandHandler("f",function(p,_,...)
    if not character(p) then notify(p,"Сначала создай персонажа.") return end
    local id=factionData(p); local f=FACTIONS[id]
    if not f then notify(p,"Ты не состоишь в организации.") return end
    local text=table.concat({...}," ")
    if text=="" then notify(p,"Используй /f сообщение.") return end
    local line="#E8C878["..f.tag.."] #FFFFFF"..character(p)..": "..text
    for _,target in ipairs(getElementsByType("player")) do
        local targetFaction=tonumber(getElementData(target,"sl:faction")) or 0
        if targetFaction==id then outputChatBox(line,target,255,255,255,true) end
    end
end)
addCommandHandler("setfaction",function(p,_,targetId,factionText,rankText)
    local acc=getPlayerAccount(p)
    local adminGroup=aclGetGroup("Admin")
    if not acc or isGuestAccount(acc) or not adminGroup or not isObjectInACLGroup("user."..getAccountName(acc),adminGroup) then
        notify(p,"Недостаточно прав.") return
    end
    local targetIdNum=tonumber(targetId); local factionId=tonumber(factionText); local rank=tonumber(rankText) or 0
    local target
    for _,candidate in ipairs(getElementsByType("player")) do
        if tonumber(getElementData(candidate,"sl:id"))==targetIdNum then target=candidate break end
    end
    if not target or not character(target) then notify(p,"Игрок не найден или у него нет персонажа.") return end
    if factionId==0 then
        persist(target,0,0)
        notify(p,"Игрок исключён из организации.")
        notify(target,"Ты больше не состоишь в организации.")
        return
    end
    if not FACTIONS[factionId] or not rank or rank%1~=0 or rank<0 or rank>10 then
        notify(p,"Формат: /setfaction ID игрока ID организации ранг (0 для увольнения).") return
    end
    persist(target,factionId,rank)
    notify(p,"Организация и ранг назначены игроку "..getPlayerName(target)..".")
    notify(target,"Тебе назначена организация: "..FACTIONS[factionId].name..", ранг "..rank..".")
end)
