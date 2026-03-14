--[[
	ItemConfig.luau
	Location: ReplicatedStorage/Modules/ItemConfig
	Type: ModuleScript

	All collectible items. Boosts are applied multiplicatively on top of
	effective stats when the item is in ActiveBoosts.

	Boost fields (all optional, default 1.0):
		AttackMult   – multiplier on Attack
		HealthMult   – multiplier on MaxHealth
		DefenseMult  – multiplier on Defense
		SpeedMult    – multiplier on Speed
		CritMult     – multiplier on CritDamage
		XPMult       – multiplier on XP gained
		IncomeMult   – multiplier on Yen income

	Rarity: 1=Common  2=Uncommon  3=Rare  4=Epic  5=Legendary  6=Mythic
]]

local ItemConfig = {}

-- Combat drop config
ItemConfig.CombatDropChance = 0.10   -- 10% flat chance per win
ItemConfig.LegendaryPlusCap = 0.001  -- 0.1% hard cap for Legendary+

-- Rarity weight table (used for rolling)
ItemConfig.RarityWeights = {
	[1] = 600;  -- Common
	[2] = 250;  -- Uncommon
	[3] = 100;  -- Rare
	[4] = 40;   -- Epic
	[5] = 9;    -- Legendary
	[6] = 1;    -- Mythic
}

ItemConfig.RarityNames = {
	[1] = "Common";
	[2] = "Uncommon";
	[3] = "Rare";
	[4] = "Epic";
	[5] = "Legendary";
	[6] = "Mythic";
}

ItemConfig.RarityColors = {
	[1] = Color3.fromRGB(200, 200, 200);  -- grey
	[2] = Color3.fromRGB(100, 220, 100);  -- green
	[3] = Color3.fromRGB(80,  140, 255);  -- blue
	[4] = Color3.fromRGB(180,  80, 255);  -- purple
	[5] = Color3.fromRGB(255, 170,  40);  -- gold
	[6] = Color3.fromRGB(255,  50,  50);  -- red
}

