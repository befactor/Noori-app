/* Rabee in English: the twenty stories, the stories of the Companions, and the forty hadiths of an-Nawawi with their meaning.
   Our own simple wording for children. The meanings of the hadiths follow the published translation by Ezzeddin Ibrahim and
   Denys Johnson-Davies and the one on sunnah.com; see docs/sources.md. [boy|girl], {N} the hero, {he} {his} {him}. */
(function(){
'use strict';
const ST=[
['The broken cup','Honesty',`{N} was playing with a ball in the house. The ball hit a cup on the table, and the cup fell and broke. {N} was scared and stood looking at the glass. Nobody was in the room. {He} could have said that the cat did it.
But {N} remembered that Allah sees everything, and that a Muslim does not lie. {He} went to {his} mother and said: "I broke the cup, Mama, and I am sorry."
Mama smiled and said: "We can buy another cup, but honesty is worth more than anything. Well done for telling the truth."
Then they picked up the glass together, carefully, and {N} felt calm and happy inside.`,'Honesty keeps us safe, and Allah loves people who tell the truth.'],
['A morning surprise','Kindness to parents',`{N} woke up early on Friday and saw that {his} mother was tired from working in the house. {N} thought: how can I make Mama happy today?
{He} made {his} bed without being asked. Then {he} picked up {his} toys from the floor and helped {his} father make breakfast.
When Mama saw the tidy room and the table all ready, she said happily: "Who did all this?" {N} said: "I did, Mama, because I love you."
Mama hugged {him} and made dua: "May Allah be pleased with you, my dear."
And {N} learned that helping your parents is one of the deeds Allah loves most.`,'We are good to our parents with kind words and with help.'],
['The lost purse','Trustworthiness',`On the way home from school, {N} found a small purse on the ground with money in it. {He} looked around and saw nobody.
{He} said to {himself}: "This money is not mine. Someone must be looking for it right now."
{N} took the purse to the teacher at school. Soon a little boy came in crying, because he had lost his pocket money. The teacher gave him the purse and said: "{N} found it and brought it back."
The boy was so happy, and he thanked {N}. The teacher said in front of everyone: "This is the honesty that the Messenger of Allah, peace be upon him, taught us."`,'A Muslim can be trusted and gives things back to their owners.'],
['The call to prayer','Prayer',`{N} was playing a favourite game and was just about to win. Suddenly {he} heard the adhan: Allahu akbar, Allahu akbar.
{N} stopped for a moment. The game was fun, but prayer is a meeting with Allah.
{He} put the game down and said: "I will come back to you after I pray." Then {he} made wudu carefully and stood to pray beside {his} [father|mother].
After the prayer {N} felt happy and calm. And when {he} went back to the game, {he} won easily!
{He} laughed and said: "When you start with prayer, Allah blesses your time."`,'Prayer first, then play.'],
['The thirsty cat','Kindness to animals',`On a hot day, {N} saw a small cat sitting in the shade of a tree, meowing in a weak voice. {He} came closer, quietly, and saw that the cat was thirsty.
{N} ran home, filled a small bowl with water and put it down in front of the cat. The cat drank until it was full. Then it looked at {N} as if to say thank you.
{N} told {his} father what had happened. He said: "Well done! The Prophet, peace be upon him, told us about a man who gave water to a thirsty dog, and Allah forgave him."
From that day on, {N} put out water for the cats and the birds every morning.`,'Allah loves it when we are kind to animals.'],
['The tower that fell','Do not get angry',`{N} worked hard and built a tall tower of blocks. Suddenly {his} little brother ran past and bumped into it, and the whole tower fell down!
{N} felt angry and wanted to shout. But {he} remembered the advice of the Prophet, peace be upon him: "Do not get angry."
{He} took a deep breath and said: "I seek refuge with Allah from Satan." Then {he} sat down until {he} was calm.
{He} looked at {his} little brother and saw that he was scared. So {N} smiled and said: "Never mind. Come, let's build a bigger one together."
And they built a tower even better than the first, and laughed and laughed.`,'A strong person stays calm when angry.'],
['The piece of candy','Sharing',`At school {N} opened {his} bag and found two pieces of candy, the kind {he} loved most.
{N} saw a classmate sitting alone with nothing to eat. {He} thought: should I eat both pieces, or give one away?
{N} remembered that a Muslim loves for others what {he} loves for {himself}. So {he} went over and said: "Here you are, this one is for you."
The classmate smiled and said: "Thank you! Would you like to play with me?"
From that day on they were friends. And {N} learned that candy tastes better with a friend.`,'Sharing brings people together.'],
['The box of blessings','Thankfulness',`{N} said: "I want a new toy. I don't have anything nice!"
[Grandpa|Grandma] smiled and said: "Come, let's play a game. For every blessing you have, put one bean in this box."
{N} began to count: two eyes to see with, one bean. A warm home, one bean. A mum and dad who love me, one bean. Tasty food, one bean. Friends, one bean.
After a few minutes the whole box was full!
{N} was amazed: "I have so many blessings that I never noticed!"
[Grandpa|Grandma] said: "And when we thank Allah, He gives us more."
So {N} raised {his} hands and said: "Alhamdulillah."`,'We thank Allah for His blessings every day.'],
['The clean park','Cleanliness',`{N} went to the park with the family. After playing, they ate a lovely lunch. When it was time to go home, {N} saw papers and empty boxes on the grass.
{He} said: "If everyone left their rubbish here, the park would not be beautiful any more."
{He} took a bag and started to pick up the rubbish, and {his} brothers and sisters helped. They even picked up what other people had left.
An old man walked by and said: "May Allah bless you. Clearing harm from the path is charity."
{N} was so happy to earn the reward of charity without spending any money.`,'Cleanliness is part of faith, and we leave a place nicer than we found it.'],
['The neighbour and her bags','Being good to neighbours',`{N} saw their old neighbour carrying heavy bags and walking slowly. {N} was in a hurry to go and play with friends.
But {he} said to {himself}: "Playing can wait. Our neighbour needs help."
{He} ran to her and said: "Assalamu alaikum, Auntie, let me carry these for you."
{He} carried the bags all the way to her door. She was so happy, and she made dua: "May Allah reward you with good."
When {N} reached {his} friends, {his} heart was full of joy.
In the evening, Dad said: "The Prophet, peace be upon him, told us to be good to our neighbours."`,'Whoever believes in Allah is good to the neighbours.'],
['Bismillah','Table manners',`{N} sat down at the table feeling very hungry, after playing in the garden. {He} saw rice, chicken and salad, and quickly reached for the dish with {his} left hand.
Dad smiled and said gently: "Wait a moment, my dear. The Messenger of Allah, peace be upon him, taught children: say the name of Allah, eat with your right hand, and eat from what is near you."
{N} said: "Bismillah." Then {he} ate with {his} right hand from the side near {him}, and did not reach into the middle of the dish.
At the end of the meal {N} said: "Praise be to Allah who gave us food and drink." And somehow the food had tasted even better.`,'We start with Bismillah, eat with the right hand, and thank Allah at the end.'],
['Before I sleep','Bedtime adhkar',`At night {N} yawned and said: "I want to sleep now." But Mama said: "Did you forget something before bed?"
{N} thought a little, and then remembered. {He} went and made wudu, brushed {his} teeth and put {his} toys back in their place.
{N} lay down on {his} right side and recited Ayat al-Kursi and the last three surahs. Then {he} said: "In Your name, O Allah, I die and I live."
Mama turned off the light and said: "Good night." And {N} fell asleep feeling safe, because Allah looks after those who remember Him.`,'We remember Allah before we sleep, and He looks after us.'],
['The beautiful smile','Smiling',`In the morning {N} went to the shop with {his} [father|mother]. The shopkeeper looked tired and sad, and he was not talking to anyone.
{N} remembered what {his} teacher had said. The Messenger of Allah, peace be upon him, said: "When you smile at your brother, it is charity."
{N} gave the shopkeeper a big smile and said: "Assalamu alaikum, good morning!" The shopkeeper smiled too and said: "Good morning! You have made my day beautiful."
On the way home {N} said: "A smile costs nothing, but it makes hearts happy."`,'A smile is charity that makes people happy.'],
['Drops of water','Not wasting',`{N} was washing {his} hands, and let the water run and run while {he} played with the soap and the bubbles.
[Dad|Mama] came and turned off the tap and said: "Water is a blessing from Allah, and there are many children who cannot find clean water."
{N} and [Dad|Mama] read together the words of Allah: "Eat and drink, but do not waste. He does not love those who waste."
From that day on, {N} opened the tap just a little, and closed it while rubbing {his} hands. And {he} reminded {his} brothers and sisters too.`,'We take care of water and do not waste it.'],
['In the new class','A kind word',`On the first day of the week, a new [boy called Samer|girl called Sarah] came to the class. [He|She] sat alone at the back, and did not know anyone.
{N} noticed, went over and said: "Assalamu alaikum, I am {N}. Would you like to sit next to me?"
At break time {N} shared {his} food with [Samer|Sarah] and introduced [him|her] to {his} friends, and they all played a lovely game together.
At the end of the day [Samer|Sarah] said: "I was scared, but your kind words made me happy." And {N} remembered that a kind word is charity.`,'A kind word is charity, and we welcome guests and new classmates.'],
['Visiting Grandma','Visiting the sick',`{N} heard that Grandma was ill, and felt very sad. {He} asked {his} mother: "Can we visit her today?"
{N} drew a card for Grandma with flowers and a sun, and took some oranges from home.
At Grandma's house, {N} kissed her head and said: "No harm, it will wash away sins, if Allah wills." This is what the Messenger of Allah, peace be upon him, used to say to someone who was ill.
Grandma smiled, made dua for {N} and said: "Your visit is the best medicine." And {N} was happy, because Allah loves it when we visit the sick.`,'Allah loves it when we visit the sick and pray for them.'],
['The cake in the oven','Patience',`{N} helped Mama make a big cake, and then Mama put it in the oven. It smelled so good.
{N} said: "Can we eat it now?" Mama said: "If we open the oven now, the cake will not bake. We need to wait a little."
{N} sat down to wait. Instead of getting bored, {he} set the plates on the table and read a short story.
Soon the cake came out, golden and delicious. {N} ate and said: "Patience is as sweet as this cake!" And {he} remembered that Allah is with those who are patient.`,'Patience is beautiful, and Allah is with those who are patient.'],
['The little tree','Planting good',`One sunny day Dad brought home a small tree in a pot and said: "{N}, come, let's plant it in the garden."
{N} dug a small hole, put the tree in it and gave it water. Dad said: "The Messenger of Allah, peace be upon him, told us that when a Muslim plants something, and a bird, a person or an animal eats from it, it counts as charity."
Every day {N} watered the tree and watched it grow, little by little.
After some months there was red fruit on it, and the birds came to eat and sing. {N} laughed and said: "My tree gives something good to everyone!"`,'We plant something good, people and birds enjoy it, and we earn the reward.'],
['The money box','Charity',`{N} was saving coins in a little money box to buy a new toy, and counted them happily every week.
One day {he} heard about a poor family in the neighbourhood whose children had no warm clothes for the winter.
{N} thought for a long time. Then {he} took half of the money, gave it to [Dad|Mama] and said: "This is charity for them." [Dad|Mama] said: "The Messenger of Allah, peace be upon him, said that charity does not make wealth any less."
A few days later {N} won a Quran competition, and the prize was more than {he} had given! {He} said: "Charity does not take our money away. Allah puts blessing in it."`,'Charity does not make our money less, and Allah blesses those who give.'],
['The broken toy','Forgiving',`{N}'s cousin came to play at the house. {N}'s favourite toy fell from [his|her] hand and broke.
At first {N} was angry and almost shouted. But the cousin said sadly: "I am sorry, I did not mean to."
{N} remembered the words of Allah that tell us to pardon and forgive: "Would you not love Allah to forgive you?" So {he} took a deep breath and said: "It's all right, I forgive you."
Then they fixed the toy together with glue, and laughed a lot. And {N} felt that forgiving is much nicer than being angry.`,'We forgive those who say sorry, and Allah loves those who forgive.']];
const NMS={'أيمن':'Ayman','عمرو':'Amr','زكريا':'Zakaria','هاشم':'Hashem','أمل':'Amal','هالة':'Hala','هيا':'Haya','آلاء':'Alaa'};
/* the Companions: value, pages, lesson, source */
const CE=[
['Friendship and trust in Allah',['When Allah allowed His Prophet, peace be upon him, to move from Makkah to Madinah, he chose his friend Abu Bakr, may Allah be pleased with him, to go with him. Abu Bakr was very happy.','They hid in a cave on Mount Thawr, while the people who wanted to harm them searched everywhere. Footsteps came close to the cave, and Abu Bakr was afraid for the Prophet, peace be upon him.','Abu Bakr said: "If one of them looked down at his feet, he would see us." The Prophet, peace be upon him, said: "Abu Bakr, what do you think of two people when Allah is the third with them?"','Abu Bakr\'s heart became calm. The searchers went away and saw nothing, and the two friends went on to Madinah, with Allah looking after them.'],'A true friend stays with you in hard times, and Allah is with those who trust Him.','al-Bukhari 3653, Muslim 2381'],
['Courage',['On the day of Khaybar the Prophet, peace be upon him, said: "Tomorrow I will give this banner to a man who loves Allah and His Messenger, and Allah and His Messenger love him. Through him Allah will bring victory."','Everyone went to sleep hoping to be that man. In the morning the Prophet, peace be upon him, asked: "Where is Ali ibn Abi Talib?" They said: "His eyes hurt."','Ali came, may Allah be pleased with him. The Prophet, peace be upon him, made dua for him, and his eyes were healed as if they had never hurt. He gave him the banner, and told him to call the people to Islam first.','Ali went forward, brave and calm, and Allah gave him success. He was brave with mercy, not with anger.'],'A brave person is strong and kind, and loves Allah and His Messenger.','al-Bukhari 4210, Muslim 2406'],
['Trustworthiness',['A group of people came from Najran to the Prophet, peace be upon him, and asked him to send with them an honest man whom they could trust.','The Prophet, peace be upon him, said: "I will send with you a man who is truly trustworthy." Each of the Companions hoped to be that man.','Then he said: "Stand up, Abu Ubaydah ibn al-Jarrah." And Abu Ubaydah, may Allah be pleased with him, stood up humbly.','The Prophet, peace be upon him, said: "This is the trustworthy one of this nation." From that day people knew him for his honesty.'],'A trustworthy person takes care of what belongs to others, so Allah loves him and people trust him.','al-Bukhari 4380, Muslim 2420'],
['Honesty',['When he was young, Abdullah ibn Masud, may Allah be pleased with him, looked after sheep in Makkah for a man of Quraysh.','The Prophet, peace be upon him, passed by with Abu Bakr and asked: "Boy, do you have any milk?" He said: "Yes, but I have been trusted with it." He meant that the sheep were not his.','The Prophet, peace be upon him, liked his honesty. He asked for a sheep that had no milk, wiped its udder and made dua. Milk came down by the will of Allah, and they drank.','The boy loved these good words and asked to learn them. The Prophet, peace be upon him, stroked his head and said: "You are a boy who will be taught." He grew up to be one of the people who knew the Quran best.'],'An honest person does not take what is not theirs, even when nobody is looking.','Musnad Ahmad 3598'],
['Strength and standing firm',['Bilal ibn Rabah, may Allah be pleased with him, was a slave in Makkah. When he heard about Islam, he believed in Allah alone.','Angry people hurt him in the great heat to make him leave his religion. But he kept saying: "One, One." He meant that Allah is One.','Abu Bakr, may Allah be pleased with him, bought him and set him free. Then the Prophet, peace be upon him, chose him to call people to prayer with his beautiful voice.','One day the Prophet, peace be upon him, told him that he had heard the sound of his sandals in Paradise. Whenever Bilal made wudu, he prayed as much as Allah had written for him.'],'Real strength is to hold on to the truth.','Ibn Majah 150, al-Bukhari 1149 and 3754, Muslim 2458'],
['Courage',['When the Prophet, peace be upon him, and Abu Bakr were getting ready to leave Makkah, Asma, the daughter of Abu Bakr, may Allah be pleased with them, was helping in secret.','She prepared food and water for the journey, but she found nothing to tie the bag and the water skin with.','Asma thought quickly. She took the belt she wore around her waist and tore it into two: she tied the food with one half, and the water skin with the other.','From that day she was called "the one with the two belts". And people learned that a brave girl thinks, helps and is not afraid.'],'We help in good things with cleverness and courage.','al-Bukhari 2979 and 3907'],
['Loyalty and strength',['When the angel Jibril, peace be upon him, came to the Prophet, peace be upon him, for the first time in the cave of Hira, he went home with his heart trembling and said: "Cover me, cover me."','His wife Khadijah, may Allah be pleased with her, covered him until he was calm. Then he told her what had happened.','She answered with strong and beautiful words: "Allah will never let you down. You are good to your family, you help the weak, and you are generous to guests." She was the first to believe in him.','One day Jibril, peace be upon him, came to bring her greetings from her Lord, and the good news of a house in Paradise, where there is no tiredness and no noise.'],'A kind word to someone who is afraid is a great strength.','al-Bukhari 3 and 3820, Muslim 160 and 2432'],
['Strength in helping people',['On a cold night the caliph Umar ibn al-Khattab, may Allah be pleased with him, went out with his helper Aslam to see how the people were.','He saw a fire far away. There was a mother with children crying from hunger. On the fire was a pot with only water in it, so that they would think it was food and fall asleep.','Umar hurried to the store and lifted a sack of flour onto his own back. Aslam said: "Let me carry it for you." Umar said: "Will you carry my sins for me on the Day of Judgement?"','He cooked for them himself, until they ate and were full and laughed. He did not go home until he saw them sleeping peacefully.'],'A strong person helps others and is never too proud.','Fadail as-Sahabah by Ahmad 382']];
/* the forty hadiths: title, the hadith in simple words, what it means for a child */
const HE=[
['Intention','Deeds are judged by the intention behind them, and each person gets what they intended.','Before I do something good, I say in my heart: I am doing this for Allah.'],
['Doing your best','Worship Allah as if you see Him. And if you do not see Him, know that He sees you.','Allah always sees us, so we do everything as well as we can.'],
['The pillars of Islam','Islam is built on five things: to bear witness that there is no god but Allah and that Muhammad is His Messenger, to pray, to give zakat, to make Hajj, and to fast in Ramadan.','Islam stands on five pillars, like a house. We learn them and live by them.'],
['How we were made','Each of you is formed in your mother\'s womb, step by step.','Allah made us little by little inside our mothers, and He already knows our life and what He will give us.'],
['Following the Sunnah','Whoever adds to our religion something that is not part of it, it is not accepted.','We worship Allah in the way the Prophet taught us, and we do not make up new ways.'],
['Halal and haram','What is halal is clear, and what is haram is clear. In between are things that many people are not sure about.','We do what is halal and leave what is haram. And if we are not sure about something, we leave it too.'],
['Sincere advice','Religion is being sincere and wanting good for others.','We want good things for people, and we give advice in a gentle way.'],
['A Muslim is safe','... they bear witness that there is no god but Allah and that Muhammad is His Messenger, and pray, and give zakat. When they do that, their lives and belongings are safe with me ...','When people say there is no god but Allah, pray and give zakat, their life and belongings are protected.'],
['Do what you can','Stay away from what I have told you not to do. And do as much as you can of what I have told you to do.','We leave what Allah has forbidden, and we do as much good as we are able to.'],
['Good and pure','Allah is good, and He accepts only what is good.','We eat what is halal, and we do good and honest things.'],
['Leave the doubt','Leave what makes you unsure for what does not make you unsure.','If something does not feel right, I leave it and choose what makes my heart calm.'],
['Mind your own business','Part of being a good Muslim is to leave what does not concern you.','I do not poke into things that are not my business.'],
['Love for others','None of you truly believes until you love for your brother what you love for yourself.','I am happy when good things happen to others, just as I am when they happen to me.'],
['Life is precious','It is not allowed to take the life of a Muslim, except in three cases ...','Every person\'s life is precious, so we never hurt anyone.'],
['Say something good','Whoever believes in Allah and the Last Day should say something good or stay quiet, and should be good to the neighbour and to the guest.','I use kind words, or I stay quiet. And I am good to my neighbours and my guests.'],
['Do not get angry','Do not get angry.','A man asked for advice, and the Prophet told him this again and again. When I feel angry, I stop, breathe and calm down.'],
['Kindness in everything','Allah has told us to do everything well and with kindness.','I do my work carefully, and I am gentle with animals so that they never suffer.'],
['Remember Allah everywhere','Remember Allah wherever you are. After a bad deed do a good one, and it will wipe it away. And treat people with good manners.','I obey Allah everywhere. If I make a mistake, I do something good after it. And I am polite to everyone.'],
['Allah looks after you','Look after what Allah asks of you, and He will look after you. When you ask, ask Allah. When you need help, seek help from Allah.','When I obey Allah, He takes care of me, and He is the first One I ask for what I need.'],
['Shyness from doing wrong','From the words of the early prophets: if you feel no shame, you will do whatever you like.','Feeling shy of doing wrong is good. It stops me from doing bad things.'],
['Stand firm','Say: I believe in Allah. Then stay firm.','I believe in Allah, and I keep doing what is right, today and tomorrow.'],
['The way to Paradise','A man asked: If I pray the prayers, fast in Ramadan, do what is halal and leave what is haram, and do nothing more than that, will I enter Paradise? The Prophet said: Yes.','Prayer, fasting, doing what is halal and leaving what is haram: this is the way to Paradise.'],
['Being clean','Being clean is half of faith, and Alhamdulillah fills the scales.','We keep our bodies, clothes and places clean. And saying Alhamdulillah has a great reward.'],
['Never be unfair','Allah says: My servants, I have forbidden Myself to be unfair, and I have forbidden it among you. So do not be unfair to one another.','I am never unfair to anyone, big or small.'],
['Words that are charity','Every Subhanallah is charity, every Allahu akbar is charity, every Alhamdulillah is charity, and every La ilaha illa Allah is charity.','Even without money I can give charity: each time I remember Allah, it is written for me.'],
['A kind word','A kind word is charity. Every step you take to the prayer is charity. And moving something harmful off the road is charity.','Kind words, walking to the mosque and clearing the path are all good deeds.'],
['Goodness','Goodness is having good manners. And wrong is what bothers you inside, and what you would not like people to find out.','Good manners are goodness. And if I would be ashamed for people to see something, I do not do it.'],
['The way of the Prophet','Hold on to my way, and the way of the rightly guided caliphs.','I follow the way of the Prophet and of his Companions after him.'],
['The doors of good','Worship Allah and nothing beside Him, pray, give zakat, fast in Ramadan and make Hajj.','I worship Allah alone and take care of my prayers. And I watch my words too.'],
['The limits Allah set','Allah has given you duties, so do not neglect them. And He has set limits, so do not cross them.','I do what Allah has asked of us, and I do not go past the limits He has set.'],
['Not being greedy','Do not run after the things of this world, and Allah will love you. Do not long for what people have, and people will love you.','I am happy with what I have, and I do not keep wishing for what others have.'],
['No harm','Do not harm others, and do not harm back.','I do not hurt myself and I do not hurt anyone else, even if they hurt me first.'],
['Proof','Whoever says something against another person has to bring proof, and the one who says it is not true swears an oath.','I do not blame anyone unless I really know.'],
['Putting things right','Whoever sees something wrong should change it with the hand. If not able to, then with words. And if not able to, then with the heart, and that is the least of faith.','When I see something wrong, I help to put it right, politely and wisely, or I tell a grown-up.'],
['Be brothers and sisters','Do not envy one another, do not cheat, do not hate and do not turn away from one another. Be brothers and sisters, servants of Allah.','I do not envy or hate anyone, because we are all brothers and sisters.'],
['Help others','Whoever takes away a hardship from a believer in this world, Allah will take away a hardship from them on the Day of Judgement.','When we help people, Allah helps us.'],
['Good deeds','Whoever wants to do a good deed but does not get to do it, Allah writes it down as a whole good deed.','Even when I only plan to do something good, Allah writes a good deed for me.'],
['What Allah loves most','Allah says: My servant does not come closer to Me with anything I love more than what I have made a duty.','The deeds Allah loves most are the ones He asked us to do, like our prayers.'],
['Mistakes and forgetting','Allah has forgiven my people what they do by mistake, what they forget, and what they are forced to do.','Allah forgives us when we make a mistake without meaning to, or when we forget.'],
['Like a traveller','Be in this world like a stranger or a traveller.','This life is short, like a journey, so I fill it with good deeds.'],
['Loving what the Prophet brought','None of you truly believes until what you want follows what I have brought.','I love what the Prophet brought, and I try to follow it.'],
['Allah forgives','Allah says: Child of Adam, as long as you call on Me and hope in Me, I will forgive you for what you have done.','Allah forgives everyone who asks Him, however big the mistake.']];
const en=()=>S.lang!=='ar',girl=()=>avOf(S).g==='girl',i4=x=>STO.findIndex(s=>s[3]===x);
const PR=[{he:'he',He:'He',his:'his',him:'him',himself:'himself'},{he:'she',He:'She',his:'her',him:'her',himself:'herself'}];
const fill=(x,i)=>{const g=girl()?1:0,n=NMS[(HERO[i]||['أيمن','أمل'])[g]]||'Amal';return x.replace(/\[([^|\]]*)\|([^\]]*)\]/g,(m,a,b)=>g?b:a).replace(/\{(\w+)\}/g,(m,k)=>k==='N'?n:PR[g][k])};
const _s=stText;stText=function(x){const i=en()?i4(x):-1;return i>=0&&ST[i]?fill(ST[i][2],i):_s(x)};
/* the lists and pages read a story or a hadith through these, so one place decides the language */
window.STX=i=>en()&&ST[i]?[STO[i][0],ST[i][0],ST[i][1],STO[i][3],ST[i][3]]:STO[i];
window.HNX=i=>en()&&HE[i]?HE[i]:HN[i];
window.CSX=x=>{const i=window.COMP?COMP.indexOf(x):-1;return en()&&CE[i]?[x[0],x[6],CE[i][0],CE[i][1],CE[i][2],CE[i][3],x[6]]:x};
window.EN20={ST,CE,HE};
})();
