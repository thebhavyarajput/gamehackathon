extends RefCounted

# Each station has a field investigation, a working machine and a private reel.
const FILES := [
{
"arrival":"The tram stops between two rows of lit kitchens. In every window a man is washing the same cup.\n\nMIRA   “That’s you, Aren. Eleven years of mornings, all laid out side by side.”\n\nThe voice is older. You ask her how old.\n\n“Nineteen. Please stop asking the little girl to do my job.”",
"places":["Kitchen 6B","Roof aerial","Laundry chute","House exchange","Birthday reel"],
"notes":[
"Two cups dry on a towel. The chipped one says CAPTAIN in a child’s handwriting. Underneath, a repair slip.\n\n‘When the exchange forgets the house, give it the floor first. We live on six.’",
"A clothes peg holds a paper aerial in place. Someone has turned the foil to face away from the harbour.\n\nMIRA   “I aimed it at your kitchen. I could see your hand move when I spoke.”",
"An envelope catches in the grate. Eleven rent receipts, all paid by M. Das. Each one carries the same flat number. B is the second door.\n\nOn the back of the last receipt you wrote, ‘Stop paying this. I’m coming out today.’"],
"prompt":"Reconnect the flat. Enter the floor, then the door number.",
"answers":["Two, then six","Six, then two","Six, then eleven"],"correct":1,
"hint":"The kitchen gives the floor. Count the doors from A.",
"result":"For the first time the man at the sink puts down the cup.\n\nAREN   “How many times have we had this conversation?”\n\nMIRA   “Just once. Usually you ask me to fetch your sister. I used to go and stand outside for a minute so you’d think I’d tried.”\n\nA second line clicks open. Someone is selling pieces of your mornings.",
"private":"A birthday recording. A small voice sings badly, then a deeper one joins in. Each year Mira added her new voice to the old ones. On the last track she sits in silence for forty seconds.\n\n“Do you want to leave something for next year?”",
"choices":["Leave her a terrible duet","Record forty seconds of company"],
"echo":["Mira plays your duet in the kitchen until the neighbour bangs on the wall.","Mira sits beside you for forty seconds. Neither of you checks the clock."]
},
{
"arrival":"The night market sells borrowed memories by the minute. People queue for the smell of somebody else’s bakery. A soldier spends his whole pension on a dog that remembers him.\n\nKabir recognises the stamp on the tickets. He takes off his guard’s cap.\n\n“I used to punch these.”",
"places":["Tea stall","Ticket scales","Pawnbroker","Auction drum","Ticket 000"],
"notes":[
"The tea seller keeps a second kettle on for people coming back from a rented childhood.\n\n‘A real memory runs a little long. The city only sells whole minutes.’",
"Three brass tickets lie in the pan. The stamps read 60, 90 and 93 seconds. Someone has scratched a tiny ferry into the last two.\n\nKABIR   “I stamped one of those. The other one I hid.”",
"A boy traded three seconds of his own birthday to keep the end of a rescue call.\n\nKABIR   “My son. He said if a man gets ninety seconds to ask for help, somebody ought to stay for the answer.”"],
"prompt":"Wind the drum to the uncut call. How many seconds did Kabir’s son keep in total?",
"answers":["60 seconds","90 seconds","93 seconds"],"correct":2,
"hint":"Keep the whole rescue call and the boy’s extra seconds.",
"result":"Three seconds of sound. A spoon against a pipe. A breath. The scrape of a chair.\n\nKABIR   “That’s the chair in your kitchen. When the city plays the disaster, it cuts off the bit where somebody at home answers.”\n\nThe market goes quiet. For eleven years Ashtide has been listening to half a conversation.",
"private":"The first ticket ever sold is still warm. A woman paid to remember her father peeling an orange. The peel comes off in one long curl.\n\nHer daughter wants to take the ticket home. The stallholder offers to teach her the trick instead.",
"choices":["Buy back the ticket for her","Stay for the lesson"],
"echo":["A woman sends a photograph of a brass ticket in a little wooden frame.","At the hearing a girl peels an orange in one long curl and hands you half."]
},
{
"arrival":"Rain falls up the walls of the tideworks. The sea is on the wrong side of the glass. A school ruler is bolted to a pump taller than a house.\n\nSEN   “We measured success in years of sleep. I never thought to measure the distance between two chairs.”",
"places":["Intake gauge","Pressure diary","Night shift","Manual bypass","Sen’s pocket"],
"notes":[
"INTAKE   •   A painted arrow points inland. Open the sea intake before engaging the piston. Dry leather tears on the first stroke.",
"Three lines, in Isha’s hand.\n\n‘Let it fill. Push down until it kicks back. Only then give the water somewhere to go.’\n\nA smear of red paint covers the rest.",
"The night engineer left the return valve open for a child too small to reach it. The pump sent every stroke back to sea.\n\n‘Open the return LAST. I’ll bring a stool.’"],
"prompt":"Operate the bypass by hand. Which control comes next?",
"answers":["Piston","Return","Intake"],"sequence":[2,0,1],
"hint":"Fill from the sea, drive the piston, then release the water.",
"result":"The pipe kicks. Something heavy hits the grate. It’s the stool.\n\nMIRA   “I was standing on it. I couldn’t see Isha. She kept telling me how tall I was getting.”\n\nThe marks on the ruler are eight seconds apart. Each is a little higher. Isha was counting the rising water without frightening her.",
"private":"Sen kept the ruler in her pocket for eleven years. She wants to give it back. Mira says she would like to be measured once, properly, on a doorframe.",
"choices":["Mark Mira’s height at nineteen","Let Mira mark your height first"],
"echo":["There is a pencil line on the kitchen doorframe. Beside it Mira has written TODAY.","Aren, age forty-six, is a little shorter than he always claimed. Mira keeps the pencil."]
},
{
"arrival":"The last tram rolls aboard a ferry in dry dock. You know the dent in the rail. You made it with a bicycle when you were twelve.\n\nA voice rises through the speaking tube.\n\nISHA   “If you’re here to apologise, take a number. If you’re here to help, get a wrench.”",
"places":["Bicycle rack","Chart table","Crew bunks","Speaking tube","Lunch tin"],
"notes":[
"A bell is wired to the handlebars. Inside its dome someone has etched a code.\n\nONE   I’m here.\nTWO   I hear you.\nTHREE   Your turn.",
"The chart shows sixty-three houses linked by blue pencil. The ferry company used their kitchen pipes as an emergency telephone. No power required. No central switch.",
"Beneath a pillow lies a list of questions for a radio interview.\n\n‘Captain, why do you always sound three notes coming into port?’\n\n‘I like to give the other person the last word.’"],
"prompt":"Three notes travel up the pipe. Isha has given you the floor. Tell her you hear her.",
"answers":["Two knocks","Three knocks","One knock"],"correct":0,
"hint":"The bicycle bell translates the captain’s code.",
"result":"Two knocks. Sixty-three kitchens answer.\n\nMIRA   “Some of us were babies. Some of us were already old. We’ve been meeting every Thursday, trying to get you out.”\n\nAREN   “Is she there?”\n\nA long pause.\n\nMIRA   “No. But I saved you a chair.”\n\nAt Beacon Nine you can now cut the automatic replay and speak to the living.",
"private":"Isha’s lunch tin is empty except for a folded note. ‘If you borrow this again I want it back full.’\n\nYou have enough change for two bowls at the market.",
"choices":["Pack the spicy lentils she loved","Pack Mira’s favourite noodles"],
"echo":["You bring lentils. Everyone has a different opinion about how much chilli Isha used.","Mira steals a mouthful of noodles on the stairs. You pretend not to see."]
}]
