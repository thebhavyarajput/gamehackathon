extends RefCounted

const NAMES := ["Saltwater Quay", "Cinder Station", "The Glass Orchard", "Beacon Nine","The Tenements","Borrowed Market","Reverse Tideworks","Dry Dock Seven"]
const COLORS := ["68e4ee", "ffac69", "91e6aa", "ffdc8a","ffc277","fb85be","56e4dc","a3bcff"]
const INTRO := [
	["01   /   LOW TIDE", "Every morning at 04:17, the ferry horn wakes you. Every morning, the harbour is empty.\n\nTonight a girl in a yellow coat beats you to it. She blows three notes through her fists.\n\n“I’ve been practising,” she says. “In case she comes back.”"],
	["AREN   /   ENGINEER", "You know how to restart a dead pump in the dark. You know the smell of a wire about to burn. You can’t remember who used to sleep in the other bed.\n\nIn your own handwriting, inside your cuff, six words.\n\nASK THE GIRL ABOUT THE PHOTO."]
]
const TAPE := [
	["02   /   THE CROSSING", "The recorder sticks. You tap the side twice, without thinking. A woman laughs.\n\n“Still doing that? One day you’ll have to buy another one.”\n\nAren knows the laugh before he knows the name. Isha. His older sister. Captain of the night ferry."],
	["04:15:30   /   CHANNEL NINE", "ISHA   “The return channel’s silting up. I’ll need the sea gate.”\n\nAREN   “The cooling line runs under it. If I open it, the east lab burns.”\n\nISHA   “Then find me another way.”\n\nA click. Ninety seconds of water. Your voice again.\n\n“Doctor, take the whole night. Start with me.”"],
	["THE CITY’S SECOND MAP", "The pillar unfolds a tram timetable. A time stamp flashes. Eleven years have passed outside. This street is a reconstruction. You are seeing everyone at the age they were that night. Three districts were cut from the city’s memory. Each still holds a piece of the ferry’s last transmission.\n\nRide to them in any order. Follow the lit terminals. Look for a small gold light off each main path. Someone left a private message there."]
]
# Each district has three pieces of physical evidence, a control station, and a private recording.
const CASES := [
	{
	"arrival":"Mira used to count the boats from the roof of the ticket office. Tonight the water is full of lights and there isn’t a single hull.\n\nThree instruments still work along the quay. Recover the ferry’s call sign, then send it from the pier.",
	"sites":[
	["Ticket window", "A strip of paper curls out of the machine. Sixty-three passenger fares. One crew pass.\n\nOn the back, Mira has drawn three little bells. Under the first she’s written SMALL, because she didn’t know how to spell QUIET."],
	["Bell buoy", "The big bell is split. Someone has welded a spoon inside the crack. You strike it with a knuckle. A great ugly note rolls across the water.\n\nThe harbour keeper’s log reads “Large bell on the second beat. Captain complains it sounds like a saucepan.”"],
	["Painted seawall", "Beneath the high-water mark, a handprint in yellow paint. The brass key from the photo fits a toy signal box here. It was never connected to the floodgate.\n\nThe final bell is as small as the first. You can still hear Mira practising."]],
	"console":"Pier bell", "question":"Which call will bring up the ferry’s final position?",
	"answers":["Small • small • large", "Small • large • small", "Large • small • large"], "answer":1,
	"hint":"Read the drawing at the ticket window and the keeper’s note on the buoy. The first and last notes match.",
	"reveal":"Three lights answer from the bottom of the harbour. Then sixty more.\n\nISHA   “All passengers ashore at the service steps. I’m taking her back out. There’s a guard on the east platform waving both arms.”\n\nThe ferry had already made it across.",
	"secret":["A tin lunchbox", "A tiny recording plays from inside the lid.\n\nMIRA   “If I tell them I played with the key, they’ll say I did it. Will you tell them it was only a toy? You have to say it where everybody can hear.”"],
	"person":"Mira","role":"child","request":"Clear Mira’s name in public","other":"Keep her voice private",
	"reply":"“Can I have the key back then? I want to show the little ones how it works.”",
	"decline":"You give her the key. She puts it in her pocket and keeps one hand there."
	},
	{
	"arrival":"A train idles behind the barrier. Its doors have been trying to close for eleven years. Open. Close. Open.\n\nFind out which line the last train actually took. The signal cabin controls the points.",
	"sites":[
	["Platform clock", "The clock stopped at 04:16. Beneath the glass, a transfer ticket reads “Last eastbound train • 04:14”.\n\nOne minute before the second blast, the train was already gone."],
	["Switch lever", "The handle has two positions. The white line runs to the sealed lab. The amber line bends down to the water.\n\nThere is blood under the amber stop and a strip of rust-orange cloth."],
	["Dispatch telephone", "DISPATCH   “Confirm the train’s at the pier.”\n\nKABIR   “I turned the points myself. Sixty-three aboard. I’m still on the platform. I can hear somebody behind the lab door.”\n\nHe puts the receiver down gently. The line stays open."]],
	"console":"Signal cabin", "question":"Reconstruct the train movement at 04:14.",
	"answers":["Hold the train at the platform", "White line to the lab", "Amber line to the pier"], "answer":2,
	"hint":"The train left before the clock stopped. Match the destination in the telephone call to the colour on the switch.",
	"reveal":"The empty train slides clear. The telephone picks up a blast of wind.\n\nKABIR   “I locked that door. I thought the room was empty. She came back for me, and I made her wait while I tried every key.”\n\nISHA   “Give me the axe, Kabir.”",
	"secret":["A guard’s locker", "A ring of keys hangs from a nail. Each key has a name scratched into it.\n\nKABIR   “Read the names if you have to. Leave my boy’s voice out of it. He just called to ask when I’d be home.”"],
	"person":"Kabir","role":"guard","request":"Cut the family call from the record","other":"Preserve the unedited tape",
	"reply":"“My boy’s old enough to take this job now. He still waits up.”",
	"decline":"Kabir takes off his badge. For the first time tonight, he looks afraid of you."
	},
	{
	"arrival":"The orchard grows in the waste heat of a hospital. Each tree wears a patient’s number. Someone has watered them every day since the fire.\n\nTrace the treatment Dr. Sen used. A terminal beneath the old tree can restore her unedited notes.",
	"sites":[
	["Seed library", "A packet marked ISHA contains a single apple pip. Inside the fold, a joke in her handwriting.\n\n“If the doctors plant me, don’t let Aren prune me. You’ve seen what he did to my fringe.”"],
	["Recovery bed", "The chart lists three treatments. White restores a memory. Blue holds it overnight. Green takes it out of circulation.\n\nA green ampoule lies empty under the bed."],
	["Consent desk", "One form. One signature. Aren’s.\n\nThe original order reads “Hold until morning.” Below it, a second order in Sen’s hand reads “Permanent. Apply to every resident.” There are no other signatures."]],
	"console":"Root archive", "question":"Which treatment did Sen actually administer?",
	"answers":["Green • remove the memory", "Blue • hold until morning", "White • restore the memory"], "answer":0,
	"hint":"The recovery bed lists all three colours. Restore, hold overnight, remove. Match each one to its colour.",
	"reveal":"SEN   “I was the woman behind the door. Isha got me out. When the second blast came, she was still on the other side.”\n\n“I told the city she’d never existed. You asked me for one night of sleep, Aren. I gave myself eleven years.”",
	"secret":["An unsent letter", "SEN   “I kept every signature I forged. If we ever go to trial, put my real name on the order. Don’t let them call it a machine fault.”\n\nBelow her name are eleven years of dates. She has signed it again every morning."],
	"person":"Dr. Sen","role":"scientist","request":"Attach Sen’s signed confession","other":"Record a system failure",
	"reply":"“Thank you. I’m going to find the families before they have to find me.”",
	"decline":"She takes the paper back. “You and I have done this before.”"
	}
]
const TOWER := [
	["03   /   BEACON NINE", "The three transmissions line up. A fourth channel opens beneath them.\n\nISHA   “Aren? If you can hear me, the manual pump still works. Give me the ninety seconds.”\n\nYou remember the red handle. You remember being so sure she’d drown that you never tried it."],
	["THE SECOND BLAST", "You opened the sea gate to save your sister. The pressure tore out the coolant line. The fire took her instead.\n\nThe service log shows a photograph of the manual pump. The handle is worn smooth. Someone on the other side kept pumping until the very end."],
	["THE LAST CLIMB", "An engraved plate reads “Emergency broadcast • one use remaining.”\n\nClimb the illuminated ramps. At the top you can wake everyone at once or let the city keep its peace. If you honour all three witnesses’ wishes, you can give each household its own switch."]
]
const EPILOGUES := [
	["I   /   HIGH WATER","You press TRANSMIT. Every kitchen radio in Ashtide plays the sound of your hand opening the gate. For ninety seconds, the whole city holds its breath.\n\nThen someone on the next street says Isha’s name. Someone else corrects the way they say it.",
	"At the inquiry, they ask whether you knew the cooling line would break.\n\n“Yes.”\n\nThe clerk waits for you to explain. You let the word stand. When they take you outside, sixty-three people are waiting on the steps."],
	["II   /   A KINDER LIE","You erase the transmission. The orchard becomes a car park. The station clock jumps forward eleven years. At the quay, a young woman forgets why she’s standing in the rain.\n\nOn the walk home you buy one bowl of soup. For once, you finish it.",
	"At 04:17 you wake to a knock. A young woman in a faded yellow coat holds out a photograph.\n\n“I don’t know who this is,” she says. “But you wrote your address on the back.”\n\nIn the kitchen, you have already set two places."],
	["III   /   THE OPEN CHANNEL","You pull out the master switch. The city goes dark, one block at a time. Then a single kitchen window lights up. A second. A hundred. Some stay dark.\n\nFor the first time in eleven years, two people on the same street are free to remember different nights.",
	"One year later, a twenty-year-old Mira takes the first crossing on a ferry called Isha. Kabir punches her ticket. Sen sits in the back, on leave from the inquiry. You’re below deck teaching an apprentice to work the manual pump.\n\nThree little notes come down the pipe. This time, you answer."]
]
