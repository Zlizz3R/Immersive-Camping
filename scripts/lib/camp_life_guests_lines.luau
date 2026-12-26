-- Immersive Camping: the guests, who they are and everything they say. Every line is { "English, as spoken", "German subtitle" }.
-- speed is how fast the voice talks. The stories of a person are told in this order: a later one may put an earlier one in a
-- different light. VISE takes no file above 256 KB, so the rest of the people are in the files of more.
return {
	more = { "camp_life_guests_lines_2", "camp_life_guests_lines_3" },
	people = {
		{ id = "g01", name = "Walt", sex = "m", age = "old", look = "fisher", voice = "am_adam", speed = 0.88, job = "retired shrimper",
			lines = {
				hello = {
					{ "Don't get up on my account. Nobody ever has.", "Bleib ruhig sitzen. Für mich ist noch nie jemand aufgestanden." },
					{ "Name's Walt. I'd shake your hand, but mine's mostly scar tissue.", "Walt. Ich würd dir ja die Hand geben, aber die besteht nur noch aus Narben." },
					{ "You look like somebody who doesn't need a lot of words. Good.", "Du siehst aus, als brauchst du nicht viele Worte. Gut." },
					{ "Just walking. Doctor says walk. So I walk.", "Ich lauf nur. Der Arzt sagt, lauf. Also lauf ich." },
				},
				again = {
					{ "You're still here. Tide didn't take you. That's something.", "Du bist ja noch da. Die Flut hat dich nicht geholt. Immerhin." },
					{ "Walked past twice today. Third time I figured, all right, say hello.", "Zweimal bin ich heute vorbeigelaufen. Beim dritten Mal dachte ich: na gut, sag Hallo." },
				},
				from = {
					{ "Port Gellhorn. Back when the harbor smelled like shrimp and not like sunscreen.", "Port Gellhorn. Als der Hafen noch nach Garnelen roch und nicht nach Sonnencreme." },
					{ "Got my father's boat, my father's house, and my father's bad knee.", "Ich hab das Boot vom Vater, das Haus vom Vater und das kaputte Knie vom Vater." },
					{ "Never lived more than a mile from salt water. I don't trust a town without a foghorn.", "Weiter als einen Kilometer war das Meer nie weg. Einer Stadt ohne Nebelhorn trau ich nicht." },
				},
				life = {
					{ "Forty-four years on a shrimp boat. Now I own a folding chair. It doesn't leak.", "Vierundvierzig Jahre auf dem Krabbenkutter. Jetzt hab ich einen Klappstuhl. Der leckt nicht." },
					{ "I wake up at three every night. Nobody's told my legs we're retired.", "Jede Nacht um drei bin ich wach. Meinen Beinen hat keiner gesagt, dass wir in Rente sind." },
					{ "Sold the boat, kept the anchor. Dottie says that's not a decoration. It is now.", "Boot verkauft, Anker behalten. Dottie sagt, das ist keine Deko. Jetzt schon." },
				},
				sit = {
					{ "That seat taken? It's my knee asking, not me.", "Ist da noch frei? Das fragt mein Knie, nicht ich." },
					{ "I can stand. I'd rather not. That all right with you?", "Ich kann stehen. Lieber nicht. Ist das in Ordnung?" },
				},
				sat = {
					{ "There. That's the whole day's work done.", "So. Damit ist das Tagewerk erledigt." },
					{ "Good chair. Doesn't roll. Took me a year ashore to stop bracing for the swell.", "Guter Stuhl. Schwankt nicht. Ein Jahr lang hab ich mich an Land noch gegen die Wellen gestemmt." },
				},
				nosit = {
					{ "Fair enough. I've been told no by bigger seas.", "Auch gut. Mir haben schon größere Meere Nein gesagt." },
				},
				eat = {
					{ "Hot food, and I didn't have to pull it out of a net. Obliged.", "Warmes Essen, und ich musste es nicht aus dem Netz holen. Bin dir was schuldig." },
					{ "Is it shrimp? No? Then hand it over.", "Sind das Garnelen? Nein? Dann her damit." },
				},
				full = {
					{ "Put it away. Dottie packs my lunch like I'm sailing for a month.", "Lass gut sein. Dottie packt mir Brote ein, als würd ich einen Monat in See stechen." },
				},
				fire = {
					{ "On a boat, fire is the worst thing you can see. On land, it's company.", "Auf dem Boot ist Feuer das Schlimmste, was du sehen kannst. An Land ist es Gesellschaft." },
				},
				dog = {
					{ "That animal of yours has sea legs. See how it plants itself?", "Dein Tier hat Seebeine. Siehst du, wie es dasteht?" },
				},
				night = {
					{ "Forty years I steered home by those. They never once moved the harbor on me.", "Vierzig Jahre hab ich nach den Sternen heimgesteuert. Die haben mir den Hafen nie verlegt." },
				},
				rain = {
					{ "This isn't rain. Rain comes in sideways and knows your name.", "Das ist kein Regen. Regen kommt von der Seite und kennt deinen Namen." },
				},
				rv = {
					{ "Nice cabin. Bunk, galley, hatch. All she's missing is a bilge pump.", "Schöne Kajüte. Koje, Kombüse, Luke. Fehlt nur noch die Lenzpumpe." },
				},
				music = {
					{ "Only music we had was the engine. You got worried when it stopped.", "Unsere Musik war der Motor. Sorgen hast du dir erst gemacht, wenn sie aufhörte." },
				},
				join = {
					{ "I could stay a few days. I don't eat much, and I fix nets. You got nets?", "Ich könnt ein paar Tage bleiben. Ich ess wenig und flicke Netze. Hast du Netze?" },
				},
				joined = {
					{ "All right, then. I'll take the early watch. I'm up anyway.", "Na dann. Ich nehm die frühe Wache. Ich bin eh auf." },
				},
				nojoin = {
					{ "No harm done. Every harbor's got a limit.", "Nichts für ungut. Jeder Hafen ist mal voll." },
				},
				camp = {
					{ "Wind's turning. Tie down anything you'd like to keep.", "Der Wind dreht. Mach alles fest, was du behalten willst." },
					{ "Fixed that hinge of yours. Don't thank me. It was getting on my nerves.", "Hab dein Scharnier repariert. Kein Danke nötig. Es ging mir auf die Nerven." },
					{ "Slept till four. I'm going soft.", "Bis vier geschlafen. Ich werd weich." },
					{ "Coffee's on. If the spoon stands up by itself, that's how it's supposed to be.", "Kaffee ist fertig. Wenn der Löffel von allein stehen bleibt, ist er richtig." },
					{ "Been watching that horizon all day. Still there.", "Hab den ganzen Tag den Horizont im Auge behalten. Ist noch da." },
					{ "You ever need a knot, ask me. I know eleven. Nine of them are useful.", "Wenn du mal einen Knoten brauchst, frag mich. Ich kann elf. Neun davon sind nützlich." },
				},
				leave = {
					{ "Been tied up long enough. Time to cast off. Good harbor, this.", "Lang genug festgemacht. Zeit, die Leinen zu lösen. Guter Hafen hier." },
				},
				bye = {
					{ "Keep your bow to the wind.", "Halt den Bug in den Wind." },
					{ "That's me. Dottie counts the minutes. Out loud.", "Ich geh dann mal. Dottie zählt die Minuten. Laut." },
				},
			},
			stories = {
				{
					{ "Eighty-nine. Storm out of nowhere. My deckhand goes over the side. Skinny kid named Pooley.", "Neunundachtzig. Sturm aus dem Nichts. Mein Matrose geht über Bord. Dünner Kerl, hieß Pooley." },
					{ "I turned the boat around eleven times. Everybody on the radio said, stop looking.", "Elfmal hab ich das Boot gewendet. Alle am Funk sagten, hör auf zu suchen." },
					{ "Twelfth time, there he is. Sitting on a cooler. Drinking one of my beers.", "Beim zwölften Mal sitzt er da. Auf einer Kühlbox. Und trinkt mein Bier." },
					{ "He owns a car wash now. I've never paid there. Not once.", "Heute hat er eine Waschanlage. Ich hab da nie bezahlt. Kein einziges Mal." },
				},
				{
					{ "Fella who bought my boat painted her pink. Put a slide on the back.", "Der Kerl, der mein Boot gekauft hat, hat es rosa gestrichen. Hinten ist jetzt eine Rutsche dran." },
					{ "Bachelorette parties. Four a day. I went down there to give him a piece of my mind.", "Junggesellinnenabschiede. Vier am Tag. Ich bin hin, um ihm die Meinung zu sagen." },
					{ "Then I saw her come in at dusk. All lit up. Everybody on deck singing.", "Dann hab ich sie in der Dämmerung einlaufen sehen. Alles beleuchtet, das ganze Deck am Singen." },
					{ "All those years I ran that boat, and nobody ever sang on her. I went home.", "All die Jahre bin ich das Boot gefahren, und nie hat da einer gesungen. Ich bin wieder heim." },
				},
				{
					{ "My father never told me I did a good job. Wasn't his way.", "Mein Vater hat mich nie gelobt. War nicht seine Art." },
					{ "The day he quit fishing, he put his knife in my hand and went in to supper.", "An dem Tag, als er aufhörte, legte er mir sein Messer in die Hand und ging rein zum Essen." },
					{ "Took me twenty years to hear what he'd said.", "Zwanzig Jahre hab ich gebraucht, um zu hören, was er da gesagt hat." },
				},
				{
					{ "That storm I told you about. The boy on the cooler. I left something out.", "Der Sturm, von dem ich dir erzählt hab. Der Junge auf der Kühlbox. Ich hab was weggelassen." },
					{ "There were two of them went over. Pooley, and his brother Sam. I only found the one.", "Es sind zwei über Bord gegangen. Pooley und sein Bruder Sam. Gefunden hab ich nur den einen." },
					{ "It was three in the morning. That's what my legs remember.", "Es war drei Uhr nachts. Das ist es, was meine Beine nicht vergessen." },
					{ "Pooley won't take my money at the car wash. And I can't stand that he won't.", "Pooley nimmt mein Geld nicht an der Waschanlage. Und ich halt es kaum aus, dass er's nicht nimmt." },
					{ "You didn't say anything just now. That was the right thing to say.", "Du hast gerade nichts gesagt. Das war genau das Richtige." },
				},
			},
		},
		{ id = "g02", name = "Dottie", sex = "f", age = "old", look = "camper", voice = "af_sarah", speed = 1.12, job = "former hairdresser from Port Gellhorn",
			lines = {
				hello = {
					{ "There you are! I said to Walt, somebody lives in that, and somebody does!", "Da bist du ja! Ich hab zu Walt gesagt, da wohnt wer drin, und da wohnt wer drin!" },
					{ "Dottie. With an I E. I don't bite, honey, I only talk.", "Dottie. Mit I E am Ende. Ich beiß nicht, Schätzchen, ich rede nur." },
					{ "Look at this, a real tablecloth person or a no tablecloth person? Don't tell me, I can see.", "Sag mal, bist du mit Tischdecke oder ohne Tischdecke? Sag nichts, ich seh's schon." },
				},
				again = {
					{ "It's me again, sugar. I got as far as the road and remembered nine more things.", "Ich bin's wieder, Schätzchen. Ich war schon an der Straße, da fielen mir noch neun Sachen ein." },
					{ "Oh good, you haven't moved. I told three people about you and none of them believed me.", "Gut, du bist noch da. Drei Leuten hab ich von dir erzählt, und keiner hat mir geglaubt." },
				},
				from = {
					{ "Port Gellhorn, honey. I did the hair of everybody there. I know who's really blonde.", "Port Gellhorn, Schätzchen. Ich hab da allen die Haare gemacht. Ich weiß, wer wirklich blond ist." },
					{ "We had one stoplight and two churches, and I heard more confessions than both.", "Wir hatten eine Ampel und zwei Kirchen, und ich hab mehr Beichten gehört als beide." },
					{ "I was born in the back of a bait shop. My mother said I came out talking.", "Geboren bin ich hinten im Angelladen. Meine Mutter sagte, ich kam schon redend raus." },
				},
				life = {
					{ "Thirty-eight years I ran a salon with four chairs. People tell you anything when you're behind them.", "Achtunddreißig Jahre hatte ich einen Salon mit vier Stühlen. Wer hinter einem steht, dem erzählt man alles." },
					{ "Walt says eleven words a day. I counted. So I do the rest for both of us.", "Walt sagt elf Wörter am Tag. Ich hab gezählt. Den Rest rede ich für uns beide mit." },
					{ "I'm not nosy. I'm just very interested in things that are none of my business.", "Ich bin nicht neugierig. Ich interessiere mich nur sehr für Dinge, die mich nichts angehen." },
				},
				sit = {
					{ "Now, I'm not staying, but if I were staying, would that chair be free?", "Ich bleib ja nicht, aber wenn ich bliebe, wäre der Stuhl da dann frei?" },
					{ "Honey, these shoes were a mistake. May I sit before I say something about them?", "Schätzchen, diese Schuhe waren ein Fehler. Darf ich mich setzen, bevor ich fluche?" },
				},
				sat = {
					{ "Oh, that's lovely. Now, where was I? It doesn't matter, I'll start over.", "Ach, herrlich. So, wo war ich? Egal, ich fang einfach von vorn an." },
					{ "I can see everything from here. This is the best seat in the county.", "Von hier aus seh ich alles. Das ist der beste Platz im ganzen Bezirk." },
				},
				nosit = {
					{ "Of course, sugar. I talk better standing up anyway. More air.", "Natürlich, Schätzchen. Im Stehen rede ich sowieso besser. Mehr Luft." },
				},
				eat = {
					{ "Oh, you shouldn't have. Is there salt in this? There should be more salt in this. I love it.", "Ach, das wär doch nicht nötig gewesen. Ist da Salz dran? Da könnte mehr Salz dran. Ich liebe es." },
					{ "I'll take one for me and one for Walt. And one for the walk, because it's a long walk.", "Ich nehm eins für mich und eins für Walt. Und eins für den Weg, der ist nämlich lang." },
				},
				full = {
					{ "I couldn't. If I eat now, I can't talk, and then where would we be?", "Ich kann nicht. Wenn ich esse, kann ich nicht reden, und wo kämen wir da hin?" },
				},
				fire = {
					{ "Everybody looks ten years younger by firelight. I should have put one in the salon.", "Am Feuer sehen alle zehn Jahre jünger aus. So eins hätte ich im Salon gebraucht." },
				},
				dog = {
					{ "Who does the coat on that one? Because somebody is not using conditioner.", "Wer macht bei dem Tier da das Fell? Da benutzt jemand nämlich keine Spülung." },
				},
				night = {
					{ "Would you look at that sky. And not one of them paying electricity.", "Nun sieh dir diesen Himmel an. Und keiner von denen zahlt Strom." },
				},
				rain = {
					{ "There goes my set. Two hours under the dryer, and the Lord says no.", "Da geht sie hin, meine Frisur. Zwei Stunden unter der Haube, und der Herrgott sagt Nein." },
				},
				rv = {
					{ "Is that the one with the little oven? I have dreamed of that little oven.", "Ist das der mit dem kleinen Ofen? Von diesem kleinen Ofen hab ich geträumt." },
				},
				music = {
					{ "Turn that up, sugar. Walt won't dance, but his foot will. Watch his foot.", "Mach das lauter, Schätzchen. Walt tanzt nicht, aber sein Fuß. Achte mal auf den Fuß." },
				},
				join = {
					{ "What if we put our chairs next to yours for a couple of days? I cook, and I bring news.", "Wie wär's, wenn wir für ein paar Tage die Stühle zu dir stellen? Ich koche, und ich bring Neuigkeiten mit." },
				},
				joined = {
					{ "Wonderful! I'll get the good pillows. You won't have a quiet minute, I promise.", "Wunderbar! Ich hol die guten Kissen. Du hast keine ruhige Minute mehr, versprochen." },
				},
				nojoin = {
					{ "I understand, honey. Not everybody's ready for me. Walt needed two years.", "Versteh ich, Schätzchen. Nicht jeder ist bereit für mich. Walt hat zwei Jahre gebraucht." },
				},
				camp = {
					{ "I rearranged your cups. By color. You're welcome.", "Ich hab deine Tassen umgeräumt. Nach Farbe. Gern geschehen." },
					{ "Sit down one of these days and let me fix the back of your hair. It's been bothering me.", "Setz dich die Tage mal hin und lass mich hinten an deine Haare. Das lässt mir keine Ruhe." },
					{ "Did you hear a car last night? I heard a car. I have a theory about the car.", "Hast du letzte Nacht ein Auto gehört? Ich hab ein Auto gehört. Ich hab eine Theorie dazu." },
					{ "I made a pie on a camp stove. It's more of an idea of a pie, but it's hot.", "Ich hab auf dem Gaskocher einen Kuchen gemacht. Eher die Idee von einem Kuchen, aber heiß." },
					{ "That woman down the way waved at me. Nobody waves like that unless they want something.", "Die Frau da hinten hat mir gewinkt. So winkt keiner, der nicht was von einem will." },
					{ "I haven't gossiped since breakfast, and I think I'm coming down with something.", "Seit dem Frühstück hab ich nicht getratscht. Ich glaub, ich werd krank." },
				},
				leave = {
					{ "Well, honey, there are people two towns over who haven't heard any of this yet.", "Tja, Schätzchen, zwei Orte weiter gibt es Leute, die das alles noch nicht gehört haben." },
				},
				bye = {
					{ "I'm going, I'm going. One more thing. No. No, I'll save it.", "Ich geh ja schon. Eins noch. Nein. Nein, das heb ich mir auf." },
					{ "You eat something, you hear me? And call your people, whoever they are.", "Du isst was, hörst du? Und ruf deine Leute an, wer immer das ist." },
				},
			},
			stories = {
				{
					{ "A woman came into my salon and said, make me look like I've got money.", "Kommt eine Frau in meinen Salon und sagt: Mach, dass ich nach Geld aussehe." },
					{ "So I did. Took me four hours. That same week, she married the mayor.", "Hab ich gemacht. Vier Stunden. In derselben Woche hat sie den Bürgermeister geheiratet." },
					{ "A year later he comes in and says, make me look like I've still got some.", "Ein Jahr später kommt er rein und sagt: Mach, dass ich aussehe, als hätte ich noch welches." },
				},
				{
					{ "Do you know how I got Walt? I cut his hair wrong. On purpose.", "Weißt du, wie ich an Walt gekommen bin? Ich hab ihm die Haare verschnitten. Mit Absicht." },
					{ "He came back every week for me to fix it, and every week I fixed it a little bit wrong.", "Er kam jede Woche wieder, damit ich's richte. Und ich hab's jede Woche ein bisschen falsch gerichtet." },
					{ "Two years. Then he looks in the mirror and says, Dottie, there's not much left. We'd better get married.", "Zwei Jahre. Dann schaut er in den Spiegel und sagt: Dottie, viel ist nicht mehr da. Heiraten wir lieber." },
				},
				{
					{ "Walt thinks I sleep like a stone. He's very proud of how quietly he gets up.", "Walt denkt, ich schlafe wie ein Stein. Er ist ganz stolz, wie leise er nachts aufsteht." },
					{ "Every night, three o'clock. He sits outside in that folding chair and looks at nothing.", "Jede Nacht um drei. Er sitzt draußen in seinem Klappstuhl und guckt ins Leere." },
					{ "So at five to three I get up, put his jacket on the chair, and get back into bed.", "Also steh ich um fünf vor drei auf, häng seine Jacke über den Stuhl und leg mich wieder hin." },
					{ "Twenty years, and he's never once asked who puts the jacket there.", "Zwanzig Jahre schon, und er hat noch nie gefragt, wer die Jacke da hinhängt." },
				},
				{
					{ "You want to know why I talk so much? I'll tell you, but you have to pour me something.", "Du willst wissen, warum ich so viel rede? Ich sag's dir, aber dafür musst du mir was einschenken." },
					{ "When Walt came home without that second boy, he didn't speak for four months. Not a word.", "Als Walt ohne den zweiten Jungen heimkam, hat er vier Monate nicht gesprochen. Kein Wort." },
					{ "So I filled up the house. I talked about curtains. I talked about soup. I was so scared of that quiet.", "Also hab ich das Haus gefüllt. Mit Gerede über Vorhänge, über Suppe. Die Stille hat mir solche Angst gemacht." },
					{ "Then one day at supper he says, Dottie, pass the salt. I've been talking ever since. Just in case.", "Eines Abends sagt er: Dottie, gib mir mal das Salz. Seitdem rede ich weiter. Nur für alle Fälle." },
				},
			},
		},
		{ id = "g03", name = "Marisol", sex = "f", age = "mid", look = "city", voice = "af_alloy", speed = 1.1, job = "real estate agent from Vice City",
			lines = {
				hello = {
					{ "Outdoor living, natural light, no upstairs neighbors. Do you have any idea what this is worth?", "Wohnen im Freien, viel Licht, keiner über dir. Hast du eine Ahnung, was das hier wert ist?" },
					{ "Marisol Vega. I'd give you my card, but I used the last one to start a fire.", "Marisol Vega. Ich würd dir ja meine Karte geben, aber mit der letzten hab ich Feuer gemacht." },
					{ "Don't panic, I'm not selling anything. I'm off duty. My shoes are on duty.", "Keine Panik, ich verkaufe nichts. Ich hab frei. Nur meine Schuhe sind noch im Dienst." },
				},
				again = {
					{ "Still on the market, I see. Still charming. Still no walls.", "Immer noch zu haben, sehe ich. Immer noch charmant. Immer noch keine Wände." },
					{ "Second viewing! In my business, that means somebody's serious.", "Zweite Besichtigung! In meiner Branche heißt das, es wird ernst." },
				},
				from = {
					{ "Vice City, born and raised. My high school is a parking garage now. A very luxurious one.", "Vice City, da geboren. Meine Schule ist heute ein Parkhaus. Ein sehr luxuriöses." },
					{ "Little apartment over a laundromat, five of us. I still fall asleep when I smell soap.", "Wohnung überm Waschsalon, zu fünft. Wenn ich Seife rieche, schlaf ich heute noch ein." },
					{ "My family came over with two suitcases. One of them was full of my aunt's shoes.", "Meine Familie kam mit zwei Koffern hier an. In einem waren nur die Schuhe meiner Tante." },
				},
				life = {
					{ "I sell houses for eight million dollars and eat crackers in my car between showings.", "Ich verkaufe Häuser für acht Millionen und esse zwischen den Terminen Cracker im Auto." },
					{ "When I say cozy, it's small. When I say historic, bring a hammer. When I say waterfront, bring a boat.", "Gemütlich heißt klein. Historisch heißt, bring einen Hammer mit. Am Wasser heißt, bring ein Boot mit." },
					{ "My phone has a hundred and twelve unread messages. Eleven are from people who are happy.", "Ich hab hundertzwölf ungelesene Nachrichten. Elf davon sind von Leuten, die zufrieden sind." },
				},
				sit = {
					{ "May I? I've been standing in kitchens pretending to love them since seven this morning.", "Darf ich? Ich steh seit sieben Uhr in fremden Küchen und tu so, als würd ich sie lieben." },
					{ "Is there open seating, or do you need to see proof of funds?", "Freie Platzwahl, oder brauchst du erst einen Finanzierungsnachweis?" },
				},
				sat = {
					{ "Oh. A chair nobody staged. I'd forgotten what that feels like.", "Oh. Ein Stuhl, den keiner fürs Foto hingestellt hat. Ich wusste gar nicht mehr, wie das ist." },
					{ "If I close my eyes for one second, it's a meditation. If I snore, it's a long meditation.", "Wenn ich kurz die Augen zumache, meditiere ich. Wenn ich schnarche, meditiere ich länger." },
				},
				nosit = {
					{ "A firm no. I respect that. I hear about three of those a year.", "Ein klares Nein. Respekt. Davon höre ich ungefähr drei im Jahr." },
				},
				eat = {
					{ "This is the first thing today I didn't eat with one hand on a steering wheel.", "Das ist heute das Erste, was ich ohne eine Hand am Lenkrad esse." },
					{ "Mm. If you served this at an open house, I'd have three offers by dessert.", "Mm. Wenn's das bei einer Besichtigung gäbe, hätte ich bis zum Nachtisch drei Angebote." },
				},
				full = {
					{ "I had a sample platter at a condo opening. Six shrimp and a brochure. I'm fine.", "Ich hatte Häppchen bei einer Eröffnung. Sechs Garnelen und ein Prospekt. Danke, reicht." },
				},
				fire = {
					{ "We call that a statement fireplace. You didn't even need a permit.", "Bei uns heißt das Designerkamin. Und du brauchtest nicht mal eine Genehmigung." },
				},
				dog = {
					{ "Pets allowed, too. You're ruining my whole industry.", "Tiere sind auch erlaubt. Du ruinierst meine ganze Branche." },
				},
				night = {
					{ "You can't see this from the penthouse. Too much penthouse.", "Vom Penthouse aus siehst du das nicht. Zu viel Penthouse." },
				},
				rain = {
					{ "In the listing, this would say water feature.", "In der Anzeige stünde jetzt: mit Wasserspiel." },
				},
				rv = {
					{ "Efficient floor plan. I've seen smaller for two thousand a month, and that had a neighbor in it.", "Kluger Grundriss. Ich kenne Kleineres für zweitausend im Monat, und da wohnte schon einer drin." },
				},
				music = {
					{ "My grandmother danced to this in the kitchen. With a knife in her hand. Beautiful woman.", "Dazu hat meine Oma in der Küche getanzt. Mit einem Messer in der Hand. Wunderschöne Frau." },
				},
				join = {
					{ "What would you take for one night in that corner? No, forget money. I mean, may I stay?", "Was nimmst du für eine Nacht in der Ecke da? Nein, vergiss das Geld. Ich meine, darf ich bleiben?" },
					{ "Hypothetically. A woman with no tent and too many blazers. Is there room for her here?", "Mal angenommen. Eine Frau ohne Zelt und mit zu vielen Blazern. Wäre hier Platz für sie?" },
				},
				joined = {
					{ "Sold! Don't shake my hand, I'll cry.", "Verkauft! Gib mir nicht die Hand, sonst heul ich." },
				},
				nojoin = {
					{ "I'll keep looking. That's what I tell everybody else to do.", "Dann such ich weiter. Das sag ich ja sonst immer den anderen." },
				},
				camp = {
					{ "I turned my phone off. I can still feel it buzzing. That's a ghost, right?", "Ich hab mein Handy ausgemacht. Ich spür es trotzdem noch vibrieren. Das ist doch ein Geist, oder?" },
					{ "Good flow in this camp. You come in, there's the fire, there's the view. I'd change nothing.", "Guter Schnitt, dieses Camp. Man kommt rein, da das Feuer, da die Aussicht. Ich würd nichts ändern." },
					{ "I woke up and there was nobody I had to impress. I didn't know what to do with my face.", "Beim Aufwachen war keiner da, den ich beeindrucken muss. Ich wusste nicht, wohin mit meinem Gesicht." },
					{ "Did you know that bird sings the same four notes? At home I'd have called the building manager.", "Der Vogel da singt immer dieselben vier Töne. Zu Hause hätte ich den Hausmeister gerufen." },
					{ "I traded my heels for those rubber boots. Best closing I've done all year.", "Ich hab meine Absätze gegen diese Gummistiefel getauscht. Mein bestes Geschäft dieses Jahr." },
					{ "I dreamed a man offered me asking price for this fire. I turned him down.", "Ich hab geträumt, einer zahlt mir den vollen Preis für dieses Feuer. Ich hab abgelehnt." },
				},
				leave = {
					{ "I have to go be a person with a calendar again. This was the nicest place I never sold.", "Ich muss wieder jemand mit Terminkalender sein. Das war der schönste Ort, den ich nie verkauft hab." },
				},
				bye = {
					{ "Lock your door. Oh, right. Well. Zip something.", "Schließ die Tür ab. Ach so. Na ja. Mach irgendeinen Reißverschluss zu." },
					{ "If anyone asks, I was never here without makeup.", "Wenn einer fragt, ich war hier nie ohne Make-up." },
				},
			},
			stories = {
				{
					{ "I once sold a house with an alligator in the pool. The buyer thought it was included.", "Ich hab mal ein Haus mit einem Alligator im Pool verkauft. Der Käufer dachte, der gehört dazu." },
					{ "I looked at that man, and I looked at the alligator, and I said, of course it is.", "Ich hab den Mann angeschaut, und den Alligator, und gesagt: Selbstverständlich." },
					{ "They're very happy. He sends me a Christmas card every year. All three of them are on it.", "Die sind sehr glücklich. Jedes Jahr kommt eine Weihnachtskarte. Da sind sie alle drei drauf." },
				},
				{
					{ "Can you keep a secret? I don't have an address.", "Kannst du was für dich behalten? Ich hab keine Adresse." },
					{ "My lease ran out, the new rent was a joke, and I had the keys to forty empty houses.", "Mein Mietvertrag lief aus, die neue Miete war ein Witz, und ich hatte die Schlüssel zu vierzig leeren Häusern." },
					{ "So I sleep in the listings. Never in the bed. On the rug, like a burglar with manners.", "Also schlafe ich in den Objekten. Nie im Bett. Auf dem Teppich, wie ein Einbrecher mit Manieren." },
					{ "Last month I showed a couple around at nine in the morning, and my toothbrush was in the bathroom.", "Letzten Monat hab ich um neun ein Paar rumgeführt, und im Bad stand noch meine Zahnbürste." },
					{ "They said it made the place feel lived in. They paid full price.", "Sie meinten, das wirkt so bewohnt. Sie haben den vollen Preis gezahlt." },
				},
				{
					{ "My grandmother had a little yellow house by the river. Mango tree, chickens, a very angry rooster.", "Meine Oma hatte ein kleines gelbes Haus am Fluss. Mangobaum, Hühner, ein sehr böser Hahn." },
					{ "A developer wanted the whole block. She was the last one who said no. She was good at no.", "Ein Investor wollte den ganzen Block. Sie war die Letzte, die Nein sagte. Darin war sie gut." },
					{ "After she died, the family sold. There was a young agent who did the paperwork for free.", "Als sie tot war, hat die Familie verkauft. Eine junge Maklerin hat den Papierkram umsonst gemacht." },
					{ "That was my first sale. Everyone said how proud she would be.", "Das war mein erster Verkauf. Alle haben gesagt, wie stolz sie gewesen wäre." },
				},
				{
					{ "I found something. It's in the Keys, one room, tin roof, and it leans.", "Ich hab was gefunden. In den Keys, ein Zimmer, Blechdach, und schief ist es auch." },
					{ "I walked in and I caught myself doing the voice. Charming! Full of potential! And there was no client.", "Ich geh rein und hör mich reden. Charmant! So viel Potenzial! Und es war gar kein Kunde da." },
					{ "There's a mango tree. It's half dead. I asked the owner what he wants for it, and he said, for the tree?", "Da steht ein Mangobaum. Halb tot. Ich hab gefragt, was er dafür will, und er sagt: Für den Baum?" },
					{ "I'm signing on Friday. I'm so scared I read the contract myself.", "Freitag unterschreibe ich. Ich hab solche Angst, dass ich den Vertrag selbst gelesen hab." },
				},
			},
		},
		{ id = "g04", name = "Teo", sex = "m", age = "young", look = "city", voice = "am_echo", speed = 0.96, job = "pool cleaner from Vice City",
			lines = {
				hello = {
					{ "Hey. No pool, huh? That's all right. I'll get over it.", "Hey. Kein Pool, was? Macht nichts. Ich komm drüber weg." },
					{ "Teo. I clean pools. If you've got a rich neighbor, I know what's at the bottom of his.", "Teo. Ich mache Pools sauber. Wenn du reiche Nachbarn hast, weiß ich, was bei denen am Grund liegt." },
					{ "Is it okay if I just stand here a second? It's so quiet. Nobody's filter is running.", "Kann ich hier kurz stehen? Es ist so still. Nirgends läuft eine Filterpumpe." },
				},
				again = {
					{ "I was going the other way, and then my feet did this.", "Ich wollte in die andere Richtung, und dann haben meine Füße das hier gemacht." },
					{ "You again. I mean, me again. You didn't do anything.", "Du wieder. Ich meine, ich wieder. Du hast ja gar nichts gemacht." },
				},
				from = {
					{ "Vice City. The part where the pools are on the roof and the people swim in the canal.", "Vice City. Die Ecke, wo die Pools auf dem Dach sind und die Leute im Kanal schwimmen." },
					{ "Same laundromat as my sister, second floor. I had the bed over the dryers. Best winters ever.", "Derselbe Waschsalon wie meine Schwester, zweiter Stock. Mein Bett stand über den Trocknern. Herrliche Winter." },
					{ "I've never lived anywhere you couldn't hear a siren. I had one as a ringtone, just to feel at home.", "Ich hab noch nie wo gewohnt, wo man keine Sirene hört. Hatte mal eine als Klingelton, gegen Heimweh." },
				},
				life = {
					{ "I've got thirty-one pools. I swim in exactly none of them. Professional distance.", "Ich hab einunddreißig Pools. Ich schwimme in keinem davon. Berufliche Distanz." },
					{ "People think it's a dead-end job. I'm barefoot at work. Show me a banker who's barefoot.", "Alle denken, das ist eine Sackgasse. Ich arbeite barfuß. Zeig mir einen Banker, der barfuß ist." },
					{ "I don't plan much. The water's green, I make it blue. By Tuesday it's green again. That's enough plan.", "Ich plane nicht viel. Wasser ist grün, ich mach's blau. Dienstag ist es wieder grün. Das reicht mir als Plan." },
				},
				sit = {
					{ "Is this one yours, or could it be mine for a bit?", "Ist das deiner, oder könnte das kurz meiner sein?" },
					{ "I've been on my feet since the Hendersons' pool. That was two pools too many. Can I sit?", "Ich bin seit den Hendersons auf den Beinen. Das waren zwei Pools zu viel. Kann ich mich setzen?" },
				},
				sat = {
					{ "Yeah. This is the shallow end. I like the shallow end.", "Ja. Das hier ist das flache Ende. Ich mag das flache Ende." },
					{ "Don't tell me what time it is. I've almost forgotten.", "Sag mir nicht, wie spät es ist. Ich hab's fast vergessen." },
				},
				nosit = {
					{ "All good. I'll lean on something. I'm a very good leaner.", "Alles gut. Ich lehn mich irgendwo an. Im Anlehnen bin ich stark." },
				},
				eat = {
					{ "Food that didn't come out of a hotel dumpster. I mean, allegedly. That was allegedly.", "Essen, das nicht aus dem Hotelmüll kommt. Angeblich. Ich hab nichts gesagt." },
					{ "You cook like my grandmother. That's the best thing I say to people.", "Du kochst wie meine Oma. Was Besseres sag ich zu niemandem." },
				},
				full = {
					{ "I ate a whole mango on the way. I'm sixty percent mango right now.", "Ich hab unterwegs eine ganze Mango gegessen. Ich besteh gerade zu sechzig Prozent aus Mango." },
				},
				fire = {
					{ "You ever notice fire moves like the light at the bottom of a pool? Same thing. Upside down.", "Schon gemerkt, dass Feuer sich bewegt wie das Licht am Poolboden? Dasselbe. Nur verkehrt rum." },
				},
				dog = {
					{ "I found one of those in a pool once. Not one like yours. A wetter one.", "So einen hatte ich mal im Pool. Nicht so einen wie deinen. Einen nasseren." },
				},
				night = {
					{ "Up there, that's somebody's pool light, and nobody ever has to clean it.", "Das da oben ist auch bloß eine Poolbeleuchtung, und keiner muss sie je putzen." },
				},
				rain = {
					{ "Thirty-one pools, all overflowing right now. And I'm here. It's beautiful.", "Einunddreißig Pools, und alle laufen gerade über. Und ich bin hier. Wunderschön." },
				},
				rv = {
					{ "So you clean one tiny bathroom, and then you're done? You've won. You know that, right?", "Du putzt ein einziges winziges Bad, und fertig? Du hast gewonnen. Ist dir klar, oder?" },
				},
				music = {
					{ "I know this one. Third pool on Mondays. The guy plays it when his wife's away.", "Das kenn ich. Montags, dritter Pool. Der spielt das immer, wenn seine Frau weg ist." },
				},
				join = {
					{ "Say I don't go home tonight. Say I stay here a few days. Would that be weird?", "Mal angenommen, ich geh heute nicht heim und bleib ein paar Tage hier. Wär das komisch?" },
				},
				joined = {
					{ "Nice. I'll skim the leaves off whatever you've got.", "Schön. Ich fisch dir die Blätter raus, egal woraus." },
				},
				nojoin = {
					{ "That's cool. The pools would miss me anyway.", "Schon okay. Die Pools würden mich eh vermissen." },
				},
				camp = {
					{ "I tested the puddle over there. Terrible chlorine. Frogs love it.", "Ich hab die Pfütze da drüben getestet. Miese Chlorwerte. Die Frösche finden's super." },
					{ "I slept in the hammock. The hammock won.", "Ich hab in der Hängematte geschlafen. Die Hängematte hat gewonnen." },
					{ "There was a leaf in your coffee. I got it out. Force of habit.", "In deinem Kaffee war ein Blatt. Hab's rausgeholt. Reine Gewohnheit." },
					{ "Marisol called nine times. I texted her a picture of a tree.", "Marisol hat neunmal angerufen. Ich hab ihr ein Foto von einem Baum geschickt." },
					{ "You ever just look at something until it gets boring, and then keep going? It gets good again.", "Schaust du manchmal was an, bis es langweilig wird, und dann weiter? Es wird wieder gut." },
					{ "Somebody should fix that step. Not me. But somebody.", "Einer sollte mal die Stufe da reparieren. Nicht ich. Aber einer." },
				},
				leave = {
					{ "The water's turning green somewhere. I can feel it. Thanks for the shade.", "Irgendwo wird gerade Wasser grün. Ich spür das. Danke für den Schatten." },
				},
				bye = {
					{ "Later. Don't swim right after eating. Or do. That was always a lie.", "Bis dann. Geh nach dem Essen nicht schwimmen. Oder doch. Das war schon immer gelogen." },
					{ "I'm out. If you find a flip-flop, it's mine. If you find two, that's somebody else.", "Ich bin weg. Findest du einen Badelatschen, ist es meiner. Findest du zwei, ist es wer anders." },
				},
			},
			stories = {
				{
					{ "You learn everything about people from the bottom of their pool. Two wedding rings, one summer, same house.", "Am Poolboden erfährst du alles über Leute. Zwei Eheringe, ein Sommer, dasselbe Haus." },
					{ "I fished them out and put them on the patio table, next to each other.", "Ich hab sie rausgefischt und auf den Terrassentisch gelegt, nebeneinander." },
					{ "Next Monday, both back at the bottom. So I left them there. Some people know what they want.", "Nächsten Montag lagen beide wieder unten. Da hab ich sie gelassen. Manche wissen eben, was sie wollen." },
				},
				{
					{ "This influencer pays me to keep her pool pink. Not the light. The water.", "Da ist diese Influencerin, die zahlt mir was, damit ihr Pool rosa ist. Nicht das Licht. Das Wasser." },
					{ "Then a flamingo lands in it. A real one. She's screaming, she's filming, two million views.", "Dann landet ein Flamingo drin. Ein echter. Sie kreischt, sie filmt, zwei Millionen Aufrufe." },
					{ "The flamingo looks at me, I look at the flamingo, and we both know this isn't right.", "Der Flamingo schaut mich an, ich schau den Flamingo an, und wir wissen beide, dass das nicht stimmt." },
					{ "I made the water blue that night. She fired me. The flamingo still comes by.", "Nachts hab ich das Wasser wieder blau gemacht. Sie hat mich gefeuert. Der Flamingo kommt immer noch vorbei." },
				},
				{
					{ "My sister sold our grandmother's house. She told you? She tells everybody she's fine about it.", "Meine Schwester hat Omas Haus verkauft. Hat sie dir das erzählt? Sie erzählt allen, es ist okay für sie." },
					{ "Now it's a tower. Thirty floors. And there's a pool on the second floor, right where the kitchen was.", "Jetzt steht da ein Turm. Dreißig Stockwerke. Und im zweiten ist ein Pool, genau da, wo die Küche war." },
					{ "That's one of my thirty-one. I took the job for half pay.", "Das ist einer von meinen einunddreißig. Den mach ich fürs halbe Geld." },
					{ "I go at five in the morning, when nobody's there. I say good morning to her. Then I clean her floor.", "Ich geh um fünf hin, wenn keiner da ist. Ich sag ihr guten Morgen. Und dann putz ich ihr den Boden." },
				},
				{
					{ "I took Marisol there. To the pool. I didn't tell her why, I just said, come see where I work.", "Ich hab Marisol mit hingenommen. Zum Pool. Ohne zu sagen warum, nur: Komm, ich zeig dir, wo ich arbeite." },
					{ "She walked to the deep end, stopped, and said, this is where the stove was. She knew. Exactly.", "Sie geht ans tiefe Ende, bleibt stehen und sagt: Hier stand der Herd. Sie wusste es. Ganz genau." },
					{ "We sat with our feet in the water until the sun came up. In her good shoes.", "Wir haben bis Sonnenaufgang die Füße ins Wasser gehalten. Sie in ihren guten Schuhen." },
					{ "Two weeks later she tells me she's looking at some shack in the Keys with a mango tree.", "Zwei Wochen später erzählt sie, sie schaut sich eine Bude in den Keys an. Mit Mangobaum." },
				},
			},
		},
		{ id = "g05", name = "Kit", sex = "f", age = "young", look = "hiker", voice = "af_sky", speed = 1.13, job = "former influencer",
			lines = {
				hello = {
					{ "Hi! Oh my gosh, this light! Sorry. Habit. Hi. I'm Kit.", "Hi! Oh mein Gott, dieses Licht! Sorry. Angewohnheit. Hi. Ich bin Kit." },
					{ "Okay, so, quick question, is this a real camp, or are you guys shooting something?", "Okay, kurze Frage, ist das ein echtes Camp, oder dreht ihr hier gerade was?" },
					{ "You don't know me, right? You're not doing the face people do. I love that. I love you.", "Du kennst mich nicht, oder? Du machst nicht dieses Gesicht. Das ist toll. Ich mag dich jetzt schon." },
				},
				again = {
					{ "It's me! No filter, no makeup, one toenail less than last time!", "Ich bin's! Kein Filter, kein Make-up, ein Zehennagel weniger als letztes Mal!" },
					{ "I told myself, if that camp is still there, it's a sign. Everything's a sign when your feet hurt.", "Ich hab mir gesagt, wenn das Camp noch da ist, ist es ein Zeichen. Mit wunden Füßen ist alles ein Zeichen." },
				},
				from = {
					{ "Vice City, but like, the inside. I lived there five years, and I'd never seen the ocean without a ring light.", "Vice City, aber nur von drinnen. Fünf Jahre, und das Meer kannte ich nur mit Ringlicht." },
					{ "Originally? A town in Ambrosia that smells like burnt sugar. My mom drives the school bus.", "Ursprünglich? Ein Ort bei Ambrosia, der nach verbranntem Zucker riecht. Meine Mama fährt da den Schulbus." },
					{ "I had a house with six other creators. Nobody owned a pan. We had forty lamps.", "Ich hab mit sechs anderen Influencern gewohnt. Keiner hatte eine Pfanne. Wir hatten vierzig Lampen." },
				},
				life = {
					{ "I used to have four hundred thousand followers. Now I have Juno, and she walks in front.", "Mir haben mal vierhunderttausend Leute gefolgt. Jetzt hab ich Juno, und die geht vor mir." },
					{ "I still narrate things in my head. Like, she reaches for the water, she's thirsty, link in bio.", "Im Kopf kommentier ich immer noch alles mit. Sie greift zum Wasser, sie hat Durst, Link im Profil." },
					{ "We're walking the whole length of Leonida. Top to bottom. I packed four kinds of dry shampoo.", "Wir laufen einmal durch ganz Leonida. Von oben bis unten. Ich hab vier Sorten Trockenshampoo dabei." },
				},
				sit = {
					{ "Can I sit? I mean, not like, content sitting. Actual sitting.", "Darf ich mich setzen? Also nicht so fürs Foto. Richtig sitzen." },
					{ "My backpack weighs as much as I do. Can we both sit down?", "Mein Rucksack wiegt so viel wie ich. Dürfen wir uns beide setzen?" },
				},
				sat = {
					{ "Oh, this is so good. I'm not even going to describe it. I'm just going to have it.", "Oh, tut das gut. Ich beschreib das jetzt nicht mal. Ich hab's einfach." },
					{ "You know what's crazy? Nobody knows I'm sitting here. It's just happening.", "Weißt du, was verrückt ist? Keiner weiß, dass ich hier sitze. Es passiert einfach nur so." },
				},
				nosit = {
					{ "Totally fine! Boundaries! I've got a whole video about boundaries. It's terrible.", "Völlig okay! Grenzen setzen! Ich hab ein ganzes Video über Grenzen. Es ist furchtbar." },
				},
				eat = {
					{ "Wait, I can just eat it? While it's hot? Without a photo? This is what it tastes like?", "Moment, ich kann das einfach essen? Solange es heiß ist? Ohne Foto? So schmeckt das also?" },
					{ "I promoted meal powder for two years. I'm going to need a minute with this.", "Ich hab zwei Jahre Werbung für Mahlzeitpulver gemacht. Ich brauch kurz einen Moment hiermit." },
				},
				full = {
					{ "I can't, I ate a whole bag of trail mix. Just the chocolate parts. Okay, there's a lot of nuts left.", "Ich kann nicht, ich hab eine ganze Tüte Studentenfutter gegessen. Nur die Schokolade. Nüsse sind noch da." },
				},
				fire = {
					{ "I had a video of a fireplace on my wall screen. Ten hours long. It never once smelled like anything.", "Ich hatte ein Kaminvideo auf dem Bildschirm. Zehn Stunden lang. Gerochen hat das nie nach irgendwas." },
				},
				dog = {
					{ "Oh my gosh, who is this? Does it have an account? No. Good. Stay pure.", "Oh mein Gott, wer bist du denn? Hat das Tier ein Profil? Nein. Gut. Bleib so." },
				},
				night = {
					{ "I bought an app that put stars on the sky in my pictures. They were just here, for free. The whole time.", "Ich hatte eine App, die Sterne in meine Bilder macht. Dabei waren die hier, umsonst. Die ganze Zeit." },
				},
				rain = {
					{ "My hair is doing what it wants, and I've decided to be supportive.", "Meine Haare machen gerade, was sie wollen, und ich hab beschlossen, sie zu unterstützen." },
				},
				rv = {
					{ "I once posed with a camper just like that. It was rented by the hour. It didn't have an engine.", "Mit so einem Camper hab ich mal posiert. Stundenweise gemietet. Der hatte nicht mal einen Motor." },
				},
				music = {
					{ "I know this from a thing where you point at words! It has a second half? It has a second half!", "Das kenn ich aus diesen Kurzvideos! Das geht noch weiter? Das geht ja noch weiter!" },
				},
				join = {
					{ "Okay, I'm just going to ask. Can we stay here for a while? I'm really good at, um. I'll find something.", "Okay, ich frag jetzt einfach. Können wir eine Weile bleiben? Ich bin echt gut in, ähm. Ich find was." },
				},
				joined = {
					{ "Yes! I'm going to be so useful! What's the thing you do with the wood? I'll do that!", "Ja! Ich werd so nützlich sein! Wie heißt das, was man mit dem Holz macht? Das mach ich!" },
				},
				nojoin = {
					{ "No, that's fair! Honestly, best rejection I've ever had. No comments section.", "Nein, voll verständlich! Ehrlich, die netteste Absage meines Lebens. Und ohne Kommentarspalte." },
				},
				camp = {
					{ "I washed a pot! With sand! I watched a beetle for an hour! Who am I?", "Ich hab einen Topf geputzt! Mit Sand! Ich hab eine Stunde einem Käfer zugeschaut! Wer bin ich?" },
					{ "I went to check what time it was, and I picked up a rock. My hand just wanted to hold a phone.", "Ich wollte auf die Uhr schauen und hatte einen Stein in der Hand. Meine Hand wollte nur was halten." },
					{ "There's a word for this feeling. Not blessed. Not obsessed. I think it's just, okay.", "Für das Gefühl gibt's ein Wort. Nicht gesegnet. Nicht besessen. Ich glaub, es heißt einfach: okay." },
					{ "Juno says I hum when I'm happy. Nobody ever told me. It was always under the music.", "Juno sagt, ich summe, wenn ich glücklich bin. Das hat mir nie wer gesagt. Da lief immer Musik drüber." },
					{ "Someone recognized me at the gas station. I said, no, but I get that a lot. It felt amazing.", "An der Tankstelle hat mich wer erkannt. Ich so: Nein, aber das hör ich oft. Das war fantastisch." },
					{ "I made breakfast! It's in the middle of the pan somewhere!", "Ich hab Frühstück gemacht! Es ist da irgendwo in der Mitte der Pfanne!" },
				},
				leave = {
					{ "We've still got half a state to walk. I'm going to remember this without any proof.", "Wir haben noch das halbe Land vor uns. Ich werd mich an das hier erinnern. Ganz ohne Beweis." },
				},
				bye = {
					{ "Okay, bye! Don't like and subscribe!", "Okay, tschüss! Bitte nicht liken und nicht abonnieren!" },
					{ "Love your camp! Never change! Or do! You're allowed!", "Euer Camp ist toll! Bleib genau so! Oder auch nicht! Darfst du!" },
				},
			},
			stories = {
				{
					{ "So I went viral for falling off a paddleboard. I said it was an accident. It was take nineteen.", "Viral ging ich, weil ich vom Paddelbrett gefallen bin. Ich sagte, es war ein Unfall. Es war Versuch neunzehn." },
					{ "By then I was so cold my lips were blue, so they put a filter on it. Everybody asked about the lipstick.", "Da hatte ich vor Kälte schon blaue Lippen, also kam ein Filter drüber. Alle fragten nach dem Lippenstift." },
					{ "I ended up selling that lipstick. It was called Undertow. I made more from it than my mom makes in ten years.", "Den Lippenstift hab ich dann verkauft. Ich hab damit mehr verdient als meine Mama in zehn Jahren." },
				},
				{
					{ "One day I cried on camera. A real one, my grandpa had just died. I forgot it was recording.", "Einmal hab ich vor der Kamera geweint. Echt, mein Opa war gerade gestorben. Ich hatte vergessen, dass sie läuft." },
					{ "My manager called it raw. He said, can you do that again on Thursday? With the sponsor's mug?", "Mein Manager fand es total authentisch. Er meinte: Geht das Donnerstag noch mal? Mit der Tasse vom Sponsor?" },
					{ "And the thing I can't get past is, I said, what time?", "Und worüber ich nicht wegkomme, ist, dass ich gesagt hab: Um wie viel Uhr?" },
				},
				{
					{ "Someone wrote me a real letter. On paper. Fifteen years old, and she'd stopped eating to look like my legs.", "Eine hat mir einen richtigen Brief geschrieben. Fünfzehn. Sie aß nichts mehr, um Beine zu haben wie ich." },
					{ "Those weren't my legs. We stretched them. There was a slider for it.", "Das waren nicht meine Beine. Die haben wir länger gezogen. Dafür gab's einen Regler." },
					{ "I drove to her house. Four hours. I sat in her kitchen with my actual legs. We made pancakes.", "Ich bin hingefahren. Vier Stunden. Ich saß in ihrer Küche, mit meinen echten Beinen. Es gab Pfannkuchen." },
				},
				{
					{ "Everybody thinks I'm walking this trail to find myself. I let them. It's a better caption.", "Alle denken, ich lauf diesen Weg, um mich selbst zu finden. Ich lass sie. Klingt halt gut." },
					{ "It's not for me. It's Juno's list. I just carry the heavy stuff and tell her what's on the left.", "Dabei ist es gar nicht für mich. Es ist Junos Liste. Ich trag das Schwere und sag ihr, was links von ihr ist." },
					{ "She'll tell you why if she wants to. I spent years making people look at me. Now I look at things for her.", "Warum, erzählt sie dir selbst, wenn sie will. Jahrelang sollten alle mich anschauen. Jetzt schau ich für sie." },
				},
			},
		},
		{ id = "g06", name = "Juno", sex = "f", age = "young", look = "hiker", voice = "af_jessica", speed = 0.94, job = "former camera operator",
			lines = {
				hello = {
					{ "Hi. You're standing in good light. That's all. Hi.", "Hi. Du stehst in gutem Licht. Das war's schon. Hi." },
					{ "Juno. I'd wave, but I'm holding everything we own.", "Juno. Ich würd winken, aber ich trag gerade alles, was wir besitzen." },
					{ "Nobody's filming. I always say that first. It's a leftover.", "Hier filmt keiner. Das sag ich immer zuerst. Ist noch von früher." },
				},
				again = {
					{ "Same place, different sky. I wanted to compare.", "Gleicher Ort, anderer Himmel. Ich wollte vergleichen." },
					{ "You remembered me. Usually people remember the one next to me.", "Du hast mich wiedererkannt. Sonst merken sich alle die neben mir." },
				},
				from = {
					{ "A small island town past the last bridge. My dad fixed televisions until people stopped fixing things.", "Ein Inselort hinter der letzten Brücke. Mein Vater hat Fernseher repariert, bis keiner mehr was reparierte." },
					{ "I went to film school in Vice City. I wanted to make sad movies. I made skincare.", "Ich war in Vice City auf der Filmschule. Ich wollte traurige Filme machen. Es wurde Hautpflege." },
					{ "Technically I'm from behind the camera. You could look at five years of my life and never see me in it.", "Eigentlich komm ich von hinter der Kamera. Fünf Jahre meines Lebens, und ich bin auf keinem Bild." },
				},
				life = {
					{ "I count steps. Not for fitness. I like knowing where things are.", "Ich zähl meine Schritte. Nicht wegen Fitness. Ich weiß gern, wo die Dinge sind." },
					{ "Kit talks, I navigate. If we ever switch jobs, call somebody.", "Kit redet, ich navigiere. Falls wir das je tauschen, ruf Hilfe." },
					{ "I own two shirts, one good knife, and nine hours of footage of a girl learning to use a can opener.", "Ich hab zwei Shirts, ein gutes Messer und neun Stunden Material von einer, die einen Dosenöffner lernt." },
				},
				sit = {
					{ "Could I sit on this side? I like to have things in front of me.", "Kann ich auf diese Seite? Ich hab die Dinge gern vor mir." },
					{ "Is that a chair or a stool? I'll take either. I'm just checking the height.", "Ist das ein Stuhl oder ein Hocker? Mir ist beides recht. Ich schau nur, wie hoch er ist." },
				},
				sat = {
					{ "Okay. Good frame. Fire, bottom left. You, center. I'd hold on this.", "Okay. Gutes Bild. Feuer unten links. Du in der Mitte. Das würd ich lange stehen lassen." },
					{ "I'm not being rude. I'm just looking. I do it kind of hard.", "Ich will nicht unhöflich sein. Ich schau nur. Das mach ich ziemlich gründlich." },
				},
				nosit = {
					{ "Copy that.", "Alles klar." },
				},
				eat = {
					{ "Thanks. Hand it to me here, right in front. Perfect.", "Danke. Gib's mir hierhin, direkt vor mich. Perfekt." },
					{ "Crispy on one side. Somebody was distracted. I like it better this way.", "Auf einer Seite kross. Da war wer abgelenkt. So mag ich es lieber." },
				},
				full = {
					{ "I'm good. I had a third of Kit's cooking. That's three meals.", "Passt schon. Ich hatte ein Drittel von Kits Essen. Das sind drei Mahlzeiten." },
				},
				fire = {
					{ "You can't light that artificially. People have tried. They all look like they're standing in an oven.", "So ein Licht kriegst du künstlich nicht hin. Haben viele versucht. Alle sehen aus wie im Backofen." },
				},
				dog = {
					{ "It walked up on my left, and I didn't notice. Sneaky. Come around here where I can see you.", "Das Tier kam von links, und ich hab's nicht gemerkt. Schleicher. Komm rum, damit ich dich sehen kann." },
				},
				night = {
					{ "Everyone looks up and says, wow. I count them. It's a good way to check something.", "Alle gucken hoch und sagen: Wow. Ich zähle sie. Damit kann man gut was überprüfen." },
				},
				rain = {
					{ "Leave the camera in the bag and just get wet. I wish someone had told me that sooner.", "Kamera in der Tasche lassen und nass werden. Hätte mir das mal früher einer gesagt." },
				},
				rv = {
					{ "Everything within arm's reach. That's smart. You could live in there with your eyes closed.", "Alles in Reichweite. Das ist klug. Da drin könntest du mit geschlossenen Augen wohnen." },
				},
				music = {
					{ "Shh, sorry. The next bit is the good bit.", "Pst, sorry. Jetzt kommt gleich die gute Stelle." },
				},
				join = {
					{ "I'd like to stay a few days. I've got a reason, but you don't need it.", "Ich würd gern ein paar Tage bleiben. Ich hab einen Grund, aber den brauchst du nicht." },
				},
				joined = {
					{ "Good. Walk me around once, slowly. Then I'll know it.", "Gut. Führ mich einmal langsam rum. Dann kenn ich mich aus." },
				},
				nojoin = {
					{ "Understood. It's a good spot. Look at it for me sometimes.", "Verstanden. Ist ein guter Platz. Schau ihn ab und zu für mich an." },
				},
				camp = {
					{ "Fourteen steps from the fire to the door. In case you ever need it.", "Vierzehn Schritte vom Feuer bis zur Tür. Falls du es mal brauchst." },
					{ "Please don't move the cooler. Or do, but tell me.", "Bitte schieb die Kühlbox nicht weg. Oder doch, aber sag's mir." },
					{ "I shot two minutes today. The steam on your cup. That was the whole day, really.", "Zwei Minuten hab ich heute gedreht. Den Dampf über deiner Tasse. Das war eigentlich der ganze Tag." },
					{ "Kit's asleep with her mouth open. I'm keeping that one for blackmail.", "Kit schläft mit offenem Mund. Das heb ich mir zum Erpressen auf." },
					{ "Your face is easy to remember. It's got good corners.", "Dein Gesicht kann man sich gut merken. Es hat gute Kanten." },
					{ "The green here is about six different greens. I'm trying to learn them all.", "Das Grün hier sind ungefähr sechs verschiedene Grüns. Ich versuch, mir alle zu merken." },
				},
				leave = {
					{ "That's a wrap on this one. I've got it. I mean, I've really got it.", "Klappe, die letzte. Ich hab's im Kasten. Ich mein, richtig im Kopf." },
				},
				bye = {
					{ "Bye. Stay in the light.", "Tschüss. Bleib im Licht." },
					{ "We'll go before Kit makes friends with your trash can.", "Wir gehen, bevor Kit sich mit deinem Mülleimer anfreundet." },
				},
			},
			stories = {
				{
					{ "People ask what I did on her channel. I held the camera. I also held the soup, her coat, and the fish.", "Alle fragen, was ich auf ihrem Kanal gemacht hab. Kamera gehalten. Und die Suppe, ihren Mantel und den Fisch." },
					{ "There was a fish day. She was supposed to kiss it. She apologized to it first, for eleven minutes.", "Es gab einen Fischtag. Sie sollte ihn küssen. Vorher hat sie sich elf Minuten bei ihm entschuldigt." },
					{ "They cut that part. I've still got it. It's the best thing we ever made.", "Das haben sie rausgeschnitten. Ich hab's noch. Es ist das Beste, was wir je gemacht haben." },
				},
				{
					{ "I have a second hard drive nobody knew about. It's all the stuff after somebody says cut.", "Ich hab eine zweite Festplatte, von der keiner wusste. Da ist alles drauf, was nach dem Schnitt kam." },
					{ "Kit yelling at a seagull. Kit eating my lunch. Kit asleep on a pile of cables in a ball gown.", "Kit schreit eine Möwe an. Kit isst mein Mittagessen. Kit schläft im Ballkleid auf einem Kabelhaufen." },
					{ "That's how I found out she was my friend. I was editing, and I noticed I was never bored.", "So hab ich gemerkt, dass sie meine Freundin ist. Beim Schneiden war mir nie langweilig." },
				},
				{
					{ "You've noticed, right? I turn my whole head to look at things.", "Dir ist es aufgefallen, oder? Dass ich immer den ganzen Kopf drehe, wenn ich was anschaue." },
					{ "My eyes are closing in. From the edges. Like when an old movie ends and the circle gets small.", "Meine Augen gehen zu. Vom Rand her. Wie im alten Film, wenn am Ende der Kreis kleiner wird." },
					{ "The doctor gave me two years, maybe four. She was very nice about it. I remember her earrings.", "Zwei Jahre, vielleicht vier, sagt die Ärztin. Sie war sehr nett dabei. Ich weiß noch, welche Ohrringe sie trug." },
					{ "So I wrote a list of what I want to have in here, for later. Kit read it, and quit that same day.", "Also hab ich aufgeschrieben, was ich da oben drin haben will. Kit hat's gelesen und am selben Tag gekündigt." },
				},
				{
					{ "Do you want to know what's on the list? It isn't big. A heron taking off. Snow, but that one's difficult here.", "Willst du wissen, was auf der Liste steht? Nichts Großes. Ein Reiher, der losfliegt. Schnee, hier schwierig." },
					{ "Somebody laughing who doesn't know I'm looking. Got that one. Got a lot of that one.", "Jemand, der lacht und nicht weiß, dass ich hinschaue. Hab ich. Davon hab ich viel." },
					{ "Number thirty is a stranger's fire. I crossed it off when we met you.", "Nummer dreißig ist das Feuer von jemand Fremdem. Das hab ich gestrichen, als wir dich getroffen haben." },
				},
			},
		},
		{ id = "g07", name = "Earl", sex = "m", age = "old", look = "camper", voice = "am_onyx", speed = 0.86, job = "retired bus driver from Vice City",
			lines = {
				hello = {
					{ "Well, now. This looks like a stop. I believe I'll get off here.", "Na, sieh an. Das sieht nach einer Haltestelle aus. Hier steig ich wohl aus." },
					{ "Good to see you. Earl's the name. Watch your step, it's uneven there.", "Schön, dich zu sehen. Earl heiß ich. Pass auf, da ist es uneben." },
					{ "Don't mind me. I say hello to everybody. Did it for a living.", "Stör dich nicht an mir. Ich grüße jeden. Davon hab ich mal gelebt." },
				},
				again = {
					{ "There you are. Right on schedule. I like a person I can set my watch by.", "Da bist du ja. Ganz pünktlich. Ich mag Leute, nach denen man die Uhr stellen kann." },
					{ "Now, I know this face. Don't tell me. It's a good face. It'll come.", "Das Gesicht kenn ich doch. Sag nichts. Es ist ein gutes Gesicht. Gleich hab ich's." },
				},
				from = {
					{ "Vice City. Route forty, north end to the beach and back. Thirty-three years.", "Vice City. Linie vierzig, vom Nordende bis zum Strand und zurück. Dreiunddreißig Jahre." },
					{ "I grew up four doors down from the bus depot. Other kids had the ocean. I had diesel.", "Vier Häuser neben dem Busdepot bin ich groß geworden. Andere hatten das Meer. Ich hatte Diesel." },
					{ "My mother cleaned rooms on the beach, back when we couldn't swim on it. I drove right past it every day. On time.", "Meine Mutter putzte am Strand die Zimmer, als wir da nicht baden durften. Ich fuhr jeden Tag vorbei. Pünktlich." },
				},
				life = {
					{ "I never had an accident. One pigeon. And that pigeon had it coming.", "Ich hatte nie einen Unfall. Eine Taube. Und die hatte es drauf angelegt." },
					{ "Slow is a speed. People forget that. It's down there at the bottom of the dial.", "Langsam ist auch eine Geschwindigkeit. Das vergessen alle. Steht ganz unten auf dem Tacho." },
					{ "My son does the driving now. I sit up front and keep my foot off a brake that isn't there.", "Mein Sohn fährt jetzt. Ich sitz vorn und nehm den Fuß von einer Bremse, die es nicht gibt." },
				},
				sit = {
					{ "Would you have a seat for an old driver? Facing forward, if you've got it.", "Hättest du einen Platz für einen alten Fahrer? In Fahrtrichtung, wenn's geht." },
					{ "I spent my life sitting down, and I'm still not tired of it. Do you mind?", "Mein Leben lang hab ich gesessen, und ich hab noch nicht genug davon. Darf ich?" },
				},
				sat = {
					{ "Ah. And nobody pulling the cord.", "Ah. Und keiner drückt auf Halt." },
					{ "This right here is what I used to call the end of the line. In a good way.", "Genau das hab ich früher Endstation genannt. Im guten Sinn." },
				},
				nosit = {
					{ "That's all right. Standing room only. I've said it many a time.", "Schon gut. Nur noch Stehplätze. Hab ich selbst oft genug gesagt." },
				},
				eat = {
					{ "Now that's a hot meal. I ate lunch out of a paper bag for thirty years, at a red light.", "Das nenn ich eine warme Mahlzeit. Dreißig Jahre hab ich an der roten Ampel aus der Tüte gegessen." },
					{ "Mm. Lord. Somebody taught you right.", "Mm. Herrje. Da hat dir jemand was Ordentliches beigebracht." },
				},
				full = {
					{ "Thank you kindly, but I've had my supper. I think I've had my supper.", "Vielen Dank, aber ich hab schon gegessen. Ich glaub, ich hab schon gegessen." },
				},
				fire = {
					{ "A fire's like a front porch. Sooner or later, everybody tells you something.", "Ein Feuer ist wie eine Veranda. Früher oder später erzählt dir jeder was." },
				},
				dog = {
					{ "I had one ride my bus every Tuesday. Alone. Got on at the park, got off at the butcher.", "So einer ist jeden Dienstag bei mir mitgefahren. Allein. Am Park rein, beim Metzger raus." },
				},
				night = {
					{ "First bus went out at four forty. I've seen more of that sky than most astronomers.", "Der erste Bus ging um vier Uhr vierzig. Ich hab mehr von dem Himmel gesehen als mancher Sternforscher." },
				},
				rain = {
					{ "Rain meant a full bus. Strangers sharing umbrellas. I always liked the rain.", "Regen hieß voller Bus. Fremde unter einem Schirm. Ich hab Regen immer gemocht." },
				},
				rv = {
					{ "She's got good mirrors. You can tell a lot about a vehicle by its mirrors.", "Der hat gute Spiegel. An den Spiegeln erkennst du ein Fahrzeug." },
				},
				music = {
					{ "Oh, now. Leave that on. I met my wife to something like that.", "Oh, warte. Lass das an. Bei so was hab ich meine Frau kennengelernt." },
				},
				join = {
					{ "My boy worries about the driving. Could we lay over here a day or two?", "Mein Junge macht sich Sorgen wegen der Fahrerei. Könnten wir hier ein, zwei Tage Pause machen?" },
				},
				joined = {
					{ "Bless you. I'll take the seat by the door. Old habit.", "Du bist ein Schatz. Ich nehm den Platz an der Tür. Alte Gewohnheit." },
				},
				nojoin = {
					{ "That's fine. There's always another one coming.", "Ist in Ordnung. Es kommt immer noch einer." },
				},
				camp = {
					{ "I set the table for six. I don't know who's coming, but I like to be ready.", "Ich hab für sechs gedeckt. Ich weiß nicht, wer kommt, aber ich bin gern bereit." },
					{ "All clear behind you. I checked.", "Hinter dir ist alles frei. Ich hab geguckt." },
					{ "Four forty this morning, I stood up and put my cap on. Then I sat back down.", "Heute früh um vier Uhr vierzig bin ich aufgestanden und hab die Mütze aufgesetzt. Dann wieder hin." },
					{ "You remind me of somebody on the late run. Never had the right change. Always had a story.", "Du erinnerst mich an wen aus dem Spätbus. Nie passendes Geld. Immer eine Geschichte." },
					{ "I've got the names of the stops on a card in my pocket. I don't need it. I like having it.", "In der Tasche hab ich eine Karte mit den Haltestellen. Ich brauch sie nicht. Ich hab sie nur gern da." },
					{ "Listen to that. No engine. Took me a while to like it.", "Hör mal. Kein Motor. Hat gedauert, bis mir das gefiel." },
				},
				leave = {
					{ "This is where we transfer. You've been good company. Mind the gap, now.", "Hier steigen wir um. Du warst gute Gesellschaft. Und gib auf dich acht." },
				},
				bye = {
					{ "You have a blessed evening, and hold on till we come to a complete stop.", "Gesegneten Abend dir, und halt dich fest, bis der Wagen steht." },
					{ "Get home safe. Wherever you've got that parked.", "Komm gut heim. Wo immer du das gerade geparkt hast." },
				},
			},
			stories = {
				{
					{ "There was a woman who rode my bus every day. Yellow umbrella, sun or rain. Always sat right behind me.", "Da war eine Frau, die fuhr jeden Tag mit mir. Gelber Schirm, bei jedem Wetter. Immer direkt hinter mir." },
					{ "Eight months, we never said a word past good morning. Then one day, I missed her stop.", "Acht Monate lang nur guten Morgen. Und dann bin ich eines Tages an ihrer Haltestelle vorbeigefahren." },
					{ "She says, driver, that was me. I said, ma'am, I know. I wasn't ready for you to get off.", "Sie sagt: Fahrer, das war meine. Ich sag: Ich weiß. Ich war noch nicht so weit, dass Sie aussteigen." },
					{ "Forty-one years, me and Lorraine.", "Einundvierzig Jahre wurden es, mit mir und Lorraine." },
				},
				{
					{ "Hurricane coming, whole city shut down. Dispatch says, bring them in, Earl. Park it.", "Ein Hurrikan im Anmarsch, die ganze Stadt dicht. Die Zentrale sagt: Komm rein, Earl. Stell ihn ab." },
					{ "I had nineteen people on that bus with no car and no place to go. So my radio broke. Funny thing.", "Ich hatte neunzehn Leute drin, ohne Auto, ohne Bleibe. Da ging mein Funkgerät kaputt. Komische Sache." },
					{ "I drove route forty all the way out of town. Two hundred miles. Made every stop on the way.", "Ich bin mit der Linie vierzig raus aus der Stadt gefahren. Dreihundert Kilometer. Mit allen Haltestellen." },
					{ "They wrote me up for it. I've got that paper framed.", "Dafür gab's eine Abmahnung. Die hab ich eingerahmt." },
				},
				{
					{ "Did I tell you about the woman with the yellow umbrella?", "Hab ich dir von der Frau mit dem gelben Schirm erzählt?" },
					{ "I did. I can see it on your face. You let me start, though. That was kind.", "Hab ich. Ich seh's dir an. Aber du hast mich anfangen lassen. Das war nett." },
					{ "It's getting so the stops come out of order. First I lose the small ones. The laundromat. The bank.", "Die Haltestellen kommen langsam durcheinander. Erst verlier ich die kleinen. Den Waschsalon. Die Bank." },
					{ "But I'll tell you, I have never once missed hers since.", "Aber ich sag dir was, an ihrer bin ich nie wieder vorbeigefahren." },
				},
				{
					{ "I made my boy promise me something. I said, when the day comes that I don't know you, don't argue with me.", "Mein Junge musste mir was versprechen. Wenn der Tag kommt, an dem ich dich nicht kenne, streit nicht mit mir." },
					{ "Don't say, Daddy, it's me. Just tell me good morning and sit down behind me.", "Sag nicht: Papa, ich bin's. Sag einfach guten Morgen und setz dich hinter mich." },
					{ "I've driven strangers my whole life. I know how to be good to a stranger.", "Ich hab mein Leben lang Fremde gefahren. Ich weiß, wie man gut zu Fremden ist." },
					{ "That's what I've got for you, too. Good morning. Sit down. We'll get there.", "Das gilt auch für dich. Guten Morgen. Setz dich. Wir kommen schon an." },
				},
			},
		},
		{ id = "g08", name = "Terrence", sex = "m", age = "mid", look = "camper", voice = "am_echo", speed = 1.03, job = "insurance adjuster on leave",
			lines = {
				hello = {
					{ "Hello. Nice clearance on both sides, no overhanging branches. Sorry. I'm an insurance adjuster.", "Hallo. Schön Abstand, keine morschen Äste drüber. Entschuldige. Ich mach Schadensgutachten." },
					{ "Terrence. If an older gentleman came through here being charming, he's with me.", "Terrence. Wenn hier ein älterer Herr durchkam und charmant war, der gehört zu mir." },
					{ "Hi. I'll be honest, I needed ten minutes of talking to somebody new.", "Hi. Ehrlich gesagt hab ich zehn Minuten mit jemand Neuem gebraucht." },
				},
				again = {
					{ "You again. Good. I wasn't sure I'd dreamed how calm it was here.", "Du wieder. Gut. Ich dachte schon, ich hätte geträumt, wie ruhig es hier ist." },
					{ "Same camp, no visible damage. I'm impressed. That's my highest compliment.", "Selbes Camp, keine sichtbaren Schäden. Respekt. Ein größeres Lob hab ich nicht." },
				},
				from = {
					{ "Vice City. I grew up in the second seat of the number forty bus. Did my homework there.", "Vice City. Ich bin auf dem zweiten Sitz der Linie vierzig groß geworden. Da hab ich Hausaufgaben gemacht." },
					{ "I live in a condo with a very good flood policy. I wrote it myself.", "Ich wohn in einem Apartment mit sehr guter Hochwasserpolice. Die hab ich selbst geschrieben." },
					{ "Officially, I'm from a desk on the ninth floor. I took six months. They asked why. I said, my father.", "Offiziell komm ich vom Schreibtisch, neunter Stock. Sechs Monate hab ich frei. Grund: mein Vater." },
				},
				life = {
					{ "After a storm, I'm the man with the clipboard. Nobody has ever been glad to see a clipboard.", "Nach dem Sturm bin ich der Mann mit dem Klemmbrett. Über ein Klemmbrett hat sich noch nie wer gefreut." },
					{ "I know the price of everything in a house. Couch, curtains, roof. There's no line for the smell of it.", "Ich kenn von allem im Haus den Preis. Sofa, Gardinen, Dach. Für den Geruch gibt's keine Zeile." },
					{ "I pack a first aid kit, and a backup first aid kit. My therapist calls it a personality.", "Ich hab einen Verbandskasten dabei und einen Ersatzverbandskasten. Meine Therapeutin nennt das Charakter." },
				},
				sit = {
					{ "Is that chair rated for, never mind. Is it free?", "Ist der Stuhl zugelassen für, ach, egal. Ist er frei?" },
					{ "If I sit down, I might not get up for a while. I want you to consent to that.", "Wenn ich mich setze, steh ich so schnell nicht wieder auf. Nur damit du Bescheid weißt. Darf ich?" },
				},
				sat = {
					{ "I just heard my own shoulders come down.", "Ich hab gerade gehört, wie meine Schultern runtergehen." },
					{ "Okay. For five minutes, nothing here is my responsibility. That's wild.", "Okay. Fünf Minuten lang bin ich hier für nichts zuständig. Verrückt." },
				},
				nosit = {
					{ "Understood. No hard feelings, no paperwork.", "Verstanden. Kein Groll, kein Papierkram." },
				},
				eat = {
					{ "Thank you. Is it cooked through? It's cooked through. I'm letting it go.", "Danke. Ist das durch? Es ist durch. Ich lass los." },
					{ "I've been eating whatever Dad doesn't finish. This is a real promotion.", "Ich hab bis jetzt Papas Reste gegessen. Das hier ist eine echte Beförderung." },
				},
				full = {
					{ "I'm all right, thanks. Stress is very filling.", "Passt schon, danke. Stress macht ungeheuer satt." },
				},
				fire = {
					{ "Ten feet from the vehicle, stones all around, water nearby. I could kiss you.", "Drei Meter Abstand zum Wagen, Steine drum rum, Wasser daneben. Ich könnt dich knutschen." },
				},
				dog = {
					{ "Does it bite? I'm only asking for the form in my head.", "Beißt das Tier? Ich frag nur für das Formular in meinem Kopf." },
				},
				night = {
					{ "Every one of those is on fire, and none of it is covered.", "Jeder einzelne von denen brennt, und keiner ist versichert." },
				},
				rain = {
					{ "Water's running away from the camper. You've got good drainage. I'm not joking, I'm happy for you.", "Das Wasser läuft vom Camper weg. Gutes Gefälle. Kein Witz, ich freu mich für dich." },
				},
				rv = {
					{ "Tires are good, gas line looks good. Most people I meet are living in a lit match.", "Reifen gut, Gasleitung sieht gut aus. Die meisten Leute, die ich treffe, wohnen in einem Streichholz." },
				},
				music = {
					{ "That's one of Dad's. If he hears it, he'll tell you about the umbrella. Let him.", "Das ist eins von Papas Liedern. Wenn er's hört, erzählt er vom Regenschirm. Lass ihn." },
				},
				join = {
					{ "Dad slept through last night. First time in weeks. Could we stay? A few days, that's all.", "Papa hat letzte Nacht durchgeschlafen. Zum ersten Mal seit Wochen. Könnten wir ein paar Tage bleiben?" },
				},
				joined = {
					{ "Thank you. I mean it. I made a list of what we'll do so we're not in your way.", "Danke. Wirklich. Ich hab eine Liste gemacht, damit wir dir nicht im Weg sind." },
				},
				nojoin = {
					{ "Of course. I'd have said no to us, too, on paper.", "Klar. Auf dem Papier hätte ich uns auch abgelehnt." },
				},
				camp = {
					{ "I put reflective tape on the tent ropes. You'll thank me at two in the morning.", "Ich hab Reflektorband an die Zeltschnüre gemacht. Nachts um zwei wirst du mir danken." },
					{ "If you see Dad walking toward the road, don't shout. Just ask him what time the next one's due.", "Wenn Papa Richtung Straße läuft, nicht rufen. Frag ihn einfach, wann der nächste kommt." },
					{ "I didn't check the weather today. I looked up. I'm told that also works.", "Ich hab heute nicht aufs Wetter-Radar geschaut. Nur nach oben. Soll ja auch gehen." },
					{ "We played cards. He cheated. It was the best hour of the week.", "Wir haben Karten gespielt. Er hat geschummelt. Es war die beste Stunde der Woche." },
					{ "Smoke alarm's in the camper, fresh battery. I didn't ask. I'm sorry. I'm not sorry.", "Im Camper ist jetzt ein Rauchmelder, frische Batterie. Ich hab nicht gefragt. Tut mir leid. Tut's nicht." },
					{ "I found him talking to your chair. He was asking it for exact change. We both laughed.", "Er hat mit deinem Stuhl geredet. Er wollte passendes Kleingeld. Da mussten wir beide lachen." },
				},
				leave = {
					{ "We've got to keep to the route. He gets restless if we skip a stop. Thank you, for all of it.", "Wir müssen auf der Strecke bleiben. Er wird unruhig, wenn wir was auslassen. Danke, für alles." },
				},
				bye = {
					{ "Keep that extinguisher where you can reach it. That's how I say take care.", "Halt den Feuerlöscher griffbereit. So sag ich: Pass auf dich auf." },
					{ "I'd better go and see who he's made friends with.", "Ich schau lieber mal, mit wem er sich schon wieder angefreundet hat." },
				},
			},
			stories = {
				{
					{ "A man filed a claim for a jet ski in his living room. Third floor. Hurricane, he says.", "Ein Mann meldet mir einen Jetski im Wohnzimmer. Dritter Stock. Der Hurrikan, sagt er." },
					{ "I go there. There is a jet ski in his living room. On the third floor. Not a scratch on the door.", "Ich fahr hin. Da steht ein Jetski im Wohnzimmer. Im dritten Stock. Kein Kratzer an der Tür." },
					{ "I said, sir, how did it get in? He said, that's what I pay you people for.", "Ich sag: Wie kam der hier rein? Er sagt: Dafür bezahl ich euch ja." },
					{ "We paid. Honestly, I just wanted to leave.", "Wir haben gezahlt. Ehrlich, ich wollte nur noch raus da." },
				},
				{
					{ "I once turned down a woman's roof. Wind damage was covered. Water wasn't. It was the water.", "Ich hab mal einer Frau das Dach abgelehnt. Wind war versichert, Wasser nicht. Es war das Wasser." },
					{ "She didn't yell. She made me a coffee in a kitchen with no ceiling, and she said, you're only doing your job.", "Sie schrie nicht. Sie hat mir in der Küche ohne Decke Kaffee gemacht und gesagt: Sie machen nur Ihre Arbeit." },
					{ "I got a bonus that year. I've still got the cup. She'd told me to keep it.", "Ich hab in dem Jahr einen Bonus gekriegt. Die Tasse hab ich noch. Die sollte ich behalten." },
				},
				{
					{ "When Dad retired, they gave him a clock. Can you believe that? A man who was never late.", "Zur Rente haben sie Papa eine Uhr geschenkt. Kannst du dir das vorstellen? Einem Mann, der nie zu spät kam." },
					{ "Last winter I found him in the street at four forty in his uniform. Waiting for his bus.", "Letzten Winter fand ich ihn um vier Uhr vierzig auf der Straße. In Uniform. Er wartete auf seinen Bus." },
					{ "I didn't know what to do. So I pulled the car up, opened the door, and said, good morning.", "Ich wusste nicht, was tun. Also hab ich mit dem Auto gehalten, die Tür aufgemacht und guten Morgen gesagt." },
					{ "He got in. He said, you're early, son. And he told me every stop, all the way to the beach.", "Er stieg ein. Du bist früh dran, mein Junge, sagt er. Und nannte mir jede Haltestelle bis zum Strand." },
				},
				{
					{ "This whole trip, he thinks I'm being nice to him. I'm recording him. I've got a little machine in my shirt.", "Er denkt, ich mach die Reise ihm zuliebe. Ich nehm ihn auf. Ich hab ein kleines Gerät in der Hemdtasche." },
					{ "The stops, Mom's umbrella, the pigeon. I've got the umbrella story sixty-one times.", "Die Haltestellen, Mamas Schirm, die Taube. Die Schirmgeschichte hab ich einundsechzig Mal." },
					{ "It's a little different every time. Once it was red. I used to correct him.", "Jedes Mal ist sie ein bisschen anders. Einmal war er rot. Früher hab ich ihn verbessert." },
					{ "Remember that woman's roof? I sent her a check last month. My own. I'm done telling people what isn't covered.", "Weißt du noch, das Dach der Frau? Ich hab ihr letzten Monat Geld geschickt. Mein eigenes. Genug abgelehnt." },
				},
			},
		},
		{ id = "g09", name = "Nigel", sex = "m", age = "old", look = "camper", voice = "bm_george", speed = 1, job = "retired railway clerk from England",
			lines = {
				hello = {
					{ "Good heavens, a proper camp. Somebody here can tie a knot. Nigel. How do you do?", "Du meine Güte, ein ordentliches Camp. Hier kann jemand Knoten. Nigel. Sehr erfreut." },
					{ "Excuse the intrusion. I'm conducting a small survey of places that actually exist.", "Entschuldige die Störung. Ich mache eine kleine Erhebung über Orte, die es wirklich gibt." },
					{ "Hello there. You wouldn't happen to own a stapler? No. Nobody ever does.", "Hallo. Du hast nicht zufällig einen Tacker? Nein. Den hat nie einer." },
				},
				again = {
					{ "Ah, you're still in the same place. You've no idea how refreshing I find that.", "Ah, du bist noch am selben Ort. Du ahnst nicht, wie wohltuend ich das finde." },
					{ "Hello again. I've written about you, by the way. Page forty. Favourably.", "Hallo noch mal. Ich hab übrigens über dich geschrieben. Seite vierzig. Wohlwollend." },
				},
				from = {
					{ "England. A small town with a large car park. It rains there in a very organised way.", "England. Ein kleiner Ort mit großem Parkplatz. Der Regen ist dort sehr gut organisiert." },
					{ "I was thirty-seven years with the railway. Lost property and complaints. Mostly complaints.", "Siebenunddreißig Jahre bei der Bahn. Fundsachen und Beschwerden. Hauptsächlich Beschwerden." },
					{ "At home we have a semi-detached house and a hedge. I think about that hedge. I wonder who's winning.", "Daheim haben wir eine Doppelhaushälfte und eine Hecke. Ich denk oft an die Hecke. Wer wohl gerade gewinnt." },
				},
				life = {
					{ "We bought a timeshare. Sea view, two bedrooms, balcony. What we own is a photograph of one.", "Wir haben eine Ferienwohnung gekauft. Meerblick, zwei Zimmer, Balkon. Was wir besitzen, ist ein Foto davon." },
					{ "I've written one hundred and sixty-two letters to that company. I number them.", "Hundertzweiundsechzig Briefe hab ich der Firma geschrieben. Ich nummeriere sie." },
					{ "I don't get angry. I get thorough.", "Ich werde nicht wütend. Ich werde gründlich." },
				},
				sit = {
					{ "Might I trouble you for a chair? I've been standing on principle since Tuesday.", "Dürfte ich um einen Stuhl bitten? Ich steh seit Dienstag, aus Prinzip." },
					{ "Is there a queue for that seat? I'm quite happy to form one.", "Gibt es für den Platz eine Schlange? Ich stell mich auch gern allein an." },
				},
				sat = {
					{ "Splendid. Actual chair, as described. You could teach some people a thing or two.", "Großartig. Ein echter Stuhl, wie beschrieben. Davon könnten sich gewisse Leute was abschauen." },
					{ "Do you know, this is a better balcony than the one we paid for.", "Weißt du, das hier ist ein besserer Balkon als der, den wir bezahlt haben." },
				},
				nosit = {
					{ "Quite right. I shan't be writing to anybody about it.", "Ganz recht. Darüber schreib ich niemandem einen Brief." },
				},
				eat = {
					{ "How very kind. Is it spicy? It's spicy. No, no. One perseveres.", "Wie überaus nett. Ist das scharf? Es ist scharf. Nein, nein. Man hält durch." },
					{ "I'll give this four stars. It would be five, but I've never given five.", "Dafür geb ich vier Sterne. Es wären fünf, aber fünf hab ich noch nie gegeben." },
				},
				full = {
					{ "You're very generous, but I've had a biscuit.", "Sehr großzügig, aber ich hatte schon einen Keks." },
				},
				fire = {
					{ "We had an electric one with plastic coals. I'm beginning to suspect it wasn't the same thing.", "Wir hatten ein elektrisches mit Plastikkohle. Langsam glaub ich, das war nicht dasselbe." },
				},
				dog = {
					{ "Good evening to you too. I don't believe we've been introduced. It's looking right through me.", "Dir auch einen guten Tag. Wir wurden uns nicht vorgestellt. Das Tier schaut glatt durch mich hindurch." },
				},
				night = {
					{ "In thirty-seven years, I never saw a timetable as reliable as that.", "In siebenunddreißig Jahren hab ich keinen Fahrplan gesehen, der so zuverlässig war wie der da oben." },
				},
				rain = {
					{ "Is that all? I've had wetter sandwiches.", "Ist das alles? Ich hatte schon nassere Butterbrote." },
				},
				rv = {
					{ "Four wheels, a door, a roof. It exists. You've no idea how few properties can say that.", "Vier Räder, eine Tür, ein Dach. Es existiert. Das können nur wenige Immobilien von sich sagen." },
				},
				music = {
					{ "Is there a volume at which that could be less? No? Then I shall learn to enjoy it.", "Gibt es davon auch eine leisere Lautstärke? Nein? Dann lerne ich, es zu mögen." },
				},
				join = {
					{ "I have a somewhat delicate question. Would you object to neighbours? Very tidy ones?", "Ich hätte da eine etwas heikle Frage. Hättest du was gegen Nachbarn? Sehr ordentliche?" },
				},
				joined = {
					{ "Marvellous. I'll draw up a rota. You won't have to follow it. I just need there to be one.", "Wunderbar. Ich mach einen Dienstplan. Keiner muss sich dran halten. Es muss ihn nur geben." },
				},
				nojoin = {
					{ "Perfectly reasonable. And in plain English, too. I wish you ran a holiday company.", "Völlig vernünftig. Und klar formuliert. Ich wünschte, du hättest eine Reisefirma." },
				},
				camp = {
					{ "Letter one hundred and seventy. I've used the word appalling four times. Is that too warm?", "Brief hundertsiebzig. Viermal das Wort entsetzlich. Ist das zu herzlich?" },
					{ "I have alphabetised your tins. Beans, beans, beans, peaches.", "Ich hab deine Dosen alphabetisch sortiert. Bohnen, Bohnen, Bohnen, Pfirsiche." },
					{ "There was a lizard in my shoe this morning. I've decided it's his shoe.", "Heute früh war eine Eidechse in meinem Schuh. Ich hab beschlossen, dass es ihr Schuh ist." },
					{ "I went without a tie today. Pauline had to sit down.", "Heute war ich ohne Krawatte. Pauline musste sich setzen." },
					{ "One doesn't like to boast, but I have lit the stove using only the instructions.", "Ich will nicht angeben, aber ich hab den Kocher an, und zwar nur mit der Anleitung." },
					{ "Do you know what I complained about today? Nothing. I've checked my notes.", "Weißt du, worüber ich mich heute beschwert hab? Nichts. Ich hab in meinen Notizen nachgesehen." },
				},
				leave = {
					{ "I'm afraid we must press on. I've left you a short note of appreciation. In triplicate.", "Leider müssen wir weiter. Ich hab dir ein kleines Dankschreiben dagelassen. In dreifacher Ausfertigung." },
				},
				bye = {
					{ "Cheerio, then. Do keep everything exactly where it is.", "Also dann. Lass bitte alles genau da, wo es ist." },
					{ "I must catch the post. There's a man at a desk somewhere who's expecting me.", "Ich muss noch zum Briefkasten. Irgendwo sitzt ein Sachbearbeiter und wartet auf mich." },
				},
			},
			stories = {
				{
					{ "We arrived with the keys, the contract, and a bottle of fizz. The address was a roundabout.", "Wir kamen an, mit Schlüsseln, Vertrag und einer Flasche Sekt. Die Adresse war ein Kreisverkehr." },
					{ "Palm tree in the middle. I walked around it twice, in case there was a door.", "In der Mitte eine Palme. Ich bin zweimal rumgelaufen, falls da irgendwo eine Tür ist." },
					{ "Then Pauline put the chairs on the grass, opened the fizz, and said, well, there's your sea view.", "Dann hat Pauline die Stühle aufs Gras gestellt, den Sekt geöffnet und gesagt: Bitte, da ist dein Meerblick." },
					{ "And do you know, if you stood on the chair, there was.", "Und weißt du was? Vom Stuhl aus sah man es tatsächlich." },
				},
				{
					{ "The company finally wrote back. Letter ninety-four. Dear valued guest, it said, how was your stay?", "Endlich kam Antwort. Auf Brief vierundneunzig. Lieber Gast, stand da, wie war Ihr Aufenthalt?" },
					{ "I gave them two stars. I said the palm tree was adequate.", "Ich hab zwei Sterne gegeben. Die Palme war zufriedenstellend, hab ich geschrieben." },
					{ "Now I receive their newsletter. I read it from start to finish. There's a crossword.", "Jetzt krieg ich ihren Rundbrief. Den les ich von vorn bis hinten. Da ist ein Kreuzworträtsel drin." },
				},
				{
					{ "In lost property, I once kept a man's umbrella for eleven years. He'd described it so carefully.", "Im Fundbüro hab ich mal elf Jahre einen Schirm aufgehoben. Der Mann hatte ihn so genau beschrieben." },
					{ "Everyone said, Nigel, throw it out. But he'd filled in the form. He'd done his part.", "Alle sagten: Wirf ihn weg, Nigel. Aber er hatte das Formular ausgefüllt. Er hatte seinen Teil getan." },
					{ "He came back. Eleven years. He said, I was just passing. I had to go into the back room for a moment.", "Er kam wieder. Nach elf Jahren. Ich war gerade in der Gegend, sagt er. Ich musste kurz nach hinten." },
					{ "I suppose that's all a complaint is. Somebody who still believes there's a back room.", "Mehr ist eine Beschwerde ja nicht. Jemand, der noch glaubt, dass es hinten einen Raum gibt." },
				},
				{
					{ "May I tell you something, in confidence? They've paid. In full. The letter came in April.", "Darf ich dir was anvertrauen? Sie haben bezahlt. Alles. Der Brief kam im April." },
					{ "Pauline hid it in the biscuit tin. She doesn't know that I know. I was after a biscuit.", "Pauline hat ihn in der Keksdose versteckt. Sie weiß nicht, dass ich's weiß. Ich wollte nur einen Keks." },
					{ "If it's settled, you see, we go home. To the hedge. And she sings here. She never sang at home.", "Wenn es erledigt ist, müssen wir nämlich heim. Zur Hecke. Und hier singt sie. Zu Hause hat sie nie gesungen." },
					{ "So I keep writing. I post them to our own address. Some poor hedge is getting an awful lot of mail.", "Also schreib ich weiter. Ich schick alles an unsere eigene Adresse. Die arme Hecke kriegt schrecklich viel Post." },
				},
			},
		},
		{ id = "g10", name = "Pauline", sex = "f", age = "old", look = "camper", voice = "bf_emma", speed = 0.97, job = "retired school cook from England",
			lines = {
				hello = {
					{ "Hello, my love. Don't mind us. Well, don't mind him.", "Hallo, mein Herz. Lass dich nicht stören. Na ja, lass dich von ihm nicht stören." },
					{ "Ooh, isn't this lovely? I'm Pauline. Is that a real gecko? He's gorgeous.", "Oh, ist das schön hier! Ich bin Pauline. Ist das ein echter Gecko? Der ist ja herrlich." },
					{ "Hello! I've got a cardigan on, a sunburn, and no idea where I am. Best year of my life.", "Hallo! Strickjacke an, Sonnenbrand, und keine Ahnung, wo ich bin. Das beste Jahr meines Lebens." },
				},
				again = {
					{ "Me again, pet! I brought you a jam. I made it from something orange.", "Ich noch mal, Herzchen! Ich hab dir Marmelade mitgebracht. Aus irgendwas Orangem." },
					{ "I said to Nigel, if there's smoke, there's company. And here you are.", "Ich hab zu Nigel gesagt: Wo Rauch ist, ist Gesellschaft. Und da bist du." },
				},
				from = {
					{ "A little town in England. You won't know it. Nobody does, and they've got a sign up.", "Ein kleiner Ort in England. Kennst du nicht. Kennt keiner, dabei haben sie ein Schild." },
					{ "I cooked dinners for four hundred children every day. I can't make soup for two to save my life.", "Ich hab jeden Tag für vierhundert Kinder gekocht. Suppe für zwei krieg ich beim besten Willen nicht hin." },
					{ "Forty years in the same street. I knew every curtain.", "Vierzig Jahre in derselben Straße. Ich kannte jede Gardine." },
				},
				life = {
					{ "Last week I swam with a manatee. I'm seventy-one. I called him Gerald.", "Letzte Woche bin ich mit einer Seekuh geschwommen. Ich bin einundsiebzig. Ich hab sie Gerald genannt." },
					{ "I say yes to things now. It started with a corn dog, and it's got completely out of hand.", "Ich sag jetzt zu allem Ja. Angefangen hat es mit einer Maiswurst, und jetzt ist es völlig aus dem Ruder." },
					{ "Nigel has his letters. I've got a tattoo. It's small. He thinks it's a bruise.", "Nigel hat seine Briefe. Ich hab ein Tattoo. Ein kleines. Er hält es für einen blauen Fleck." },
				},
				sit = {
					{ "Would I be in the way, love, if I perched on the end there?", "Stör ich, mein Herz, wenn ich mich da ans Ende setze?" },
					{ "I've been told I'm good company as long as I've got a cup in my hand. Is that seat free?", "Es heißt, ich bin gute Gesellschaft, solange ich eine Tasse in der Hand hab. Ist da frei?" },
				},
				sat = {
					{ "Ooh. That's my bones saying thank you.", "Oh. Da sagen meine Knochen danke." },
					{ "There's a bird over there dressed like a cocktail. Nobody told me about these birds.", "Der Vogel da ist angezogen wie ein Cocktail. Von diesen Vögeln hat mir keiner was gesagt." },
				},
				nosit = {
					{ "Not to worry, pet. I'll have a little wander and look at your plants.", "Kein Problem, Herzchen. Ich spazier ein bisschen und guck mir die Pflanzen an." },
				},
				eat = {
					{ "Oh, that's got a proper crust on it. You'd have been welcome in my kitchen.", "Oh, das hat eine richtige Kruste. Du hättest bei mir in der Küche anfangen können." },
					{ "What's in it? No, don't tell me. I'll have a nice think about it tonight.", "Was ist da drin? Nein, nicht verraten. Da grübel ich heute Nacht schön drüber nach." },
				},
				full = {
					{ "I'm full to the brim, bless you. I had something on a stick from a man in a van.", "Ich bin randvoll, du lieber Himmel. Ich hatte was am Stiel, von einem Mann mit Lieferwagen." },
				},
				fire = {
					{ "I could sit by that all night. At home, I'd be watching a man on the telly buy an old lamp.", "Daran könnt ich die ganze Nacht sitzen. Zu Hause würd ich im Fernsehen zugucken, wie einer eine Lampe kauft." },
				},
				dog = {
					{ "Hello, you. Yes. Yes, I know. They don't understand us, do they?", "Na, du. Ja. Ja, ich weiß. Die verstehen uns nicht, was?" },
				},
				night = {
					{ "Seventy-one years, and I thought the sky was grey with a lid on it.", "Einundsiebzig Jahre dachte ich, der Himmel ist grau und hat einen Deckel." },
				},
				rain = {
					{ "It's warm! The rain is warm! I still can't get over it. Come on, get your face in it.", "Der ist warm! Der Regen ist warm! Ich komm da nicht drüber weg. Los, halt mal das Gesicht rein." },
				},
				rv = {
					{ "Ours has a curtain with pineapples on. I chose it. First curtain in my life I didn't have to discuss.", "Unser Vorhang hat Ananas drauf. Hab ich ausgesucht. Der erste Vorhang ohne Diskussion." },
				},
				music = {
					{ "Oh, I like this! Is there a dance to it? Never mind, I've started.", "Oh, das gefällt mir! Gibt's da einen Tanz dazu? Egal, ich hab schon angefangen." },
				},
				join = {
					{ "We'd be no trouble. I'll cook, and he'll file things. Could we stop here a while?", "Wir machen auch keine Umstände. Ich koche, und er heftet ab. Dürfen wir eine Weile bleiben?" },
				},
				joined = {
					{ "Oh, you've made my day. I'm putting the kettle on, and I'm not taking it off again.", "Ach, du hast mir den Tag gerettet. Ich setz Teewasser auf, und das bleibt jetzt auch auf dem Herd." },
				},
				nojoin = {
					{ "No, you're quite right, love. I'd want it to myself as well.", "Nein, hast ja recht, mein Herz. Ich würd das auch für mich allein wollen." },
				},
				camp = {
					{ "There's stew. There's stew for about four hundred.", "Es gibt Eintopf. Es gibt Eintopf für ungefähr vierhundert." },
					{ "I had a swim in the dark. Don't tell Nigel. Actually, do. I'd like to see his face.", "Ich war im Dunkeln schwimmen. Sag's nicht Nigel. Oder doch. Das Gesicht will ich sehen." },
					{ "I found a biscuit tin with a good lid. If you see it, love, just leave it be.", "Da steht eine Keksdose mit festem Deckel. Wenn du sie siehst, mein Herz, lass sie einfach stehen." },
					{ "Some lads by the water taught me a card game. I've got their sunglasses now.", "Ein paar Jungs am Wasser haben mir ein Kartenspiel beigebracht. Jetzt hab ich ihre Sonnenbrillen." },
					{ "I've been singing all morning, haven't I? Somebody could have said.", "Ich sing schon den ganzen Morgen, oder? Das hätte ja mal einer sagen können." },
					{ "You've got a look of my sister about you when you're thinking. It's a compliment. She was the clever one.", "Beim Nachdenken guckst du wie meine Schwester. Das ist ein Kompliment. Sie war die Schlaue." },
				},
				leave = {
					{ "We'll be off, then. I've left you a pie, a jam, and a cardigan. You looked cold. In this heat.", "Wir ziehen dann mal los. Ich lass dir Kuchen, Marmelade und eine Strickjacke da. Du sahst verfroren aus." },
				},
				bye = {
					{ "Ta-ra, my love. Wear a hat.", "Mach's gut, mein Herz. Setz einen Hut auf." },
					{ "Bye, pet. If a man called Gerald comes by, he's a manatee.", "Tschüss, Herzchen. Falls ein Gerald vorbeikommt, das ist eine Seekuh." },
				},
			},
			stories = {
				{
					{ "I was a school cook. The rule was, one scoop each. One boy, Darren, always asked for the burnt bit.", "Ich war Schulköchin. Regel war: eine Kelle für jeden. Ein Junge, Darren, wollte immer das Angebrannte." },
					{ "I thought he was being polite. So every day, I burnt a bit on purpose. For six years.", "Ich dachte, aus Höflichkeit. Also hab ich jeden Tag ein Stück anbrennen lassen. Sechs Jahre lang." },
					{ "He's a chef now. Very posh. There's a thing on his menu called Pauline's Corner. Forty pounds!", "Heute ist er Koch. Ganz vornehm. Auf der Karte steht Paulines Eckchen. Für vierzig Pfund!" },
				},
				{
					{ "I never wanted the timeshare. I wanted a week off from the washing up.", "Ich wollte die Ferienwohnung nie. Ich wollte mal eine Woche keinen Abwasch." },
					{ "When we stood at that roundabout, Nigel went white. And I thought, oh no. I'm going to laugh.", "Als wir vor diesem Kreisverkehr standen, wurde Nigel weiß. Und ich dachte: Oh nein. Ich muss gleich lachen." },
					{ "We'd saved for eleven years, and it was a palm tree. I've never felt so light in all my life.", "Elf Jahre gespart, und es war eine Palme. Ich hab mich noch nie im Leben so leicht gefühlt." },
				},
				{
					{ "I've done something wicked. I'll whisper it. We won. The money came through.", "Ich hab was Schlimmes getan. Ich flüster es dir. Wir haben gewonnen. Das Geld ist da." },
					{ "I haven't told him. He's got such a spring in his step since he's been furious.", "Ich hab's ihm nicht gesagt. Seit er so wütend ist, hat er so einen Schwung." },
					{ "At home he sat at the window and waited for the post. Here, he is the post.", "Zu Hause saß er am Fenster und hat auf die Post gewartet. Hier ist er die Post." },
					{ "Don't look at me like that. You'd have put it in the biscuit tin, too.", "Schau mich nicht so an. Du hättest es auch in die Keksdose getan." },
				},
				{
					{ "It's gone. The letter, from the tin. And there was a new packet of biscuits in there. My favourites.", "Er ist weg. Der Brief aus der Dose. Dafür lag eine neue Packung Kekse drin. Meine Lieblingssorte." },
					{ "So he knows. And he knows that I know. And this morning he sat down and wrote another complaint.", "Also weiß er's. Und er weiß, dass ich's weiß. Und heute früh schreibt er einfach die nächste Beschwerde." },
					{ "I asked him, who's that one to? He said, the management, dear. We may have to stay for years.", "Ich frag: An wen geht die denn? Er sagt: An die Geschäftsführung, Liebes. Das kann noch Jahre dauern." },
					{ "Forty-four years married. I think that's the most romantic thing he's ever said.", "Vierundvierzig Jahre verheiratet. Ich glaub, das war das Romantischste, was er je gesagt hat." },
				},
			},
		},
		{ id = "g11", name = "Ruben", sex = "m", age = "mid", look = "fisher", voice = "am_eric", speed = 1.06, job = "locksmith",
			lines = {
				hello = {
					{ "Knock, knock. I know there's no door. It's a professional courtesy.", "Klopf, klopf. Ich weiß, da ist keine Tür. Reine Berufsehre." },
					{ "Ruben. I open things. Doors, safes, beers. Mostly beers.", "Ruben. Ich mach Sachen auf. Türen, Tresore, Bierflaschen. Meistens Bierflaschen." },
					{ "Is the fishing any good here? You can lie to me. Everybody does.", "Beißen sie hier? Du kannst mich ruhig anlügen. Das machen alle." },
				},
				again = {
					{ "Back already. I got locked out of my own truck. Yes, I know. Don't say it.", "Schon wieder da. Hab mich aus dem eigenen Auto ausgesperrt. Ja, ich weiß. Sag nichts." },
					{ "Hey, it's you. I caught nothing since we last met, and I've never been happier about it.", "Hey, du bist's. Seit letztem Mal hab ich nichts gefangen, und zwar mit Begeisterung." },
				},
				from = {
					{ "Ambrosia. My mother ran the key counter at the hardware store. I teethed on blanks.", "Ambrosia. Meine Mutter hatte im Baumarkt den Schlüsseldienst. Ich hab als Baby auf Rohlingen gekaut." },
					{ "I grew up near the sugar mill. When the wind was right, you could lick the air.", "Ich bin neben der Zuckerfabrik groß geworden. Bei gutem Wind konnte man an der Luft lecken." },
					{ "I got thrown out of high school there. Ask the old fella about it. He signed the paper.", "Da bin ich von der Schule geflogen. Frag mal den Alten. Der hat's unterschrieben." },
				},
				life = {
					{ "People lock themselves out naked. A lot. I've got a towel in the van. It's a very well-traveled towel.", "Die Leute sperren sich nackt aus. Ständig. Ich hab ein Handtuch im Wagen. Das ist weit gereist." },
					{ "I can open any lock in this state. I still can't open a bag of chips without losing half.", "Ich krieg jedes Schloss in diesem Land auf. Aber keine Chipstüte, ohne dass die Hälfte rausfällt." },
					{ "I fish every weekend with the man who ruined my life. Best friend I've got.", "Jedes Wochenende angle ich mit dem Mann, der mir das Leben versaut hat. Mein bester Freund." },
				},
				sit = {
					{ "Is that chair locked? I'm kidding. But is it?", "Ist der Stuhl abgeschlossen? Kleiner Scherz. Oder doch?" },
					{ "My feet have filed a complaint. Can I park them here?", "Meine Füße haben sich beschwert. Kann ich sie hier abstellen?" },
				},
				sat = {
					{ "That's it. That's the click. You hear it? Everything lined up.", "Das ist es. Das ist das Klicken. Hörst du? Alles sitzt." },
					{ "Nice and quiet. I can hear my own knees thinking about it.", "Schön ruhig. Ich hör, wie meine Knie darüber nachdenken." },
				},
				nosit = {
					{ "A deadbolt. All right! I know when I'm beat.", "Riegel vor. Alles klar! Ich weiß, wann ich verloren hab." },
				},
				eat = {
					{ "I was going to catch us something. You're a wise person for not waiting.", "Ich wollte uns ja was fangen. Klug von dir, dass du nicht gewartet hast." },
					{ "Oh, that's good. What did you do to it? No, wait, let me work it out.", "Oh, das ist gut. Was hast du damit gemacht? Nein, warte, ich krieg's selbst raus." },
				},
				full = {
					{ "I had gas station sushi. I need to sit very still and see what it decides.", "Ich hatte Sushi von der Tankstelle. Ich muss jetzt still sitzen und schauen, was es vorhat." },
				},
				fire = {
					{ "One match? You got that going with one match? I'd hire you.", "Ein Streichholz? Das ging mit einem Streichholz an? Dich würd ich einstellen." },
				},
				dog = {
					{ "That one's been watching my sandwich like it's casing the place.", "Dein Tier beobachtet mein Sandwich, als würd es einen Einbruch planen." },
				},
				night = {
					{ "Biggest vault in the world, that. And nobody ever thought to lock it.", "Der größte Tresor der Welt da oben. Und keiner kam je drauf, ihn abzuschließen." },
				},
				rain = {
					{ "This is when they bite. Or it's when I tell people they bite.", "Genau jetzt beißen sie. Oder ich erzähl den Leuten nur, dass sie jetzt beißen." },
				},
				rv = {
					{ "You know that door lock takes me about four seconds? I'm saying it with love. Get a better one.", "Weißt du, dass ich dein Türschloss in vier Sekunden aufhab? Ich mein's gut. Kauf ein besseres." },
				},
				music = {
					{ "I've got the worst voice in the county, and I'm about to prove it.", "Ich hab die schlimmste Stimme im ganzen Bezirk, und gleich kommt der Beweis." },
				},
				join = {
					{ "I'm between couches. Would you mind if I hung around? I fix things. Some of them on purpose.", "Ich bin gerade zwischen zwei Sofas. Kann ich hierbleiben? Ich reparier Sachen. Manche sogar mit Absicht." },
				},
				joined = {
					{ "Fantastic. I already know where you keep the spare key. We need to talk about that.", "Fantastisch. Ich weiß schon, wo dein Ersatzschlüssel liegt. Darüber müssen wir reden." },
				},
				nojoin = {
					{ "No problem. A closed door is just a door that's having a day.", "Kein Problem. Eine zugesperrte Tür hat halt auch mal einen schlechten Tag." },
				},
				camp = {
					{ "I oiled everything that squeaked. Now I can't hear anybody coming. Didn't think that through.", "Ich hab alles geölt, was gequietscht hat. Jetzt hör ich keinen mehr kommen. Nicht zu Ende gedacht." },
					{ "Found an old padlock in the dirt. Took me an hour. There was nothing behind it. Great hour.", "Hab ein altes Vorhängeschloss im Dreck gefunden. Eine Stunde dran gesessen. War nichts dahinter. Tolle Stunde." },
					{ "That can opener's a crime. I've made you a new one.", "Dieser Dosenöffner ist ein Verbrechen. Ich hab dir einen neuen gebaut." },
					{ "I bet I can throw this rock into that bucket. Okay, that was a warm-up.", "Wetten, ich treff mit dem Stein den Eimer? Okay, der war zum Warmwerden." },
					{ "Odell called. He says he's not worried about me. He called to say that.", "Odell hat angerufen. Er sagt, er macht sich keine Sorgen um mich. Extra dafür hat er angerufen." },
					{ "I fell asleep with the rod in my hand and woke up without the rod. Something's having a good day.", "Eingeschlafen mit Angel in der Hand, aufgewacht ohne Angel. Irgendwer da unten hat einen guten Tag." },
				},
				leave = {
					{ "There's a lady in Ambrosia stuck outside her house with a cake in the oven. Duty calls!", "In Ambrosia steht eine Frau vor ihrer Haustür, und drin ist ein Kuchen im Ofen. Die Pflicht ruft!" },
				},
				bye = {
					{ "See you. If you lose your keys, no, you know what, just lose them. Live a little.", "Bis dann. Wenn du mal die Schlüssel verlierst, ach, weißt du was, verlier sie einfach." },
					{ "I'm off. Count your spoons. I'm joking. But count them, it's good practice.", "Ich bin weg. Zähl deine Löffel. Kleiner Scherz. Aber zähl sie ruhig, schadet nie." },
				},
			},
			stories = {
				{
					{ "Sixteen years old, I picked the lock on the school. Every lock. The gym, the kitchen, the trophy case.", "Mit sechzehn hab ich die Schule geknackt. Jedes Schloss. Turnhalle, Küche, Pokalvitrine." },
					{ "I didn't take a thing. I just left all the doors wide open. It was beautiful. You could see straight through.", "Geklaut hab ich nichts. Ich hab nur alle Türen offen gelassen. Wunderschön. Man konnte glatt durchgucken." },
					{ "And at the end of the hall, there's Principal Odell in his pajamas. Holding a golf club.", "Und am Ende vom Flur steht Direktor Odell. Im Schlafanzug. Mit einem Golfschläger." },
					{ "He said, Mister Ortiz, close the doors. All of them. And then come and see me.", "Er sagt: Ortiz, Türen zu. Alle. Und dann kommst du zu mir." },
				},
				{
					{ "A lady once called me to open a safe. Her husband had died and never told her the code.", "Mich hat mal eine Frau wegen einem Tresor gerufen. Der Mann tot, und keiner kannte den Code." },
					{ "Three hours. She's making me lemonade. We're both thinking, jewels. We're both thinking, second family.", "Drei Stunden. Sie bringt mir Limonade. Wir denken beide an Juwelen. Wir denken beide an eine Zweitfamilie." },
					{ "It opens. It's full of cookies. She'd put him on a diet in two thousand and nine.", "Er geht auf. Voller Kekse. Sie hatte ihn zweitausendneun auf Diät gesetzt." },
					{ "She laughed until she couldn't stand up. Then she ate one, and then she cried. I ate one, too.", "Sie hat gelacht, bis sie nicht mehr konnte. Dann einen gegessen und geweint. Ich hab auch einen genommen." },
				},
				{
					{ "After they threw me out, I was no good for about a year. I'd open anything, for anybody.", "Nach dem Rauswurf war ich ein Jahr lang nicht zu gebrauchen. Ich hab alles aufgemacht, für jeden." },
					{ "Then an envelope shows up. Trade school, two years, paid in full. No name on it.", "Dann kommt ein Umschlag. Handwerksschule, zwei Jahre, alles bezahlt. Kein Name drauf." },
					{ "All it said was, learn how to close them, too.", "Da stand nur: Lern auch, wie man sie zumacht." },
				},
				{
					{ "I never told Odell this. I know it was him. That envelope. I knew the first time he wrote out a fishing license.", "Ich hab's Odell nie gesagt. Ich weiß, dass das von ihm war. Ich hab die Schrift auf seinem Angelschein erkannt." },
					{ "He dots his i like he's correcting you. And he had a boat before that year. After that, he didn't.", "Seine i-Punkte sehen aus wie Korrekturen. Und vor dem Jahr hatte er ein Boot. Danach nicht mehr." },
					{ "I found her. She's in a barn outside Ambrosia. The engine's shot, the hull's sound.", "Ich hab es gefunden. Es liegt in einer Scheune bei Ambrosia. Motor hin, Rumpf in Ordnung." },
					{ "Two more summers, and I'll have her running. So if he asks where I go on Thursdays, I'm seeing a dentist.", "Noch zwei Sommer, dann läuft es wieder. Wenn er fragt, wo ich donnerstags bin: beim Zahnarzt." },
				},
			},
		},
		{ id = "g12", name = "Odell", sex = "m", age = "old", look = "fisher", voice = "am_fenrir", speed = 0.92, job = "retired school principal",
			lines = {
				hello = {
					{ "Good to meet you. Stand up straight. I'm teasing. Half teasing.", "Freut mich. Steh gerade. Kleiner Scherz. Halber Scherz." },
					{ "Odell Price. I was a high school principal for twenty-nine years. You may relax.", "Odell Price. Ich war neunundzwanzig Jahre Schuldirektor. Du kannst dich entspannen." },
					{ "I'm looking for a fish. He'd be about this long, and he'd look pleased with himself.", "Ich suche einen Fisch. Etwa so lang, und sehr mit sich zufrieden." },
				},
				again = {
					{ "You showed up twice. That already puts you in the top half of the class.", "Du bist zweimal erschienen. Damit gehörst du schon zur besseren Hälfte der Klasse." },
					{ "Ah. I was hoping I'd run into a familiar face. The fish aren't talking.", "Ah. Ich hatte auf ein bekanntes Gesicht gehofft. Die Fische reden heute nicht." },
				},
				from = {
					{ "Ambrosia. I had four thousand students there. I still can't buy milk without checking somebody's homework.", "Ambrosia. Ich hatte dort viertausend Schüler. Bis heute kann ich keine Milch kaufen, ohne wen zu ermahnen." },
					{ "My father cut cane, and he couldn't read. He made me read him the paper every night. The whole paper.", "Mein Vater hat Zuckerrohr geschnitten und konnte nicht lesen. Jeden Abend las ich ihm die ganze Zeitung vor." },
					{ "I left Ambrosia once, for college. I came back with a tie and four opinions. I've still got the tie.", "Einmal bin ich weg, zum Studieren. Zurück kam ich mit Krawatte und vier Meinungen. Die Krawatte hab ich noch." },
				},
				life = {
					{ "I read the instructions. For everything. Somebody has to.", "Ich lese Anleitungen. Alle. Einer muss es ja tun." },
					{ "I've chased one single fish for twenty-two years. We call him the Senator. He makes promises and disappears.", "Seit zweiundzwanzig Jahren jage ich einen einzigen Fisch. Der Senator. Verspricht viel und taucht dann ab." },
					{ "A quiet room makes me suspicious. Out here, I've had to learn not to take attendance.", "Stille macht mich misstrauisch. Hier draußen musste ich lernen, nicht durchzuzählen." },
				},
				sit = {
					{ "Might I join you, or is this a private lesson?", "Darf ich dazukommen, oder ist das Einzelunterricht?" },
					{ "I've been on my feet since the bell. Would you mind?", "Ich bin seit dem ersten Klingeln auf den Beinen. Darf ich?" },
				},
				sat = {
					{ "Excellent. No speeches, no assembly, no gum under the seat. I checked.", "Hervorragend. Keine Rede, keine Versammlung, kein Kaugummi unterm Sitz. Ich hab nachgesehen." },
					{ "I could get used to the back row. I see why they all fought over it.", "An die letzte Reihe könnte ich mich gewöhnen. Kein Wunder, dass sich alle drum gerissen haben." },
				},
				nosit = {
					{ "Very well. Clear, polite, to the point. Full marks.", "Na schön. Klar, höflich, auf den Punkt. Volle Punktzahl." },
				},
				eat = {
					{ "I survived twenty-nine years of cafeteria food. This is a graduation present.", "Ich hab neunundzwanzig Jahre Kantine überlebt. Das hier ist ein Abschlussgeschenk." },
					{ "Solid work. A little rushed at the edges. I'd still put it on the wall.", "Solide Arbeit. Am Rand etwas gehetzt. Ich würd's trotzdem aushängen." },
				},
				full = {
					{ "You're kind to offer. I've had an apple. People still bring me apples.", "Nett von dir. Ich hatte einen Apfel. Man bringt mir immer noch Äpfel." },
				},
				fire = {
					{ "That's good. Air at the bottom, small wood first. I've known men with diplomas who couldn't do that.", "Gut so. Luft von unten, erst das kleine Holz. Ich kenne Leute mit Diplom, die das nicht können." },
				},
				dog = {
					{ "It sat down the moment I looked at it. I've still got it.", "Ich hab es nur angesehen, da hat das Tier sich hingesetzt. Ich kann's noch." },
				},
				night = {
					{ "I used to make them learn all the names. Now I'd just tell them to go outside.", "Früher mussten sie alle Sternbilder lernen. Heute würd ich nur sagen: Geht mal raus." },
				},
				rain = {
					{ "Indoor recess. The three worst words in education.", "Regenpause im Klassenzimmer. Die schlimmsten Worte im ganzen Schulwesen." },
				},
				rv = {
					{ "Well organised, a place for everything. I'd have put you in charge of the supply closet.", "Gut geordnet, alles hat seinen Platz. Dir hätte ich den Materialraum anvertraut." },
				},
				music = {
					{ "I chaperoned sixty school dances. That is one of the four songs I don't hold a grudge against.", "Ich hab sechzig Schulbälle beaufsichtigt. Das ist eins der vier Lieder, denen ich verzeihe." },
				},
				join = {
					{ "I'd like to put in a request. Two or three nights. I'm quiet, I'm punctual, and I snore in complete sentences.", "Ich möchte einen Antrag stellen. Zwei, drei Nächte. Ich bin leise, pünktlich und schnarche in ganzen Sätzen." },
				},
				joined = {
					{ "Approved? Well, now. I haven't felt this good since summer vacation.", "Genehmigt? Na so was. So gut ging's mir seit den großen Ferien nicht." },
				},
				nojoin = {
					{ "Request denied. I've stamped it often enough. It builds character.", "Antrag abgelehnt. Hab ich selbst oft genug gestempelt. Das formt den Charakter." },
				},
				camp = {
					{ "Breakfast was at seven. I'm not upset. I'm just mentioning the number seven.", "Frühstück war um sieben. Ich bin nicht böse. Ich erwähne nur die Zahl Sieben." },
					{ "I put a sharpened pencil by the coffee. In case of an idea.", "Ich hab einen gespitzten Bleistift neben den Kaffee gelegt. Falls jemandem was einfällt." },
					{ "There's a word for the way that heron stands. Supervising.", "Für die Haltung von dem Reiher da gibt es ein Wort. Aufsicht." },
					{ "I heard running last night. I nearly shouted, walk.", "Letzte Nacht hab ich was rennen gehört. Fast hätte ich gerufen: Gehen, nicht rennen." },
					{ "I've started your crossword in pen. I hope we can move past this.", "Ich hab dein Kreuzworträtsel mit Kugelschreiber angefangen. Ich hoffe, wir kommen darüber hinweg." },
					{ "No sign of the Senator. But something out there laughed at me.", "Vom Senator keine Spur. Aber irgendwas da draußen hat mich ausgelacht." },
				},
				leave = {
					{ "That's the bell, I'm afraid. You've been a pleasure to have in class.", "Es klingelt, fürchte ich. Es war mir eine Freude, dich in der Klasse zu haben." },
				},
				bye = {
					{ "Read something tonight. Anything. The back of a can will do.", "Lies heute noch was. Irgendwas. Notfalls die Rückseite einer Dose." },
					{ "Dismissed. Both of us.", "Unterricht beendet. Für uns beide." },
				},
			},
			stories = {
				{
					{ "The Senator. First time I hooked him, he took my rod, my hat, and a good part of my religion.", "Der Senator. Beim ersten Mal nahm er mir die Angel, den Hut und einen Gutteil meines Glaubens." },
					{ "Second time, he swam up to the boat, looked at me, and swam under it. The line went right around the motor.", "Beim zweiten Mal kommt er ans Boot, schaut mich an und taucht drunter durch. Die Schnur war rund um den Motor." },
					{ "That's not a fish. That's a school board.", "Das ist kein Fisch. Das ist eine Schulbehörde." },
				},
				{
					{ "You want to know who made the most trouble in twenty-nine years? It wasn't the loud ones.", "Weißt du, wer in all den Jahren den meisten Ärger gemacht hat? Nicht die Lauten." },
					{ "It was a polite little girl named Constance. She ran a loan business out of her locker.", "Ein höfliches kleines Mädchen namens Constance. Sie hatte im Spind einen Kreditverleih." },
					{ "Twelve percent a week. I owed her nine dollars myself before I caught on.", "Zwölf Prozent die Woche. Ich selbst schuldete ihr neun Dollar, bevor ich dahinterkam." },
					{ "She owns three banks now. She sends me a calendar every year. I look at it, and I feel afraid.", "Heute hat sie drei Banken. Jedes Jahr schickt sie mir einen Kalender. Ich schau drauf und hab Angst." },
				},
				{
					{ "I expelled one boy in my whole career. One. The board wanted it done. I had the pen in my hand.", "Ich hab einen einzigen Jungen von der Schule geworfen. Die Behörde wollte es. Den Stift hatte ich in der Hand." },
					{ "He'd opened every door in my school. Do you know what I thought, standing there in my pajamas?", "Er hatte jede Tür in meiner Schule geöffnet. Weißt du, was ich dachte, da im Schlafanzug?" },
					{ "I thought, that's the first time I've ever felt a breeze in here.", "Ich dachte: Zum ersten Mal weht hier drin ein bisschen Wind." },
					{ "I signed anyway. I had a mortgage. A brave man gets very small with a mortgage.", "Unterschrieben hab ich trotzdem. Ich hatte einen Kredit abzuzahlen. Damit wird auch ein mutiger Mann ganz klein." },
				},
				{
					{ "I used to have a boat. She was called Second Period. I sold her that same summer.", "Ich hatte mal ein Boot. Es hieß Zweite Stunde. Ich hab es in genau dem Sommer verkauft." },
					{ "I tell people it was the upkeep. It wasn't the upkeep.", "Ich sag allen, es war der Unterhalt. Es war nicht der Unterhalt." },
					{ "A year later, I lock myself out, on purpose. I call the number in the book. And there he is, with a toolbox.", "Ein Jahr drauf sperr ich mich absichtlich aus. Ich ruf die Nummer an. Und da steht er, mit Werkzeugkoffer." },
					{ "He fixed my door, wouldn't take a dime, and asked me if I liked to fish.", "Er macht mir die Tür auf, will keinen Cent und fragt, ob ich gern angle." },
					{ "Twenty-two years, I've been out there with him. Between you and me, I hope we never catch it.", "Zweiundzwanzig Jahre sitz ich jetzt mit ihm da draußen. Unter uns: Hoffentlich fangen wir den Fisch nie." },
				},
			},
		},
		{ id = "g13", name = "Roxy", sex = "f", age = "mid", look = "biker", voice = "af_river", speed = 1.02, job = "tattoo artist who fixes other people's tattoos",
			lines = {
				hello = {
					{ "Relax, we're loud, but we're housebroken.", "Entspann dich, wir sind laut, aber stubenrein." },
					{ "Roxy. Got any ink you regret? No? Give it time.", "Roxy. Hast du ein Tattoo, das du bereust? Nein? Kommt noch." },
					{ "Smells good, looks good, nobody's crying. I'll stop here.", "Riecht gut, sieht gut aus, keiner heult. Hier halt ich an." },
				},
				again = {
					{ "Hey, trouble. Miss me?", "Na, du Ärger auf zwei Beinen. Hab ich dir gefehlt?" },
					{ "Still got both your eyebrows, so nobody's played with fire. Good.", "Beide Augenbrauen noch dran, also hat hier keiner mit Feuer gespielt. Gut." },
				},
				from = {
					{ "Port Gellhorn. The side with the pawn shops. My first needle was a guitar string.", "Port Gellhorn. Die Seite mit den Pfandhäusern. Meine erste Nadel war eine Gitarrensaite." },
					{ "I got my trade in a strip mall between a church and a vape shop. Same customers.", "Gelernt hab ich in einer Ladenzeile, zwischen Kirche und Dampferladen. Gleiche Kundschaft." },
					{ "These days I'm from wherever the bike's leaking oil.", "Zurzeit komm ich von da, wo das Motorrad gerade Öl verliert." },
				},
				life = {
					{ "I don't do tattoos. I do apologies. Somebody else messed up, and I make it a panther.", "Ich mach keine Tattoos. Ich mach Entschuldigungen. Ein anderer hat's verbockt, und ich mach einen Panther draus." },
					{ "I have covered up two hundred and six Tiffanys. I've started to worry about Tiffany.", "Ich hab zweihundertsechs Tiffanys überstochen. Langsam mach ich mir Sorgen um Tiffany." },
					{ "I ride in front because he brakes for butterflies.", "Ich fahr vorn, weil er für Schmetterlinge bremst." },
				},
				sit = {
					{ "My backside's been on that bike for four hours. Got something that doesn't vibrate?", "Mein Hintern sitzt seit vier Stunden auf der Maschine. Hast du was, das nicht vibriert?" },
					{ "You going to use that chair, or is it just for show?", "Brauchst du den Stuhl, oder steht der nur zur Deko da?" },
				},
				sat = {
					{ "Oh, hell yes. Nobody talk to me for a full minute.", "Oh ja, verdammt. Eine Minute lang redet jetzt keiner mit mir." },
					{ "See, this is all I ever wanted from a spa.", "Siehst du, mehr wollte ich von einem Wellnesshotel nie." },
				},
				nosit = {
					{ "Fine by me. I look better standing.", "Mir recht. Im Stehen seh ich eh besser aus." },
				},
				eat = {
					{ "Give me the burnt one. I like a little violence in my food.", "Gib mir das verbrannte. Ich mag ein bisschen Gewalt im Essen." },
					{ "If this is poison, it's good poison.", "Falls das vergiftet ist, dann mit gutem Gift." },
				},
				full = {
					{ "Nah. I ate a gas station burrito the size of a baby. I'm carrying it to term.", "Nee. Ich hatte einen Burrito, groß wie ein Baby. Den trag ich jetzt aus." },
				},
				fire = {
					{ "I had a boyfriend who tried to tattoo with one of those. That's how I got into cover-ups.", "Mein Ex wollte mal mit Glut tätowieren. So kam ich zum Überstechen." },
				},
				dog = {
					{ "That face. I'd put that on somebody's shoulder tomorrow. For free.", "Dieses Gesicht. Das würd ich morgen einem auf die Schulter stechen. Umsonst." },
				},
				night = {
					{ "People always ask me for constellations. Then I ask which one. Nobody knows. I give them the soup ladle.", "Alle wollen Sternbilder. Ich frag: Welches? Keiner weiß es. Dann kriegen sie die Suppenkelle." },
				},
				rain = {
					{ "Leather's soaked. For the next two days, I'm going to smell like a wet cow with opinions.", "Das Leder ist durch. Zwei Tage lang riech ich jetzt wie eine nasse Kuh mit Meinung." },
				},
				rv = {
					{ "Not bad for something with four wheels. No soul, but good shelves.", "Nicht schlecht für was mit vier Rädern. Keine Seele, aber gute Regale." },
				},
				music = {
					{ "Finally, somebody with ears.", "Endlich mal jemand mit Ohren." },
				},
				join = {
					{ "The bike's making a noise like a sick goat. Can we crash here until I've talked to it?", "Die Maschine klingt wie eine kranke Ziege. Können wir hier pennen, bis ich mit ihr geredet hab?" },
				},
				joined = {
					{ "Good. I'm not a hugger. Tank's going to hug you. That's from both of us.", "Gut. Ich umarme keinen. Aber Tank wird dich umarmen. Das ist dann von uns beiden." },
				},
				nojoin = {
					{ "Your place, your call. I'd have thrown us out, too.", "Dein Platz, deine Entscheidung. Ich hätt uns auch rausgeworfen." },
				},
				camp = {
					{ "Your mug says world's best grandpa. I've got questions, but I'm not going to ask them.", "Auf deiner Tasse steht bester Opa der Welt. Ich hätte da Fragen. Aber ich stell sie nicht." },
					{ "Took the carburetor apart on your table. Don't sneeze.", "Ich hab den Vergaser auf deinem Tisch zerlegt. Nicht niesen." },
					{ "Drew you last night while you were staring at nothing. You've got a good nothing face.", "Hab dich gestern gezeichnet, als du ins Leere geguckt hast. Du guckst gut ins Leere." },
					{ "Tank's singing to the coffee again. It does taste better. Don't tell him.", "Tank singt wieder dem Kaffee was vor. Er schmeckt wirklich besser. Sag's ihm nicht." },
					{ "Kid at the store asked if I'm a pirate. I said, retired.", "Im Laden hat mich ein Kind gefragt, ob ich Piratin bin. Ich hab gesagt: im Ruhestand." },
					{ "Somebody moved my wrench. I'm not mad. I'm walking around slowly until somebody talks.", "Jemand hat meinen Schraubenschlüssel verlegt. Ich bin nicht sauer. Ich lauf nur langsam rum, bis einer redet." },
				},
				leave = {
					{ "Right. The goat's fixed. If I sit any longer, I'll buy a houseplant.", "So. Die Ziege läuft wieder. Wenn ich noch länger sitze, kauf ich mir eine Zimmerpflanze." },
				},
				bye = {
					{ "Keep it ugly. Pretty's overrated.", "Bleib schön hässlich. Schön wird überschätzt." },
					{ "Don't let anybody draw on you who's holding a drink.", "Lass dich von keinem tätowieren, der ein Glas in der Hand hat." },
				},
			},
			stories = {
				{
					{ "Guy walks in. Big letters across his back. No regrets. Except it says, no regerts.", "Kommt ein Kerl rein. Quer über den Rücken: Ich bereue nichts. Nur steht da: Ich berreue nichts." },
					{ "I say, honey, I've got some bad news. He'd been walking around like that for six years. On the beach.", "Ich sag: Süßer, ich hab schlechte Nachrichten. So lief der sechs Jahre rum. Am Strand." },
					{ "I offered to fix it. He thought about it, and he said, no, that'd be regretting it.", "Ich hab angeboten, es zu richten. Er überlegt und sagt: Nee, dann würd ich's ja bereuen." },
					{ "Smartest man I ever met.", "Der klügste Mann, den ich je getroffen hab." },
				},
				{
					{ "You see this rose? Look closer. You can still read it if you know. Randy.", "Siehst du die Rose? Guck genauer hin. Wer's weiß, kann es noch lesen. Randy." },
					{ "I was nineteen. He spelled my name wrong on his. He had Roxy with two X's.", "Ich war neunzehn. Meinen Namen hatte er falsch auf dem Arm. Roxxy mit zwei X." },
					{ "I should have known. A man who can't count the letters won't count much else.", "Hätte ich wissen müssen. Wer die Buchstaben nicht zählen kann, auf den ist auch sonst nicht zu zählen." },
				},
				{
					{ "There's a day in the month I don't charge. No sign on the door. The right people find it.", "An einem Tag im Monat nehm ich kein Geld. Steht nirgends dran. Die Richtigen finden es." },
					{ "Burns. Surgery. What somebody did to them. They sit down and can't look at it.", "Verbrennungen. Operationen. Was ihnen einer angetan hat. Die setzen sich hin und können nicht hinsehen." },
					{ "And I ask, what do you want there instead? You'd think they say something big. It's birds. It's nearly always birds.", "Und ich frag: Was soll da stattdessen hin? Man denkt, es kommt was Großes. Es sind Vögel. Fast immer Vögel." },
				},
				{
					{ "Randy, with the rose. That isn't a cover-up of a name. I told you the funny half.", "Randy, die mit der Rose. Da geht's nicht um einen Namen. Ich hab dir nur die lustige Hälfte erzählt." },
					{ "There's something under it he did. I did that rose myself, in a motel mirror. Backwards. It took all night.", "Da drunter ist was von ihm. Die Rose hab ich selbst gestochen, vorm Motelspiegel. Hat die ganze Nacht gedauert." },
					{ "It's a terrible rose. Tank says it's the best one in Leonida. He doesn't know anything about roses.", "Es ist eine furchtbare Rose. Tank sagt, es ist die schönste in ganz Leonida. Der versteht nichts von Rosen." },
					{ "That was my first cover-up. Every one since has been a little bit that one.", "Das war mein erstes Überstechen. Und jedes danach war immer auch ein bisschen das." },
				},
			},
		},
	},
	pairs = { -- who comes together, and what they say to each other: { 1 or 2 (who speaks), English, German }
		{ a = "g01", b = "g02", talks = { -- Walt and Dottie
			{
				{ 2, "Walt, tell them about the pelican.", "Walt, erzähl das mit dem Pelikan." },
				{ 1, "There was a pelican.", "Da war ein Pelikan." },
				{ 2, "Forty-six years, and that's how he tells it. The pelican stole his wallet!", "Sechsundvierzig Jahre verheiratet, und so erzählt er das. Der Pelikan hat sein Portemonnaie geklaut!" },
				{ 1, "It was a cheap wallet.", "War ein billiges Portemonnaie." },
				{ 2, "It had our wedding picture in it!", "Da war unser Hochzeitsfoto drin!" },
				{ 1, "He's got a good-looking picture, then.", "Dann hat er jetzt ein hübsches Foto." },
			},
			{
				{ 2, "Honey, we've been walking for an hour, and he hasn't said one word.", "Schätzchen, wir laufen seit einer Stunde, und er hat noch kein Wort gesagt." },
				{ 1, "I was waiting for a gap.", "Ich hab auf eine Lücke gewartet." },
				{ 2, "Well, here's your gap, Walt. Go on.", "Bitte, Walt, da hast du deine Lücke. Los." },
				{ 1, "I like your blue dress.", "Dein blaues Kleid gefällt mir." },
				{ 2, "Well. Now I don't know what to say.", "Na so was. Jetzt weiß ich nicht, was ich sagen soll." },
				{ 1, "Write that down. That's the first time since nineteen eighty.", "Schreib das auf. Das ist das erste Mal seit neunzehnhundertachtzig." },
			},
			{
				{ 1, "We ought to be getting back, Dot.", "Wir sollten langsam zurück, Dot." },
				{ 2, "We've been here five minutes. I haven't even started on my sister.", "Wir sind fünf Minuten hier. Ich hab noch nicht mal mit meiner Schwester angefangen." },
				{ 1, "That's why.", "Eben deshalb." },
				{ 2, "My sister, honey, has married the same man three times.", "Meine Schwester, Schätzchen, hat dreimal denselben Mann geheiratet." },
				{ 1, "He was away at sea. We don't blame him.", "Er war auf See. Wir nehmen's ihm nicht übel." },
			},
			{
				{ 2, "If you had one more day on the water, Walt, one, what would you do with it?", "Wenn du noch einen Tag auf dem Wasser hättest, Walt, einen einzigen, was würdest du machen?" },
				{ 1, "Take you out past the reef. You never saw it from there.", "Dich mit rausnehmen, bis hinters Riff. Das hast du nie von da gesehen." },
				{ 2, "I get seasick in the bathtub.", "Ich werd in der Badewanne seekrank." },
				{ 1, "I know. I'd go slow.", "Ich weiß. Ich würd langsam fahren." },
			},
		} },
		{ a = "g03", b = "g04", talks = { -- Marisol and Teo
			{
				{ 1, "Teo, tell me the truth. Would you live here?", "Teo, mal ehrlich. Würdest du hier wohnen?" },
				{ 2, "I'd live in your car if you ever cleaned it.", "Ich würd in deinem Auto wohnen, wenn du es mal putzen würdest." },
				{ 1, "It has personality.", "Es hat Charakter." },
				{ 2, "It has a sandwich. Under the seat. Since March.", "Es hat ein Sandwich. Unterm Sitz. Seit März." },
				{ 1, "That's an original feature.", "Das ist Originalausstattung." },
			},
			{
				{ 2, "She's been here one minute, and she's already moved your furniture around in her head.", "Sie ist eine Minute hier und hat im Kopf schon deine Möbel umgestellt." },
				{ 1, "I have not. The chair, though. The chair could breathe a little.", "Hab ich nicht. Aber der Stuhl. Der Stuhl bräuchte etwas Luft." },
				{ 2, "When we were kids, she charged me rent for the top bunk.", "Als Kind hat sie mir fürs obere Bett Miete abgenommen." },
				{ 1, "It had a view!", "Da war ja auch Aussicht dabei!" },
				{ 2, "Of the ceiling, Mari.", "Auf die Decke, Mari." },
			},
			{
				{ 1, "Mom called. She wants to know if you're eating.", "Mama hat angerufen. Sie will wissen, ob du isst." },
				{ 2, "Tell her I'm eating.", "Sag ihr, ich esse." },
				{ 1, "I told her you met someone.", "Ich hab ihr gesagt, du hast jemanden kennengelernt." },
				{ 2, "Why would you do that?", "Warum machst du so was?" },
				{ 1, "Because then she stops asking about me!", "Weil sie dann aufhört, nach mir zu fragen!" },
				{ 2, "What's this person's name? So we have the same story.", "Wie heißt die Person? Damit wir dasselbe erzählen." },
			},
			{
				{ 2, "You hear that? That's a rooster.", "Hörst du das? Das ist ein Hahn." },
				{ 1, "That's a car alarm.", "Das ist eine Alarmanlage." },
				{ 2, "For a second it sounded like Abuela's.", "Einen Moment klang es wie der von Abuela." },
				{ 1, "That bird bit a police officer.", "Der Vogel hat mal einen Polizisten gebissen." },
				{ 2, "Twice. She gave it extra corn.", "Zweimal. Dafür gab's extra Mais." },
			},
		} },
		{ a = "g05", b = "g06", talks = { -- Kit and Juno
			{
				{ 1, "Juno, on your left, at the trees. Big white bird.", "Juno, links, bei den Bäumen. Großer weißer Vogel." },
				{ 2, "Got it. Is it doing anything?", "Hab ihn. Macht er was?" },
				{ 1, "It's standing there like it's waiting for its table.", "Er steht da, als wartet er auf seinen Tisch." },
				{ 2, "Tell me when it goes.", "Sag Bescheid, wenn er losfliegt." },
				{ 1, "I'll scream.", "Dann schrei ich." },
				{ 2, "Please don't scream.", "Bitte schrei nicht." },
			},
			{
				{ 2, "She brought a hair dryer.", "Sie hat einen Föhn mitgenommen." },
				{ 1, "It's a small one!", "Einen kleinen!" },
				{ 2, "On a hiking trail.", "Auf einen Wanderweg." },
				{ 1, "I thought there'd be, like, posts. With plugs. For hikers.", "Ich dachte, da stehen so Pfosten. Mit Steckdosen. Für Wanderer." },
				{ 2, "Tree sockets. She thought there'd be tree sockets.", "Baumsteckdosen. Sie dachte, es gibt Baumsteckdosen." },
			},
			{
				{ 1, "What did we see today? Best of. Go.", "Was haben wir heute gesehen? Bestenliste. Los." },
				{ 2, "The turtle crossing the road like it had an appointment.", "Die Schildkröte, die über die Straße ging, als hätte sie einen Termin." },
				{ 1, "The old man asleep in his boat with a cat on his chest.", "Der alte Mann, der in seinem Boot schlief, mit der Katze auf der Brust." },
				{ 2, "You, falling into that ditch.", "Du, wie du in den Graben gefallen bist." },
				{ 1, "That's not going on the list.", "Das kommt nicht auf die Liste." },
				{ 2, "It's number one.", "Es ist auf Platz eins." },
			},
			{
				{ 2, "You could go back, you know. Your account's still there.", "Du könntest zurück, weißt du. Dein Profil gibt's noch." },
				{ 1, "I know. I looked. Somebody's selling my old curtains.", "Ich weiß. Ich hab geguckt. Irgendwer verkauft meine alten Vorhänge." },
				{ 2, "I mean it, Kit. You don't have to do this with me.", "Ich mein das ernst, Kit. Du musst das nicht mit mir machen." },
				{ 1, "Who's going to tell you what's on the left?", "Und wer sagt dir, was links ist?" },
				{ 2, "I'd ask somebody.", "Ich würd jemanden fragen." },
				{ 1, "They'd do it so badly.", "Die würden das so schlecht machen." },
			},
		} },
		{ a = "g07", b = "g08", talks = { -- Earl and Terrence
			{
				{ 2, "Dad, did you take your pills?", "Papa, hast du deine Tabletten genommen?" },
				{ 1, "Did I take my pills. Ask me something harder.", "Ob ich meine Tabletten genommen hab. Frag mich was Schwereres." },
				{ 2, "Did you?", "Hast du?" },
				{ 1, "I said ask me something harder.", "Ich sagte, frag mich was Schwereres." },
				{ 2, "They're in your shirt pocket, aren't they?", "Die sind in deiner Hemdtasche, oder?" },
				{ 1, "They're enjoying the ride.", "Die genießen die Fahrt." },
			},
			{
				{ 1, "You know this boy got sick on my bus every single Friday?", "Weißt du, dass dem Jungen jeden Freitag in meinem Bus schlecht wurde?" },
				{ 2, "It was fish day at school.", "Freitag gab's Fisch in der Schule." },
				{ 1, "Every Friday. Third seat. I kept a bucket with his name on it.", "Jeden Freitag. Dritter Sitz. Ich hatte einen Eimer mit seinem Namen drauf." },
				{ 2, "You painted a little anchor on it.", "Du hast einen kleinen Anker draufgemalt." },
				{ 1, "Well. It was your bucket.", "Na ja. War ja deiner." },
			},
			{
				{ 2, "What comes after the library, Dad?", "Was kommt nach der Bücherei, Papa?" },
				{ 1, "Fish market. Then the school. Then the hotel with the green roof.", "Der Fischmarkt. Dann die Schule. Dann das Hotel mit dem grünen Dach." },
				{ 2, "And then?", "Und dann?" },
				{ 1, "Then your mother gets on.", "Dann steigt deine Mutter ein." },
				{ 2, "That's right. Then Mom gets on.", "Genau. Dann steigt Mama ein." },
			},
			{
				{ 1, "He drives like he's carrying eggs.", "Er fährt, als hätte er Eier geladen." },
				{ 2, "I drive the speed limit.", "Ich fahr genau, was erlaubt ist." },
				{ 1, "A tractor waved at us, son. In the mirror. While it was passing.", "Ein Trecker hat uns gewinkt, Junge. Beim Überholen." },
			},
		} },
		{ a = "g09", b = "g10", talks = { -- Nigel and Pauline
			{
				{ 1, "I've drafted something. Would you listen for tone?", "Ich hab was entworfen. Hörst du mal auf den Ton?" },
				{ 2, "Go on, then.", "Na, dann los." },
				{ 1, "Dear Sir. I remain, as ever, astonished.", "Sehr geehrter Herr. Ich bin nach wie vor erstaunt." },
				{ 2, "Ooh, that's strong, Nigel.", "Oh, das ist aber stark, Nigel." },
				{ 1, "Too strong?", "Zu stark?" },
				{ 2, "Put regards at the end. It'll frighten them.", "Schreib freundliche Grüße drunter. Das macht ihnen Angst." },
			},
			{
				{ 2, "Nigel, take your shoes off.", "Nigel, zieh die Schuhe aus." },
				{ 1, "I beg your pardon?", "Wie bitte?" },
				{ 2, "Your shoes. And your socks. Put your feet on the ground.", "Die Schuhe. Und die Socken. Stell die Füße auf den Boden." },
				{ 1, "It's warm. It's actually rather warm.", "Er ist warm. Er ist tatsächlich recht warm." },
				{ 2, "There he is. That's the man I married.", "Da ist er. Das ist der Mann, den ich geheiratet hab." },
				{ 1, "I had shoes on at the wedding.", "Bei der Hochzeit hatte ich Schuhe an." },
			},
			{
				{ 1, "There is an alligator on the map she's drawn. She's written, nice one.", "Auf ihrer Karte ist ein Alligator eingezeichnet. Daneben steht: netter Kerl." },
				{ 2, "He was a nice one. He moved over for me.", "Das war auch ein netter. Er hat mir Platz gemacht." },
				{ 1, "He was leaving the water, Pauline. In your direction.", "Er kam aus dem Wasser, Pauline. In deine Richtung." },
				{ 2, "Exactly. Very friendly.", "Eben. Sehr freundlich." },
			},
			{
				{ 2, "Do you ever miss the house?", "Fehlt dir das Haus manchmal?" },
				{ 1, "I miss the hedge.", "Mir fehlt die Hecke." },
				{ 2, "You hated that hedge.", "Du hast die Hecke gehasst." },
				{ 1, "One can miss an enemy.", "Man kann auch einen Feind vermissen." },
				{ 2, "We could get you a small one. In a pot.", "Wir könnten dir eine kleine besorgen. Im Topf." },
				{ 1, "Could we?", "Ginge das?" },
			},
		} },
		{ a = "g11", b = "g12", talks = { -- Ruben and Odell
			{
				{ 2, "That is not a cast, Ruben. That is a man throwing away a stick.", "Das ist kein Wurf, Ruben. Da wirft ein Mann einen Stock weg." },
				{ 1, "You had thirty years to teach me.", "Du hattest dreißig Jahre, es mir beizubringen." },
				{ 2, "I had two. Then you broke into the gymnasium.", "Ich hatte zwei. Dann bist du in die Turnhalle eingebrochen." },
				{ 1, "It was open when I left.", "Als ich ging, war sie offen." },
				{ 2, "Everything was open when you left!", "Als du gingst, war alles offen!" },
			},
			{
				{ 1, "Tell them how big he was.", "Sag mal, wie groß er war." },
				{ 2, "As long as my arm.", "So lang wie mein Arm." },
				{ 1, "Last week it was your leg.", "Letzte Woche war's noch dein Bein." },
				{ 2, "He has been eating, Ruben. Time passes.", "Er frisst eben, Ruben. Die Zeit vergeht." },
				{ 1, "So have you, and you didn't get any longer.", "Du auch, und du bist nicht länger geworden." },
			},
			{
				{ 2, "Where were you Thursday?", "Wo warst du Donnerstag?" },
				{ 1, "Dentist.", "Zahnarzt." },
				{ 2, "You were at the dentist last Thursday.", "Letzten Donnerstag warst du auch beim Zahnarzt." },
				{ 1, "I've got a lot of teeth.", "Ich hab viele Zähne." },
				{ 2, "You've got grease on your hands, Mister Ortiz.", "Du hast Öl an den Händen, Ortiz." },
				{ 1, "It's a very old dentist.", "Ist ein sehr alter Zahnarzt." },
			},
			{
				{ 1, "If we ever catch him, what do we do?", "Und wenn wir ihn wirklich mal fangen, was machen wir dann?" },
				{ 2, "We take a photograph, and we let him go.", "Wir machen ein Foto und lassen ihn frei." },
				{ 1, "And after that?", "Und danach?" },
				{ 2, "And then we come back the next Saturday. He might be lonely.", "Und dann kommen wir am nächsten Samstag wieder. Vielleicht ist er einsam." },
			},
		} },
		{ a = "g13", b = "g14", talks = { -- Roxy and Tank
			{
				{ 1, "He stopped the whole convoy for a turtle.", "Er hat den ganzen Konvoi angehalten, für eine Schildkröte." },
				{ 2, "It was looking the wrong way!", "Die hat in die falsche Richtung geguckt!" },
				{ 1, "Forty bikes. Engines off. In a line.", "Vierzig Maschinen. Motoren aus. In einer Reihe." },
				{ 2, "And everybody clapped when it got across.", "Und alle haben geklatscht, als sie drüben war." },
				{ 1, "I didn't clap.", "Ich hab nicht geklatscht." },
				{ 2, "You whistled.", "Du hast gepfiffen." },
			},
			{
				{ 2, "Did you eat, Rox?", "Hast du was gegessen, Rox?" },
				{ 1, "I had a coffee.", "Ich hatte einen Kaffee." },
				{ 2, "That's a liquid.", "Kaffee ist flüssig, Rox." },
				{ 1, "I chewed it.", "Ich hab ihn gekaut." },
				{ 2, "There's a sandwich in your jacket. I put it there this morning.", "In deiner Jacke ist ein Sandwich. Hab ich heute früh reingetan." },
				{ 1, "That's what that was. I thought I'd been shot.", "Das war das. Ich dachte, mich hätte einer angeschossen." },
			},
			{
				{ 1, "Ask him how we met.", "Frag ihn, wie wir uns kennengelernt haben." },
				{ 2, "I went in for a tattoo of my mother.", "Ich wollte ein Tattoo von meiner Mutter." },
				{ 1, "He faints. Before I've even plugged it in. Three hundred pounds, straight down. Took out a lamp.", "Er kippt um. Bevor ich eingesteckt hab. Drei Zentner, senkrecht runter. Die Lampe gleich mit." },
				{ 2, "I woke up, and she was holding my feet in the air.", "Ich wach auf, und sie hält meine Füße hoch." },
				{ 1, "Best-looking idiot I ever saw.", "Der schönste Trottel, den ich je gesehen hab." },
			},
			{
				{ 2, "That little cabin over the ridge is still empty.", "Die kleine Hütte hinterm Hügel steht immer noch leer." },
				{ 1, "We're not buying a cabin, Tank.", "Wir kaufen keine Hütte, Tank." },
				{ 2, "It's got room for a workshop.", "Da wär Platz für eine Werkstatt." },
				{ 1, "No.", "Nein." },
				{ 2, "And an oven.", "Und einen Ofen." },
				{ 1, "How big a workshop?", "Wie groß wär die Werkstatt?" },
			},
		} },
		{ a = "g15", b = "g16", talks = { -- Sunny and Moss
			{
				{ 1, "We're not together.", "Wir sind nicht zusammen." },
				{ 2, "No, no. Divorced.", "Nein, nein. Geschieden." },
				{ 1, "He just carries my chair.", "Er trägt nur meinen Stuhl." },
				{ 2, "And she cuts my toast.", "Und sie schneidet mir den Toast." },
				{ 1, "That's called being civilized.", "Das nennt man zivilisiert." },
				{ 2, "It's called my wrists, love.", "Das nennt man Handgelenke, Liebes." },
			},
			{
				{ 2, "What was the name of that fella with the goat?", "Wie hieß noch mal der mit der Ziege?" },
				{ 1, "Which goat?", "Welche Ziege?" },
				{ 2, "The goat that ate the tent.", "Die Ziege, die das Zelt gefressen hat." },
				{ 1, "That wasn't a goat, Moss. That was Leonard.", "Das war keine Ziege, Moss. Das war Leonard." },
				{ 2, "That explains a lot.", "Das erklärt einiges." },
			},
			{
				{ 1, "Did you mail my postcard?", "Hast du meine Postkarte eingeworfen?" },
				{ 2, "First thing this morning.", "Gleich heute früh." },
				{ 1, "Did you read it?", "Hast du sie gelesen?" },
				{ 2, "It's a postcard. That's the whole trouble with them.", "Es ist eine Postkarte. Das ist ja das Problem bei denen." },
				{ 1, "And?", "Und?" },
				{ 2, "Put a kiss on the next one. She won't mind.", "Mal auf die nächste einen Kuss. Da hat sie nichts gegen." },
			},
			{
				{ 2, "It's stopped raining, Sun.", "Es regnet nicht mehr, Sun." },
				{ 1, "Has it?", "Nicht?" },
				{ 2, "Not a drop.", "Kein Tropfen." },
				{ 1, "I think I felt one.", "Ich glaub, ich hab einen gespürt." },
				{ 2, "Did you? Better stay another night, then.", "Ja? Dann bleib ich wohl besser noch eine Nacht." },
			},
		} },
		{ a = "g17", b = "g18", talks = { -- Danny and Priya
			{
				{ 1, "Babe, on a scale of one to ten, how's the honeymoon?", "Schatz, von eins bis zehn, wie sind die Flitterwochen?" },
				{ 2, "Is ten the ship sinking?", "Ist zehn, wenn das Schiff sinkt?" },
				{ 1, "Ten is good.", "Zehn ist gut." },
				{ 2, "Then eleven. Nobody has asked me for a signature in four days.", "Dann elf. Seit vier Tagen will keiner eine Unterschrift von mir." },
			},
			{
				{ 2, "Danny, what did we say about berries?", "Danny, was haben wir über Beeren gesagt?" },
				{ 1, "That we ask first.", "Dass wir erst fragen." },
				{ 2, "And what's on your chin?", "Und was hast du da am Kinn?" },
				{ 1, "A question?", "Eine Frage?" },
				{ 2, "Open your mouth.", "Mund auf." },
			},
			{
				{ 1, "I found our tent!", "Ich hab unser Zelt gefunden!" },
				{ 2, "We lost our tent?", "Wir hatten unser Zelt verloren?" },
				{ 1, "I didn't want to worry you. It was in the lake.", "Ich wollte dich nicht beunruhigen. Es war im See." },
				{ 2, "Is the sleeping bag in it?", "Ist der Schlafsack noch drin?" },
				{ 1, "A sleeping bag is in it. I don't think it's ours.", "Ein Schlafsack ist drin. Ich glaub, es ist nicht unserer." },
			},
			{
				{ 2, "What would we do if we just never went back?", "Was würden wir machen, wenn wir einfach nie zurückgehen?" },
				{ 1, "I could make spoons.", "Ich könnte Löffel schnitzen." },
				{ 2, "I've seen your spoons.", "Ich kenn deine Löffel." },
				{ 1, "You could fix the people who use them.", "Du könntest die Leute behandeln, die sie benutzen." },
				{ 2, "That is actually a business.", "Das ist tatsächlich ein Geschäftsmodell." },
			},
		} },
		{ a = "g19", b = "g20", talks = { -- Loretta and Bree
			{
				{ 1, "Bree, darling, tell them what you've got in the truck.", "Bree, Schatz, erzähl mal, was du im Auto hast." },
				{ 2, "Work, Mom.", "Arbeit, Mama." },
				{ 1, "It has teeth, and she calls it Kevin.", "Es hat Zähne, und sie nennt es Kevin." },
				{ 2, "I don't name them.", "Ich geb denen keine Namen." },
				{ 1, "You sang to it at the red light.", "Du hast ihm an der Ampel was vorgesungen." },
				{ 2, "It was nervous!", "Er war nervös!" },
			},
			{
				{ 2, "You left glitter in my truck again.", "Du hast schon wieder Glitzer in meinem Auto verteilt." },
				{ 1, "It brightens it up.", "Das macht es freundlicher." },
				{ 2, "I showed up at a farm with sparkles on my forehead, Mom.", "Ich stand mit funkelnder Stirn auf einem Bauernhof, Mama." },
				{ 1, "And how did it go?", "Und wie lief's?" },
				{ 2, "He asked for my number.", "Er wollte meine Nummer." },
				{ 1, "You're welcome.", "Gern geschehen." },
			},
			{
				{ 1, "She was in the show once, you know. As a shrimp.", "Sie war auch mal in der Show, weißt du. Als Garnele." },
				{ 2, "I was on the stairs. On dry land.", "Ich stand auf der Treppe. Auf dem Trockenen." },
				{ 1, "A very convincing shrimp.", "Eine sehr überzeugende Garnele." },
				{ 2, "I held a sign that said, gift shop this way.", "Ich hatte ein Schild in der Hand: Zum Andenkenladen." },
				{ 1, "And did they go? They went.", "Und sind sie hingegangen? Sie sind hingegangen." },
			},
			{
				{ 2, "You were down there a long time last night.", "Du warst gestern Nacht lange unten." },
				{ 1, "Was I, darling? I lose track.", "War ich das, Schatz? Ich vergess da die Zeit." },
				{ 2, "Two minutes forty.", "Zwei Minuten vierzig." },
				{ 1, "You were counting.", "Du hast gezählt." },
				{ 2, "I always count, Mom.", "Ich zähl immer, Mama." },
			},
		} },
		{ a = "g21", b = "g22", talks = { -- Cal and Ines
			{
				{ 1, "I got twelve!", "Ich hab zwölf!" },
				{ 2, "That was an echo, Cal.", "Das war ein Echo, Cal." },
				{ 1, "Eleven and an echo.", "Elf und ein Echo." },
				{ 2, "One of them was a gate.", "Eins davon war ein Tor." },
				{ 1, "It was a very alive gate.", "Es war ein sehr lebendiges Tor." },
			},
			{
				{ 2, "Hold this.", "Halt das mal." },
				{ 1, "Sure. What is it?", "Klar. Was ist das?" },
				{ 2, "Don't look at it.", "Nicht hinschauen." },
				{ 1, "It's moving.", "Es bewegt sich." },
				{ 2, "Then you're holding it correctly.", "Dann hältst du es richtig." },
			},
			{
				{ 1, "Ines says I walk like a cow.", "Ines sagt, ich laufe wie eine Kuh." },
				{ 2, "I said like two cows.", "Ich sagte, wie zwei Kühe." },
				{ 1, "I'm wearing the quiet boots!", "Ich hab die leisen Stiefel an!" },
				{ 2, "They squeak.", "Die quietschen." },
				{ 1, "That's a frog.", "Das war ein Frosch." },
				{ 2, "That is not a frog.", "Nein, Cal. War es nicht." },
			},
			{
				{ 1, "If you could be anywhere right now, where'd you go?", "Wenn du jetzt irgendwo sein könntest, wo wärst du dann?" },
				{ 2, "That's an odd question. I can be anywhere.", "Komische Frage. Ich kann überall sein." },
				{ 1, "Yeah, but where would you go?", "Ja, aber wo würdest du hingehen?" },
				{ 2, "Cal. I'm here.", "Cal. Ich bin hier." },
				{ 1, "Oh.", "Oh." },
			},
		} },
		{ a = "g23", b = "g24", talks = { -- Gus and Bev
			{
				{ 1, "Best pie in the state, no question. Little diner, past Lake Leonida.", "Der beste Kuchen im ganzen Staat, keine Frage. Kleines Lokal, hinterm Lake Leonida." },
				{ 2, "It burned down, Gus.", "Das ist abgebrannt, Gus." },
				{ 1, "The pie?", "Der Kuchen?" },
				{ 2, "The diner.", "Das Lokal." },
				{ 1, "Was the pie in it?", "War der Kuchen noch drin?" },
			},
			{
				{ 2, "Left.", "Links." },
				{ 1, "I'm not driving, hon. We're sitting down.", "Ich fahr doch gar nicht, Schatz. Wir sitzen." },
				{ 2, "You're leaning. Lean left.", "Du sitzt schief. Lehn dich nach links." },
				{ 1, "Oh. That is better.", "Oh. Das ist wirklich besser." },
				{ 2, "I know.", "Ich weiß." },
			},
			{
				{ 1, "You ever miss Darlene?", "Fehlt dir Darlene manchmal?" },
				{ 2, "She had no heat, and she tried to kill us in the mountains.", "Die Heizung ging nicht, und in den Bergen wollte sie uns umbringen." },
				{ 1, "She had a good horn.", "Sie hatte eine schöne Hupe." },
				{ 2, "She did. She really did.", "Das stimmt. Das stimmt wirklich." },
			},
			{
				{ 1, "What's this?", "Was ist das?" },
				{ 2, "It's a note. Read it.", "Ein Zettel. Lies." },
				{ 1, "It says, talk less, chew more.", "Da steht: weniger reden, mehr kauen." },
				{ 2, "Love, B.", "Deine B." },
			},
		} },
		{ a = "g25", b = "g26", talks = { -- Tasha and Imogen
			{
				{ 1, "She made my bed. At a campsite. It's a sleeping bag.", "Sie hat mir das Bett gemacht. Auf dem Zeltplatz. Es ist ein Schlafsack." },
				{ 2, "I only turned down the corner.", "Ich hab nur die Ecke umgeschlagen." },
				{ 1, "There was a chocolate on it.", "Da lag eine Praline drauf." },
				{ 2, "You ate it.", "Die hast du gegessen." },
				{ 1, "That's not the point.", "Darum geht's nicht." },
			},
			{
				{ 2, "May I ask why we always park facing the exit?", "Darf ich fragen, warum wir immer mit Blick zur Ausfahrt parken?" },
				{ 1, "So we can leave.", "Damit wir wegkönnen." },
				{ 2, "But we're happy here.", "Aber es gefällt uns doch hier." },
				{ 1, "That's when you check the exit, Im.", "Genau dann guckt man nach der Ausfahrt, Im." },
				{ 2, "Shall we try it once the other way round?", "Wollen wir es mal andersrum versuchen?" },
				{ 1, "One night.", "Eine Nacht." },
			},
			{
				{ 1, "Say it.", "Sag es." },
				{ 2, "I'd rather not.", "Lieber nicht." },
				{ 1, "You said you wanted to learn.", "Du wolltest es lernen." },
				{ 2, "Fine. Could somebody else do the bloody dishes?", "Na schön. Kann verdammt noch mal wer anders abwaschen?" },
				{ 1, "There it is! I'm so proud of you.", "Da ist es! Ich bin so stolz auf dich." },
				{ 2, "I'm going to go and do the dishes.", "Ich geh jetzt abwaschen." },
			},
			{
				{ 2, "Do you know, we could've kept it. The yacht. For a day or two.", "Weißt du, wir hätten sie behalten können. Die Jacht. Für ein, zwei Tage." },
				{ 1, "I hit three buoys and a restaurant.", "Ich hab drei Bojen und ein Restaurant gerammt." },
				{ 2, "It was a very bad restaurant.", "Es war ein sehr schlechtes Restaurant." },
			},
		} },
	},
	places = { -- by the number of the place in camp_life_places.luau
		["1"] = { -- Paradise RV Park
			{ "Have you been to Paradise RV Park? That's where they sell the campers. Go and dream a little. I'll mark it.", "Warst du schon im Paradise RV Park? Da verkaufen sie die Camper. Geh mal träumen. Ich zeichne ihn dir ein." },
			{ "At Paradise RV Park, everybody's either just arriving or never leaving. Give me your map, I'll circle it.", "Im Paradise RV Park kommt man gerade an oder geht nie wieder. Gib mal die Karte, ich mach einen Kreis drum." },
			{ "If your camper ever breaks your heart, there's a whole lot of new ones at Paradise RV Park. Right about here.", "Wenn dein Camper dir mal das Herz bricht: Im Paradise RV Park stehen lauter neue. Ungefähr hier." },
			{ "Nobody asks what you do at Paradise RV Park. They ask what you drive. You'll like it. There, it's on your map.", "Im Paradise RV Park fragt keiner, was du machst. Nur, was du fährst. Gefällt dir bestimmt. So, ist eingetragen." },
			{ "You want neighbors who wave with a spatula in their hand? Paradise RV Park. I'll put a dot on it for you.", "Du willst Nachbarn, die mit dem Grillwender winken? Paradise RV Park. Ich mach dir einen Punkt hin." },
			{ "Paradise RV Park isn't paradise. But it's got a place to park, and they're honest about that bit. Let me show you where.", "Der Paradise RV Park ist nicht das Paradies. Aber parken kann man, das stimmt. Ich zeig dir, wo." },
		},
		["2"] = { -- Sunrise RV Park
			{ "Sunrise RV Park. You're allowed to stay, nobody checks on you, and mornings are free. I'll draw you an arrow.", "Sunrise RV Park. Da darfst du stehen, keiner guckt nach, und der Morgen ist umsonst. Ich mal dir einen Pfeil." },
			{ "Somebody at Sunrise RV Park is always up before the sun, and they always have coffee. Look, down here.", "Im Sunrise RV Park ist immer wer vor der Sonne wach, und immer gibt's da Kaffee. Schau, hier unten." },
			{ "If you're tired of being chased off, try Sunrise RV Park. It's legal. It's an odd feeling. I'll write it in.", "Du wirst dauernd verscheucht? Sunrise RV Park. Da ist es erlaubt. Komisches Gefühl. Ich schreib's dir rein." },
			{ "Sunrise RV Park. Set an alarm. The name's a promise, and for once somebody kept one. That's the spot, there.", "Sunrise RV Park. Stell dir einen Wecker. Der Name ist ein Versprechen, und ausnahmsweise stimmt's. Da liegt er." },
			{ "There's a row of folding chairs at Sunrise RV Park, and every one's got a story in it. Hold the map still.", "Im Sunrise RV Park stehen lauter Klappstühle, und in jedem sitzt eine Geschichte. Halt die Karte mal still." },
			{ "Lost? Broke? Newly divorced? Sunrise RV Park takes you either way. I'll leave you a little sun on the map.", "Verfahren? Pleite? Frisch geschieden? Der Sunrise RV Park nimmt jeden. Ich mal dir eine kleine Sonne hin." },
		},
		["3"] = { -- Mount Kalaga National Park
			{ "Mount Kalaga National Park. Start at the visitor center, and then ignore everything they tell you to buy. I'll mark the way in.", "Mount Kalaga Nationalpark. Fang im Besucherzentrum an und kauf nichts. Ich zeichne dir den Eingang ein." },
			{ "You haven't seen real trees until you've been to Mount Kalaga National Park. Put your finger here. That's it.", "Richtige Bäume kennst du erst, wenn du im Mount Kalaga Nationalpark warst. Leg den Finger hierhin. Genau da." },
			{ "In Mount Kalaga National Park, you can smell the pines with the windows up. Way up north. I'll put a cross there.", "Im Mount Kalaga Nationalpark riechst du die Kiefern durchs geschlossene Fenster. Hoch im Norden. Hier." },
			{ "Bring a sweater to Mount Kalaga National Park. I know. In Leonida! That's why you've got to go. Here, see?", "Nimm einen Pullover mit in den Mount Kalaga Nationalpark. Ja, in Leonida! Genau darum musst du hin. Hier." },
			{ "They let you camp in Mount Kalaga National Park, and it isn't even a trick. It's this big green bit. I'll outline it.", "Im Mount Kalaga Nationalpark darfst du campen, ganz ohne Haken. Das große Grüne hier. Ich fahr's dir nach." },
			{ "Go to Mount Kalaga National Park on a weekday. Then it's just you and the deer, and the deer don't litter. There. Marked.", "Fahr unter der Woche in den Mount Kalaga Nationalpark. Dann bist du mit den Rehen allein. So. Eingezeichnet." },
		},
		["4"] = { -- Switchback Point
			{ "Switchback Point. A few cabins on a slope, and a lookout tower. Climb it before breakfast. I'll note it down for you.", "Switchback Point. Ein paar Hütten am Hang und ein Aussichtsturm. Geh vorm Frühstück rauf. Ich schreib's dir auf." },
			{ "The road up to Switchback Point will test your brakes and your marriage. Worth both. This squiggle here, that's it.", "Die Straße zum Switchback Point prüft Bremsen und Ehen. Lohnt sich trotzdem. Der Kringel hier, das ist es." },
			{ "There's a tower above Switchback Point where you can see weather that hasn't happened yet. I'm putting it on your map.", "Über dem Switchback Point steht ein Turm, da siehst du das Wetter von morgen. Ich trag ihn dir ein." },
			{ "At Switchback Point, turn everything off for a minute and just listen up the hill. Here, I'll mark it with a little tower.", "Mach am Switchback Point mal alles aus und lausch den Hang hoch. Hier, ich mal dir einen kleinen Turm hin." },
			{ "You can sleep at Switchback Point, right under the lookout, and no ranger minds. Pass me the pen.", "Am Switchback Point kannst du direkt unterm Ausguck schlafen, und kein Ranger sagt was. Gib mir mal den Stift." },
			{ "Take the curves to Switchback Point slowly. There's a view in every one of them. I'll trace the road for you.", "Nimm die Kurven zum Switchback Point langsam. In jeder steckt eine Aussicht. Ich zieh dir die Straße nach." },
		},
		["5"] = { -- Kalaga Cabins
			{ "Kalaga Cabins. Six of them, and every one's named after a tree. Pick your favorite tree. I'll show you where.", "Die Kalaga-Hütten. Sechs Stück, jede heißt wie ein Baum. Such dir deinen Lieblingsbaum aus. Ich zeig dir, wo." },
			{ "If you want to know what quiet sounds like with a roof on it, go to Kalaga Cabins. I'll set you a mark.", "Wenn du wissen willst, wie Stille mit Dach klingt, fahr zu den Kalaga-Hütten. Ich setz dir eine Markierung." },
			{ "Up at Kalaga Cabins, the fog comes to the door in the morning like it wants something. Look, it's right up here.", "Oben bei den Kalaga-Hütten steht morgens der Nebel vor der Tür, als wollte er was. Schau, ganz hier oben." },
			{ "You don't need a cabin at Kalaga Cabins. Just park next to one and feel smug. There you go, it's marked.", "Bei den Kalaga-Hütten brauchst du keine Hütte. Park daneben und freu dich. Bitte schön, ist markiert." },
			{ "Kalaga Cabins is what people mean when they say, let's get away. They just never look where it is. It's here.", "Die Kalaga-Hütten sind das, was alle meinen mit: Wir müssten mal raus. Nur schaut keiner nach, wo das ist. Hier." },
			{ "Ask at Kalaga Cabins which tree yours is named after, and then go find one. That's a whole afternoon. I'll write it here.", "Frag bei den Kalaga-Hütten, wie deine heißt, und dann such den Baum dazu. Das füllt den Nachmittag. Genau hier." },
		},
		["6"] = { -- Tallaloko Lakeside
			{ "Tallaloko Lakeside. It's a small resort, but the lake doesn't know that. I'll mark it, up here in the north.", "Tallaloko Lakeside. Eine kleine Ferienanlage, aber das weiß der See ja nicht. Ich markier's, oben im Norden." },
			{ "You can park right by the water at Tallaloko Lakeside, and nobody comes with a ticket. Let me find it. There.", "In Tallaloko Lakeside stehst du direkt am Wasser, und keiner kommt mit einem Strafzettel. Moment. Da." },
			{ "Tallaloko Lakeside, in the evening, when the day guests have gone. That's the one you want. I'll star it for you.", "Tallaloko Lakeside, abends, wenn die Tagesgäste weg sind. Da musst du hin. Kriegt von mir einen Stern." },
			{ "At Tallaloko Lakeside, the towels are thin, and the water's perfect. Bring your own towel. I've put a ring around it.", "In Tallaloko Lakeside sind die Handtücher dünn, aber das Wasser ist perfekt. Bring eins mit. Ist eingekringelt." },
			{ "Try Tallaloko Lakeside when it's hot down south. Ten degrees cooler, and the people are, too. Here's where you turn.", "Fahr nach Tallaloko Lakeside, wenn's im Süden heiß ist. Oben ist es kühler, die Leute auch. Hier biegst du ab." },
			{ "Everybody drives right past Tallaloko Lakeside, looking for the lake. It's on the lake. It's in the name. I'll mark it anyway.", "Alle fahren an Tallaloko Lakeside vorbei und suchen den See. Es liegt am See. Ich zeichne es dir trotzdem ein." },
		},
		["7"] = { -- The Captain's Cabins
			{ "The Captain's Cabins, on Key Lento. You fall asleep to the sound of other people's boats. I'll point it out.", "The Captain's Cabins, auf Key Lento. Da schläfst du ein, während anderer Leute Boote klappern. Ich zeig's dir." },
			{ "Nobody's ever met the captain at The Captain's Cabins. But the parking's good. Look down here, in the Keys.", "In The Captain's Cabins hat noch keiner den Kapitän gesehen. Parken kann man aber gut. Hier, in den Keys." },
			{ "Out at The Captain's Cabins, you can smell the salt before you see the water. Let me draw you the bridge, too.", "Bei The Captain's Cabins riechst du das Salz, bevor du Wasser siehst. Ich mal dir auch die Brücke hin." },
			{ "You want the Keys without the hotel prices? The Captain's Cabins. Give me that, I'll do it properly.", "Die Keys ohne Hotelpreise? The Captain's Cabins. Gib mal her, ich zeichne das ordentlich ein." },
			{ "The Captain's Cabins. Shoes off at the car, and you won't need them again till you leave. I've marked it with an anchor.", "The Captain's Cabins. Schuhe aus, und bis zur Heimfahrt brauchst du sie nicht mehr. Ich mal dir einen Anker." },
			{ "There's a kind of slow you only get at The Captain's Cabins. Two days, and you'll forget your own phone number. Right there.", "So langsam wie in The Captain's Cabins ist es nirgends. Nach zwei Tagen vergisst du deine Nummer. Genau da." },
		},
		["8"] = { -- Richard Barebone State Park
			{ "Richard Barebone State Park. All the way east. So big, you can get lost and still be allowed to camp. I'll shade it.", "Richard Barebone State Park, ganz im Osten. Riesig. Da darfst du dich verlaufen und campen. Ich schraffier's." },
			{ "Nobody knows who he was, but Richard Barebone State Park is lovely. Far east side. See my thumb?", "Keiner weiß, wer das war, aber der Richard Barebone State Park ist herrlich. Im Osten. Siehst du meinen Daumen?" },
			{ "Go east until you think it's too far. Then a bit more. Richard Barebone State Park. I'll make a note on the edge.", "Nach Osten, bis es zu weit ist. Dann noch ein Stück. Richard Barebone State Park. Ich schreib's an den Rand." },
			{ "You can walk all day in Richard Barebone State Park, and nobody talks to you but you. I'll put it on there.", "Im Richard Barebone State Park läufst du den ganzen Tag, und nur du redest mit dir. Ich trag's dir ein." },
			{ "They let you pitch a camp in Richard Barebone State Park. No fine, no fuss. It's almost suspicious. Here it is.", "Im Richard Barebone State Park darfst du campen. Keine Strafe, kein Theater. Fast schon verdächtig. Hier ist er." },
			{ "Richard Barebone State Park is where the state keeps its spare trees. Take a day for it. I'll mark the middle.", "Im Richard Barebone State Park lagert Leonida seine Ersatzbäume. Nimm dir einen Tag. Ich markier dir die Mitte." },
		},
		["9"] = { -- Lake Leonida
			{ "Lake Leonida. You can't see the other side, and some folks say you shouldn't try. Bring a rod. I'll mark the shore.", "Lake Leonida. Das andere Ufer siehst du nicht. Vielleicht besser so. Nimm eine Angel mit. Ich markier's dir." },
			{ "You have to spend one night at Lake Leonida. It's so big, it's got its own weather. Can't miss it. This blue thing.", "Eine Nacht am Lake Leonida muss sein. So groß, der hat sein eigenes Wetter. Nicht zu verfehlen. Das Blaue da." },
			{ "There are photos of a monster in Lake Leonida. Mostly logs. Go and take your own. I'll put an X where to stand.", "Vom Lake Leonida gibt's Fotos mit Ungeheuer. Meistens Baumstämme. Mach dein eigenes. Beim X musst du stehen." },
			{ "Half the state is named after Lake Leonida, or the other way round. Either way, sleep there once. I'll circle a good bit.", "Der halbe Staat heißt nach dem Lake Leonida, oder umgekehrt. Schlaf mal da. Ich kringel dir was Schönes ein." },
			{ "At Lake Leonida, park uphill. The gators think the beach is theirs, and they've got a point. There, I've marked it.", "Park am Lake Leonida weiter oben. Die Alligatoren halten das Ufer für ihres. Stimmt ja auch. So, ist markiert." },
			{ "Watch the sun go into Lake Leonida. I swear you wait for the hiss. Hold on, I'll show you on the map.", "Schau zu, wie die Sonne im Lake Leonida versinkt. Man wartet richtig auf das Zischen. Moment, ich zeig's dir." },
		},
		["10"] = { -- Lake Tallaloko
			{ "Lake Tallaloko, up north. Cold, clear, and full of fish that have never been lied to. I'll give it a mark.", "Lake Tallaloko, oben im Norden. Kalt, klar und voller Fische, die noch keiner angelogen hat. Kriegt ein Zeichen." },
			{ "Go to Lake Tallaloko for the fishing, stay because you've forgotten what day it is. Up here. I'll write it in.", "Zum Lake Tallaloko fährt man zum Angeln und bleibt, weil man den Wochentag vergisst. Ich schreib's rein." },
			{ "In the morning, Lake Tallaloko looks like somebody ironed it. Get there early. Where's your map? There.", "Morgens sieht der Lake Tallaloko aus wie gebügelt. Sei früh da. Wo ist deine Karte? Da." },
			{ "You can hear a fish jump right across Lake Tallaloko. That's how quiet it is. I'm drawing you a fish.", "Am Lake Tallaloko hörst du Fische springen, quer über den ganzen See. So still ist es. Ich mal dir einen hin." },
			{ "Everybody goes to the big lake. The clever ones go to Lake Tallaloko. Don't tell the others. It's this little one.", "Alle fahren an den großen See. Die Schlauen an den Lake Tallaloko. Nicht weitersagen. Der kleine hier." },
			{ "Take a warm blanket and a rod to Lake Tallaloko. You won't use the rod. I'll put it on your map anyway.", "Nimm eine warme Decke und eine Angel mit an den Lake Tallaloko. Die Angel brauchst du nicht. Ich trag's dir ein." },
		},
		["11"] = { -- Kalaga Reservoir
			{ "Kalaga Reservoir. The mountain sits there looking at itself in the water all day. You would, too. I'll mark it.", "Kalaga-Stausee. Der Berg guckt sich da den ganzen Tag im Wasser an. Würdest du auch. Ich markier ihn dir." },
			{ "They built a wall, and by accident, it got beautiful. Kalaga Reservoir. Right at the foot of the mountain, here.", "Die haben eine Mauer gebaut, und aus Versehen wurde es schön. Kalaga-Stausee. Direkt am Fuß vom Berg, hier." },
			{ "Kalaga Reservoir, when there's no wind. You won't know which way is up. Let me put a pin in it.", "Kalaga-Stausee bei Windstille. Du weißt nicht mehr, wo oben ist. Ich steck dir eine Nadel rein." },
			{ "Somebody's drinking water's never looked so good. Go and see Kalaga Reservoir. Here, I'll draw you a line to it.", "So schön war Trinkwasser noch nie. Schau dir den Kalaga-Stausee an. Hier, ich mach dir einen Strich dran." },
			{ "You can have Mount Kalaga twice at Kalaga Reservoir, once up and once down. I'll draw both. No, one. There.", "Am Kalaga-Stausee gibt's den Mount Kalaga doppelt, einmal rauf, einmal runter. Ich zeichne dir nur einen ein." },
			{ "If you need to think about something big, take it to Kalaga Reservoir. It's got room. I'll show you where to pull over.", "Wenn du über was Großes nachdenken musst: Kalaga-Stausee. Da ist Platz. Ich zeig dir, wo du anhalten kannst." },
		},
		["12"] = { -- Manifest Reservoir
			{ "Manifest Reservoir, out west. Nobody goes there, and nobody can tell you why. Perfect. I'll mark it for you.", "Manifest-Stausee, draußen im Westen. Da fährt keiner hin, und keiner weiß, warum. Perfekt. Ich markier ihn dir." },
			{ "There's a lonely one out west, Manifest Reservoir. It'd be glad of the company. I'll put a little heart there.", "Im Westen liegt ganz einsam der Manifest-Stausee. Der freut sich über Besuch. Ich mal dir ein Herzchen hin." },
			{ "If you stand at Manifest Reservoir long enough, you start talking to it. It's a very good listener. Way over here.", "Wer lange genug am Manifest-Stausee steht, fängt an, mit ihm zu reden. Er hört gut zu. Ganz hier drüben." },
			{ "Manifest Reservoir. It's a long drive, and then there's nothing, and it's the best nothing around. Got a pen?", "Manifest-Stausee. Lange Fahrt, und dann ist da nichts. Das schönste Nichts weit und breit. Hast du einen Stift?" },
			{ "Take the western road to Manifest Reservoir with a full tank. There's more sky than gas out there. I'll draw the turn.", "Fahr mit vollem Tank zum Manifest-Stausee. Da gibt's mehr Himmel als Benzin. Ich zeichne dir die Abzweigung ein." },
			{ "Stars over Manifest Reservoir. I counted, and I gave up, and I started again. This spot, on the left side of the map.", "Sterne überm Manifest-Stausee. Ich hab gezählt, aufgegeben und neu angefangen. Hier, ganz links auf der Karte." },
		},
		["13"] = { -- waterfall
			{ "There's a waterfall right below Switchback Point. You'll hear it before you find it. I'll mark it, but follow your ears.", "Unterm Switchback Point ist ein Wasserfall. Du hörst ihn, bevor du ihn siehst. Ich markier ihn, folg den Ohren." },
			{ "Do you know about the waterfall? Free shower, no coins, no line. The water's a bit rude, that's all. Here.", "Kennst du den Wasserfall? Dusche umsonst, ohne Münzen, ohne Schlange. Das Wasser ist nur etwas unhöflich. Hier." },
			{ "Stand by the waterfall and say whatever you like. Nobody'll hear it, not even you. This is it, here.", "Stell dich an den Wasserfall und sag, was du willst. Keiner hört es, nicht mal du. Ich trag ihn dir ein." },
			{ "The waterfall up in the hills. It's not the biggest. It doesn't know that. Go and clap. I'm marking it now.", "Der Wasserfall in den Bergen. Er ist nicht der größte. Er weiß es nur nicht. Geh klatschen. Ich trag ihn ein." },
			{ "You climb down from Switchback Point, and it's suddenly cool, and there's the waterfall. I'll draw you some drops.", "Du steigst vom Switchback Point runter, es wird kühl, und da ist der Wasserfall. Ich mal dir ein paar Tropfen." },
			{ "Camp near the waterfall once. You'll sleep like a stone, and you'll wake up needing to go. There, that's where it is.", "Campe mal am Wasserfall. Du schläfst wie ein Stein, und morgens musst du ganz dringend. Da ist er." },
		},
		["14"] = { -- Cottonmouth Lake
			{ "Cottonmouth Lake. It's named after a snake, and the snake earned it. Beautiful, though. Keep your shoes on. I'll mark it.", "Cottonmouth Lake. Heißt nach einer Schlange, und zu Recht. Trotzdem schön. Schuhe anlassen. Ich markier ihn." },
			{ "They called it Cottonmouth Lake so nobody would come. It worked. That's why you should. Give me your map.", "Sie haben ihn Cottonmouth Lake genannt, damit keiner kommt. Hat geklappt. Genau darum musst du hin. Karte her." },
			{ "At Cottonmouth Lake, look down first, then look up. In that order. It's worth it. I've drawn a snake there.", "Am Cottonmouth Lake erst nach unten schauen, dann nach oben. Genau so rum. Lohnt sich. Da, mit Schlange." },
			{ "You know what you never find at Cottonmouth Lake? A crowd. Watch your ankles and enjoy yourself. It's about here.", "Was findest du am Cottonmouth Lake nie? Gedränge. Pass auf die Knöchel auf und genieß es. Ungefähr hier." },
			{ "If somebody dares you to go barefoot at Cottonmouth Lake, that's not a friend. The rest's lovely. I'll circle it.", "Wer dich barfuß an den Cottonmouth Lake schickt, mag dich nicht. Sonst ist es traumhaft. Ich kringel ihn ein." },
			{ "Cottonmouth Lake at dusk. Everything rustles, and most of it's harmless. Most of it. I'll put a dot. Two dots. Like a bite.", "Cottonmouth Lake in der Dämmerung. Alles raschelt, meistens harmlos. Ich mach zwei Punkte hin. Wie ein Biss." },
		},
		["15"] = { -- Lake Bonner
			{ "Lake Bonner, over by Waning Sands. The east gets the sun first, and that lake gets it before anybody. I'll write it down.", "Lake Bonner, bei Waning Sands. Im Osten kommt die Sonne zuerst, und am See als Allererstes. Ich notier's dir." },
			{ "Nobody ever says, let's go to Lake Bonner. And then you're there, and you wonder why. Look, east side.", "Keiner sagt je: Los, wir fahren an den Lake Bonner. Und dann bist du da und fragst dich, warum. Schau, im Osten." },
			{ "Get up in the dark and drive to Lake Bonner. Coffee on the hood, sun on the water. I'll mark the way.", "Steh im Dunkeln auf und fahr zum Lake Bonner. Kaffee auf der Haube, Sonne überm Wasser. Ich zeichne ihn dir ein." },
			{ "Lake Bonner's one of those places that doesn't do anything. It just is. Out by Waning Sands. Here, I'll put a cross.", "Der Lake Bonner tut nichts. Der ist einfach nur da. Und das reicht. Bei Waning Sands. Hier, ich mach ein Kreuz." },
			{ "When you've had enough of the coast, there's Lake Bonner. No surfers, no speakers. Lend me the map a moment.", "Wenn du genug von der Küste hast, gibt's den Lake Bonner. Keine Surfer, keine Boxen. Leih mir kurz die Karte." },
			{ "Ask for Lake Bonner in Waning Sands, and they'll say, why? That's how you know it's good. Right there, see it?", "Frag in Waning Sands nach dem Lake Bonner, und die sagen: Wieso? Daran erkennst du, dass er gut ist. Genau da." },
		},
		["16"] = { -- Mount Kalaga Summit
			{ "Mount Kalaga Summit. It's the highest thing for miles, and it's in Leonida, so be nice about it. I'll mark the top.", "Der Gipfel des Mount Kalaga. Der höchste weit und breit. Für Leonida ist das viel. Ich markier dir die Spitze." },
			{ "You've got to stand on Mount Kalaga Summit once and see how small your problems park. I'll draw you a triangle.", "Einmal musst du auf dem Gipfel des Mount Kalaga stehen. Da werden die Sorgen klein. Ich mal dir ein Dreieck hin." },
			{ "Mount Kalaga Summit. Check your handbrake, and then check the view. In that order. There's your cross.", "Gipfel des Mount Kalaga. Erst die Handbremse prüfen, dann die Aussicht. In der Reihenfolge. Da ist dein Kreuz." },
			{ "Sunset on Mount Kalaga Summit. The whole state goes orange, even the ugly parts. I'm putting it on your map.", "Sonnenuntergang auf dem Gipfel des Mount Kalaga. Alles wird orange, auch die hässlichen Ecken. Ich trag's ein." },
			{ "It's cold on Mount Kalaga Summit, and it's windy, and you'll be so happy you went. Take a hat. It's here.", "Auf dem Gipfel des Mount Kalaga ist es kalt und windig, und du wirst froh sein. Mütze mitnehmen. Hier ist er." },
			{ "You've been down here at sea level too long. Go up Mount Kalaga Summit and breathe something thin. I'll show you.", "Du bist zu lange auf Meereshöhe. Fahr auf den Gipfel des Mount Kalaga und hol mal dünne Luft. Ich zeig's dir." },
		},
		["17"] = { -- Stone Hills Tower
			{ "Stone Hills Tower. An old watchtower over the woods. You climb up tired and come down quiet. I'll mark it.", "Stone Hills Turm. Ein alter Wachturm über den Wäldern. Müde rauf, still wieder runter. Ich markier ihn dir." },
			{ "Somebody used to sit in Stone Hills Tower and look for smoke all day. Now you can go and look for nothing. Here.", "Im Stone Hills Turm hielt früher einer nach Rauch Ausschau. Jetzt kannst du nach gar nichts schauen. Hier." },
			{ "From Stone Hills Tower, the forest looks like the ocean with the sound off. I'll put a little ladder on the map.", "Vom Stone Hills Turm aus sieht der Wald aus wie das Meer ohne Ton. Ich mal dir eine kleine Leiter auf die Karte." },
			{ "If heights bother you, go to Stone Hills Tower and stay at the bottom. That's nice, too. Let me mark it.", "Höhe ist nichts für dich? Dann bleib beim Stone Hills Turm einfach unten. Auch schön. Ich zeichne ihn dir ein." },
			{ "You can park your camper under Stone Hills Tower and have the biggest upstairs in Leonida. See that spot?", "Park unterm Stone Hills Turm, dann hast du das höchste Obergeschoss in Leonida. Siehst du die Stelle?" },
			{ "Count the steps up Stone Hills Tower and tell me what you got. Nobody ever gets the same number. I'll put it there.", "Zähl die Stufen am Stone Hills Turm. Jeder kommt auf eine andere Zahl. Ich mach dir ein Zeichen hin." },
		},
		["18"] = { -- Moreau Tower
			{ "Moreau Tower, way up north. On a clear day, you can see places you owe money. I'll put a mark on it.", "Moreau Turm, ganz im Norden. Bei klarer Sicht siehst du Orte, wo du Schulden hast. Ich mach ein Zeichen." },
			{ "There are two towers people talk about. Moreau Tower's the one they whisper about. It's nothing bad. It's just that nice.", "Es gibt zwei Türme. Über den Moreau Turm wird geflüstert. Nichts Schlimmes. Er ist nur so schön. Hier steht er." },
			{ "Go to Moreau Tower on a foggy morning. You'll be standing on a cloud with a handrail. I'll draw it for you.", "Fahr bei Nebel zum Moreau Turm. Da stehst du auf einer Wolke mit Geländer. Ich zeichne ihn dir ein." },
			{ "Past Moreau, there's a watchtower. Moreau Tower. They weren't very creative, but they built it solid. Up here.", "Bei Moreau steht ein Wachturm. Der Moreau Turm. Beim Namen waren sie faul, beim Bauen nicht. Hier oben." },
			{ "You want to feel like the last person on earth, but in a good way? Moreau Tower. Let me find it. There.", "Willst du dich fühlen wie der letzte Mensch auf Erden, aber im Guten? Moreau Turm. Moment, ich such ihn. Da." },
			{ "The wind plays Moreau Tower like a flute. A bad flute. Take a blanket and stay for the whole concert. Marked.", "Der Wind spielt auf dem Moreau Turm Flöte. Schlecht. Decke mitnehmen und das ganze Konzert hören. Markiert." },
		},
		["19"] = { -- Buckskin Swamp
			{ "Buckskin Swamp. Don't sleep by the bank, don't trust the logs, and don't miss it. I'll mark the dry part.", "Buckskin Swamp. Nicht am Ufer schlafen, keinem Baumstamm trauen, nicht verpassen. Ich markier die trockene Ecke." },
			{ "Everything in Buckskin Swamp is looking at you, and all of it's got manners. Go once. I'll write swamp on it.", "Im Buckskin Swamp schaut dich alles an, aber mit Manieren. Einmal musst du hin. Ich schreib Sumpf dazu." },
			{ "The frogs in Buckskin Swamp are so loud that you can't hear yourself worry. Best thing for you. Here.", "Im Buckskin Swamp sind die Frösche so laut, dass du deine Sorgen nicht hörst. Das tut dir gut. Hier." },
			{ "If a log in Buckskin Swamp blinks, it's time to have dinner somewhere else. Lovely light, though. I'll draw teeth on it.", "Wenn im Buckskin Swamp ein Baumstamm blinzelt, iss woanders. Aber das Licht! Ich mal ein paar Zähne dran." },
			{ "Buckskin Swamp smells like the beginning of the world. Give it ten minutes. Then you'll like it. Pass me the map.", "Der Buckskin Swamp riecht wie der Anfang der Welt. Gib ihm zehn Minuten, dann magst du's. Gib mal die Karte." },
			{ "You'll never have a neighbor problem at Buckskin Swamp. Park high, keep the door shut, and look up. That's the place.", "Ärger mit Nachbarn hast du im Buckskin Swamp nie. Park erhöht, Tür zu, Blick nach oben. Das ist die Stelle." },
		},
		["20"] = { -- Big Pine Creek
			{ "Big Pine Creek. There's a creek, there are big pines, and there's nobody trying to sell you anything. I'll mark it.", "Big Pine Creek. Ein Bach, große Kiefern, und keiner will dir was verkaufen. Ich markier ihn dir." },
			{ "Put your feet in Big Pine Creek, and don't say anything for an hour. It fixes more than you'd think. Look, here.", "Halt die Füße in den Big Pine Creek und sag eine Stunde nichts. Das repariert mehr, als du denkst. Schau, hier." },
			{ "The road to Big Pine Creek's awful. That's what keeps it so nice. I'll show you where to leave the asphalt.", "Der Weg zum Big Pine Creek ist furchtbar. Darum ist es da so schön. Ich zeig dir, wo du vom Asphalt runtermusst." },
			{ "Big Pine Creek talks all night. It isn't saying anything, but you end up listening. I'll put it on there for you.", "Der Big Pine Creek redet die ganze Nacht. Er sagt nichts, aber man hört doch zu. Ich trag ihn dir ein." },
			{ "Chill a bottle in Big Pine Creek, and tie it to something. Trust me on the second part. There. I've drawn it in.", "Kühl eine Flasche im Big Pine Creek und bind sie fest. Glaub mir das mit dem Festbinden. So. Ist drin." },
			{ "You'd walk right past Big Pine Creek if you didn't know. Now you know. It's this thin blue line, with the cross.", "Am Big Pine Creek läuft man glatt vorbei, wenn man's nicht weiß. Jetzt weißt du's. Die dünne blaue Linie da." },
		},
		["21"] = { -- Turkey Creek
			{ "Turkey Creek. No promises about the turkeys, but the creek's there every time. I'll mark it on your map.", "Turkey Creek. Truthähne kann ich nicht versprechen, aber der Bach ist immer da. Ich markier ihn auf der Karte." },
			{ "If you want to hear water and nothing else, that's Turkey Creek. It's down in Mariana County. I'll put a drop on it.", "Nur Wasser hören und sonst nichts: Turkey Creek, unten in Mariana County. Ich mal dir einen Tropfen hin." },
			{ "I'd have breakfast at Turkey Creek every day if I could. Pan, eggs, cold feet. I'll write you the way.", "Am Turkey Creek würd ich jeden Tag frühstücken. Pfanne, Eier, kalte Füße. Ich schreib dir den Weg auf." },
			{ "Turkey Creek's shallow, slow, and in no hurry to impress you. You'd get along. Let me put an X.", "Der Turkey Creek ist flach, langsam und will keinen beeindrucken. Ihr würdet euch verstehen. Ich mach ein X." },
			{ "It's wild and it's quiet at Turkey Creek. Do you know what quiet's worth in this state? I'm marking it in ink.", "Am Turkey Creek ist es wild und still. Weißt du, was das hier wert ist? Ich markier's mit Kugelschreiber." },
			{ "Go to Turkey Creek with somebody you've run out of things to say to. The creek'll do it for you both. It's here.", "Fahr mit jemandem zum Turkey Creek, mit dem du nichts mehr zu reden hast. Der Bach übernimmt das. Hier ist er." },
		},
		["22"] = { -- Permit Keys Beach
			{ "Permit Keys Beach. You need no permit. I asked. The sand gets into everything, and you won't care. I'll mark it.", "Strand der Permit Keys. Genehmigung brauchst du keine. Danach ist überall Sand, und es ist egal. Ich markier's." },
			{ "At Permit Keys Beach, the water's so warm you can't tell where you stop. Go in the evening. This little one here.", "Am Strand der Permit Keys ist das Wasser so warm, man merkt nicht, wo man aufhört. Fahr abends hin. Genau hier." },
			{ "Permit Keys Beach at low tide. It's like somebody pulled the blanket off the sea. I'll draw a shell on it.", "Strand der Permit Keys bei Ebbe. Als hätte einer dem Meer die Decke weggezogen. Ich mal dir eine Muschel hin." },
			{ "Drive the bridges down to Permit Keys Beach with the windows open. That's half of it. Here's the other half.", "Fahr mit offenen Fenstern zum Strand der Permit Keys, über alle Brücken. Das ist die halbe Miete. Hier der Rest." },
			{ "Wake up at Permit Keys Beach once, and you'll never trust an alarm clock again. Let me have your map.", "Wach einmal am Strand der Permit Keys auf, und du willst nie wieder einen Wecker. Gib mir mal deine Karte." },
			{ "The gulls at Permit Keys Beach take your sandwich and look you in the eye. Bring two. I've put it down for you.", "Die Möwen am Strand der Permit Keys klauen dein Brot und schauen dich dabei an. Nimm zwei mit. Ist eingetragen." },
		},
		["23"] = { -- Abismo Key
			{ "Abismo Key. That's as far south as Leonida goes. After that, it's just water and bad decisions. I'll mark it.", "Abismo Key. Weiter südlich geht Leonida nicht. Danach kommen nur Wasser und Dummheiten. Ich markier's dir." },
			{ "There's a boat ramp on Abismo Key, and people sit there without a boat. You'll see why. Down at the bottom.", "Auf Abismo Key gibt's eine Bootsrampe. Da sitzen Leute ganz ohne Boot. Du wirst sehen, warum. Ganz unten." },
			{ "Everything loose rolls down to Abismo Key sooner or later. Hats, bottles, people. I'll put a cross at the end of the road.", "Was lose ist, rollt irgendwann nach Abismo Key. Hüte, Flaschen, Leute. Ans Straßenende mach ich ein Kreuz." },
			{ "Stand on Abismo Key and look south. That's all. That's the whole tip. See, it's the last dot on the map.", "Stell dich auf Abismo Key und schau nach Süden. Das ist der ganze Tipp. Siehst du, der letzte Punkt da unten." },
			{ "You run out of radio on the way to Abismo Key, and then you run out of excuses. I've marked it.", "Auf dem Weg nach Abismo Key ist erst das Radio weg und dann die Ausreden. Ich hab's dir markiert." },
			{ "On Abismo Key, you get the sunset and the storm warnings first. Take a chair and a full tank. Right there.", "Auf Abismo Key kommen Sonnenuntergang und Sturmwarnung zuerst an. Nimm einen Stuhl mit und tank voll. Genau da." },
		},
		["24"] = { -- North Lighthouse
			{ "The North Lighthouse. Drive up till your ears are cold, and there it is. I'll mark it, right at the top edge.", "Der Leuchtturm im Norden. Fahr, bis du kalte Ohren kriegst, dann bist du da. Ich markier ihn, ganz oben am Rand." },
			{ "You haven't seen Leonida until you've seen the North Lighthouse. It's the other end of everything. Hold this corner.", "Leonida kennst du erst, wenn du am Leuchtturm im Norden warst. Das andere Ende von allem. Halt mal die Ecke." },
			{ "Hold on to your hat at the North Lighthouse. Then let go of everything else. I'll draw you a little beam.", "Halt am Leuchtturm im Norden deinen Hut fest. Und alles andere lass los. Ich mal dir einen kleinen Lichtstrahl." },
			{ "There's nothing to do at the North Lighthouse except feel like you're in a painting. I'll put it on your map.", "Am Leuchtturm im Norden kann man nichts tun, außer sich zu fühlen wie auf einem Gemälde. Ich trag ihn dir ein." },
			{ "Park at the North Lighthouse, turn the engine off, and let the wind do the talking. Way up here, look.", "Park am Leuchtturm im Norden, Motor aus, und lass den Wind reden. Ganz hier oben, schau." },
			{ "It's a long way to the North Lighthouse. It's meant to be. Nobody builds those in the middle of town. Marked.", "Bis zum Leuchtturm im Norden ist es weit. Soll es auch. So was baut ja keiner in die Innenstadt. Ist markiert." },
		},
		["25"] = { -- Emerald Springs Cave
			{ "Emerald Springs Cave. Say hello when you go in. If something says hello back, come out. I'll mark it.", "Höhle bei Emerald Springs. Sag Hallo, wenn du reingehst. Sagt was Hallo zurück, geh wieder. Ich markier sie." },
			{ "It's cool in Emerald Springs Cave, even in August. You could charge money for that. They don't. I'll circle it.", "In der Höhle bei Emerald Springs ist es sogar im August kühl. Dafür könnte man Geld nehmen. Ich kringel sie ein." },
			{ "The water around Emerald Springs Cave's so clear, you'll think it's missing. Here, I'm putting it on your map.", "Das Wasser bei der Höhle von Emerald Springs ist so klar, du denkst, es fehlt. Hier, ich trag sie dir ein." },
			{ "Take a flashlight to Emerald Springs Cave. Take two. One for you, and one for the feeling behind you. There it is.", "Nimm eine Taschenlampe mit zur Höhle bei Emerald Springs. Oder zwei. Eine für das Gefühl hinter dir. Da ist sie." },
			{ "You know that silence when you put your head under water? Emerald Springs Cave. On dry land. Let me show you.", "Kennst du die Stille mit dem Kopf unter Wasser? Höhle bei Emerald Springs. Nur trocken. Ich zeig's dir." },
			{ "People come for the springs and walk right by the cave. Emerald Springs Cave. Don't be people. I'll write it in big.", "Alle wollen zu den Quellen und laufen an der Höhle bei Emerald Springs vorbei. Du nicht. Ich schreib's groß hin." },
		},
		["26"] = { -- Tortoise Lake
			{ "Tortoise Lake. Nobody's ever hurried there. It'd be rude. It's close to Capri. Here's Capri, and here's my dot.", "Tortoise Lake. Da hat es noch nie einer eilig gehabt. Wäre unhöflich. Hier ist Capri, und da mein Punkt." },
			{ "You need groceries and a sunset? Tortoise Lake. Town on one side, quiet on the other. Look, it's right here.", "Einkaufen und Sonnenuntergang? Tortoise Lake. Die Stadt gleich nebenan und trotzdem Wasser. Schau, genau hier." },
			{ "Tortoise Lake's the kind of place where you go for an hour and call in sick from. I'll put a cross on it.", "Zum Tortoise Lake fährst du für eine Stunde, und dann meldest du dich krank. Ich mach ein Kreuz hin." },
			{ "If you miss the city, but only a little, camp at Tortoise Lake. You'll hear it, and you needn't answer. There.", "Wenn dir die Stadt fehlt, aber nur ein bisschen: Tortoise Lake. Du hörst sie, musst aber nicht rangehen. Da." },
			{ "Down by Capri, there's Tortoise Lake. Let the turtles cross first. That's the only rule I know of. I'm drawing one.", "Bei Capri liegt der Tortoise Lake. Schildkröten haben Vorfahrt. Das ist die einzige Regel. Ich mal dir eine hin." },
			{ "The town lights lie down on Tortoise Lake at night, like they're tired, too. I'll draw the shore a bit thicker.", "Nachts legen sich die Lichter der Stadt auf den Tortoise Lake, als wären sie auch müde. Hier ist das Ufer." },
		},
		["27"] = { -- Manifest Creek
			{ "Manifest Creek, in Kelly County. Cold water, warm stones, no signs. I'll mark where the road gets close.", "Manifest Creek, in Kelly County. Kaltes Wasser, warme Steine, keine Schilder. Ich markier dir den Weg." },
			{ "At Manifest Creek, you can hear yourself change your mind. Take something you can't decide. Here, on the map.", "Am Manifest Creek hörst du dir beim Umdenken zu. Nimm was mit, das du nicht entscheiden kannst. Hier, siehst du?" },
			{ "Manifest Creek doesn't look like much from the road. Get out of the car. That's all it asks. I'll put a dot there.", "Von der Straße macht der Manifest Creek nicht viel her. Steig aus. Mehr will er nicht. Ich setz dir einen Punkt." },
			{ "Follow Manifest Creek for a bit, and you'll forget what you were mad about. It's this little line. I'll go over it.", "Lauf ein Stück am Manifest Creek entlang, und du vergisst deinen Ärger. Die kleine Linie. Ich zieh sie nach." },
			{ "They named it Manifest Creek, and then they forgot about it. Lucky for us. Give me your map, I'll put it back.", "Sie haben ihn Manifest Creek getauft und dann vergessen. Glück für uns. Karte her, ich trag ihn wieder ein." },
			{ "Sleep by Manifest Creek with the door open. It sounds like somebody turning pages. I'll show you where it is.", "Schlaf mit offener Tür am Manifest Creek. Das klingt, als blättert einer in einem Buch. Ich zeig dir, wo er ist." },
		},
	},
	place_any = { -- any place
		{ "Do you like a secret? I've got one. Where's your map? Don't look at my face, look at the pen.", "Magst du Geheimnisse? Ich hab eins. Wo ist deine Karte? Nicht mein Gesicht anschauen, den Stift." },
		{ "I don't tell everybody this. I've told about six people. All right, seven. I'll mark it for you.", "Das erzähl ich nicht jedem. Ungefähr sechs Leuten. Na gut, sieben. Ich zeichne es dir ein." },
		{ "There's a spot I keep thinking about when I can't sleep. You should have it, too. There.", "An einen Ort denk ich immer, wenn ich nicht schlafen kann. Den sollst du auch haben. So, da." },
		{ "Your map's got a lot of white on it. Let's do something about that.", "Auf deiner Karte ist noch viel Weiß. Da machen wir jetzt was dran." },
		{ "I'm not going to describe it, because I'd do it badly. Just go. I've put a cross on it.", "Ich beschreib's dir nicht, das kann ich nicht gut. Fahr einfach hin. Da ist ein Kreuz." },
		{ "You've been good to me tonight, so here's something back. Follow this mark, and take your time.", "Du warst nett zu mir, also kriegst du was zurück. Fahr zu dem Zeichen da, und lass dir Zeit." },
		{ "See this bend in the road? Everybody drives past it. Don't. I've drawn an arrow.", "Siehst du die Biegung hier? Da fahren alle dran vorbei. Du nicht. Ich hab dir einen Pfeil gemalt." },
		{ "I left something of mine there once. Not a thing. A mood. It might still be there. I'll mark it.", "Da hab ich mal was von mir gelassen. Keine Sache. Eine Laune. Vielleicht ist sie noch da. Ich markier's dir." },
		{ "If it rains, it's better. If it doesn't rain, it's better in a different way. Here, on your map.", "Bei Regen ist es schöner. Und ohne Regen ist es anders schöner. Hier, auf deiner Karte." },
		{ "Bring somebody, or don't. It works both ways. I'll put a circle round it.", "Nimm wen mit oder auch nicht. Geht beides. Ich mach dir einen Kreis drum." },
		{ "Somebody drew it on a map for me once. So now I'm drawing it on yours. That's how it works.", "Mir hat's auch mal wer eingezeichnet. Jetzt zeichne ich es dir ein. So läuft das." },
		{ "It hasn't got a gift shop. That's how you know it's worth it. I'll put it there for you.", "Da gibt's keinen Andenkenladen. Daran erkennst du, dass es sich lohnt. Ich trag's dir ein." },
	},
	place_none = { -- you know them all
		{ "I was going to mark something for you, but there's no room left on this map. You've been everywhere!", "Ich wollte dir was einzeichnen, aber da ist ja kein Platz mehr. Du warst schon überall!" },
		{ "Been there. Been there. You've been there, too? Then I've got nothing. You tell me one.", "Warst du. Warst du. Da auch? Dann hab ich nichts mehr. Dann erzähl du mir mal was." },
		{ "Every place I know has already got your cross on it. I feel like a beginner.", "An jedem Ort, den ich kenne, ist schon dein Kreuz. Ich komm mir vor, als hätte ich gerade erst angefangen." },
		{ "Show me that map. Well, I'll be. You don't need tips, you need a hobby.", "Zeig mal die Karte. Na so was. Du brauchst keine Tipps, du brauchst ein Hobby." },
		{ "You've got them all. So now you do what I do. You go back to the good ones.", "Du hast sie alle. Dann machst du's jetzt wie ich. Du fährst zu den guten noch mal hin." },
		{ "Not one I could give you. That's a beautiful thing, a full map. Keep it somewhere dry.", "Keinen einzigen kann ich dir noch geben. Was Schönes, so eine volle Karte. Bewahr sie trocken auf." },
		{ "I'd love to know which one was your favorite. No, don't say. I'd only go there and ruin it.", "Welcher war der schönste? Nein, sag's nicht. Ich fahr sonst nur hin und mach ihn kaputt." },
		{ "You should be drawing on my map. Go on. Here's the pen.", "Eigentlich müsstest du auf meiner Karte rummalen. Na los. Hier ist der Stift." },
	},
}
