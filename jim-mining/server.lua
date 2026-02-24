local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP","jim-mining")

vRPJimServer = {}
Tunnel.bindInterface("jim-mining",vRPJimServer)
Proxy.addInterface("jim-mining",vRPJimServer)
local craftingReward = {}
local panningReward = {}
local washingReward = {}
local crackingReward = {}
local miningReward = {}
vRPJimClient = Tunnel.getInterface("jim-mining","jim-mining")

--completly added
RegisterServerEvent("JimMining:tryStartJob",function ()
	local src = source
    local user_id = vRP.getUserId{src}
	if user_id then
		local makeJ = false
		if Config.job then
			if vRP.hasGroup{user_id,Config.Job} then
				makeJ = true
			end
		else 
			makeJ = true
		end
		if makeJ then
			TriggerClientEvent("JimMining:startJob", src)
		end
	end
end)
RegisterServerEvent("jim-mining:server-MiningStart",function (bl)
	local src = source
    local user_id = vRP.getUserId{src}
	if user_id and bl then
		miningReward[user_id] = true
	end
end)


RegisterServerEvent("jim-mining:server-PanStart",function (bl)
	local src = source
    local user_id = vRP.getUserId{src}
	if user_id and bl then
		panningReward[user_id] = true
	end
end)

RegisterServerEvent("jim-mining:server-WashingStart",function (bl)
	local src = source
    local user_id = vRP.getUserId{src}
	if user_id and bl then
		washingReward[user_id] = true
	end
end)
RegisterServerEvent("jim-mining:server-CrackingStart",function (bl)
	local src = source
    local user_id = vRP.getUserId{src}
	if user_id and bl then
		crackingReward[user_id] = true
	end
end)

RegisterServerEvent("jim-mining:openShop",function (cfgItems)
	local src = source
    local user_id = vRP.getUserId{src}
	if user_id then
		if cfgItems then
			local shopMenu = {}
			for k,v in pairs(cfgItems) do
				local nameI = vRP.getItemName{v.name}
				shopMenu[nameI] = {function (player)
					if vRP.getInventoryMaxWeight{user_id} >= vRP.getInventoryWeight{user_id} + vRP.getItemWeight{user_id}*v.amount then
						if vRP.tryPayment{user_id,v.price} then
							vRP.giveInventoryItem{user_id,v.name,v.amount,true}
						else
							vRPclient.notify(player,{"Nu ai destui bani la tine mane"})
						end
					else
						vRPclient.notify(player,{"Nu ai destul loc in inventar man3"})
					end
					vRP.closeMenu{player}
				end,"Cumpara "..v.amount.." "..nameI.." pentru "..v.price.."\n"..v.info.."\n <img src='nui://vrp_inventoryhud/html/img/"..v.name..".png' height='70' width='70'>"}
			end
			vRP.openMenu{src,shopMenu}
		end
	end
end)

RegisterServerEvent("jim-mining:giveCraftingReward",function (dataR,item,itemAmountToGive)
	local src = source
    local user_id = vRP.getUserId{src}
	if user_id then
		if craftingReward[user_id] then
			for itemToGive,amountToGive in pairs(dataR) do
				vRP.tryGetInventoryItem{user_id,itemToGive,amountToGive,true}
			end
			vRP.giveInventoryItem{user_id,item,itemAmountToGive,true}
		else print("JIm-MINING: Hacker detected (ID "..user_id..") for crafting reward")
		end
	end
end)

RegisterServerEvent("jim-mining:openCraftingMenu",function (cfgItems,isCrafting)
	if isCrafting == nil then isCrafting = false end;
	local src = source
    local user_id = vRP.getUserId{src}
	if user_id then
		if cfgItems then
			local shopMenu = {}
			
			for i = 1,#cfgItems do
				local itemAmountToGive = cfgItems[i]["amount"] or 1
				for item,dataR in pairs(cfgItems[i]) do
					if item ~= "amount" then
						local itemName,recipeList = vRP.getItemName{item},""
						local canCraft = true
						for itemToGive,amountToGive in pairs(dataR) do
								if vRP.getInventoryItemAmount{user_id,itemToGive} < amountToGive then
									canCraft = false
									
								end
								recipeList = recipeList.."<i>- "..vRP.getItemName{itemToGive}.." x"..amountToGive.."</i> <br>"
						end
						local emojiAdjust = "✔️"
						if canCraft  == false then
							emojiAdjust = "❌"
							recipeList = recipeList.." <br> <font color = 'red'> Atentie! Va lipsesc obiecte! </font>"
						end
							shopMenu[itemName..emojiAdjust] = {function (player)
							if canCraft then
								vRP.closeMenu{player}
								craftingReward[user_id] = item
								TriggerClientEvent("jim-mining:startCraftingProgress",player,dataR,item,itemAmountToGive,isCrafting)
							else
								vRPclient.notify(player,{"Asigurati-va ca aveti toate obiectele pentru a crafta "..itemName})
							end
						end,"Crafteaza "..itemName.." x"..itemAmountToGive.." <br><img src='nui://vrp_inventoryhud/html/img/"..item..".png' height='70' width='70'> <br>"..recipeList}
					end
				end
		end
			vRP.openMenu{src,shopMenu}
		end
	end
end)



