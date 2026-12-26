-- STREETLIFE RL civilian jobs (MTA 1.6)
local JOBS = {
    courier={name="Курьер",min=280,max=430,cooldown=5*60*1000},
    builder={name="Строитель",min=350,max=520,cooldown=7*60*1000},
    farmer={name="Фермер",min=300,max=470,cooldown=6*60*1000},
    taxi={name="Таксист",min=320,max=500,cooldown=5*60*1000}
}
local lastWork={}
local function say(p,s) if isElement(p) then outputChatBox("#E8C878[РАБОТА] #FFFFFF"..s,p,255,255,255,true) end end
local function account(p) local a=getPlayerAccount(p); if a and not isGuestAccount(a) then return a end end
local function loadJob(p)
    local a=account(p)
    setElementData(p,"sl:job",a and (getAccountData(a,"sl:job") or "") or "",true)
end
local function cash(p,n)
    local value=math.max(0,math.floor((tonumber(getElementData(p,"sl:cash")) or 0)+n))
    setElementData(p,"sl:cash",value,true)
    local a=account(p); if a then setAccountData(a,"sl:cash",value) end
end
addEventHandler("onResourceStart",resourceRoot,function() for _,p in ipairs(getElementsByType("player")) do loadJob(p) end end)
addEventHandler("onPlayerLogin",root,function(_,a) setElementData(source,"sl:job",getAccountData(a,"sl:job") or "",true) end)
addEventHandler("onPlayerLogout",root,function() setElementData(source,"sl:job","",true) end)
addEventHandler("onPlayerQuit",root,function() lastWork[source]=nil end)
addCommandHandler("jobs",function(p)
    say(p,"Доступные профессии:")
    for key,j in pairs(JOBS) do say(p,""..key.." — "..j.name.." | /job "..key) end
end)
addCommandHandler("job",function(p,_,key)
    local a=account(p)
    if not a then say(p,"Сначала войди в аккаунт.") return end
    if not getElementData(p,"sl:characterName") then say(p,"Сначала создай персонажа.") return end
    if not key then say(p,"Текущая работа: "..(getElementData(p,"sl:job") or "нет")..". Список: /jobs") return end
    local j=JOBS[string.lower(key)]
    if not j then say(p,"Такой работы нет. Используй /jobs.") return end
    setElementData(p,"sl:job",string.lower(key),true)
    setAccountData(a,"sl:job",string.lower(key))
    say(p,"Ты устроился: "..j.name..". Выполняй смены командой /jobwork.")
end)
addCommandHandler("jobwork",function(p)
    local key=getElementData(p,"sl:job")
    local j=JOBS[key]
    if not j then say(p,"Сначала выбери работу: /jobs, затем /job название.") return end
    if not getElementData(p,"sl:characterName") then say(p,"Сначала создай персонажа.") return end
    local now=getTickCount(); local ready=lastWork[p] or 0
    if now<ready then say(p,"Следующая смена через "..math.ceil((ready-now)/60000).." мин.") return end
    local reward=math.random(j.min,j.max)
    cash(p,reward); lastWork[p]=now+j.cooldown
    say(p,"Смена («"..j.name.."») завершена. Получено $"..reward..".")
end)
