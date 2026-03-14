--[[
	CombatModule.lua
	Location: ReplicatedStorage/Modules/CombatModule
	Type: ModuleScript

	Server-side turn-based combat engine.  The server creates a CombatState,
	then processes turns until one side reaches 0 HP.  Results and per-turn
	logs are sent to the client for animated playback.

	Flow
	----
	1. Server calls CombatModule.StartCombat(playerData, enemyDef)
	   ? returns a CombatState table
	2. Server calls CombatModule.ProcessPlayerTurn(state, moveId)
	   ? applies the player's chosen move
	3. Server calls CombatModule.ProcessEnemyTurn(state)
	   ? the enemy acts (simple AI)
	4. Repeat 2-3 until state.Winner ~= nil
	5. Server calls CombatModule.GetRewards(state, playerData)
	   ? returns reward table
]]

local MoveConfig        = require(script.Parent:WaitForChild("MoveConfig"))
local ProgressionConfig = require(script.Parent:WaitForChild("ProgressionConfig"))

local CombatModule = {}

---------------------------------------------------------------------------
-- Create initial combat state
---------------------------------------------------------------------------
function CombatModule.StartCombat(effectiveStats, equippedMoves, enemyDef)
	local state = {
		-- Player
		PlayerHP       = effectiveStats.MaxHealth;
		PlayerMaxHP    = effectiveStats.MaxHealth;
		PlayerAtk      = effectiveStats.Attack;
		PlayerDef      = effectiveStats.Defense;
		PlayerSpd      = effectiveStats.Speed;
		PlayerCritDmg  = effectiveStats.CritDamage or 1.5;
		PlayerShield   = 0;
		PlayerBuffs    = {};  -- { {Type, Value, TurnsLeft} }

		-- Enemy
		EnemyId        = enemyDef.Id;
		EnemyName      = enemyDef.Name;
		EnemyHP        = enemyDef.Health;
		EnemyMaxHP     = enemyDef.Health;
		EnemyAtk       = enemyDef.Attack;
		EnemyDef       = enemyDef.Defense;
		EnemySpd       = enemyDef.Speed;
		EnemyBuffs     = {};
		EnemyIsBoss    = enemyDef.IsBoss;

		-- Equipped move ids
		EquippedMoves  = equippedMoves;

		-- Turn tracking
		Turn           = 0;
		Winner         = nil;  -- "Player" | "Enemy" | nil
		Log            = {};   -- array of turn result tables for client replay

		-- Rewards (populated when combat ends)
		Rewards        = nil;
	}
	return state
end

---------------------------------------------------------------------------
-- Internal: apply damage with defense / shield
---------------------------------------------------------------------------
local function applyDamage(targetSide, state, rawDamage)
	local hp, def, shield
	if targetSide == "Enemy" then
		hp     = state.EnemyHP
		def    = state.EnemyDef
		shield = 0
		-- Check DefDown buff on enemy
		for _, b in ipairs(state.EnemyBuffs) do
			if b.Type == "DefDown" then def = math.max(0, def - b.Value) end
		end
		local dmg = math.max(1, rawDamage - def)
		state.EnemyHP = math.max(0, hp - dmg)
		return dmg
	else
		hp     = state.PlayerHP
		def    = state.PlayerDef
		shield = state.PlayerShield
		for _, b in ipairs(state.PlayerBuffs) do
			if b.Type == "DefDown" then def = math.max(0, def - b.Value) end
		end
		local dmg = math.max(1, rawDamage - def)
		-- Shield absorbs first
		if shield > 0 then
			local absorbed = math.min(shield, dmg)
			state.PlayerShield = shield - absorbed
			dmg = dmg - absorbed
		end
		state.PlayerHP = math.max(0, hp - dmg)
		return dmg
	end
end

---------------------------------------------------------------------------
-- Internal: tick status effects (burn, poison) at end of turn
---------------------------------------------------------------------------
local function tickBuffs(buffs, side, state)
	local tickLog = {}
	local remaining = {}
	for _, b in ipairs(buffs) do
		if b.Type == "Burn" or b.Type == "Poison" then
			local dmg
			if side == "Enemy" then
				state.EnemyHP = math.max(0, state.EnemyHP - b.Value)
				dmg = b.Value
			else
				state.PlayerHP = math.max(0, state.PlayerHP - b.Value)
				dmg = b.Value
			end
			table.insert(tickLog, { Type = b.Type; Damage = dmg })
		end
		b.TurnsLeft = (b.TurnsLeft or 0) - 1
		if b.TurnsLeft > 0 then
			table.insert(remaining, b)
		end
	end
	return remaining, tickLog
end