RegisterServerEvent('jim-mining:MineReward', function(bl)
	local src = source
	local user_id = vRP.getUserId{src}
	if user_id and bl then
		if miningReward[user_id] then
			local randomChance = math.random(1, 3)
			vRP.giveInventoryItem{user_id,'stone',randomChance}
		else print("JIm-MINING: Hacker detected (ID "..user_id..") for mining reward")
		end
	end
end)

--Stone Cracking Checking Triggers
--Command here to check if any stone is in inventory
RegisterServerEvent('jim-mining:CrackReward', function(cost)
	local src = source
	local user_id = vRP.getUserId{src}
	if user_id then
		if crackingReward[user_id] then
			if vRP.tryGetInventoryItem{user_id,'stone',cost} then
				crackingReward[user_id] = nil
				for i = 1, math.random(1,3) do
					local randItem = Config.CrackPool[math.random(1, #Config.CrackPool)]
					local amount = math.random(1, 2)
					if vRP.getInventoryMaxWeight{user_id} >= vRP.getInventoryWeight{user_id,} + vRP.getItemWeight{randItem}*amount then
						vRP.giveInventoryItem{user_id,randItem,amount,true}
					else 
						vRPclient.notify(src,{"No space in inventory"})
					end
				end
			end
		else print("JIm-MINING: Hacker detected (ID "..user_id..") for cracking reward")
		end
	end
end)

--Stone Cracking Checking Triggers
--Command here to check if any stone is in inventory
RegisterServerEvent('jim-mining:WashReward', function(cost)
	local src = source
	local user_id = vRP.getUserId{src}
	if user_id then
		if washingReward[user_id] then
			washingReward[user_id] = nil
			if vRP.tryGetInventoryItem{user_id,'stone',cost,true} then
				for i = 1, math.random(1,2) do
					local randItem = Config.WashPool[math.random(1, #Config.WashPool)]
					local amount = math.random(1, 2)
					if vRP.getInventoryMaxWeight{user_id} >= vRP.getInventoryWeight{user_id,} + vRP.getItemWeight{randItem}*amount then
						vRP.giveInventoryItem{user_id,randItem,amount,true}
					else 
						vRPclient.notify(src,{"No space in inventory"})
					end
				end
			end
		else print("JIm-MINING: Hacker detected (ID "..user_id..") for washing reward")
		end
	end
end)

RegisterServerEvent('jim-mining:PanReward', function()
	local src = source
	local user_id = vRP.getUserId{src}
	if user_id then
		if panningReward[user_id] then
			panningReward[user_id] = false
			for i = 1, math.random(1,3) do
				local randItem = Config.PanPool[math.random(1, #Config.PanPool)]
				local amount = 1
				vRP.giveInventoryItem{user_id,randItem,amount,true}
			end
		else print("JIm-MINING: Hacker detected (ID "..user_id..") for panning reward")
		end
	end
end)

local function openSubSellingCategory(user_id,src,dataC,data)
	if user_id then
		local menuShop = {}
		for item,itemPrice in pairs(dataC) do
			local itemName = vRP.getItemName{item}
			local hasItem = vRP.getInventoryItemAmount{user_id,item} >= 1
			local emoji = ""
			if hasItem then
				emoji = "💰"
			end
			menuShop[item..emoji] = {function (player)
				if vRP.tryGetInventoryItem{user_id,item,1,true} then
					TriggerClientEvent("jim-mining:SellOreAnim", src, data)
					vRP.giveMoney{user_id,itemPrice}
					vRPclient.notify{"Ai vandut cu succes 1x "..itemName}
					vRP.closeMenu{player}
				else
					vRPclient.notify(player,{"Nu ai la tine 1x "..itemName})
				end
			end,"Vinde "..itemName.." pentru pretul de "..itemPrice.."$ <br><img src='nui://vrp_inventoryhud/html/img/"..item..".png' height='70' width='70'>"}
		end
		vRP.openMenu{src,menuShop}
	end
end

RegisterServerEvent("jim-mining:openJewelSellerMenu",function (data)
	local src = source
	local user_id = vRP.getUserId{src}
	if user_id then
		if data  then
			local mainMenu = {}
			for category,dataC in pairs(Config.SellItems['JewelBuyer']) do
				mainMenu[category] = {function (player)
					openSubSellingCategory(user_id,player,dataC,data)
				end,"Vinde in categoria "..category}
			end
			vRP.openMenu{src,mainMenu}
		end
	end
end)

RegisterServerEvent("jim-mining:openJewelCuttingMenu",function ()
	local src = source
	local user_id = vRP.getUserId{src}
	if user_id then
		local allTypesMenu = {}
		for menuName,menuData in pairs(Crafting) do
			if menuName ~= "SmeltMenu" then
				if menuName == "GemCut" then
					allTypesMenu["Prelucreaza minerale"] = {function (player)
						TriggerClientEvent("jim-mining:CraftMenu", player, {craftable = menuData},false)
					end,"Intra in sectiunea de prelucrat minerale"}
				else
					allTypesMenu["Crafteaza "..menuName] = {function (player)
						TriggerClientEvent("jim-mining:CraftMenu", player, {craftable = menuData},false)
					end,"Intra in sectiunea "..menuName}
				end
			end
		end
		vRP.openMenu{src,allTypesMenu}
	end
end)
RegisterNetEvent("jim-mining:openSellingOreMenu", function(data)
    local src = source
	local user_id = vRP.getUserId{src}
	if user_id then
		if data and Config.SellItems["OreBuyer"] then
			local menuShop = {}
			for item,itemPrice in pairs(Config.SellItems["OreBuyer"]) do
				local itemName = vRP.getItemName{item}
				local hasItem = vRP.getInventoryItemAmount{user_id,item} >= 1
				local emoji = ""
				if hasItem then
					emoji = "💰"
				end
				menuShop[item..emoji] = {function (player)
					if vRP.tryGetInventoryItem{user_id,item,1,true} then
						TriggerClientEvent("jim-mining:SellOreAnim", src, data)
						vRP.giveMoney{user_id,itemPrice}
						vRPclient.notify{"Ai vandut cu succes 1x "..itemName}
						vRP.closeMenu{player}
					else
						vRPclient.notify(player,{"Nu ai la tine 1x "..itemName})
					end
				end,"Vinde "..itemName.." pentru pretul de "..itemPrice.."$ <br><img src='nui://vrp_inventoryhud/html/img/"..item..".png' height='70' width='70'>"}
			end
			vRP.openMenu{src,menuShop}
		end
	end
end)

RegisterServerEvent("jim-mining:server:toggleItem",function (give,item,amount)
	local src = source
	local user_id = vRP.getUserId{src}
	if user_id then
		if give  then
			vRP.giveInventoryItem{user_id,item,amount,true}
		else
			vRP.tryGetInventoryItem{user_id,item,amount,true}
		end
	end
end)


RegisterNetEvent("jim-mining:server:DupeWarn", function(item, newsrc)
	local src = newsrc or source
	local P = vRP.getUserId{src} 
	print("^5DupeWarn: ^1"..GetPlayerName(src).." ^7(^1"..tostring(P).."^7) ^2Tried to remove item ^7('^3"..item.."^7')^2 but it wasn't there^7")
	print("^5DupeWarn: ^1"..GetPlayerName(src).." ^7(^1"..tostring(P).."^7) ^2Dropped from server for item duplicating^7")
	DropPlayer(src, "Kicked for attempting to duplicate items")
end)

function vRPJimServer.HasJimMiningItem(item, amount)
   return vRP.getInventoryItemAmount{vRP.getUserId{source},item} >= amount
end

AddEventHandler("vRP:playerSpawn",function(identifier,playerId,first_spawn)
    if first_spawn then
		if identifier then
			local identifier = vRP.getUserId{playerId}
			if identifier then
				local makeJ = false
				if Config.job then
					if vRP.hasGroup{identifier,Config.Job} then
						makeJ = true
					end
				else 
					makeJ = true
				end
				if makeJ then
					TriggerClientEvent("JimMining:startJob", playerId,Config.Job)
				end
			end
		end
	end
end)

AddEventHandler("onResourceStart", function(rs)  
    if rs == "jim-mining" then
        Wait(1000)
        for _, playerId in ipairs(GetPlayers()) do
            if playerId then
                    local identifier = vRP.getUserId{playerId}
                    if identifier then
						local makeJ = false
						if Config.job then
							if vRP.hasGroup{identifier,Config.Job} then
								makeJ = true
							end
						else 
							makeJ = true
						end
						if makeJ then
							TriggerClientEvent("JimMining:startJob", playerId,Config.Job)
						end
                end
            end
        end
    end
end)


AddEventHandler("vRP:playerJoinGroup",function (user_id, group, gtype)
	if user_id then
			if Config.job then
				if vRP.hasGroup{identifier,Config.Job} then
					makeJ = true
				end
			else 
				makeJ = true
			end
			if makeJ then
				TriggerClientEvent("JimMining:startJob", playerId,Config.Job)
			end
		end
end)