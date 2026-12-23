-- Offline Lua 5.1 tests of Bagnon's real Sort button and queued moves.
local original, candidate = assert(arg[1]), assert(arg[2])
local assertions = 0
local function check(condition, msg)
    assert(condition, msg)
    assertions = assertions + 1
end
local items = {
    [1] = {"Green Sword", 2, "Weapon", "Sword", 100},
    [2] = {"Broken Shield", 0, "Armor", "Shield", 10},
    [3] = {"Grey Claw", 0, "Miscellaneous", "Junk", 2},
    [4] = {"Quest Relic", 0, "Quest", "Quest", 0},
    [5] = {"Healing Potion", 1, "Consumable", "Potion", 25},
    [6] = {"Green Boots", 2, "Armor", "Cloth", 50},
    [7] = {"Broken Sword", 0, "Weapon", "Sword", 9},
    [8] = {"Grey Token", 0, "Miscellaneous", "Junk", nil},
    [9] = {"Ore", 1, "Trade Goods", "Metal", 6},
    [10] = {"Grey Claw", 0, "Miscellaneous", "Junk", 2},
}
local function stack(id, count, locked, unknown)
    return {id=id,count=count or 1,locked=locked,unknown=unknown}
end
local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for k,v in pairs(value) do result[k] = copy(v) end
    return result
end
local function makeHarness(path, layouts, families, uncached)
    local bags, bagFamilies = copy(layouts), families or {}
    local env = setmetatable({}, {__index=_G})
    local class = {}
    local Bagnon = {Classy={New=function() return class end}}
    local frame = {shown=false}
    local cursor, sourceBag, sourceSlot
    local messages, swaps, merges = 0,0,0
    local function get(bag,slot) return (bags[bag] or {})[slot] end
    local function link(item)
        if item and not item.unknown then return "|Hitem:"..item.id..":0|h[x]|h" end
    end
    env.LibStub = function()
        return {GetAddon=function() return Bagnon end, GetLocale=function() return {} end}
    end
    env.CreateFrame = function()
        return frame
    end
    function frame:SetScript(k, fn) self[k]=fn end
    function frame:Hide() self.shown=false end
    function frame:Show() self.shown=true end
    function frame:IsShown() return self.shown end
    env.NUM_BAG_FRAMES=4
    env.NUM_BANKBAGSLOTS=7
    env.GetContainerNumSlots = function(bag) return #(bags[bag] or {}) end
    env.GetContainerNumFreeSlots = function(bag) return 0, bagFamilies[bag] or 0 end
    env.GetContainerItemInfo = function(bag,slot)
        local v = get(bag,slot)
        if v then return "texture",v.count,v.locked,nil,nil,nil,link(v) end
    end
    env.GetItemInfo = function(id)
        if uncached and uncached[id] then return nil end
        local v=assert(items[id],"unknown fixture item")
        return v[1],"item:"..id,v[2],1,1,v[3],v[4],20,"","texture",v[5]
    end
    env.GetCursorInfo = function()
        if cursor then return "item",cursor.id end
    end
    env.CursorHasItem = function() return cursor ~= nil end
    env.ClearCursor = function()
        assert(not cursor,"attempt to clear held cursor")
    end
    env.UIErrorsFrame = {AddMessage=function() messages=messages+1 end}
    local function pickup(bag,slot)
        local target=get(bag,slot)
        if not cursor then
            cursor=target or nil
            if cursor then
                sourceBag,sourceSlot=bag,slot
                bags[bag][slot]=false
            end
            return
        end
        if target and target.id==cursor.id and target.count<20 then
            merges=merges+1
            local amount=math.min(cursor.count,20-target.count)
            target.count=target.count+amount
            cursor.count=cursor.count-amount
            if cursor.count>0 then bags[sourceBag][sourceSlot]=cursor end
        else
            assert((bagFamilies[bag] or 0)==(bagFamilies[sourceBag] or 0),"specialty bag crossing")
            bags[bag][slot]=cursor
            bags[sourceBag][sourceSlot]=target or false
            swaps=swaps+1
        end
        cursor=nil
    end
    env.PickupContainerItem=pickup
    env.GetCurrentGuildBankTab=function() return 1 end
    env.GetGuildBankTabInfo=function() return "tab",nil,true,true,nil,-1 end
    env.GetGuildBankItemInfo=function(tab,slot)
        local v=get(20+tab,slot)
        if v then return "texture",v.count,v.locked end
    end
    env.GetGuildBankItemLink=function(tab,slot) return link(get(20+tab,slot)) end
    env.PickupGuildBankItem=function(tab,slot) pickup(20+tab,slot) end
    env.arg1=0.05
    local chunk=assert(loadfile(path));setfenv(chunk,env);chunk()
    local function click(id) class.OnClick({frameID=id}) end
    local function finish()
        local ticks=0
        while frame.shown and ticks<200 do frame.OnUpdate();ticks=ticks+1 end
        assert(not frame.shown,"sort did not complete")
        assert(not cursor,"sort left item on cursor")
    end
    return {bags=bags,click=click,finish=finish,frame=frame,
        setCursor=function(v) cursor=v end,
        counts=function() return swaps,merges,messages end}
