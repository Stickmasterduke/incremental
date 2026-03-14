--[[
	StoryConfig.luau
	Location: ReplicatedStorage/Modules/StoryConfig
	30 JJK-themed chapters. Chapter 9 = Jogo, Chapter 10 = Toji Fushiguro.
	v2 — Expanded, character-authentic dialogue for all 30 chapters.
]]

local StoryConfig = {}

StoryConfig.Chapters = {
	-- ----------------------------------------------
	-- ACT 1: AWAKENING  (Chapters 1-5)
	-- ----------------------------------------------
	{
		Id=1; Title="The Cursed Begins"; Subtitle="A Grade 4 curse stirs near the school.";
		EnemyId="hollow_grunt"; Difficulty="Beginner";
		DiffColor=Color3.fromRGB(120,220,120);
		DialogueBefore={
			"[ The air smells wrong. Like copper and old rot. You can feel it before you see it. ]",
			"IJICHI: \"Stop. Don't walk in there like it's nothing. That feeling in your chest? That's cursed energy. Yours and theirs.\"",
			"IJICHI: \"Grade 4 curse. Manifested from the residual fear of the people who shop here every day. Ironic.\"",
			"YOU: \"How do I know when it's dead?\"",
			"IJICHI: \"You'll feel it. Like a breath you didn't know you were holding, finally let out.\"",
			"IJICHI: \"Now go. And try not to destroy the building.\"",
		};
		DialogueAfter={
			"IJICHI: \"Grade 4. Clean exorcism. No collateral. Honestly better than I expected from someone who learned about curses three days ago.\"",
			"IJICHI: \"Tokyo Jujutsu High has been monitoring your cursed energy output. They want a formal evaluation.\"",
			"YOU: \"Evaluation for what?\"",
			"IJICHI: \"To see if you're worth training. Or worth... other arrangements. Report tomorrow at dawn.\"",
			"[ He walks away before you can ask what 'other arrangements' means. ]",
		};
		Rewards={ Yen=1000; SoulEssence=12; SpiritFragments=0; XP=180 };
		RewardPreview="\xa51,000 \xb7 12 Essence \xb7 180 XP";
		Lore="Every sorcerer's journey begins with a Grade 4.";
	};
	{
		Id=2; Title="Cursed Womb"; Subtitle="A Death Painting lurks in the morgue.";
		EnemyId="wandering_spirit"; Difficulty="Easy";
		DiffColor=Color3.fromRGB(160,240,120);
		DialogueBefore={
			"NANAMI: \"Three bodies at Eishu Detention Center. Each one drained of cursed energy from the inside out.\"",
			"NANAMI: \"A Cursed Womb: Death Painting has taken residence in the lower morgue. It's not yet fully conscious.\"",
			"YOU: \"Death Painting? What's the difference from a regular curse?\"",
			"NANAMI: \"Regular curses are born from ambient human fear. Death Paintings were born from a sorcerer. They remember. They evolve. Do not let it touch you.\"",
			"NANAMI: \"Overtime rules apply. Every minute past the expected duration, I bill the higher-ups.\"",
			"YOU: \"That's what you're concerned about?\"",
			"NANAMI: \"Professionalism is the only dignity left in this job. Move.\"",
		};
		DialogueAfter={
			"NANAMI: \"Clean. Efficient. You kept the exorcism contained to two rooms. Impressive for someone your age.\"",
			"NANAMI: \"You have potential. I don't say that to flatter you. I say it because potential either becomes something or it gets someone killed.\"",
			"NANAMI: \"Don't let it become the latter. Goodnight.\"",
			"[ He closes his notepad. That's apparently your debrief. ]",
		};
		Rewards={ Yen=2000; SoulEssence=24; SpiritFragments=1; XP=300 };
		RewardPreview="\xa52,000 \xb7 24 Essence \xb7 1 Fragment \xb7 300 XP";
		Lore="The Death Paintings are special. They remember.";
	};
	{
		Id=3; Title="The Wandering Curse"; Subtitle="A Shadow Womb prowls the underground.";
		EnemyId="shadow_wisp"; Difficulty="Easy";
		DiffColor=Color3.fromRGB(160,240,120);
		DialogueBefore={
			"[ Gojo is sitting on top of a vending machine outside the subway entrance. Somehow, this is normal. ]",
			"GOJO: \"Oh! Still breathing! Nanami texted me about your detention center thing. Not bad for someone who didn't know curses existed last week.\"",
			"YOU: \"Is there a briefing, or are you just here to narrate?\"",
			"GOJO: \"Shadow Womb. Subway tunnels under Shinjuku. It's fast \x97 faster than anything you've fought. It feeds on disorientation.\"",
			"GOJO: \"It'll try to make you lose your sense of direction. Don't. The moment you hesitate, it's already behind you.\"",
			"YOU: \"How do I track something I can't see coming?\"",
			"GOJO: \"Feel it. Your cursed energy extends beyond your eyes if you let it. Stop looking and start sensing.\"",
			"GOJO: \"Also \x97 don't die. I've only just started liking you.\"",
		};
		DialogueAfter={
			"GOJO: \"HA. You felt it, didn't you? That moment right before it moved \x97 you stopped using your eyes. That's it. That's the thing.\"",
			"GOJO: \"Most sorcerers take months to develop that instinct. You did it in one fight.\"",
			"YOU: \"I just didn't want to get hit.\"",
			"GOJO: \"Best motivation there is. Come to Jujutsu High tomorrow. Real training starts. And by real I mean I'll probably scare you a little. That's also good.\"",
		};
		Rewards={ Yen=3500; SoulEssence=40; SpiritFragments=1; XP=450 };
		RewardPreview="\xa53,500 \xb7 40 Essence \xb7 1 Fragment \xb7 450 XP";
		Lore="Shadow Womb curses feed on fear in dark places.";
	};
	{
		Id=4; Title="The Finger Bearer"; Subtitle="A Grade 3 curse bearing Sukuna's finger.";
		EnemyId="cursed_hound"; Difficulty="Normal";
		DiffColor=Color3.fromRGB(80,160,255);
		DialogueBefore={
			"MEGUMI: \"Finger Bearer confirmed inside the old psychiatric hospital on the east wing. Don't come in the front entrance.\"",
			"YOU: \"Why not?\"",
			"MEGUMI: \"Because it took the front entrance apart. Use the loading dock. Third floor.\"",
			"YOU: \"What am I actually dealing with?\"",
			"MEGUMI: \"Grade 3. Its skin reinforces itself with cursed energy every time it takes a hit. The longer you drag out the fight, the harder it gets to damage.\"",
			"MEGUMI: \"There's also... something else. It's carrying a Sukuna finger. The cursed object is amplifying it.\"",
			"YOU: \"Sukuna's finger? As in the King of Curses Sukuna?\"",
			"MEGUMI: \"Yes. Which is why we're recovering it before it fully merges with the host. If that happens, we have a very different conversation about what enters that building.\"",
			"YOU: \"...Got it.\"",
			"MEGUMI: \"Fast is better than careful, here. Don't let it stack hits.\"",
		};
		DialogueAfter={
			"MEGUMI: \"Finger's secure. You kept the fight short. Good call.\"",
			"YOU: \"The thing got stronger every time I hit it. I noticed.\"",
			"MEGUMI: \"Most people notice that about three hits too late.\"",
			"[ A pause. He's studying you the way he studies shikigami \x97 calculating something. ]",
			"MEGUMI: \"You're going to be trouble, aren't you.\"",
			"YOU: \"Is that a question?\"",
			"MEGUMI: \"No.\"",
		};
		Rewards={ Yen=6000; SoulEssence=65; SpiritFragments=2; XP=700 };
		RewardPreview="\xa56,000 \xb7 65 Essence \xb7 2 Fragments \xb7 700 XP";
		Lore="Finger Bearers are born to protect. They don't know how to stop.";
	};
	{
		Id=5; Title="Vengeful Spirit"; Subtitle="An ancient spirit bound by unfinished business.";
		EnemyId="oni_warrior"; Difficulty="Normal";
		DiffColor=Color3.fromRGB(80,160,255);
		DialogueBefore={
			"NOBARA: \"Here's the situation: sixty-year-old shrine. Keeper died still angry about something. Now the whole neighbourhood is sleeping wrong \x97 nightmares, sleepwalking, the works.\"",
			"NOBARA: \"The spirit's locked into the main shrine grounds. Evacuation is done. It's just us.\"",
			"YOU: \"And the plan is?\"",
			"NOBARA: \"You engage, I'll flank with Hairpin if it tries to run. Try not to take a hit in the first ten seconds. Vengeful spirits test you right off the bat.\"",
			"VENGEFUL SPIRIT: \"\xe2\x80\x94SORCERERS! Inheritors of those who sealed me! I remember every one of your predecessors! I will grind you to NOTHING!\"",
			"NOBARA: \"Wow, it's chatty. That's annoying.\"",
			"YOU: \"It's been in here alone for sixty years. Maybe it just wants someone to talk to.\"",
			"NOBARA: \"Sure. Talk to it while I nail it with a Straw Doll.\"",
			"YOU: \"Let's set it free.\"",
		};
		DialogueAfter={
			"[ The spirit dissolves. Not in rage \x97 in relief. Like something finally let go. ]",
			"NOBARA: \"...Okay. That was actually really good. I didn't expect you to hold ground when it went for the full-force swing.\"",
			"YOU: \"I had a feeling you'd get it from the side if I kept it busy.\"",
			"NOBARA: \"I would have! But you still took a stupid risk.\"",
			"NOBARA: \"...A stupid risk that worked, so. Fine. Don't let it go to your head.\"",
			"[ She's already walking away. You can tell she's smiling. ]",
		};
		Rewards={ Yen=10000; SoulEssence=100; SpiritFragments=3; XP=1000 };
		RewardPreview="\xa510,000 \xb7 100 Essence \xb7 3 Fragments \xb7 1,000 XP";
		Lore="Vengeful spirits remember every slight. Every century of them.";
	};

	-- ----------------------------------------------
	-- ACT 2: GRADE UP  (Chapters 6-10)
	-- ----------------------------------------------
	{
		Id=6; Title="Smallpox Deity"; Subtitle="An ancient curse god walks again.";
		EnemyId="curse_king"; Difficulty="Hard";
		DiffColor=Color3.fromRGB(180,80,255);
		DialogueBefore={
			"[ The stadium PA system crackles. Then goes silent. The entire crowd left twenty minutes ago and doesn't know why. ]",
			"NANAMI: \"Stop. Meiji Jingu Stadium. Smallpox Deity \x97 sealed two centuries ago during the Edo period, when smallpox killed one in four people it touched.\"",
			"NANAMI: \"It remembers what it used to mean to the world. That memory is what makes it dangerous.\"",
			"YOU: \"Someone broke the seal deliberately?\"",
			"NANAMI: \"The wax seal showed signs of intentional puncture. This wasn't an accident. Someone wanted this thing loose.\"",
			"SMALLPOX DEITY: \"A sorcerer. How delightful. It has been two centuries since I tasted one.\"",
			"SMALLPOX DEITY: \"One thousand curses per moment. Rotting skin, boiling blood, collapsing lungs. I remember them all. Which shall visit you first?\"",
			"YOU: \"None of them.\"",
			"SMALLPOX DEITY: \"That... is the most amusing thing any human has said to me since 1832.\"",
		};
		DialogueAfter={
			"[ The deity collapses inward. Two centuries of accumulated malice, dispersed. ]",
			"NANAMI: \"You held against a legendary-class curse for eleven minutes before landing a decisive strike. I won't pretend that's normal.\"",
			"NANAMI: \"Whoever broke that seal knew what would happen. They wanted a distraction, or a test. Either way, this isn't the last of it.\"",
			"YOU: \"You think there's more?\"",
			"NANAMI: \"I think someone with a millennium of patience is starting to move pieces. And you've just become one of the interesting ones.\"",
		};
		Rewards={ Yen=18000; SoulEssence=160; SpiritFragments=6; XP=1800 };
		RewardPreview="\xa518,000 \xb7 160 Essence \xb7 6 Frags \xb7 1,800 XP  \xe2\x98\x85 BOSS";
		Lore="The Smallpox Deity predates modern medicine. It remembers when its name meant death.";
	};
	{
		Id=7; Title="Plasma Curse"; Subtitle="Pure cursed energy given lethal form.";
		EnemyId="demon_soldier"; Difficulty="Hard";
		DiffColor=Color3.fromRGB(220,60,60);
		DialogueBefore={
			"[ Gojo is eating convenience store onigiri in front of Shibuya Station. He waves when he sees you. ]",
			"GOJO: \"So something weird has been happening at Platform B2 for about three days. No body, no vessel, no nothing.\"",
			"GOJO: \"A Plasma Curse. Pure cursed energy that became self-aware and decided: I'm going to kill things now. Fascinating evolutionary step, honestly.\"",
			"YOU: \"How do I even hit something with no physical form?\"",
			"GOJO: \"You don't hit it. You overwhelm it. Cursed energy is competitive by nature. Yours versus its. Flood the space. Don't give it room to think.\"",
			"YOU: \"And if mine isn't enough?\"",
			"GOJO: \"Then it is and you just don't know it yet.\" [ He finishes the onigiri. ] \"I believe in you. Go.\"",
			"YOU: \"That's terrifying motivation.\"",
			"GOJO: \"I know. I've found it works better than the alternative.\"",
		};
		DialogueAfter={
			"GOJO: \"Okay WAIT. You actually just out-energied a pure cursed spirit through raw output. Do you understand how stupid that is?\"",
			"GOJO: \"That thing had been concentrating its energy for three days straight. And you just\xe2\x80\x94\"",
			"YOU: \"I flooded the space. Like you said.\"",
			"GOJO: \"I said it as encouragement, not as a literal strategy that would work!\" [ He's laughing now. ] \"You're growing. Faster than anyone I've seen in years. This is going to be very interesting.\"",
		};
		Rewards={ Yen=28000; SoulEssence=220; SpiritFragments=10; XP=2500 };
		RewardPreview="\xa528,000 \xb7 220 Essence \xb7 10 Frags \xb7 2,500 XP";
		Lore="Plasma Curses have no biology. They are purely the will to destroy.";
	};
	{
		Id=8; Title="Dagon Rises"; Subtitle="The seafloor curse lord breaches the surface.";
		EnemyId="blood_fiend"; Difficulty="Very Hard";
		DiffColor=Color3.fromRGB(255,140,0);
		DialogueBefore={
			"[ Odaiba. The bay looks wrong \x97 the water is moving in patterns that don't match the wind. ]",
			"NANAMI: \"Reports started six hours ago. Seismic anomalies, dead fish, electromagnetic interference. All centred on a grid point four hundred metres offshore.\"",
			"NANAMI: \"Dagon. A Special Grade accumulation curse. It has been building in the Tokyobay seabed for over a century. It is not fully awakened \x97 we have maybe twenty minutes before it is.\"",
			"YOU: \"And at full awakening?\"",
			"NANAMI: \"At full awakening, I don't know if the two of us together could stop it. That's not defeatism. That's honesty. So we go now.\"",
			"[ The water parts. Something ancient and enormous turns its attention upward. ]",
			"DAGON: \"...Visitors. Such small things. I have been dreaming for a very long time. Come closer. Let me see what woke me.\"",
			"YOU: \"We're not visiting. We're here to end this.\"",
			"DAGON: \"End... me? A century of patience. A century of becoming. And you want to end it in an evening. How beautifully arrogant.\"",
		};
		DialogueAfter={
			"[ The water stills. Dagon's awakening collapses back into latency. ]",
			"NANAMI: \"Seventeen minutes. You held it exactly long enough. That was not skill \x97 that was barely controlled chaos. But it worked.\"",
			"YOU: \"What would full awakening have looked like?\"",
			"NANAMI: \"Odaiba. Gone. Possibly more.\" [ A long pause. ] \"Get some rest. You've earned it.\"",
			"[ He says nothing else. For Nanami, that's practically a standing ovation. ]",
		};
		Rewards={ Yen=45000; SoulEssence=360; SpiritFragments=18; XP=4000 };
		RewardPreview="\xa545,000 \xb7 360 Essence \xb7 18 Frags \xb7 4,000 XP  \xe2\x98\x85 BOSS";
		Lore="Dagon dreamed for centuries beneath the sea. You interrupted those dreams.";
	};
	{
		Id=9; Title="Mountain Deity \xe2\x80\x94 Jogo"; Subtitle="A Special Grade Curse of volcanic fury.";
		EnemyId="azure_dragon"; Difficulty="Extreme";
		DiffColor=Color3.fromRGB(255,80,20);
		DialogueBefore={
			"[ The highway overpass. Sulfur in the air. The asphalt is soft underfoot. The temperature has risen twelve degrees since you got off the train. ]",
			"JOGO: \"...Gojo's student. You're carrying his stench.\" [ He turns. One enormous eye, burning. ] \"Tell me. Do you believe cursed spirits have the right to exist?\"",
			"YOU: \"I think anything that threatens people needs to be stopped.\"",
			"JOGO: \"Naive. PATHETICALLY naive. Humans created us. Every drop of fear they ever felt, every sleepless night, every child who wouldn't look under the bed \x97 WE were born from that. We are their truest children.\"",
			"JOGO: \"And the so-called sorcerers hunt us like vermin. Do you not see the injustice?\"",
			"YOU: \"I see people dying.\"",
			"JOGO: \"Yes! They die! As they should! As everything SHOULD! That is the natural order!\"",
			"JOGO: \"Maximum: Meteor.\"",
			"YOU: \"Then I'll surpass the natural order.\"",
			"JOGO: \"...You sound like HIM. That disgusts me.\"",
		};
		DialogueAfter={
			"JOGO: \"I... cannot believe...\"",
			"JOGO: \"I burned with the fury of a mountain. I brought down the sky. And you... you're still standing.\"",
			"[ He's sinking. Slower than he should be. There's something in his expression that isn't rage. ]",
			"JOGO: \"Gojo's influence. It's everywhere. Even in the ones he didn't raise from birth.\"",
			"JOGO: \"Is that... what it felt like? To be him? To be that strong and just... know it?\"",
			"[ He doesn't wait for an answer. The volcano subsides. Jogo dissolves. ]",
			"[ And for a moment, looking at where he was, you almost understand what he was fighting for. ]",
		};
		Rewards={ Yen=100000; SoulEssence=700; SpiritFragments=50; XP=10000 };
		RewardPreview="\xa5100,000 \xb7 700 Essence \xb7 50 Frags \xb7 10,000 XP  \xe2\x98\x85 SPECIAL GRADE";
		Lore="Jogo believed he was righteous. That belief made him genuinely dangerous.";
	};
	{
		Id=10; Title="The Sorcerer Killer \xe2\x80\x94 Toji"; Subtitle="No cursed energy. Only lethal precision.";
		EnemyId="fallen_swordsman"; Difficulty="Legendary";
		DiffColor=Color3.fromRGB(255,170,40);
		DialogueBefore={
			"[ Rain. A parking structure on the edge of Shinjuku. He's leaning against a pillar like he's been waiting for a while and isn't bothered by it. ]",
			"[ No cursed energy. None. You can feel the nothing where his energy should be, and it's worse than any curse you've ever sensed. ]",
			"TOJI: \"You've got his smell. Not Gojo's \x97 his students carry that. Something older. Like you've already been close to something that should've killed you.\"",
			"YOU: \"I've been close to a few.\"",
			"TOJI: \"Heh.\" [ He straightens. ] \"I killed the strongest sorcerer of his generation. Kid with Six Eyes, unlimited potential, the whole myth. Killed him for money.\"",
			"TOJI: \"What makes you think you're worth a real fight?\"",
			"YOU: \"More than he could.\"",
			"[ A pause. One second. Two. Then Toji smiles \x97 not warmly, but genuinely. ]",
			"TOJI: \"Now THAT is something I haven't heard before.\"",
			"[ He draws. The chain moves before the blade does. The air screams. ]",
		};
		DialogueAfter={
			"[ The Inverted Spear of Heaven clatters on the concrete. He's breathing harder than he was. ]",
			"TOJI: \"You move like someone who's already taken the worst hit of their life and decided it didn't count.\"",
			"YOU: \"Something like that.\"",
			"TOJI: \"Keep that. Whatever that is \x97 the thing that made you not flinch when I went for the throat. Keep it.\"",
			"TOJI: \"Most sorcerers fight like they're trying to survive. You fought like surviving was already settled and you were figuring out what came next.\"",
			"[ He walks toward the exit. The rain picks up. ]",
			"TOJI: \"Don't waste it being noble. Noble's expensive. Strong is cheaper and lasts longer.\"",
			"[ He's gone before you can respond. You're not sure that was advice or a warning. ]",
		};
		Rewards={ Yen=200000; SoulEssence=1200; SpiritFragments=90; XP=18000 };
		RewardPreview="\xa5200,000 \xb7 1,200 Essence \xb7 90 Frags \xb7 18,000 XP  \xe2\x98\x85 LEGENDARY";
		Lore="Toji Fushiguro \x97 the Sorcerer Killer. A man who rejected everything and became perfect.";
	};

	-- ----------------------------------------------
	-- ACT 3: SHIBUYA  (Chapters 11-17)
	-- ----------------------------------------------
	{
		Id=11; Title="Haruta's Game"; Subtitle="A curse user toying with the wrong target.";
		EnemyId="haruta_shigemo"; Difficulty="Hard";
		DiffColor=Color3.fromRGB(180,80,255);
		DialogueBefore={
			"[ Shibuya. Everything is wrong. Sounds too loud. Lights too bright. People who should be here, aren't. ]",
			"HARUTA: \"Oh WOW. Another first-year? They're just letting you in anywhere tonight, huh?\"",
			"HARUTA: \"I've clocked three sorcerers already today. Three! With this little thing.\" [ He waves the cursed tool like it's a toy. ] \"You'll be the fourth. That's a personal best.\"",
			"YOU: \"Three. Which three?\"",
			"HARUTA: \"Does it matter? They were all very surprised. That part never gets old.\"",
			"YOU: \"Here's something different: I'm not surprised.\"",
			"HARUTA: \"That's \x97 that's what they all said!\"",
			"YOU: \"Then you should know how it ends.\"",
		};
		DialogueAfter={
			"HARUTA: \"Okay okay okay no no no NO \x97 that's NOT FAIR, luck is SUPPOSED to \x97 the TIMING \x97\"",
			"[ He runs. Actually runs. Trips over a barrier twice. ]",
			"[ You let him go. For now, the chase would waste time you don't have. ]",
			"[ But you note his face. Luck-based technique users remember their losses differently. He'll be back, and he'll be less cocky next time. ]",
			"[ That will make him more dangerous. You file that away. ]",
		};
		Rewards={ Yen=55000; SoulEssence=400; SpiritFragments=22; XP=5500 };
		RewardPreview="\xa555,000 \xb7 400 Essence \xb7 22 Frags \xb7 5,500 XP";
		Lore="Some curse users are strong. Some are just lucky. Haruta was mostly just lucky.";
	};
	{
		Id=12; Title="The Zenin Prodigy"; Subtitle="Naoya Zenin enforces clan law.";
		EnemyId="thunder_serpent"; Difficulty="Very Hard";
		DiffColor=Color3.fromRGB(255,140,0);
		DialogueBefore={
			"NAOYA: \"You're the one they're talking about. The nobody with no lineage who keeps surviving things they shouldn't.\"",
			"NAOYA: \"Let me be precise: the Zenin Clan has produced the finest sorcerers in Japan for four generations. Every technique refined, every bloodline curated.\"",
			"NAOYA: \"And then there's you. A footnote. An accident of talent.\"",
			"YOU: \"Footnotes outlast the main text.\"",
			"NAOYA: \"Ha.\" [ He actually smiles, but it doesn't reach his eyes. ] \"Cute. I'm going to enjoy carving that particular sentiment out of you with my speed technique.\"",
			"NAOYA: \"Projection Sorcery. I move in frames. Twenty-four frames per second. You'll be stuck on one while I'm already on the next.\"",
			"YOU: \"Then I'll hit the frame you'll be on, not the one you're on.\"",
			"NAOYA: \"...You can't possibly predict\xe2\x80\x94\"",
			"YOU: \"Let's find out.\"",
		};
		DialogueAfter={
			"NAOYA: \"Impossible. IMPOSSIBLE. My technique operates on a physical constant. You cannot anticipate a constant.\"",
			"YOU: \"I wasn't anticipating. I was reading your intent. Two different things.\"",
			"NAOYA: \"Intent. From someone with no\xe2\x80\x94\" [ He stops. ] \"What ARE you?\"",
			"[ He doesn't wait for an answer. That question isn't for you. It's for himself. ]",
			"[ And you realize: this might actually bother him more than the loss. ]",
		};
		Rewards={ Yen=75000; SoulEssence=500; SpiritFragments=30; XP=7000 };
		RewardPreview="\xa575,000 \xb7 500 Essence \xb7 30 Frags \xb7 7,000 XP";
		Lore="Naoya Zenin was born perfect. He simply couldn't accept that perfect isn't enough.";
	};
	{
		Id=13; Title="Choso's Vengeance"; Subtitle="A Death Painting seeks his siblings.";
		EnemyId="celestial_monk"; Difficulty="Very Hard";
		DiffColor=Color3.fromRGB(255,140,0);
		DialogueBefore={
			"[ He steps out of the smoke. No weapon. Just stillness and an expression like a door that's been closed for a very long time. ]",
			"CHOSO: \"You carry the scent of my brothers' blood. The residue of their deaths.\"",
			"YOU: \"I haven't\xe2\x80\x94\"",
			"CHOSO: \"I am Choso. Death Painting Womb, first of nine. I carry my siblings' blood in my own veins. I don't need evidence. I need resolution.\"",
			"CHOSO: \"Convergence.\"",
			"YOU: \"Wait. I understand why you're\xe2\x80\x94\"",
			"CHOSO: \"Don't.\" [ His voice is completely even. That's more frightening than anger. ] \"Don't tell me you understand. No one who hasn't lost what I've lost understands anything.\"",
			"CHOSO: \"I'm going to purify you. And then I'm going to find who sent you.\"",
		};
		DialogueAfter={
			"CHOSO: \"How... how are you\xe2\x80\x94\"",
			"[ He doesn't finish the sentence. He's staring at you with something that isn't rage anymore. ]",
			"CHOSO: \"This feeling. In my blood. Why do I feel like I need to\xe2\x80\x94\"",
			"[ He reaches out, almost reflexively. Then stops. His hand trembles. ]",
			"CHOSO: \"...My brothers' blood remembers something. Something about you that I don't understand yet.\"",
			"[ He doesn't attack. He just stands there, looking at you like you're a problem he can't solve with violence. ]",
			"[ For a Death Painting, that's practically a peace treaty. ]",
		};
		Rewards={ Yen=90000; SoulEssence=600; SpiritFragments=38; XP=8500 };
		RewardPreview="\xa590,000 \xb7 600 Essence \xb7 38 Frags \xb7 8,500 XP";
		Lore="Choso loves his brothers more than he hates his enemies. That love is both his weakness and his power.";
	};
	{
		Id=14; Title="Uraume's Frost"; Subtitle="Sukuna's loyal servant arrives.";
		EnemyId="uraume"; Difficulty="Extreme";
		DiffColor=Color3.fromRGB(255,220,0);
		DialogueBefore={
			"[ The temperature drops before you see them. Frost crawls up the window glass behind you. ]",
			"URAUME: \"You carry a faint echo of Ryomen-sama's energy. How peculiar.\"",
			"YOU: \"Who are you?\"",
			"URAUME: \"I have served Ryomen Sukuna for over a thousand years. I have watched sorcerers, scholars, warlords and gods rise and fall in that time.\"",
			"URAUME: \"I have outlasted them all. What do you serve, little sorcerer?\"",
			"YOU: \"The living.\"",
			"URAUME: \"How... quaint.\" [ A pause so precise it feels calculated. ] \"And how brief.\"",
			"[ The ice moves like water and cuts like neither. ]",
		};
		DialogueAfter={
			"URAUME: \"...A thousand years, and I still find new things to observe.\"",
			"URAUME: \"You are not finished becoming what you will be. Ryomen-sama will encounter you eventually. That is no longer in doubt.\"",
			"[ They retreat into a frost that closes behind them without a mark. ]",
			"[ The temperature rises. The windows are still frozen. ]",
			"[ You realise: they weren't trying to kill you. They were evaluating you. ]",
		};
		Rewards={ Yen=140000; SoulEssence=900; SpiritFragments=60; XP=13000 };
		RewardPreview="\xa5140,000 \xb7 900 Essence \xb7 60 Frags \xb7 13,000 XP";
		Lore="Uraume has served Sukuna for over a thousand years. Loyalty that old transcends reason.";
	};
	{
		Id=15; Title="Mahito \xe2\x80\x94 True Body"; Subtitle="The Soul Curse manifests fully.";
		EnemyId="mahito_true"; Difficulty="Extreme";
		DiffColor=Color3.fromRGB(255,80,20);
		DialogueBefore={
			"MAHITO: \"You again! Every time we meet, you've changed just a little. It's like watching an experiment in real time.\"",
			"MAHITO: \"I love it, honestly. Most sorcerers are boring. They get stronger and more rigid. You get stronger and more\xe2\x80\x94 interesting.\"",
			"YOU: \"Stop talking.\"",
			"MAHITO: \"No, listen! I've been thinking about you. Idle Transfiguration at maximum output \x97 do you know what I could make of your soul?\"",
			"MAHITO: \"Something broken in just the right places. A soul that's been stretched and torn and reshaped\xe2\x80\x94 those are the most beautiful ones. The ones that survive transfiguration and become something new.\"",
			"YOU: \"You won't touch my soul.\"",
			"MAHITO: \"Oh, but I ALREADY have. Every person you've watched me hurt, every moment of doubt I've planted in you \x97 that IS touching your soul. And you're still here.\"",
			"MAHITO: \"Doesn't that make you curious? Just a little?\"",
			"YOU: \"It makes me angry.\"",
			"MAHITO: \"Even better.\"",
		};
		DialogueAfter={
			"MAHITO: \"I\xe2\x80\x94 I don't\xe2\x80\x94\"",
			"[ For once, he isn't performing. There's something genuinely lost in his expression. ]",
			"MAHITO: \"I AM the truth of the human soul. I have reshaped thousands of them. I understand the soul better than any sorcerer alive.\"",
			"MAHITO: \"So how. HOW. How did a human override their own soul to\xe2\x80\x94\"",
			"[ He disintegrates mid-sentence. Not dramatically. Just... stops. ]",
			"[ And in the silence you realise: he wasn't evil in the way that has an explanation. He was evil in the way that believed it was wisdom. ]",
			"[ That was always going to be harder to fight than power. ]",
		};
		Rewards={ Yen=280000; SoulEssence=1800; SpiritFragments=120; XP=25000 };
		RewardPreview="\xa5280,000 \xb7 1,800 Essence \xb7 120 Frags \xb7 25,000 XP  \xe2\x98\x85 BOSS";
		Lore="Mahito believed humans were cursed spirits waiting to happen. He was almost right.";
	};
	{
		Id=16; Title="Kenjaku's Design"; Subtitle="A thousand-year scheme revealed.";
		EnemyId="kenjaku_geto"; Difficulty="Extreme";
		DiffColor=Color3.fromRGB(255,80,20);
		DialogueBefore={
			"[ Shibuya Station, B5F. The barrier hums at a frequency that feels like pressure behind your eyes. ]",
			"KENJAKU (GETO'S BODY): \"You've survived everything I've arranged for this evening. I'm genuinely impressed.\"",
			"KENJAKU: \"This body belonged to someone who believed in sorcerers' potential to be more. I find that sentiment\xe2\x80\x94 useful. Poetic, even.\"",
			"YOU: \"You're using his face to mock everything he stood for.\"",
			"KENJAKU: \"I'm using his face to advance an evolution that HE would have appreciated, had he understood the full scope. A millennium of patience. Every cursed spirit, every sorcerer, every tragedy tonight \x97 all pieces.\"",
			"KENJAKU: \"And you. You are the most interesting piece I didn't place on this board myself.\"",
			"YOU: \"I'm not a piece.\"",
			"KENJAKU: \"No. You're a wildcard. A variable I didn't model.\" [ Something like genuine delight crosses that stolen face. ] \"Do you know how rare that is? After a thousand years?\"",
			"KENJAKU: \"Those are my absolute favourite.\"",
		};
		DialogueAfter={
			"KENJAKU: \"Impressive restraint. Impressive output. Genuinely impressive.\"",
			"KENJAKU: \"But don't mistake this for a defeat. The Gojo seal is complete. The Culling Game will begin.\"",
			"KENJAKU: \"Every sorcerer reincarnated, every ancient technique re-entering the world, every nation thrown into beautiful, necessary chaos.\"",
			"KENJAKU: \"See you on the other side of history. I do hope you survive to see how it ends.\"",
			"[ The barrier dissolves. Shibuya returns to you. What's left of it. ]",
		};
		Rewards={ Yen=350000; SoulEssence=2200; SpiritFragments=150; XP=30000 };
		RewardPreview="\xa5350,000 \xb7 2,200 Essence \xb7 150 Frags \xb7 30,000 XP  \xe2\x98\x85 BOSS";
		Lore="Kenjaku has worn a thousand faces. Each one a lie. Each one a step toward his goal.";
	};
	{
		Id=17; Title="The King's Shadow"; Subtitle="Two Fingers. Two seconds. Infinite violence.";
		EnemyId="sukuna_early"; Difficulty="Legendary";
		DiffColor=Color3.fromRGB(255,170,40);
		DialogueBefore={
			"[ The air changes. Not like a curse or a sorcerer. Like gravity increased by two percent and every nerve in your body decided to agree on one word: wrong. ]",
			"SUKUNA: \"You've grown considerably since the last time I looked through his eyes.\"",
			"SUKUNA: \"Don't take that as a compliment. I observe insects growing too. It's merely information.\"",
			"YOU: \"Two fingers tonight?\"",
			"SUKUNA: \"You've been counting. Good. Yes. Two. This vessel's control is improving and I find myself\xe2\x80\x94 limited in my recreation lately. Consider this a stretch.\"",
			"SUKUNA: \"I won't use more than two. You are not worth the effort of three. Yet.\"",
			"YOU: \"I'll make you use all twenty.\"",
			"[ A silence that lasts exactly long enough to matter. Then Sukuna smiles with someone else's face. ]",
			"SUKUNA: \"That. Right there. That is the most interesting thing any human has said to me in four hundred years. Say it again.\"",
			"YOU: \"All twenty.\"",
			"SUKUNA: \"Then let's see if you can survive two.\"",
		};
		DialogueAfter={
			"SUKUNA: \"...You forced an adjustment at three minutes and forty seconds. I used 2.4 fingers worth of output. Not three. But more than I intended.\"",
			"SUKUNA: \"That is\xe2\x80\x94 not nothing.\"",
			"YOU: \"I told you.\"",
			"SUKUNA: \"You told me nothing. You made a claim. Tonight you gave it a foundation. There is a difference.\"",
			"SUKUNA: \"Grow. Become something worth twenty. When you do \x97 I will know. And I will find you.\"",
			"[ The presence lifts. The gravity normalises. You breathe. ]",
		};
		Rewards={ Yen=500000; SoulEssence=3000; SpiritFragments=200; XP=40000 };
		RewardPreview="\xa5500,000 \xb7 3,000 Essence \xb7 200 Frags \xb7 40,000 XP  \xe2\x98\x85 LEGENDARY";
		Lore="Even at two fingers, Sukuna is categorically above all other threats.";
	};

	-- ----------------------------------------------
	-- ACT 4: CULLING GAME  (Chapters 18-24)
	-- ----------------------------------------------
	{
		Id=18; Title="Sukuna \xe2\x80\x94 Four Fingers"; Subtitle="The King of Curses flexes.";
		EnemyId="sukuna_partial"; Difficulty="Mythic";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ The Culling Game colony. Colony 1. The sky here feels sealed. ]",
			"SUKUNA: \"You made it here. Past the barriers, past the players, past the early noise of this game.\"",
			"SUKUNA: \"Four fingers. I'll allow that. It's more than you've seen before and less than you deserve, but\xe2\x80\x94\" [ He tilts his head. ] \"\xe2\x80\x94I want to see something first.\"",
			"SUKUNA: \"My rules for this encounter: survive everything I throw, or die. Those are the only two outcomes.\"",
			"YOU: \"I choose a third one.\"",
			"SUKUNA: \"...There is no third option in a fight with me. List your options: survive or die.\"",
			"YOU: \"Win.\"",
			"SUKUNA: \"...\"",
			"SUKUNA: \"...That is not a third option. That is arrogance dressed as tactics.\"",
			"YOU: \"Watch.\"",
		};
		DialogueAfter={
			"SUKUNA: \"A third option.\"",
			"[ He isn't smiling. He's doing something rarer: he's genuinely reassessing. ]",
			"SUKUNA: \"You didn't survive. You didn't merely endure. You countered. Against four fingers.\"",
			"SUKUNA: \"HAHAHA.\" [ The laugh startles birds for three blocks. ] \"HAHAHAHA. I retract what I said. ALL of what I said.\"",
			"SUKUNA: \"You ARE worth my time. You have ALWAYS been worth my time. I was simply slow to see it.\"",
			"SUKUNA: \"Come back when you're ready for ten. And bring that same impossible arrogance.\"",
		};
		Rewards={ Yen=700000; SoulEssence=4000; SpiritFragments=280; XP=55000 };
		RewardPreview="\xa5700,000 \xb7 4,000 Essence \xb7 280 Frags \xb7 55,000 XP  \xe2\x98\x85 MYTHIC";
		Lore="Four fingers Sukuna destroyed a city district as a warmup. You survived.";
	};
	{
		Id=19; Title="Ishigori's Thunder"; Subtitle="An ancient sorcerer reawakened by the Game.";
		EnemyId="ishigori"; Difficulty="Mythic";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ Colony 7. The stones here have been carved with technique marks from four hundred years ago. ]",
			"ISHIGORI: \"FINALLY! I've been in this colony for two weeks and everyone keeps running away! DO YOU KNOW HOW BORING THAT IS?\"",
			"YOU: \"...You've been reincarnated for two weeks and you're bored?\"",
			"ISHIGORI: \"I reincarnated SPECIFICALLY for a worthy fight! Four hundred years sealed away dreaming of a real contest! And I wake up to people running FROM me!\"",
			"ISHIGORI: \"But YOU! You walked in here without hesitation! You ARE what I came back for!\"",
			"YOU: \"Four hundred years is a long time to wait for a fight.\"",
			"ISHIGORI: \"And I would wait four hundred MORE! Now STOP TALKING!\"",
			"ISHIGORI: \"ULTRA CANNON!\"",
		};
		DialogueAfter={
			"ISHIGORI: \"MAGNIFICENT!! GLORIOUS!! BEATEN!! After four hundred years of waiting, BEATEN!!\"",
			"YOU: \"You're... happy about losing?\"",
			"ISHIGORI: \"If I'd won easily, what would it have meant? A fight worth having is worth losing!\"",
			"ISHIGORI: \"I regret nothing! You are EXACTLY what I came back for! This is the best day of my life and also the last one, I think, but WHAT A DAY!\"",
			"[ He's laughing as he disperses. Genuinely laughing. ]",
			"[ You've never watched someone be so happy about their own defeat. You don't entirely know how to feel about it. ]",
		};
		Rewards={ Yen=800000; SoulEssence=4500; SpiritFragments=300; XP=60000 };
		RewardPreview="\xa5800,000 \xb7 4,500 Essence \xb7 300 Frags \xb7 60,000 XP";
		Lore="Ishigori sought only worthy opponents. He found one four centuries too late.";
	};
	{
		Id=20; Title="Yorozu's Absolute"; Subtitle="Sukuna's admirer uses everything.";
		EnemyId="yorozu"; Difficulty="Mythic";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ Colony 10. She's building something from thin air and the quality of her focus is absolute. ]",
			"YOROZU: \"You. You carry Ryomen-sama's energy. Not borrowed \x97 absorbed. As if he chose to leave it on you.\"",
			"YOU: \"We've met.\"",
			"YOROZU: \"I know. That's why I don't like you.\"",
			"YOROZU: \"Construction. The technique that builds anything from any material, given sufficient understanding. I have built shelters, weapons, armour, chains and cages from nothing.\"",
			"YOROZU: \"I will build your defeat from the materials of your own technique.\"",
			"YOU: \"Construction can be torn down.\"",
			"YOROZU: \"Not mine. Nothing I have built has ever been destroyed by an outside force.\"",
			"YOU: \"First time for everything.\"",
			"YOROZU: \"...You have exactly his arrogance. I find that infuriating. Begin.\"",
		};
		DialogueAfter={
			"YOROZU: \"...You tore it apart. You found the seam I didn't know was there.\"",
			"YOU: \"Everything has a seam.\"",
			"YOROZU: \"I've been building for three hundred years and I never found one. And you found it in four minutes.\"",
			"[ A long pause. Something shifts in her expression. ]",
			"YOROZU: \"Ryomen-sama chose wisely. Whatever that means for the rest of us.\"",
			"[ She disperses. The half-built structure beside her collapses into dust. ]",
		};
		Rewards={ Yen=900000; SoulEssence=5000; SpiritFragments=330; XP=65000 };
		RewardPreview="\xa5900,000 \xb7 5,000 Essence \xb7 330 Frags \xb7 65,000 XP";
		Lore="Yorozu's love for Sukuna was the only thing stronger than her technique. Almost.";
	};
	{
		Id=21; Title="Hakari's Jackpot"; Subtitle="The gambler's odds turn against him.";
		EnemyId="hakari"; Difficulty="Very Hard";
		DiffColor=Color3.fromRGB(180,80,255);
		DialogueBefore={
			"[ A pachinko parlour in the game zone. Hakari is playing the machine. He doesn't look up. ]",
			"HAKARI: \"Three more spins. I'm on a run.\"",
			"YOU: \"We're supposed to be\xe2\x80\x94\"",
			"HAKARI: \"I know. Three more spins.\" [ Clatter, lights, music. ] \"Okay, that's me. What do you want?\"",
			"YOU: \"I need to get through this colony.\"",
			"HAKARI: \"Can't let you do that without a fight. My technique only works when the stakes are real. How about this: we fight, and if I go dry, you get to pass.\"",
			"YOU: \"What does 'go dry' mean?\"",
			"HAKARI: \"My Idle Death Gamble hits jackpot, I'm invincible. The cursed energy regenerates faster than anything can drain it. But when the jackpot streak ends, I'm normal again.\"",
			"HAKARI: \"Survive long enough and the luck runs out. Simple.\"",
			"YOU: \"I don't rely on luck.\"",
			"HAKARI: \"I don't rely on it either. I CONSTRUCT it. Come on, let's go.\"",
		};
		DialogueAfter={
			"HAKARI: \"HAHAHAHAHA. I went DRY! On the FOURTH run! That has happened to me ONCE before and I was fighting three people at the time!\"",
			"YOU: \"I kept you burning energy on corners. Forced the streak.\"",
			"HAKARI: \"I KNOW what you did and I respect it so much! You played the game, not the person. That's rare.\"",
			"HAKARI: \"Fine. You pass. And hey \x97\" [ He grins. ] \"\x97 when this is over, you want to run a real job together? I think your brain and my luck would be terrifying.\"",
		};
		Rewards={ Yen=600000; SoulEssence=3500; SpiritFragments=240; XP=48000 };
		RewardPreview="\xa5600,000 \xb7 3,500 Essence \xb7 240 Frags \xb7 48,000 XP";
		Lore="Hakari Kinji operates on the boundary between insane and invincible.";
	};
	{
		Id=22; Title="Angel's Decree"; Subtitle="A heavenly sorcerer judges your worth.";
		EnemyId="angel_hana"; Difficulty="Extreme";
		DiffColor=Color3.fromRGB(255,220,0);
		DialogueBefore={
			"[ The centre of Colony 11. She's hovering. Not dramatically \x97 just because that's apparently where her feet prefer to be. ]",
			"ANGEL: \"Halt. The stench of the King of Curses surrounds you like a second skin. You have been in close contact with Ryomen Sukuna.\"",
			"YOU: \"He's been\xe2\x80\x94 it's complicated.\"",
			"ANGEL: \"It is not complicated. Contamination by the King of Curses is sufficient grounds for elimination. My mission preceded the Culling Game by a thousand years.\"",
			"ANGEL: \"Jacob's Ladder eliminates any cursed technique. Any. I have tested this claim across centuries of reincarnations.\"",
			"YOU: \"Even mine?\"",
			"ANGEL: \"Especially yours, which carries traces of the King's own technique signature.\"",
			"YOU: \"Then you'd better be ready for what happens after it fails.\"",
			"ANGEL: \"It has never failed.\"",
			"YOU: \"First time for everything.\"",
		};
		DialogueAfter={
			"ANGEL: \"...You resisted Jacob's Ladder. That is\xe2\x80\x94 I have no framework for that outcome.\"",
			"YOU: \"Maybe your framework is wrong.\"",
			"ANGEL: \"...\" [ She descends to the ground for the first time, slowly. ] \"My mission has been clear for a thousand years. I have never questioned its premises.\"",
			"ANGEL: \"You have given me reason to question one premise. That is\xe2\x80\x94 new.\"",
			"ANGEL: \"I will observe you further before passing judgment. This is not mercy. This is methodology.\"",
			"[ But there's something behind her eyes that looks, just slightly, like wonder. ]",
		};
		Rewards={ Yen=650000; SoulEssence=3800; SpiritFragments=260; XP=52000 };
		RewardPreview="\xa5650,000 \xb7 3,800 Essence \xb7 260 Frags \xb7 52,000 XP";
		Lore="Angel came to judge the modern era. The modern era judged back.";
	};
	{
		Id=23; Title="Takaba's Comedy"; Subtitle="A comedian who can make anything real.";
		EnemyId="takaba"; Difficulty="Extreme";
		DiffColor=Color3.fromRGB(255,220,0);
		DialogueBefore={
			"[ Colony 8. Something deeply wrong is happening: the laws of physics are negotiating with a man in a tracksuit. ]",
			"TAKABA: \"HEY! Another player! Is this a fight? Can we make it a fight?\"",
			"YOU: \"What are you doing right now?\"",
			"TAKABA: \"I thought it would be funny if the floor was made of water. And now it is!\" [ He gestures to the water floor. ] \"That's basically my whole deal.\"",
			"YOU: \"Your technique is whatever you find funny.\"",
			"TAKABA: \"NO LIMITS! That's the scary part, right? Infinite comedic potential! Everything is funnier with more stakes!\"",
			"YOU: \"That is objectively terrifying.\"",
			"TAKABA: \"HA! SEE? You get it! That IS funny! The most terrifying things are always the funniest!\"",
			"TAKABA: \"Okay, here we go \x97 what if you couldn't tell which version of me was real\xe2\x80\x94\"",
			"[ There are now seven of him. ]",
		};
		DialogueAfter={
			"TAKABA: \"Okay. Okay. You know what's actually really funny?\"",
			"YOU: \"What.\"",
			"TAKABA: \"Losing! To someone who played it completely straight the entire time! I threw everything and you just\xe2\x80\x94 you just didn't find any of it funny! That negated it!\"",
			"TAKABA: \"That might be the funniest thing that's ever happened to me!\"",
			"YOU: \"You're laughing about your own loss.\"",
			"TAKABA: \"It's HILARIOUS! You're like a comedy straight-man who manifested as a weapon! Do you know how rare that is?\"",
			"TAKABA: \"Come find me when this is all over. I think we'd be incredible friends. Or at least a really good duo.\"",
		};
		Rewards={ Yen=620000; SoulEssence=3600; SpiritFragments=245; XP=50000 };
		RewardPreview="\xa5620,000 \xb7 3,600 Essence \xb7 245 Frags \xb7 50,000 XP";
		Lore="Takaba's power is incomprehensible because it refuses to be comprehended.";
	};
	{
		Id=24; Title="Kashimo's Hunt"; Subtitle="The Thunder God seeks Sukuna.";
		EnemyId="kashimo"; Difficulty="Mythic";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ The final colony gate. He's sitting on the remnants of a wall, looking at his hands with an expression you can't read. ]",
			"KASHIMO: \"You. You carry the mark of something that's fought Sukuna and hasn't been erased yet.\"",
			"YOU: \"A few times.\"",
			"KASHIMO: \"I reincarnated four hundred and nineteen times to find a worthy fight. Four hundred and nineteen lifetimes, each one ended deliberately to roll the dice again.\"",
			"KASHIMO: \"And I still haven't found what I came here for. Sukuna. The original. The only one I've ever wanted.\"",
			"YOU: \"You'll have to get past me first.\"",
			"KASHIMO: \"Good.\" [ He stands. Lightning arcs between his fingers without effort. ] \"I needed a real fight before the real fight. Something to remind me what this body can do.\"",
			"KASHIMO: \"Genju Fission. Everything becomes lightning. Everything becomes electricity and force and the purest expression of what it means to want something more than you want to survive.\"",
			"YOU: \"Then show me.\"",
			"KASHIMO: \"I was hoping you'd say that.\"",
		};
		DialogueAfter={
			"[ The lightning fades. Kashimo is breathing harder than he's probably ever breathed. ]",
			"KASHIMO: \"...Incredible. I haven't been pushed like that since\xe2\x80\x94 I don't think I've ever been pushed like that.\"",
			"YOU: \"You held back.\"",
			"KASHIMO: \"A little. Instinct. I'm saving the full output for Sukuna.\" [ He looks at you differently now. ] \"Tell me honestly. How strong is he?\"",
			"YOU: \"Stronger than anything I've described.\"",
			"KASHIMO: \"Good.\" [ A pause. ] \"Is it possible to kill him?\"",
			"YOU: \"Everything's possible.\"",
			"KASHIMO: \"Ha. I'll hold you to that.\" [ He steps aside. ] \"Go. One of us needs to see how this ends.\"",
		};
		Rewards={ Yen=1000000; SoulEssence=6000; SpiritFragments=400; XP=75000 };
		RewardPreview="\xa51,000,000 \xb7 6,000 Essence \xb7 400 Frags \xb7 75,000 XP  \xe2\x98\x85 MYTHIC";
		Lore="Kashimo reincarnated hundreds of times just to find a worthy fight. He found one.";
	};

	-- ----------------------------------------------
	-- ACT 5: THE FINAL BATTLE  (Chapters 25-30)
	-- ----------------------------------------------
	{
		Id=25; Title="Kenjaku's True Face"; Subtitle="A thousand years of scheming ends here.";
		EnemyId="kenjaku_final"; Difficulty="Mythic";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ Somewhere outside the Culling Game. Somewhere between what was planned and what actually happened. ]",
			"KENJAKU: \"Here we are at last. All my pieces in position. All my centuries of labour, compounded.\"",
			"KENJAKU: \"Do you know what it feels like to work toward a single goal for a thousand years? Every life a stepping stone. Every body a tool.\"",
			"KENJAKU: \"I have worn emperors, scholars, criminals, saints. I have watched the world be born and die in miniature a dozen times.\"",
			"YOU: \"And now it ends.\"",
			"KENJAKU: \"Hahahaha! YES! That's the spirit! Every sorcerer who's ever confronted me has tried to be solemn about it. You just say it like a fact!\"",
			"KENJAKU: \"That is precisely why you're the most interesting variable I've ever failed to model.\"",
			"KENJAKU: \"Come on then. Let's find out if a thousand years of planning is worth one sorcerer's resolve.\"",
		};
		DialogueAfter={
			"KENJAKU: \"A thousand years... concluded. By a single sorcerer who refused to be a piece.\"",
			"[ He's still. For the first time in a thousand years, he's genuinely still. ]",
			"KENJAKU: \"I... actually feel satisfied. Not defeated. Satisfied.\"",
			"KENJAKU: \"The evolution I sought\xe2\x80\x94 perhaps it was always going to come through resistance rather than design.\"",
			"KENJAKU: \"How... unexpected. How entirely, perfectly unexpected.\"",
			"[ He dissolves. A thousand years of plans unravel in silence. The world does not become what he intended. ]",
			"[ It becomes something he didn't model. ]",
			"[ Something better. ]",
		};
		Rewards={ Yen=1500000; SoulEssence=8000; SpiritFragments=550; XP=100000 };
		RewardPreview="\xa51,500,000 \xb7 8,000 Essence \xb7 550 Frags \xb7 100,000 XP  \xe2\x98\x85 BOSS";
		Lore="Kenjaku's ambition outlived empires. Your will outlived his ambition.";
	};
	{
		Id=26; Title="Sukuna \xe2\x80\x94 Ten Fingers"; Subtitle="The King's patience ends.";
		EnemyId="sukuna_10f"; Difficulty="Mythic";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ Ten fingers. You can feel all ten from two streets away. The air has weight. ]",
			"SUKUNA: \"You promised me this moment. At two fingers, in the rain, in a parking structure. Do you remember?\"",
			"YOU: \"All twenty. That's what I said.\"",
			"SUKUNA: \"And you've built toward it. I've watched. Every fight, every upgrade, every scar. All of it a ladder to this point.\"",
			"SUKUNA: \"Ten fingers. I will not hold back from this point. I want to be clear about that.\"",
			"SUKUNA: \"Not out of respect \x97 though I am granting you something close to it. Out of curiosity. I want to know where your ceiling actually is.\"",
			"YOU: \"I've been waiting for this too.\"",
			"SUKUNA: \"Good. Open \x97 Cleave.\"",
		};
		DialogueAfter={
			"SUKUNA: \"...You survived Cleave. At ten fingers. Direct application.\"",
			"[ He looks at his own hand. Then at you. ]",
			"SUKUNA: \"That should not be possible. I have killed Special Grade sorcerers with a fraction of that output.\"",
			"SUKUNA: \"And yet here you stand. Breathing. Bleeding, but breathing.\"",
			"SUKUNA: \"Interesting. Genuinely, structurally interesting.\" [ A pause. ] \"I am curious what your actual limit is. I have not been curious about a human in four centuries.\"",
			"SUKUNA: \"Come back when you're ready for the real thing. I will be waiting.\"",
		};
		Rewards={ Yen=2000000; SoulEssence=10000; SpiritFragments=700; XP=130000 };
		RewardPreview="\xa52,000,000 \xb7 10,000 Essence \xb7 700 Frags \xb7 130,000 XP  \xe2\x98\x85 MYTHIC";
		Lore="Ten fingers Sukuna is not fighting you. He's studying you.";
	};
	{
		Id=27; Title="Sukuna \xe2\x80\x94 Fifteen Fingers"; Subtitle="The four-armed devil unleashes Shrine.";
		EnemyId="sukuna_15f"; Difficulty="Mythic";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ Fifteen fingers. Four arms now. The second face watches you from behind. You can feel both of them thinking. ]",
			"SUKUNA: \"You return. Stronger. More settled. Like you've made peace with the possibility of dying here.\"",
			"YOU: \"I've made peace with the fact that I won't.\"",
			"SUKUNA: \"Hoh. That's new.\" [ The four arms flex. ] \"Fifteen fingers. And for the first time since I was last whole... I'll use Shrine. The real one.\"",
			"SUKUNA: \"Dismantle and Cleave. Two techniques from a single innate technique. The pinnacle of cursed technique application. No living sorcerer has seen both in the same encounter and survived.\"",
			"YOU: \"Then I'll be the first.\"",
			"SUKUNA: \"You have the eyes of someone who actually believes that. Do you know how rare that is?\"",
			"SUKUNA: \"FASCINATING. Let us find out if belief is sufficient.\"",
		};
		DialogueAfter={
			"SUKUNA: \"Shrine. Reduced. By a human.\"",
			"[ Both faces are looking at you now. Four eyes. And in all four, the same expression: recalculation. ]",
			"SUKUNA: \"I said at two fingers that you were interesting. At four fingers that you were worth my time. At ten that you had no ceiling I could identify.\"",
			"SUKUNA: \"At fifteen\xe2\x80\x94\" [ He pauses for a long moment. ] \"\xe2\x80\x94I have underestimated you. For the last time.\"",
			"SUKUNA: \"Twenty fingers. That's where this ends. And when we reach it \x97 no games. No curiosity. Everything.\"",
			"YOU: \"I'll be ready.\"",
			"SUKUNA: \"I know. That's what frightens me.\"",
		};
		Rewards={ Yen=2500000; SoulEssence=13000; SpiritFragments=900; XP=160000 };
		RewardPreview="\xa52,500,000 \xb7 13,000 Essence \xb7 900 Frags \xb7 160,000 XP  \xe2\x98\x85 MYTHIC";
		Lore="Shrine is the pinnacle of Sukuna's technique. You survived the pinnacle.";
	};
	{
		Id=28; Title="Sukuna \xe2\x80\x94 Twenty Fingers"; Subtitle="The complete King of Curses.";
		EnemyId="sukuna_20f"; Difficulty="TRANSCENDENT";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ Twenty fingers. Four arms, two faces, and the full weight of a thousand years of being the apex of everything. ]",
			"[ No one says anything for a moment. The air is too dense with cursed energy for words. ]",
			"SUKUNA: \"This is what I am. Not reduced, not partial, not constrained by a vessel's limits. This is the original. Ryomen Sukuna.\"",
			"SUKUNA: \"Four arms. Two faces. The beginning and the end of all cursed energy. Every cursed spirit in the world is a footnote to what I represent.\"",
			"SUKUNA: \"And you stand before it. Alone. Knowing full well what I am.\"",
			"YOU: \"I know exactly what you are.\"",
			"SUKUNA: \"Do you.\"",
			"YOU: \"The last obstacle.\"",
			"[ Both faces smile. Not cruelty. Not contempt. Something older than both: genuine anticipation. ]",
			"SUKUNA: \"Then let us find out if the apex of humanity can touch the apex of curses. Show me everything.\"",
		};
		DialogueAfter={
			"[ The cursed energy dissipates. Twenty fingers' worth of power, spent. ]",
			"[ Sukuna is on one knee. For the first time in recorded history, Ryomen Sukuna is on one knee. ]",
			"SUKUNA: \"...I will remember this fight. In whatever comes after this.\"",
			"SUKUNA: \"You did not defeat me. You proved something far more valuable.\"",
			"YOU: \"What did I prove?\"",
			"SUKUNA: \"That humans... evolve. That the ceiling I set four centuries ago is not the ceiling.\"",
			"SUKUNA: \"That somewhere in the gap between what I am and what you became... humanity grew past its own definition.\"",
			"SUKUNA: \"Past me.\"",
			"[ A long silence. ]",
			"SUKUNA: \"Well fought. Sorcerer.\"",
		};
		Rewards={ Yen=5000000; SoulEssence=25000; SpiritFragments=2000; XP=300000 };
		RewardPreview="\xa55,000,000 \xb7 25,000 Essence \xb7 2,000 Frags \xb7 300,000 XP  \xe2\x98\x85 BOSS";
		Lore="Twenty fingers. The complete King of Curses. And you still stood up.";
	};
	{
		Id=29; Title="Sukuna in Megumi"; Subtitle="The King wears a stolen face.";
		EnemyId="sukuna_megumi"; Difficulty="TRANSCENDENT";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ Megumi's face. Sukuna's eyes. The worst configuration possible. ]",
			"[ You've known Megumi long enough to see the difference in a single glance. Everything is off: the stillness, the weight behind the eyes, the way he stands like he owns the ground. ]",
			"SUKUNA (MEGUMI): \"The Ten Shadows Technique. Every shikigami this body ever tamed. His entire history of technique \x97 all mine now.\"",
			"SUKUNA (MEGUMI): \"Mahoraga adapted and fell to me. The strongest shikigami in the Fushiguro line, conquered in the span of a single battle. Wasn't he a friend of yours?\"",
			"YOU: \"Megumi is in there. I know he is.\"",
			"SUKUNA (MEGUMI): \"His soul is present, yes. Observing. Would you like to know what he thinks about this situation?\"",
			"YOU: \"Give him back.\"",
			"SUKUNA (MEGUMI): \"No. But I'll pass along your request with the contempt it deserves.\"",
			"SUKUNA (MEGUMI): \"Divine General \xe2\x80\x94 Mahoraga.\"",
		};
		DialogueAfter={
			"SUKUNA (MEGUMI): \"...Mahoraga adapted to your technique's rhythm. That shikigami has never adapted twice to the same person in the same encounter. And yet.\"",
			"SUKUNA (MEGUMI): \"How did you make it adapt to something it had already adjusted for?\"",
			"YOU: \"I changed. Mid-fight. I stopped being what it had already seen.\"",
			"SUKUNA (MEGUMI): \"...\" [ The longest pause. ] \"Megumi would have wanted to see that.\"",
			"[ Something flickers in those eyes. Something that isn't Sukuna. ]",
			"[ Just for a moment \x97 just one moment \x97 the posture changes. ]",
			"[ And then it's gone. ]",
			"[ But it was there. ]",
		};
		Rewards={ Yen=7000000; SoulEssence=35000; SpiritFragments=3000; XP=450000 };
		RewardPreview="\xa57,000,000 \xb7 35,000 Essence \xb7 3,000 Frags \xb7 450,000 XP  \xe2\x98\x85 BOSS";
		Lore="There is no greater cruelty than being forced to fight a friend's stolen face.";
	};
	{
		Id=30; Title="FINAL: King of Curses"; Subtitle="The origin of all evil. The end of everything.";
		EnemyId="sukuna_final"; Difficulty="MYTHIC";
		DiffColor=Color3.fromRGB(255,50,50);
		DialogueBefore={
			"[ A silence falls over all of existence. ]",
			"[ Not the silence of distance or separation. The silence of an ending that's been building for a thousand years. ]",
			"SUKUNA: \"Here we stand. At the end of the story.\"",
			"SUKUNA: \"Every sorcerer who died. Every battle fought. Every life spent becoming what you needed to be. All of it compressed into this moment, between you and me.\"",
			"SUKUNA: \"I am Ryomen Sukuna. I have never lost. I have never been matched. In a thousand years of history, nothing has been able to touch the answer to the question: what is the strongest?\"",
			"SUKUNA: \"I am the answer.\"",
			"YOU: \"There's always a first time.\"",
			"SUKUNA: \"HAHAHAHAHA \x97 YES!!! THAT! That right there!\"",
			"[ He's laughing. Actually laughing. The kind of laugh that shakes the air. ]",
			"SUKUNA: \"A thousand years, and no one has ever said it like that. Like it's just a FACT waiting to happen!\"",
			"SUKUNA: \"Come then, sorcerer. Show me everything you have built. Every scar. Every technique. Every impossible thing you've survived.\"",
			"SUKUNA: \"Show me if you can kill a god.\"",
		};
		DialogueAfter={
			"[ The cursed realm shatters. Every accumulated curse disperses. The weight of a thousand years lifts from the air all at once. ]",
			"[ Sukuna is falling. Slowly. Like something that has forgotten how to hold itself up. ]",
			"SUKUNA: \"...I see. So this is what losing feels like.\"",
			"[ He doesn't sound angry. He sounds\xe2\x80\x94 for the first time in recorded history\xe2\x80\x94 at rest. ]",
			"SUKUNA: \"After a thousand years... I finally understand why Gojo smiled.\"",
			"YOU: \"What do you mean?\"",
			"SUKUNA: \"He smiled at the end too. When he saw that someone had grown past him. When he realised it was never about being the strongest.\xe2\x80\x94\"",
			"SUKUNA: \"\xe2\x80\x94It was about the ones who kept coming. The ones who refused to accept the ceiling.\"",
			"SUKUNA: \"It was about you. People like you.\"",
			"YOU: \"It's over.\"",
			"SUKUNA: \"Yes. It is. Well done.\"",
			"[ He closes both sets of eyes. ]",
			"[ An eternal silence. ]",
			"[ And then \xe2\x80\x94 light. ]",
			"",
			"\xe2\x98\x85  YOU HAVE COMPLETED SOUL SURGE  \xe2\x98\x85",
			"The King of Curses has fallen. The world breathes again.",
			"And somewhere, in the space between what was and what will be, someone is smiling.",
		};
		Rewards={ Yen=10000000; SoulEssence=50000; SpiritFragments=5000; XP=999999 };
		RewardPreview="\xa510,000,000 \xb7 50,000 Essence \xb7 5,000 Frags \xb7 \xe2\x98\x85 STORY COMPLETE";
		Lore="Ryomen Sukuna \x97 King of Curses. The greatest evil in history. Defeated by the greatest will in history.";
	};
}

StoryConfig.TotalChapters = #StoryConfig.Chapters

function StoryConfig.GetChapter(id)
	for _, ch in ipairs(StoryConfig.Chapters) do
		if ch.Id == id then return ch end
	end
	return nil
end

return StoryConfig