-- Replace ImageId values with real Roblox decal asset IDs once you upload them
ItemConfig.Items = {

	-- -- JoJo's Bizarre Adventure -----------------------------------------
	{
		Id          = "dios_bone";
		Name        = "DIO's Bone";
		Series      = "JoJo's Bizarre Adventure";
		Rarity      = 3;
		ImageId     = "rbxassetid://0"; -- replace with real asset id
		Description = "A fragment of DIO's remains. Radiates an eerie Stand aura.";
		Boost       = { DefenseMult = 1.18; HealthMult = 1.12 };
	};
	{
		Id          = "stand_arrow";
		Name        = "Stand Arrow";
		Series      = "JoJo's Bizarre Adventure";
		Rarity      = 4;
		ImageId     = "rbxassetid://0";
		Description = "Pierce yourself and awaken a power beyond imagination.";
		Boost       = { AttackMult = 1.25; CritMult = 1.20 };
	};
	{
		Id          = "hamon_stone";
		Name        = "Hamon Training Stone";
		Series      = "JoJo's Bizarre Adventure";
		Rarity      = 2;
		ImageId     = "rbxassetid://0";
		Description = "Used by the Ripple masters of old. Breathe and grow stronger.";
		Boost       = { SpeedMult = 1.15; XPMult = 1.10 };
	};
	{
		Id          = "requiem_arrow";
		Name        = "Requiem Arrow";
		Series      = "JoJo's Bizarre Adventure";
		Rarity      = 5;
		ImageId     = "rbxassetid://0";
		Description = "An arrow that grants a Stand the ability to reach Requiem. Legendary tier power.";
		Boost       = { AttackMult = 1.40; CritMult = 1.35; SpeedMult = 1.15 };
	};
	{
		Id          = "rokakaka";
		Name        = "Rokakaka Fruit";
		Series      = "JoJo's Bizarre Adventure";
		Rarity      = 3;
		ImageId     = "rbxassetid://0";
		Description = "A strange fruit with equalization properties. Converts damage to healing energy.";
		Boost       = { HealthMult = 1.30; DefenseMult = 1.10 };
	};

	-- -- Jujutsu Kaisen ---------------------------------------------------
	{
		Id          = "sukunas_finger";
		Name        = "Sukuna's Finger";
		Series      = "Jujutsu Kaisen";
		Rarity      = 5;
		ImageId     = "rbxassetid://0";
		Description = "A cursed object containing a fragment of the King of Curses. Overwhelming malevolent energy.";
		Boost       = { AttackMult = 1.45; CritMult = 1.30 };
	};
	{
		Id          = "cursed_energy_crystal";
		Name        = "Cursed Energy Crystal";
		Series      = "Jujutsu Kaisen";
		Rarity      = 1;
		ImageId     = "rbxassetid://0";
		Description = "Crystallised cursed energy. A sorcerer's most basic resource.";
		Boost       = { AttackMult = 1.06 };
	};
	{
		Id          = "reverse_cursed_core";
		Name        = "Reverse Cursed Technique Core";
		Series      = "Jujutsu Kaisen";
		Rarity      = 4;
		ImageId     = "rbxassetid://0";
		Description = "Positive energy that heals wounds instead of inflicting them.";
		Boost       = { HealthMult = 1.35; DefenseMult = 1.20 };
	};
	{
		Id          = "gojo_blindfold";
		Name        = "Gojo's Blindfold";
		Series      = "Jujutsu Kaisen";
		Rarity      = 6;
		ImageId     = "rbxassetid://0";
		Description = "The blindfold worn by the strongest sorcerer. Limitless potential sealed within white cloth.";
		Boost       = { AttackMult = 1.60; SpeedMult = 1.40; CritMult = 1.50 };
	};

	-- -- Attack on Titan --------------------------------------------------
	{
		Id          = "titan_shard";
		Name        = "Titan Shard";
		Series      = "Attack on Titan";
		Rarity      = 2;
		ImageId     = "rbxassetid://0";
		Description = "A hardened fragment from a Titan's nape. Dense and near-indestructible.";
		Boost       = { HealthMult = 1.14; DefenseMult = 1.10 };
	};
	{
		Id          = "founding_vial";
		Name        = "Vial of Founding Power";
		Series      = "Attack on Titan";
		Rarity      = 5;
		ImageId     = "rbxassetid://0";
		Description = "Contains the essence of the Founding Titan's royal bloodline.";
		Boost       = { HealthMult = 1.50; AttackMult = 1.30 };
	};

	-- -- My Hero Academia -------------------------------------------------
	{
		Id          = "one_for_all_core";
		Name        = "One For All Core";
		Series      = "My Hero Academia";
		Rarity      = 6;
		ImageId     = "rbxassetid://0";
		Description = "The stockpiled power of eight generations of heroes. Impossible to fully comprehend.";
		Boost       = { AttackMult = 1.65; HealthMult = 1.40; SpeedMult = 1.30 };
	};
	{
		Id          = "all_might_medal";
		Name        = "All Might's Medal";
		Series      = "My Hero Academia";
		Rarity      = 3;
		ImageId     = "rbxassetid://0";
		Description = "A commemorative medal from the Symbol of Peace. Inspires those who hold it.";
		Boost       = { XPMult = 1.25; IncomeMult = 1.15 };
	};

	-- -- Bleach -----------------------------------------------------------
	{
		Id          = "zanpakuto_fragment";
		Name        = "Zanpakuto Fragment";
		Series      = "Bleach";
		Rarity      = 3;
		ImageId     = "rbxassetid://0";
		Description = "A shard from a manifested Zanpakuto spirit. Carries the Soul Reaper's will.";
		Boost       = { AttackMult = 1.20; CritMult = 1.12 };
	};
	{
		Id          = "hogyoku";
		Name        = "Hogyoku Shard";
		Series      = "Bleach";
		Rarity      = 6;
		ImageId     = "rbxassetid://0";
		Description = "A fragment of Aizen's Hogyoku. Dissolves the boundary between Soul Reaper and Hollow.";
		Boost       = { AttackMult = 1.55; CritMult = 1.45; DefenseMult = 1.25 };
	};

	-- -- One Piece ---------------------------------------------------------
	{
		Id          = "devil_fruit_seed";
		Name        = "Devil Fruit Seed";
		Series      = "One Piece";
		Rarity      = 4;
		ImageId     = "rbxassetid://0";
		Description = "An unidentified Devil Fruit. Grants power at the cost of swimming forever.";
		Boost       = { AttackMult = 1.28; IncomeMult = 1.20 };
	};
	{
		Id          = "haki_stone";
		Name        = "Conqueror's Haki Stone";
		Series      = "One Piece";
		Rarity      = 5;
		ImageId     = "rbxassetid://0";
		Description = "Crystallised Haoshoku Haki. Only one in a million can wield this.";
		Boost       = { AttackMult = 1.40; CritMult = 1.35; SpeedMult = 1.20 };
	};

	-- -- Demon Slayer -----------------------------------------------------
	{
		Id          = "sun_breathing_scroll";
		Name        = "Hinokami Kagura Scroll";
		Series      = "Demon Slayer";
		Rarity      = 4;
		ImageId     = "rbxassetid://0";
		Description = "The original breathing technique passed down by Yoriichi. Burns with solar intensity.";
		Boost       = { AttackMult = 1.30; CritMult = 1.25 };
	};
	{
		Id          = "muzan_blood";
		Name        = "Muzan's Blood";
		Series      = "Demon Slayer";
		Rarity      = 5;
		ImageId     = "rbxassetid://0";
		Description = "A vial of the Demon King's blood. Grants demonic regeneration and strength.";
		Boost       = { HealthMult = 1.45; DefenseMult = 1.30; AttackMult = 1.20 };
	};
}

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
function ItemConfig.GetById(id)
	for _, item in ipairs(ItemConfig.Items) do
		if item.Id == id then return item end
	end
	return nil