end
local function sequence(bags,bagIDs)
    local values={}
    for _,bag in ipairs(bagIDs) do
        for _,v in ipairs(bags[bag] or {}) do values[#values+1]=v and (v.id..":"..v.count) or "empty" end
    end
    return table.concat(values,",")
end
local function totals(bags, bagIDs)
    local tally={}
    for _,bag in ipairs(bagIDs) do
        for _,v in ipairs(bags[bag] or {}) do if v then tally[v.id]=(tally[v.id] or 0)+v.count end end
    end
    local result={}
    for id,n in pairs(tally) do result[#result+1]=id..":"..n end
    table.sort(result)
    return table.concat(result,",")
end
local function checkTrashFirst(bags,bagIDs)
    local other,empty=false,false
    for _,bag in ipairs(bagIDs) do
        for _,v in ipairs(bags[bag] or {}) do
            if not v then empty=true
            else
                check(not empty,"occupied after empty")
                local meta=items[v.id]
                if meta[2]==0 and meta[5] and meta[5]>0 then check(not other,"vendor trash after non-trash")
                else other=true end
            end
        end
    end
end
local mixed={[0]={stack(1),stack(4),false,stack(3,2)},[1]={stack(6),stack(2),stack(5),stack(7),stack(8)}}
local h=makeHarness(candidate,mixed)
local before=totals(h.bags,{0,1});h.click("inventory");h.finish()
check(sequence(h.bags,{0,1})=="7:1,2:1,3:2,1:1,6:1,5:1,8:1,4:1,empty","vendor trash order and original category order")
check(totals(h.bags,{0,1})==before,"all items and counts preserved")
checkTrashFirst(h.bags,{0,1})
local initial=sequence(h.bags,{0,1});local swaps=h.counts();h.click("inventory");h.finish();check(sequence(h.bags,{0,1})==initial,"sort idempotence");check(h.counts()==swaps,"already sorted no moves")
-- Specialty bags keep their separate family groups.
h=makeHarness(candidate,{[0]={stack(1),stack(3)},[1]={stack(2),false},[2]={stack(9),false,stack(9,4)}},{[2]=32})
h.click("inventory");h.finish();checkTrashFirst(h.bags,{0,1});check(totals(h.bags,{2})=="9:5","specialty bag contents preserved")
-- Exercise full bags and equal item IDs with different stack counts, including another ID sharing the name.
math.randomseed(20261218)
for trial=1,120 do
    local values={stack(1),stack(3,11),stack(3,2),stack(10,5),stack(2),stack(7),stack(4),stack(8),stack(6),stack(5)}
    for i=#values,2,-1 do local j=math.random(i);values[i],values[j]=values[j],values[i] end
    h=makeHarness(candidate,{[0]={unpack(values,1,5)},[1]={unpack(values,6,10)}})
    before=totals(h.bags,{0,1});h.click("inventory");h.finish();checkTrashFirst(h.bags,{0,1})
    local _,merged=h.counts();check(merged==0,"sort must avoid merging equal IDs")
    check(totals(h.bags,{0,1})==before,"full-bag item totals preserved")
    initial=sequence(h.bags,{0,1});h.click("inventory");h.finish();check(sequence(h.bags,{0,1})==initial,"repeat sort stable")
end
-- Inventory refuses to create a move queue with unready item metadata, locks or an occupied cursor.
for _,case in ipairs({{stack(1),stack(2,1,true)}, {stack(1),stack(2,1,false,true)}, {stack(1),stack(2)}}) do
    h=makeHarness(candidate,{[0]=case},nil,{[2]=true});h.click("inventory");local n,m,msg=h.counts()
    check(not h.frame.shown and n==0 and m==0 and msg==1,"unready inventory defers sort")
end
h=makeHarness(candidate,mixed);h.setCursor(stack(1));h.click("inventory");check(not h.frame.shown and h.counts()==0,"held cursor unchanged")
h=makeHarness(candidate,mixed);h.click("inventory");h.click("inventory");h.finish();checkTrashFirst(h.bags,{0,1})
-- Bank and guild-bank sorting follow precisely the original result for the same fixtures.
local bank={[-1]={stack(1),stack(3),false,stack(2)},[5]={stack(4),stack(7)}}
local tab={};for i=1,98 do tab[i]=false end
for i,v in ipairs({stack(2),stack(1),stack(3),stack(4),stack(7)}) do tab[i]=v end
for _,case in ipairs({{id="bank",bags=bank,ids={-1,5}}, {id="guildbank",bags={[21]=tab},ids={21}}}) do
    local old=makeHarness(original,case.bags);old.click(case.id);old.finish()
    local new=makeHarness(candidate,case.bags);new.click(case.id);new.finish()
    check(sequence(old.bags,case.ids)==sequence(new.bags,case.ids),case.id.." original sorting preserved")
end
print("Bagnon vendor-first inventory checks passed: "..assertions)
