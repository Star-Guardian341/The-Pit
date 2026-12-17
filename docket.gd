extends RefCounted

const CRIMES = [
	"Stole three loaves from the abbey.",
	"Insulted the king’s horse in verse.",
	"Practiced medicine without a writ.",
	"Murdered six travelling merchants.",
	"Sold a map of the city gates to the enemy.",
	"Stole grain to feed a starving family.",
	"Framed a neighbour for witchcraft.",
	"Attempted to teach a chicken to read.",
	"Poisoned a village well.",
	"Forged pardons for condemned rebels.",
	"Set fire to a crowded workhouse.",
	"Smuggled plague victims past the watch.",
	"Passed brass coins as royal gold.",
	"Opened the granary during a famine.",
	"Gave sanctuary to a fugitive.",
	"Raised an army of eleven unlicensed ducks.",
	"Robbed the dead on the battlefield.",
	"Cut the ropes of a crowded ferry.",
	"Sold false relics to the dying.",
	"Buried a stranger without paying the tithe.",
	"Refused to hang a deserter.",
	"Drowned the tax collector’s ledgers.",
	"Led a mutiny against a brutal captain.",
	"Extorted silver from war widows.",
	"Ransomed a child back to her mother.",
	"Declared Tuesday independent of the Crown."
]
const EVIDENCE = [
	["The sole witness owes the accused a considerable sum.",0.32],
	["Two watchmen agree on the face, but give different dates.",0.58],
	["The accused confessed after three nights on the rack.",0.37],
	["A signed confession was delivered before the arrest.",0.87],
	["The alleged victim appeared alive in court this morning.",0.04],
	["Three strangers named the accused independently.",0.93],
	["The accuser withdrew the charge. The Crown restored it.",0.34],
	["The accused claims to have acted under threat of death.",0.79],
	["A sibling took the blame. Both have matching scars.",0.48],
	["The arresting officer collects a bounty for every conviction.",0.42],
	["A sealed letter from the abbess confirms the alibi.",0.09],
	["The accused returned voluntarily to stand trial.",0.67],
	["The clerk admits he copied the name from another case.",0.02]
]
const LINES = {
	"Cowardly":["Please! I’ll do anything! Anything!","Is there a smaller pit?","I can pay. Give me a day. An hour!"],
	"Arrogant":["Do you know who my father is?","This court smells of damp and peasants.","My boots cost more than your throne."],
	"Remorseful":["I have no excuse for what I’ve done.","Tell my sister I am sorry.","Let me live long enough to put it right."],
	"Defiant":["Your kingdom will burn before I beg.","I’ll see you at the bottom, judge.","Take off these irons and ask me again."],
	"Confused":["Was I meant to bring my own witness?","I was told this was the queue for soup.","Which one of you is the magistrate?"]
}
var rng = RandomNumberGenerator.new()
func pick(items):
	return items[rng.randi_range(0,items.size()-1)]

func make(id):
	rng.seed = id
	var female = rng.randf()<0.5
	var first = pick(["Ada","Rowan","Edith","Maud","Sabine","Agnes","Ysabel","Mara","Elspeth","Brigid"] if female else ["Alaric","Edwin","Bram","Cedric","Osric","Silas","Matthias","Odo","Wulfric","Hugh"])
	var mood = pick(LINES.keys())
	var note = pick(EVIDENCE)
	var charges = []
	var count = pick([1,1,2,2,3,3,4,5])
	while charges.size()<count:
		var item = pick(CRIMES)
		if item not in charges: charges.append(item)
	var line = pick(LINES[mood])
	if CRIMES[7] in charges and mood=="Confused": line = "Why is the chicken a witness?"
	return {
		"id":id,"name":first+" "+pick(["Thorn","Graves","Blackwell","Ash","Vale","Crowe","Fox","Holt","Fenn","Morrow","Frost","Rook","Marsh"]),
		"sex":"Female" if female else "Male","age":rng.randi_range(18,80),
		"job":pick(["Farmer","Knight","Merchant","Noble","Gravedigger","Baker","Midwife","Tanner","Clerk","Rat catcher","Miller","Poet","Scribe"]),
		"body":rng.randi_range(0,3),"mood":mood,"line":line,
		"history":pick(["First offender","Repeat offender"]),"charges":charges,
		"note":note[0],"guilty":rng.randf()<note[1],"hair":pick(["472820","9f512c","ce9957","2d2123","847674"]),
		"skin":pick(["da996a","bd7850","975536","ebb589"]),"style":rng.randi_range(0,2),
		"beard":not female and rng.randf()<0.65,"scar":rng.randf()<0.4,
		"cloth":pick(["ab6740","76868a","9e8459","88716a","8e5140","657859"])
	}
