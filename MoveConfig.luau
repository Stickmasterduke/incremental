--[[
	MoveConfig.luau
	Location: ReplicatedStorage/Modules/MoveConfig
	Buffed moves with VFX metadata field for client effects.
	VFXStyle: "slash","blast","burst","aura","beam","domain","pulse","drain"
]]

local MoveConfig = {}

MoveConfig.ElementColors = {
	Physical  = Color3.fromRGB(200, 200, 200);
	Fire      = Color3.fromRGB(255, 90,  40);
	Ice       = Color3.fromRGB(100, 200, 255);
	Lightning = Color3.fromRGB(255, 230, 60);
	Dark      = Color3.fromRGB(130, 50,  180);
	Holy      = Color3.fromRGB(255, 240, 180);
	Void      = Color3.fromRGB(40,  0,   60);
}

MoveConfig.Moves = {
	---------- TIER 1 ----------
	{
		Id="basic_punch"; Name="Spirit Punch"; Element="Physical"; Tier=1;
		BaseDamage=25; Accuracy=98; CritChance=8; Effect=nil;
		CostYen=0; CostEssence=0; VFXStyle="slash";
		Description="A powerful punch infused with raw spiritual energy.";
		Color=Color3.fromRGB(200,200,200);
	};
	{
		Id="quick_slash"; Name="Quick Slash"; Element="Physical"; Tier=1;
		BaseDamage=32; Accuracy=93; CritChance=14; Effect=nil;
		CostYen=50; CostEssence=0; VFXStyle="slash";
		Description="A blinding-speed blade strike that tears through weak points.";
		Color=Color3.fromRGB(210,210,220);
	};
	{
		Id="guard_stance"; Name="Guard Stance"; Element="Physical"; Tier=1;
		BaseDamage=0; Accuracy=100; CritChance=0;
		Effect={ Type="Shield"; Value=35; Duration=2 };
		CostYen=60; CostEssence=0; VFXStyle="aura";
		Description="Reinforced barrier — absorbs significant incoming damage for 2 turns.";
		Color=Color3.fromRGB(180,180,180);
	};
	{
		Id="shadow_strike"; Name="Shadow Strike"; Element="Dark"; Tier=1;
		BaseDamage=42; Accuracy=88; CritChance=18; Effect=nil;
		CostYen=0; CostEssence=0; VFXStyle="slash";
		Description="Strike from the void with cursed energy.";
		Color=Color3.fromRGB(100,40,140);
	};

	---------- TIER 2 ----------
	{
		Id="iron_fist"; Name="Iron Fist"; Element="Physical"; Tier=2;
		BaseDamage=65; Accuracy=93; CritChance=10;
		Effect={ Type="Stun"; Value=1; Duration=1 };
		CostYen=0; CostEssence=0; VFXStyle="burst";
		Description="A crushing blow that may paralyze the target.";
		Color=Color3.fromRGB(190,190,190);
	};
	{
		Id="cursed_flame"; Name="Cursed Flame"; Element="Fire"; Tier=2;
		BaseDamage=55; Accuracy=90; CritChance=12;
		Effect={ Type="Burn"; Value=18; Duration=3 };
		CostYen=0; CostEssence=0; VFXStyle="blast";
		Description="Unholy fire that scorches the soul across multiple turns.";
		Color=Color3.fromRGB(255,80,30);
	};
	{
		Id="frost_wave"; Name="Frost Wave"; Element="Ice"; Tier=2;
		BaseDamage=50; Accuracy=94; CritChance=6;
		Effect={ Type="Freeze"; Value=1; Duration=1 };
		CostYen=200; CostEssence=0; VFXStyle="burst";
		Description="A chilling wave that may freeze the enemy solid.";
		Color=Color3.fromRGB(100,200,255);
	};
	{
		Id="blood_drain"; Name="Blood Drain"; Element="Dark"; Tier=2;
		BaseDamage=48; Accuracy=92; CritChance=8;
		Effect={ Type="Lifesteal"; Value=0.40; Duration=0 };
		CostYen=0; CostEssence=0; VFXStyle="drain";
		Description="Siphon the enemy's life force to restore your own.";
		Color=Color3.fromRGB(160,20,20);
	};

	---------- TIER 3 ----------
	{
		Id="dark_slash"; Name="Dark Slash"; Element="Dark"; Tier=3;
		BaseDamage=110; Accuracy=90; CritChance=14;
		Effect={ Type="DefDown"; Value=18; Duration=2 };
		CostYen=0; CostEssence=0; VFXStyle="slash";
		Description="Cursed blade tears through defenses like paper.";
		Color=Color3.fromRGB(80,20,120);
	};
	{
		Id="thunder_palm"; Name="Thunder Palm"; Element="Lightning"; Tier=3;
		BaseDamage=100; Accuracy=88; CritChance=18;
		Effect={ Type="Stun"; Value=1; Duration=1 };
		CostYen=800; CostEssence=5; VFXStyle="beam";
		Description="Channel lightning through your palm — paralyzes foes on contact.";
		Color=Color3.fromRGB(255,220,50);
	};
	{
		Id="flame_burst"; Name="Flame Burst"; Element="Fire"; Tier=3;
		BaseDamage=125; Accuracy=84; CritChance=12;
		Effect={ Type="Burn"; Value=28; Duration=3 };
		CostYen=900; CostEssence=5; VFXStyle="blast";
		Description="An explosive eruption of spiritual fire.";
		Color=Color3.fromRGB(255,120,30);
	};
	{
		Id="healing_mantra"; Name="Reverse Cursed Technique"; Element="Holy"; Tier=3;
		BaseDamage=0; Accuracy=100; CritChance=0;
		Effect={ Type="Heal"; Value=120; Duration=0 };
		CostYen=1000; CostEssence=8; VFXStyle="aura";
		Description="Positive energy reverses all wounds — a sorcerer's greatest gift.";
		Color=Color3.fromRGB(255,240,180);
	};

	---------- TIER 4 ----------
	{
		Id="foxfire"; Name="Foxfire"; Element="Fire"; Tier=4;
		BaseDamage=160; Accuracy=90; CritChance=20;
		Effect={ Type="Burn"; Value=40; Duration=3 };
		CostYen=0; CostEssence=0; VFXStyle="blast";
		Description="Mystical flames from the nine-tailed lineage.";
		Color=Color3.fromRGB(255,150,80);
	};
	{
		Id="lightning_fang"; Name="Lightning Fang"; Element="Lightning"; Tier=4;
		BaseDamage=175; Accuracy=86; CritChance=24;
		Effect={ Type="Stun"; Value=1; Duration=1 };
		CostYen=0; CostEssence=0; VFXStyle="beam";
		Description="A thousand bolts condensed into one devastating strike.";
		Color=Color3.fromRGB(255,240,80);
	};
	{
		Id="dragon_breath"; Name="Dragon's Breath"; Element="Fire"; Tier=4;
		BaseDamage=200; Accuracy=82; CritChance=14;
		Effect={ Type="Burn"; Value=55; Duration=4 };
		CostYen=0; CostEssence=0; VFXStyle="blast";
		Description="The scorching breath of the Azure Dragon — melts all defenses.";
		Color=Color3.fromRGB(50,180,255);
	};
	{
		Id="ice_coffin"; Name="Ice Coffin"; Element="Ice"; Tier=4;
		BaseDamage=145; Accuracy=88; CritChance=12;
		Effect={ Type="Freeze"; Value=1; Duration=2 };
		CostYen=3000; CostEssence=15; VFXStyle="burst";
		Description="Encase the enemy in an inescapable tomb of ice.";
		Color=Color3.fromRGB(140,220,255);
	};

	---------- TIER 5 ----------
	{
		Id="void_slash"; Name="Void Slash"; Element="Void"; Tier=5;
		BaseDamage=260; Accuracy=84; CritChance=22;
		Effect={ Type="DefDown"; Value=45; Duration=3 };
		CostYen=0; CostEssence=0; VFXStyle="slash";
		Description="A cut through the fabric of reality — defense crumbles.";
		Color=Color3.fromRGB(40,0,60);
	};
	{
		Id="holy_barrier"; Name="Holy Barrier"; Element="Holy"; Tier=5;
		BaseDamage=0; Accuracy=100; CritChance=0;
		Effect={ Type="Shield"; Value=200; Duration=3 };
		CostYen=0; CostEssence=0; VFXStyle="aura";
		Description="A divine barrier that absorbs massive incoming damage.";
		Color=Color3.fromRGB(255,250,200);
	};
	{
		Id="inferno_domain"; Name="Inferno Domain"; Element="Fire"; Tier=5;
		BaseDamage=300; Accuracy=80; CritChance=18;
		Effect={ Type="Burn"; Value=80; Duration=4 };
		CostYen=0; CostEssence=0; VFXStyle="domain";
		Description="Expand your domain — everything burns without exception.";
		Color=Color3.fromRGB(255,40,0);
	};
	{
		Id="soul_mend"; Name="Soul Mend"; Element="Holy"; Tier=5;
		BaseDamage=0; Accuracy=100; CritChance=0;
		Effect={ Type="Heal"; Value=360; Duration=0 };
		CostYen=8000; CostEssence=30; VFXStyle="aura";
		Description="Channel the spirits — fully restore your vitality.";
		Color=Color3.fromRGB(240,255,220);
	};

	---------- TIER 6 ----------
	{
		Id="reality_tear"; Name="Reality Tear"; Element="Void"; Tier=6;
		BaseDamage=450; Accuracy=78; CritChance=28;
		Effect={ Type="DefDown"; Value=75; Duration=3 };
		CostYen=0; CostEssence=0; VFXStyle="slash";
		Description="Rip a hole in existence — nothing survives the void.";
		Color=Color3.fromRGB(20,0,40);
	};
	{
		Id="domain_expansion"; Name="Domain Expansion: Infinite Void"; Element="Void"; Tier=6;
		BaseDamage=600; Accuracy=72; CritChance=32;
		Effect={ Type="Stun"; Value=1; Duration=2 };
		CostYen=0; CostEssence=0; VFXStyle="domain";
		Description="The ultimate technique — an inescapable domain of infinite knowledge.";
		Color=Color3.fromRGB(10,0,30);
	};
	{
		Id="soul_reap"; Name="Soul Reap"; Element="Dark"; Tier=6;
		BaseDamage=540; Accuracy=74; CritChance=24;
		Effect={ Type="Lifesteal"; Value=0.60; Duration=0 };
		CostYen=0; CostEssence=0; VFXStyle="drain";
		Description="Harvest the enemy's very soul — immense lifesteal.";
		Color=Color3.fromRGB(50,0,80);
	};
	{
		Id="divine_judgement"; Name="Divine Judgement"; Element="Holy"; Tier=6;
		BaseDamage=510; Accuracy=82; CritChance=18;
		Effect={ Type="AtkUp"; Value=90; Duration=3 };
		CostYen=50000; CostEssence=100; VFXStyle="beam";
		Description="Pass judgement from above — your power surges beyond limits.";
		Color=Color3.fromRGB(255,255,200);
	};
}

-- Infinite Void (granted via special means)
MoveConfig.Moves[#MoveConfig.Moves + 1] = {
	Id="infinite_void"; Name="Infinite Void"; Element="Void"; Tier=6;
	BaseDamage=153530; Accuracy=100; CritChance=0;
	CostYen=0; CostEssence=0; VFXStyle="domain";
	Description="Domain Expansion: Infinite Void. A boundless realm where all senses are overloaded into oblivion.";
	Color=Color3.fromRGB(80,0,180);
	Effect=nil;
}

function MoveConfig.GetById(id)
	for _, m in ipairs(MoveConfig.Moves) do
		if m.Id == id then return m end
	end
	return nil
end

function MoveConfig.GetStarterMoves()
	return { "basic_punch", "quick_slash" }
end

function MoveConfig.GetMovesForTier(tier)
	local result = {}
	for _, m in ipairs(MoveConfig.Moves) do
		if m.Tier <= tier then table.insert(result, m) end
	end
	return result
end

return MoveConfig