end

-- Roll a rarity using the weight table, with an optional minimum rarity floor
function ItemConfig.RollRarity(minRarity)
	minRarity = minRarity or 1
	local totalWeight = 0
	for r, w in pairs(ItemConfig.RarityWeights) do
		if r >= minRarity then
			totalWeight = totalWeight + w
		end
	end

	local roll = math.random() * totalWeight
	local cumulative = 0
	for r = minRarity, 6 do
		cumulative = cumulative + (ItemConfig.RarityWeights[r] or 0)
		if roll <= cumulative then return r end
	end
	return 6
end

-- Roll a random item at exactly the given rarity (fallback: any item)
function ItemConfig.RollItemAtRarity(rarity)
	local pool = {}
	for _, item in ipairs(ItemConfig.Items) do
		if item.Rarity == rarity then
			table.insert(pool, item)
		end
	end
	if #pool == 0 then
		for _, item in ipairs(ItemConfig.Items) do
			table.insert(pool, item)
		end
	end
	return pool[math.random(1, #pool)]
end

-- Apply all ActiveBoost items to a stats table (returns a modified copy)
function ItemConfig.ApplyBoosts(stats, activeBoosts)
	local s = {}
	for k, v in pairs(stats) do s[k] = v end

	for itemId, _ in pairs(activeBoosts or {}) do
		local def = ItemConfig.GetById(itemId)
		if def and def.Boost then
			local b = def.Boost
			s.Attack     = math.floor(s.Attack    * (b.AttackMult  or 1))
			s.MaxHealth  = math.floor(s.MaxHealth  * (b.HealthMult  or 1))
			s.Defense    = math.floor(s.Defense    * (b.DefenseMult or 1))
			s.Speed      = math.floor(s.Speed      * (b.SpeedMult   or 1))
			s.CritDamage = s.CritDamage * (b.CritMult or 1)
		end
	end
	return s
end

-- Get combined multiplier (XPMult or IncomeMult) from all active boosts
function ItemConfig.GetBoostMultiplier(activeBoosts, boostType)
	local mult = 1.0
	for itemId, _ in pairs(activeBoosts or {}) do
		local def = ItemConfig.GetById(itemId)
		if def and def.Boost and def.Boost[boostType] then
			mult = mult * def.Boost[boostType]
		end
	end
	return mult
end

return ItemConfig
