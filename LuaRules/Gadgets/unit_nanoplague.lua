--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
if not gadgetHandler:IsSyncedCode() then
	return
end
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

local version = "0.0.1"

function gadget:GetInfo()
	return {
		name        = "Nanoplague!",
		desc        = "Reuse of Zombies as firable weapon/weaponCustomParam.", -- Unsure if I could reuse the zombie gadgets somehow... it is a good bit of duplication but on disabled zombies the gadget removed itself
		author      = "Stiofan", -- adapted from Zombies! by Tom Fyuri, he credits banana_Ai and Anarchid. Most comments are from Tom.
		license     = "GPL v2 or later",
		layer       = math.huge,
		enabled     = true
	}
end

--SYNCED-------------------------------------------------------------------

local spGetGroundHeight           = Spring.GetGroundHeight
local spGetUnitPosition           = Spring.GetUnitPosition
local spGetFeaturePosition        = Spring.GetFeaturePosition
local spCreateUnit                = Spring.CreateUnit
local spGetUnitDefID              = Spring.GetUnitDefID
local spGetUnitTeam               = Spring.GetUnitTeam
local spGetAllUnits               = Spring.GetAllUnits
local spGetGameFrame              = Spring.GetGameFrame
local spGetAllFeatures            = Spring.GetAllFeatures
local spGiveOrderToUnit           = Spring.GiveOrderToUnit
local spGetUnitCommandCount       = Spring.GetUnitCommandCount
local spDestroyFeature            = Spring.DestroyFeature
local spGetFeatureResurrect       = Spring.GetFeatureResurrect
local spGetUnitIsDead             = Spring.GetUnitIsDead
local spGiveOrderArrayToUnitArray = Spring.GiveOrderArrayToUnitArray
local spGetUnitsInCylinder        = Spring.GetUnitsInCylinder
local spAddTeamResource           = Spring.AddTeamResource
local spSetTeamResource           = Spring.SetTeamResource
local spGetUnitHealth             = Spring.GetUnitHealth
local spSetUnitRulesParam         = Spring.SetUnitRulesParam

local GaiaTeamID     = Spring.GetGaiaTeamID()
local GaiaAllyTeamID = select(6, Spring.GetTeamInfo(GaiaTeamID, false))

local wreckPlagueWeaponDefIDs = {} -- keeps track of which weaponID zombified the wrecks. Faster rez overwrites slower rez.
local unitPlagueWeaponDefIDs = {} -- keeps track of which weaponID zombified the unit.
local nanoPlagueZombies = {}

local ZOMBIE_SOUNDS = {
	"sounds/misc/zombie_1.wav",
	"sounds/misc/zombie_2.wav",
	"sounds/misc/zombie_3.wav",
}
local REZ_SOUND = "sounds/misc/resurrect.wav"

local defined = false -- wordaround, because i meet some kind of racing condition, if any gadget spawns gaia BEFORE this gadget can process all the stuff...

local NonZombies = {
	["asteroid"] = true,
}

local defaultPlagueRezMin 			= 10    -- minimum rez time
local defaultPlagueRezMax 			= 100000-- maximum rez time
local defaultPlagueRezSpeed 		= 30	-- Resurrection speed in buildpower
local defaultPlagueRezDelay 		= 0		-- extra flat offset to resurrection time, doesnt override minimum
local defaultPlaguInfectChance 		= 1 	-- chance an effected feature contracts nanoplague
local defaultPlagueCanRezZombies	= true  -- if this weapon can rez zombies wrecks.
local defaultPlagueRezChanceOffset  = 0.5  	-- flat offset on revive chance which is based on reclaim left in wrecks
local defaultPlaguePartialHealth 	= true  -- if a wreck spawns with health proportional to metal left in its wreck
local defaultPlaguePropagation		= true  -- if zombie units spread their own plague further when hitting wrecks or producing units.
local defaultPlagueUnitSpeedMult   	= 0.7  	-- zombie speed multiplier

local defaultPlagueUnitDecay 		= 0		-- TODO if and how fast a plagued unit decays its max health 
local defaultPlagueUnitRegen		= 0 	-- TODO if and how fast plagued units regen.

--TODO Propageted plague could want it's own set of params? Maybe a default plague?


local nanoPlagueWeaponDefs = {}
for i = 1, #WeaponDefs do
	local wcp = WeaponDefs[i].customParams
	if wcp and wcp.apply_nano_plague then
		nanoPlagueWeaponDefs[i] = { 
			plagueRezMin 			= tonumber(wcp.plague_rez_min) or defaultPlagueRezMin,
			plagueRezMax 			= tonumber(wcp.plague_rez_max) or defaultPlagueRezMax,
			plagueRezBuildPower 	= tonumber(wcp.plague_rez_build_power) or tonumber(wcp.plague_rez_speed) or defaultPlagueRezSpeed,
			plagueRezDelay 			= tonumber(wcp.plague_rez_delay) or defaultPlagueRezDelay,	
			plagueInfectChance 		= tonumber(wcp.plague_infect_chance) or defaultPlaguInfectChance, 
			plagueCanRezZombies 	= wcp.plague_can_rez_zombies or defaultPlagueCanRezZombies,			
			plagueRezChanceOffset 	= tonumber(wcp.plague_rez_chance_offset) or defaultPlagueRezChanceOffset,
			plaguePartialHealth		= wcp.plague_partial_health or defaultPlaguePartialHealth,
			plaguePropagation 		= wcp.plague_can_propagate  or defaultPlaguePropagation,
			plagueUnitSpeedMult		= tonumber(wcp.plague_speed_mult) or defaultPlagueUnitSpeedMult,
			--plagueUnitDecay
			--plagueUnitRegen

			-- Lots of extra options possible. Could have zombies/lose health after a while etc.
		}
	end