---------------------------------------------------------------------------
-- Process the player's chosen move
---------------------------------------------------------------------------
function CombatModule.ProcessPlayerTurn(state, moveId)
	state.Turn = state.Turn + 1
	local moveDef = MoveConfig.GetById(moveId)
	if not moveDef then return end

	local turnResult = {
		Turn       = state.Turn;
		Actor      = "Player";
		MoveName   = moveDef.Name;
		MoveElement= moveDef.Element;
		Hit        = false;
		Damage     = 0;
		Crit       = false;
		Effect     = nil;
		HealAmount = 0;
		ShieldGain = 0;
		StatusTicks= {};
		PlayerHP   = 0;
		EnemyHP    = 0;
	}

	-- Accuracy check
	local roll = math.random(1, 100)
	if roll > moveDef.Accuracy then
		-- Miss
		turnResult.Hit = false
		turnResult.PlayerHP = state.PlayerHP
		turnResult.EnemyHP  = state.EnemyHP
		table.insert(state.Log, turnResult)
		return turnResult
	end

	turnResult.Hit = true

	-- AtkUp buff on player
	local bonusAtk = 0
	for _, b in ipairs(state.PlayerBuffs) do
		if b.Type == "AtkUp" then bonusAtk = bonusAtk + b.Value end
	end

	-- Damage calc
	local rawDmg = moveDef.BaseDamage + state.PlayerAtk + bonusAtk
	-- Crit
	if math.random(1, 100) <= moveDef.CritChance then
		rawDmg = math.floor(rawDmg * state.PlayerCritDmg)
		turnResult.Crit = true
	end

	if rawDmg > 0 then
		turnResult.Damage = applyDamage("Enemy", state, rawDmg)
	end

	-- Effect
	if moveDef.Effect then
		local eff = moveDef.Effect
		turnResult.Effect = eff.Type

		if eff.Type == "Burn" or eff.Type == "Poison" then
			table.insert(state.EnemyBuffs, { Type = eff.Type; Value = eff.Value; TurnsLeft = eff.Duration })
		elseif eff.Type == "Freeze" or eff.Type == "Stun" then
			table.insert(state.EnemyBuffs, { Type = "Stun"; Value = 1; TurnsLeft = eff.Duration })
		elseif eff.Type == "DefDown" then
			table.insert(state.EnemyBuffs, { Type = "DefDown"; Value = eff.Value; TurnsLeft = eff.Duration })
		elseif eff.Type == "Lifesteal" then
			local heal = math.floor(turnResult.Damage * eff.Value)
			state.PlayerHP = math.min(state.PlayerMaxHP, state.PlayerHP + heal)
			turnResult.HealAmount = heal
		elseif eff.Type == "Heal" then
			local heal = eff.Value
			state.PlayerHP = math.min(state.PlayerMaxHP, state.PlayerHP + heal)
			turnResult.HealAmount = heal
		elseif eff.Type == "Shield" then
			state.PlayerShield = state.PlayerShield + eff.Value
			turnResult.ShieldGain = eff.Value
		elseif eff.Type == "AtkUp" then
			table.insert(state.PlayerBuffs, { Type = "AtkUp"; Value = eff.Value; TurnsLeft = eff.Duration })
		end
	end

	-- Tick enemy status effects
	state.EnemyBuffs, turnResult.StatusTicks = tickBuffs(state.EnemyBuffs, "Enemy", state)

	-- Check enemy death
	if state.EnemyHP <= 0 then
		state.Winner = "Player"
	end

	turnResult.PlayerHP = state.PlayerHP
	turnResult.EnemyHP  = state.EnemyHP
	table.insert(state.Log, turnResult)
	return turnResult
end

---------------------------------------------------------------------------
-- Process the enemy's turn  (simple AI: random attack)
---------------------------------------------------------------------------
function CombatModule.ProcessEnemyTurn(state)
	if state.Winner then return nil end

	-- Check if enemy is stunned
	local stunned = false
	for i, b in ipairs(state.EnemyBuffs) do
		if b.Type == "Stun" then
			stunned = true
			break
		end
	end

	state.Turn = state.Turn + 1
	local turnResult = {
		Turn       = state.Turn;
		Actor      = "Enemy";
		MoveName   = stunned and "Stunned!" or "Attack";
		MoveElement= "Physical";
		Hit        = not stunned;
		Damage     = 0;
		Crit       = false;
		Effect     = nil;
		HealAmount = 0;
		ShieldGain = 0;
		StatusTicks= {};
		PlayerHP   = 0;
		EnemyHP    = 0;
	}

	if not stunned then
		local rawDmg = state.EnemyAtk
		-- 10% enemy crit chance
		if math.random(1, 100) <= 10 then
			rawDmg = math.floor(rawDmg * 1.3)
			turnResult.Crit = true
		end
		turnResult.Damage = applyDamage("Player", state, rawDmg)
		turnResult.Hit = true
	end

	-- Tick player status effects
	state.PlayerBuffs, turnResult.StatusTicks = tickBuffs(state.PlayerBuffs, "Player", state)

	-- Check player death
	if state.PlayerHP <= 0 then
		state.Winner = "Enemy"
	end

	turnResult.PlayerHP = state.PlayerHP
	turnResult.EnemyHP  = state.EnemyHP
	table.insert(state.Log, turnResult)
	return turnResult
end

---------------------------------------------------------------------------
-- Calculate rewards on victory
---------------------------------------------------------------------------
function CombatModule.GetRewards(state, enemyDef, playerData)
	if state.Winner ~= "Player" then
		return { Yen = 0; SoulEssence = 0; SpiritFragments = 0; MoveDrop = nil }
	end

	local rank = ProgressionConfig.GetRankForYen(playerData.LifetimeYen)

	local yen = math.floor(enemyDef.YenReward * rank.IncomeMulti)
	local ess = enemyDef.EssenceReward
	local frags = 0
	if math.random() < enemyDef.FragmentChance then
		frags = 1
	end

	-- Loot roll
	local moveDrop = nil
	if enemyDef.Loot then
		for _, loot in ipairs(enemyDef.Loot) do
			if math.random() < loot.DropChance then
				moveDrop = loot.MoveId
				break
			end
		end
	end

	return {
		Yen            = yen;
		SoulEssence    = ess;
		SpiritFragments= frags;
		MoveDrop       = moveDrop;
	}
end

return CombatModule
