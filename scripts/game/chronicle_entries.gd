extends RefCounted
## Narrative unlocked by reaching a region, not by simulated inspection.
## Stable IDs belong to permanent meta story_flags, not individual runs.
const ENTRIES := [
 {"id":"chronicle_catacombs", "room":0,
  "en_title":"I  ·  THE UNBURIED", "ru_title":"I  ·  НЕПОХОРОНЕННЫЕ",
  "en":"The first graves were sealed from the inside. Their keepers feared that a name forgotten by the living would vanish forever.\n\nSo they bound the last moments of the dead to stone. The voices remained; the people did not. Now every opened grave calls another echo to arms.",
  "ru":"Первые могилы запечатывали изнутри. Их хранители боялись, что имя, забытое живыми, исчезнет навсегда.\n\nОни привязали последние мгновения мёртвых к камню. Голоса остались; сами люди — нет. Теперь каждая открытая могила зовёт в бой ещё одно эхо."},
 {"id":"chronicle_temple", "room":3,
  "en_title":"II  ·  THE KEEPERS' VOW", "ru_title":"II  ·  ОБЕТ ХРАНИТЕЛЕЙ",
  "en":"In the temple, remembrance became a rite. The keepers promised that no soul would be lost, then taught the bells to summon the same moments again and again.\n\nEach return weakened the boundary. Those who questioned the rite were made its guardians, unable to leave the halls they once defended.",
  "ru":"В храме память стала обрядом. Хранители поклялись не потерять ни одной души и научили колокола снова и снова призывать одни и те же мгновения.\n\nКаждое возвращение истончало границу. Тех, кто усомнился в обряде, сделали его стражами: теперь им не покинуть залы, которые они когда-то защищали."},
 {"id":"chronicle_abyss", "room":6,
  "en_title":"III  ·  THE BROKEN RECORD", "ru_title":"III  ·  РАЗОРВАННАЯ ЗАПИСЬ",
  "en":"The abyss is not a place beneath the world. It is the wound left when the keepers tried to erase a memory without releasing the one who made it.\n\nBroken echoes wander there without a beginning or an end. Your own recordings still know how to fight, but none can tell you what you have forgotten.",
  "ru":"Бездна — не место под землёй. Это рана, оставшаяся после того, как хранители попытались стереть память, не отпустив того, кому она принадлежала.\n\nРазорванные эха блуждают здесь без начала и конца. Твои собственные записи ещё помнят, как сражаться, но ни одна не скажет, что ты забыл."},
 {"id":"chronicle_citadel", "room":9,
  "en_title":"IV  ·  THE CROWN AND THE DOOR", "ru_title":"IV  ·  КОРОНА И ДВЕРЬ",
  "en":"The Hollow King took the crown to hold the wound shut. Every death fed the seal; every return gave the dead another moment of borrowed time.\n\nNow the seal fails, and the throne offers no painless answer. Keep watch over the door, or break the cycle and let the dead go.",
  "ru":"Пустой Король принял корону, чтобы удержать рану закрытой. Каждая смерть питала печать; каждое возвращение дарило мёртвым ещё мгновение взаймы.\n\nТеперь печать слабеет, а у трона нет безболезненного ответа. Остаться на страже двери — или разорвать цикл и отпустить мёртвых."},
]

static func unlock_through(flags: Dictionary, room: int) -> void:
 for entry in ENTRIES:
  if room >= entry.room: flags[entry.id] = true

static func is_unlocked(flags: Dictionary, entry: Dictionary) -> bool:
 var value = flags.get(entry.id, false)
 return value is bool and value