end

local function CheckZombieOrders()	-- i can't rely on Idle because if for example unit is unloaded it doesnt count as idle... weird
	for unitID, _ in pairs(nanoPlagueZombies) do
		local queueSize = spGetUnitCommandCount(unitID)
		if not (queueSize) or not (queueSize > 0) then -- oh
			GG.Zombies.SetZombieBehavior(unitID)
		end
	end
end

local function RezFrameCallback(featureID)
	-- we could do many things here!
	
	local thisPlagueWeaponID = wreckPlagueWeaponDefIDs[featureID] or {}
	local thisPlagueWeaponDef = nanoPlagueWeaponDefs[thisPlagueWeaponID] or {}
	local unitID = nil
	local remainingReclaim = 1
	
	local currentMetal, maxMetal = Spring.GetFeatureResources(featureID)
	if currentMetal and maxMetal and (maxMetal > 0) then
		remainingReclaim = currentMetal/maxMetal
	end
	
	-- Anti Wreck farming tool
	if(math.random() < remainingReclaim + thisPlagueWeaponDef.plagueRezChanceOffset)then
		unitID = GG.Zombies.TurnFeatureIntoUnit(featureID,GaiaTeamID)
	else
		-- Some other effect to singnal a failed revive?
	end
	
	if unitID then
		nanoPlagueZombies[unitID] = true

		--Handle Plague Parameters!
		
		-- could have param for different behavior
		GG.Zombies.SetZombieBehavior(unitID)
		
		if thisPlagueWeaponDef.plagueUnitSpeedMult then
			GG.Zombies.SetZombieSpeedMult(unitID,thisPlagueWeaponDef.plagueUnitSpeedMult)
		else
			GG.Zombies.SetZombieSpeedMult(unitID,defaultPlagueUnitSpeedMult)
		end
		
		if thisPlagueWeaponDef.plaguePropagation then
			unitPlagueWeaponDefIDs[unitID] = thisPlagueWeaponID
		end
		
		if thisPlagueWeaponDef.plaguePartialHealth then
			GG.Zombies.SetHealthToReclaimPercent(featureID,unitID)
		end
	end
	if thisPlagueWeaponDef.plagueKeepWreck then
		--Could do continous revives.
	else
		Spring.DestroyFeature(featureID)
	end
	
	
end

function gadget:FeatureDamaged(featureID, featureDefID, featureTeam, damage, weaponDefID,
	projectileID, attackerID, attackerDefID, attackerTeam)
	
	local thisWeaponDef = nanoPlagueWeaponDefs[weaponDefID]
	local propagationWeaponDef = nanoPlagueWeaponDefs[unitPlagueWeaponDefIDs[attackerID]]
	
	-- Stiofan: Prioritising a zombiefying weapon over only being hit by a zombie
	-- Unsure if this is the best way to handle it, or if there should be a default zombie weapon used instead of the parent zombie weapon.
	if not thisWeaponDef then
		if propagationWeaponDef and propagationWeaponDef.plaguePropagation then
			-- could instead default to some usual one...
			weaponDefID = unitPlagueWeaponDefIDs[attackerID]
			thisWeaponDef = propagationWeaponDef
		else
			return
		end
	end

	-- Check to to see if neutrals should be revivable
	if featureTeam == GaiaTeamID and thisWeaponDef.plagueCanRezZombies == false then
		return
	end
	-- Roll the dice on if a wreck should be infected, based on weaponparam
	if (math.random() > thisWeaponDef.plagueInfectChance) then
		return
	end
	
	wreckPlagueWeaponDefIDs[featureID] = weaponDefID
	
	GG.Zombies.AddFeatureToZombieCountdown(featureID,
		thisWeaponDef.plagueRezBuildPower,
		thisWeaponDef.plagueRezMin,
		thisWeaponDef.plagueRezMax,
		RezFrameCallback
	)
end

function gadget:FeatureDestroyed(featureID)
	if wreckPlagueWeaponDefIDs[featureID] then
		wreckPlagueWeaponDefIDs[featureID] = nil
	end
end

function gadget:UnitCreated(unitID, unitDefID, teamID, builderID)
	if nanoPlagueZombies[builderID] and nanoPlagueWeaponDefs[unitPlagueWeaponDefIDs[builderID]].plaguePropagation then
		unitPlagueWeaponDefIDs[unitID] = unitPlagueWeaponDefIDs[builderID]
	end
end

function gadget:UnitTaken(unitID, unitDefID, teamID, newTeamID)
	if nanoPlagueZombies[unitID] and newTeamID ~= GaiaTeamID then
		nanoPlagueZombies[unitID] = nil
		-- taking away a zombie from gaia team resets it's speed
		SetZombieSpeedMult(unitID, 1)
	elseif newTeamID == GaiaTeamID then
		GG.Zombies.SetZombieBehavior(unitID)
	end
end

function gadget:UnitDestroyed(unitID, unitDefID, unitTeam)
	if nanoPlagueZombies[unitID] then
		nanoPlagueZombies[unitID] = nil
		unitPlagueWeaponDefIDs[unitID] = nil
	end
end

function gadget:GameFrame(f)
	if (f%640) == 1 then
		CheckZombieOrders()
	end
end


function gadget:Initialize()
	if (Spring.GetModOptions().disableresurrect == 1) or (Spring.GetModOptions().disableresurrect == "1") then
		gadgetHandler:RemoveGadget()
		return
	end
end
