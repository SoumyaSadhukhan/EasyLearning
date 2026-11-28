import '../../data/models/verb_model.dart';

/// Helper utility for verb dictionary lookups, lemmatization, and conjugation.
/// Contains an offline built-in dictionary of 115+ regular and irregular English verbs.
class VerbHelper {
  final Map<String, VerbModel> _verbIndex = {};

  VerbHelper([List<VerbModel>? initialVerbs]) {
    if (initialVerbs != null && initialVerbs.isNotEmpty) {
      registerVerbs(initialVerbs);
    } else {
      _loadDefaultVerbs();
    }
  }

  void registerVerbs(List<VerbModel> verbs) {
    for (final v in verbs) {
      _verbIndex[v.v1.toLowerCase()] = v;
      _verbIndex[v.v2.toLowerCase()] = v;
      _verbIndex[v.v3.toLowerCase()] = v;
      _verbIndex[v.vIng.toLowerCase()] = v;
      _verbIndex[v.vS.toLowerCase()] = v;
    }
  }

  /// Finds the base VerbModel for any word form (V1, V2, V3, V-ing, V-s).
  VerbModel? findVerb(String word) {
    final clean = word.trim().toLowerCase();
    return _verbIndex[clean];
  }

  /// Checks if a word is any known verb form.
  bool isVerb(String word) => findVerb(word) != null;

  /// Returns all registered unique base verbs.
  List<VerbModel> get allVerbs {
    final unique = <String, VerbModel>{};
    for (final v in _verbIndex.values) {
      unique[v.v1] = v;
    }
    return unique.values.toList();
  }

  void _loadDefaultVerbs() {
    final builtIn = [
      // Common & Irregular Verbs (55+)
      const VerbModel(v1: 'read', v2: 'read', v3: 'read', vIng: 'reading', vS: 'reads', isRegular: false, definition: 'To look at words and understand their meaning', example: 'I read a book.'),
      const VerbModel(v1: 'write', v2: 'wrote', v3: 'written', vIng: 'writing', vS: 'writes', isRegular: false, definition: 'To make letters and words with a pen or pencil', example: 'She writes a letter.'),
      const VerbModel(v1: 'eat', v2: 'ate', v3: 'eaten', vIng: 'eating', vS: 'eats', isRegular: false, definition: 'To put food into your mouth and chew it', example: 'He eats an apple.'),
      const VerbModel(v1: 'drink', v2: 'drank', v3: 'drunk', vIng: 'drinking', vS: 'drinks', isRegular: false, definition: 'To take liquid into your mouth and swallow it', example: 'They drink fresh juice.'),
      const VerbModel(v1: 'sing', v2: 'sang', v3: 'sung', vIng: 'singing', vS: 'sings', isRegular: false, definition: 'To make musical sounds with your voice', example: 'The birds sing sweetly.'),
      const VerbModel(v1: 'run', v2: 'ran', v3: 'run', vIng: 'running', vS: 'runs', isRegular: false, definition: 'To move fast using your legs', example: 'He runs in the park.'),
      const VerbModel(v1: 'swim', v2: 'swam', v3: 'swum', vIng: 'swimming', vS: 'swims', isRegular: false, definition: 'To move through water using your body', example: 'Dolphins swim fast.'),
      const VerbModel(v1: 'go', v2: 'went', v3: 'gone', vIng: 'going', vS: 'goes', isRegular: false, definition: 'To move from one place to another', example: 'They go home.'),
      const VerbModel(v1: 'come', v2: 'came', v3: 'come', vIng: 'coming', vS: 'comes', isRegular: false, definition: 'To move toward the speaker', example: 'He comes to my party.'),
      const VerbModel(v1: 'see', v2: 'saw', v3: 'seen', vIng: 'seeing', vS: 'sees', isRegular: false, definition: 'To notice something using your eyes', example: 'I see a rainbow.'),
      const VerbModel(v1: 'sleep', v2: 'slept', v3: 'slept', vIng: 'sleeping', vS: 'sleeps', isRegular: false, definition: 'To rest with your eyes closed in slumber', example: 'The puppy sleeps quietly.'),
      const VerbModel(v1: 'draw', v2: 'drew', v3: 'drawn', vIng: 'drawing', vS: 'draws', isRegular: false, definition: 'To make pictures with pencils or crayons', example: 'Emma draws flowers.'),
      const VerbModel(v1: 'fly', v2: 'flew', v3: 'flown', vIng: 'flying', vS: 'flies', isRegular: false, definition: 'To move through the air with wings', example: 'Eagles fly high.'),
      const VerbModel(v1: 'build', v2: 'built', v3: 'built', vIng: 'building', vS: 'builds', isRegular: false, definition: 'To create something by putting parts together', example: 'Workers build houses.'),
      const VerbModel(v1: 'buy', v2: 'bought', v3: 'bought', vIng: 'buying', vS: 'buys', isRegular: false, definition: 'To get something by paying money', example: 'She buys fresh fruit.'),
      const VerbModel(v1: 'catch', v2: 'caught', v3: 'caught', vIng: 'catching', vS: 'catches', isRegular: false, definition: 'To grab and hold an object moving in the air', example: 'He catches the ball.'),
      const VerbModel(v1: 'show', v2: 'showed', v3: 'shown', vIng: 'showing', vS: 'shows', isRegular: false, definition: 'To allow someone to see something', example: 'She shows her painting.'),
      const VerbModel(v1: 'drive', v2: 'drove', v3: 'driven', vIng: 'driving', vS: 'drives', isRegular: false, definition: 'To operate and steer a motor vehicle', example: 'Mom drives the car safely.'),
      const VerbModel(v1: 'ride', v2: 'rode', v3: 'ridden', vIng: 'riding', vS: 'rides', isRegular: false, definition: 'To sit on and travel on a bike or horse', example: 'I ride my bicycle.'),
      const VerbModel(v1: 'wear', v2: 'wore', v3: 'worn', vIng: 'wearing', vS: 'wears', isRegular: false, definition: 'To have clothes or accessories on your body', example: 'He wears a warm coat.'),
      const VerbModel(v1: 'choose', v2: 'chose', v3: 'chosen', vIng: 'choosing', vS: 'chooses', isRegular: false, definition: 'To pick one item out of several options', example: 'She chooses the red book.'),
      const VerbModel(v1: 'throw', v2: 'threw', v3: 'thrown', vIng: 'throwing', vS: 'throws', isRegular: false, definition: 'To send something through the air with your arm', example: 'He throws the frisbee.'),
      const VerbModel(v1: 'hide', v2: 'hid', v3: 'hidden', vIng: 'hiding', vS: 'hides', isRegular: false, definition: 'To put something where it cannot easily be seen', example: 'The squirrel hides nuts.'),
      const VerbModel(v1: 'ring', v2: 'rang', v3: 'rung', vIng: 'ringing', vS: 'rings', isRegular: false, definition: 'To make a clear chime sound like a bell', example: 'The school bell rings.'),
      const VerbModel(v1: 'blow', v2: 'blew', v3: 'blown', vIng: 'blowing', vS: 'blows', isRegular: false, definition: 'To send out air from your mouth or of the wind', example: 'The wind blows gently.'),
      const VerbModel(v1: 'shine', v2: 'shone', v3: 'shone', vIng: 'shining', vS: 'shines', isRegular: false, definition: 'To produce or reflect bright light', example: 'The sun shines brightly.'),
      const VerbModel(v1: 'wake', v2: 'woke', v3: 'woken', vIng: 'waking', vS: 'wakes', isRegular: false, definition: 'To stop sleeping and become alert', example: 'I wake up early.'),
      const VerbModel(v1: 'bite', v2: 'bit', v3: 'bitten', vIng: 'biting', vS: 'bites', isRegular: false, definition: 'To cut or clamp with your teeth', example: 'The puppy bites the toy bone.'),
      const VerbModel(v1: 'break', v2: 'broke', v3: 'broken', vIng: 'breaking', vS: 'breaks', isRegular: false, definition: 'To separate into pieces suddenly or damage', example: 'Glass breaks easily.'),
      const VerbModel(v1: 'freeze', v2: 'froze', v3: 'frozen', vIng: 'freezing', vS: 'freezes', isRegular: false, definition: 'To turn from liquid into solid ice', example: 'Water freezes at zero degrees.'),
      const VerbModel(v1: 'speak', v2: 'spoke', v3: 'spoken', vIng: 'speaking', vS: 'speaks', isRegular: false, definition: 'To say words using your voice', example: 'She speaks English fluently.'),
      const VerbModel(v1: 'tell', v2: 'told', v3: 'told', vIng: 'telling', vS: 'tells', isRegular: false, definition: 'To communicate information or a story', example: 'Grandpa tells great stories.'),
      const VerbModel(v1: 'say', v2: 'said', v3: 'said', vIng: 'saying', vS: 'says', isRegular: false, definition: 'To utter words or make a statement', example: 'They say thank you politely.'),
      const VerbModel(v1: 'give', v2: 'gave', v3: 'given', vIng: 'giving', vS: 'gives', isRegular: false, definition: 'To present something to someone freely', example: 'She gives a present to her brother.'),
      const VerbModel(v1: 'take', v2: 'took', v3: 'taken', vIng: 'taking', vS: 'takes', isRegular: false, definition: 'To reach out and grasp something', example: 'He takes an umbrella.'),
      const VerbModel(v1: 'find', v2: 'found', v3: 'found', vIng: 'finding', vS: 'finds', isRegular: false, definition: 'To discover something that was lost or hidden', example: 'We find seashells on the beach.'),
      const VerbModel(v1: 'bring', v2: 'brought', v3: 'brought', vIng: 'bringing', vS: 'brings', isRegular: false, definition: 'To carry something toward a person or place', example: 'She brings flowers.'),
      const VerbModel(v1: 'send', v2: 'sent', v3: 'sent', vIng: 'sending', vS: 'sends', isRegular: false, definition: 'To cause a message or parcel to go to a destination', example: 'I send a postcard.'),
      const VerbModel(v1: 'spend', v2: 'spent', v3: 'spent', vIng: 'spending', vS: 'spends', isRegular: false, definition: 'To use money or time on something', example: 'They spend time in nature.'),
      const VerbModel(v1: 'teach', v2: 'taught', v3: 'taught', vIng: 'teaching', vS: 'teaches', isRegular: false, definition: 'To help someone learn a subject or skill', example: 'The teacher teaches mathematics.'),
      const VerbModel(v1: 'think', v2: 'thought', v3: 'thought', vIng: 'thinking', vS: 'thinks', isRegular: false, definition: 'To use your mind to consider something', example: 'She thinks about the puzzle.'),
      const VerbModel(v1: 'know', v2: 'knew', v3: 'known', vIng: 'knowing', vS: 'knows', isRegular: false, definition: 'To have knowledge or understanding in your mind', example: 'He knows the answer.'),
      const VerbModel(v1: 'understand', v2: 'understood', v3: 'understood', vIng: 'understanding', vS: 'understands', isRegular: false, definition: 'To grasp the meaning or nature of something', example: 'We understand the lesson.'),
      const VerbModel(v1: 'meet', v2: 'met', v3: 'met', vIng: 'meeting', vS: 'meets', isRegular: false, definition: 'To come into the presence of someone', example: 'They meet at the park.'),
      const VerbModel(v1: 'feel', v2: 'felt', v3: 'felt', vIng: 'feeling', vS: 'feels', isRegular: false, definition: 'To experience an emotion or touch sensation', example: 'I feel excited today.'),
      const VerbModel(v1: 'hear', v2: 'heard', v3: 'heard', vIng: 'hearing', vS: 'hears', isRegular: false, definition: 'To perceive sound through your ears', example: 'She hears the robin singing.'),
      const VerbModel(v1: 'keep', v2: 'kept', v3: 'kept', vIng: 'keeping', vS: 'keeps', isRegular: false, definition: 'To retain possession of or continue in a state', example: 'He keeps his desk organized.'),
      const VerbModel(v1: 'leave', v2: 'left', v3: 'left', vIng: 'leaving', vS: 'leaves', isRegular: false, definition: 'To go away from a place', example: 'The train leaves the station.'),
      const VerbModel(v1: 'lose', v2: 'lost', v3: 'lost', vIng: 'losing', vS: 'loses', isRegular: false, definition: 'To be deprived of or fail to keep something', example: 'Never lose your curiosity.'),
      const VerbModel(v1: 'win', v2: 'won', v3: 'won', vIng: 'winning', vS: 'wins', isRegular: false, definition: 'To achieve victory in a competition', example: 'Our team wins the trophy.'),
      const VerbModel(v1: 'pay', v2: 'paid', v3: 'paid', vIng: 'paying', vS: 'pays', isRegular: false, definition: 'To give money in exchange for goods or services', example: 'She pays for the tickets.'),
      const VerbModel(v1: 'sell', v2: 'sold', v3: 'sold', vIng: 'selling', vS: 'sells', isRegular: false, definition: 'To give something in exchange for money', example: 'The baker sells fresh bread.'),
      const VerbModel(v1: 'grow', v2: 'grew', v3: 'grown', vIng: 'growing', vS: 'grows', isRegular: false, definition: 'To increase in size or develop over time', example: 'Sunflowers grow tall.'),
      const VerbModel(v1: 'fall', v2: 'fell', v3: 'fallen', vIng: 'falling', vS: 'falls', isRegular: false, definition: 'To drop toward the ground by gravity', example: 'Autumn leaves fall gently.'),
      const VerbModel(v1: 'cut', v2: 'cut', v3: 'cut', vIng: 'cutting', vS: 'cuts', isRegular: false, definition: 'To divide or slice with a sharp blade', example: 'She cuts the birthday cake.'),
      const VerbModel(v1: 'put', v2: 'put', v3: 'put', vIng: 'putting', vS: 'puts', isRegular: false, definition: 'To place something into a specific spot', example: 'He puts the keys on the counter.'),
      const VerbModel(v1: 'set', v2: 'set', v3: 'set', vIng: 'setting', vS: 'sets', isRegular: false, definition: 'To arrange or place things ready for use', example: 'We set the dining table.'),
      const VerbModel(v1: 'begin', v2: 'began', v3: 'begun', vIng: 'beginning', vS: 'begins', isRegular: false, definition: 'To start something for the first time', example: 'The concert begins now.'),

      // Common Regular Verbs (55+)
      const VerbModel(v1: 'play', v2: 'played', v3: 'played', vIng: 'playing', vS: 'plays', isRegular: true, definition: 'To do an activity for fun and enjoyment', example: 'We play soccer.'),
      const VerbModel(v1: 'dance', v2: 'danced', v3: 'danced', vIng: 'dancing', vS: 'dances', isRegular: true, definition: 'To move your body to the rhythm of music', example: 'She dances with grace.'),
      const VerbModel(v1: 'jump', v2: 'jumped', v3: 'jumped', vIng: 'jumping', vS: 'jumps', isRegular: true, definition: 'To push yourself up into the air', example: 'The frog jumps high.'),
      const VerbModel(v1: 'walk', v2: 'walked', v3: 'walked', vIng: 'walking', vS: 'walks', isRegular: true, definition: 'To move along on foot at a steady pace', example: 'We walk to school.'),
      const VerbModel(v1: 'watch', v2: 'watched', v3: 'watched', vIng: 'watching', vS: 'watches', isRegular: true, definition: 'To look at something for a period of time', example: 'We watch a movie.'),
      const VerbModel(v1: 'bake', v2: 'baked', v3: 'baked', vIng: 'baking', vS: 'bakes', isRegular: true, definition: 'To cook food inside an oven', example: 'Mom bakes cookies.'),
      const VerbModel(v1: 'cook', v2: 'cooked', v3: 'cooked', vIng: 'cooking', vS: 'cooks', isRegular: true, definition: 'To prepare food using heat', example: 'Dad cooks dinner.'),
      const VerbModel(v1: 'paint', v2: 'painted', v3: 'painted', vIng: 'painting', vS: 'paints', isRegular: true, definition: 'To create art using liquid colors and a brush', example: 'The artist paints a canvas.'),
      const VerbModel(v1: 'clean', v2: 'cleaned', v3: 'cleaned', vIng: 'cleaning', vS: 'cleans', isRegular: true, definition: 'To remove dirt and make things tidy', example: 'I clean my room.'),
      const VerbModel(v1: 'learn', v2: 'learned', v3: 'learned', vIng: 'learning', vS: 'learns', isRegular: true, definition: 'To gain knowledge or a new skill', example: 'Students learn grammar.'),
      const VerbModel(v1: 'help', v2: 'helped', v3: 'helped', vIng: 'helping', vS: 'helps', isRegular: true, definition: 'To assist someone with a task', example: 'I help my friends.'),
      const VerbModel(v1: 'love', v2: 'loved', v3: 'loved', vIng: 'loving', vS: 'loves', isRegular: true, definition: 'To care very deeply about someone or something', example: 'We love our family.'),
      const VerbModel(v1: 'smile', v2: 'smiled', v3: 'smiled', vIng: 'smiling', vS: 'smiles', isRegular: true, definition: 'To make a happy face curving your lips', example: 'She smiles brightly.'),
      const VerbModel(v1: 'laugh', v2: 'laughed', v3: 'laughed', vIng: 'laughing', vS: 'laughs', isRegular: true, definition: 'To make cheerful sounds when something is funny', example: 'The children laugh together.'),
      const VerbModel(v1: 'climb', v2: 'climbed', v3: 'climbed', vIng: 'climbing', vS: 'climbs', isRegular: true, definition: 'To go up using your hands and feet', example: 'Monkeys climb trees.'),
      const VerbModel(v1: 'kick', v2: 'kicked', v3: 'kicked', vIng: 'kicking', vS: 'kicks', isRegular: true, definition: 'To hit something with your foot', example: 'He kicks the ball into the net.'),
      const VerbModel(v1: 'open', v2: 'opened', v3: 'opened', vIng: 'opening', vS: 'opens', isRegular: true, definition: 'To unlock or move a door or box so it is not closed', example: 'She opens the front door.'),
      const VerbModel(v1: 'close', v2: 'closed', v3: 'closed', vIng: 'closing', vS: 'closes', isRegular: true, definition: 'To shut a door, window, or book', example: 'Please close the window.'),
      const VerbModel(v1: 'listen', v2: 'listened', v3: 'listened', vIng: 'listening', vS: 'listens', isRegular: true, definition: 'To pay attention to sounds with your ears', example: 'We listen to music.'),
      const VerbModel(v1: 'talk', v2: 'talked', v3: 'talked', vIng: 'talking', vS: 'talks', isRegular: true, definition: 'To speak words to communicate', example: 'They talk about stories.'),
      const VerbModel(v1: 'call', v2: 'called', v3: 'called', vIng: 'calling', vS: 'calls', isRegular: true, definition: 'To say someone\'s name loudly or phone them', example: 'Mom calls my name.'),
      const VerbModel(v1: 'ask', v2: 'asked', v3: 'asked', vIng: 'asking', vS: 'asks', isRegular: true, definition: 'To say a question to get an answer', example: 'Students ask good questions.'),
      const VerbModel(v1: 'answer', v2: 'answered', v3: 'answered', vIng: 'answering', vS: 'answers', isRegular: true, definition: 'To reply to a question', example: 'The teacher answers kindly.'),
      const VerbModel(v1: 'start', v2: 'started', v3: 'started', vIng: 'starting', vS: 'starts', isRegular: true, definition: 'To begin an activity or journey', example: 'The game starts at noon.'),
      const VerbModel(v1: 'finish', v2: 'finished', v3: 'finished', vIng: 'finishing', vS: 'finishes', isRegular: true, definition: 'To complete a task to the end', example: 'I finish my homework.'),
      const VerbModel(v1: 'work', v2: 'worked', v3: 'worked', vIng: 'working', vS: 'works', isRegular: true, definition: 'To do a job or task requiring effort', example: 'Engineers work hard.'),
      const VerbModel(v1: 'study', v2: 'studied', v3: 'studied', vIng: 'studying', vS: 'studies', isRegular: true, definition: 'To read and learn about a subject', example: 'She studies science.'),
      const VerbModel(v1: 'visit', v2: 'visited', v3: 'visited', vIng: 'visiting', vS: 'visits', isRegular: true, definition: 'To go see a person or place', example: 'We visit grandma.'),
      const VerbModel(v1: 'travel', v2: 'traveled', v3: 'traveled', vIng: 'traveling', vS: 'travels', isRegular: true, definition: 'To take a trip to distant places', example: 'They travel around the world.'),
      const VerbModel(v1: 'plant', v2: 'planted', v3: 'planted', vIng: 'planting', vS: 'plants', isRegular: true, definition: 'To put seeds or plants in the ground to grow', example: 'We plant colorful flowers.'),
      const VerbModel(v1: 'water', v2: 'watered', v3: 'watered', vIng: 'watering', vS: 'waters', isRegular: true, definition: 'To pour water on plants', example: 'He waters the garden.'),
      const VerbModel(v1: 'wash', v2: 'washed', v3: 'washed', vIng: 'washing', vS: 'washes', isRegular: true, definition: 'To clean something with water and soap', example: 'She washes her hands.'),
      const VerbModel(v1: 'brush', v2: 'brushed', v3: 'brushed', vIng: 'brushing', vS: 'brushes', isRegular: true, definition: 'To clean or smooth with a brush', example: 'I brush my teeth.'),
      const VerbModel(v1: 'comb', v2: 'combed', v3: 'combed', vIng: 'combing', vS: 'combs', isRegular: true, definition: 'To smooth and untangle hair with a comb', example: 'She combs her hair.'),
      const VerbModel(v1: 'hug', v2: 'hugged', v3: 'hugged', vIng: 'hugging', vS: 'hugs', isRegular: true, definition: 'To hold someone close with your arms lovingly', example: 'He hugs his teddy bear.'),
      const VerbModel(v1: 'wave', v2: 'waved', v3: 'waved', vIng: 'waving', vS: 'waves', isRegular: true, definition: 'To move your hand to greet or say goodbye', example: 'We wave to our neighbors.'),
      const VerbModel(v1: 'count', v2: 'counted', v3: 'counted', vIng: 'counting', vS: 'counts', isRegular: true, definition: 'To say numbers in order to find total', example: 'Children count numbers.'),
      const VerbModel(v1: 'share', v2: 'shared', v3: 'shared', vIng: 'sharing', vS: 'shares', isRegular: true, definition: 'To give a portion of something to another', example: 'Good friends share toys.'),
      const VerbModel(v1: 'care', v2: 'cared', v3: 'cared', vIng: 'caring', vS: 'cares', isRegular: true, definition: 'To feel concern and look after someone', example: 'Doctors care for patients.'),
      const VerbModel(v1: 'cheer', v2: 'cheered', v3: 'cheered', vIng: 'cheering', vS: 'cheers', isRegular: true, definition: 'To shout in praise or encouragement', example: 'Fans cheer for the team.'),
      const VerbModel(v1: 'enjoy', v2: 'enjoyed', v3: 'enjoyed', vIng: 'enjoying', vS: 'enjoys', isRegular: true, definition: 'To take delight or pleasure in something', example: 'They enjoy the picnic.'),
      const VerbModel(v1: 'wish', v2: 'wished', v3: 'wished', vIng: 'wishing', vS: 'wishes', isRegular: true, definition: 'To express a hope for something to happen', example: 'I wish on a shooting star.'),
      const VerbModel(v1: 'hope', v2: 'hoped', v3: 'hoped', vIng: 'hoping', vS: 'hopes', isRegular: true, definition: 'To want something good to happen', example: 'We hope for sunny weather.'),
      const VerbModel(v1: 'guess', v2: 'guessed', v3: 'guessed', vIng: 'guessing', vS: 'guesses', isRegular: true, definition: 'To give an answer without being completely sure', example: 'She guesses the riddle.'),
      const VerbModel(v1: 'look', v2: 'looked', v3: 'looked', vIng: 'looking', vS: 'looks', isRegular: true, definition: 'To direct your eyes in a direction', example: 'Look at the birds.'),
      const VerbModel(v1: 'touch', v2: 'touched', v3: 'touched', vIng: 'touching', vS: 'touches', isRegular: true, definition: 'To place your hand against something', example: 'The baby touches the soft blanket.'),
      const VerbModel(v1: 'smell', v2: 'smelled', v3: 'smelled', vIng: 'smelling', vS: 'smells', isRegular: true, definition: 'To notice scents using your nose', example: 'Roses smell sweet.'),
      const VerbModel(v1: 'taste', v2: 'tasted', v3: 'tasted', vIng: 'tasting', vS: 'tastes', isRegular: true, definition: 'To sense flavor with your tongue', example: 'The soup tastes delicious.'),
      const VerbModel(v1: 'push', v2: 'pushed', v3: 'pushed', vIng: 'pushing', vS: 'pushes', isRegular: true, definition: 'To use force to move something away', example: 'He pushes the shopping cart.'),
      const VerbModel(v1: 'pull', v2: 'pulled', v3: 'pulled', vIng: 'pulling', vS: 'pulls', isRegular: true, definition: 'To use force to draw something closer', example: 'She pulls the wagon.'),
      const VerbModel(v1: 'shout', v2: 'shouted', v3: 'shouted', vIng: 'shouting', vS: 'shouts', isRegular: true, definition: 'To speak in a very loud voice', example: 'Children shout with joy.'),
      const VerbModel(v1: 'whisper', v2: 'whispered', v3: 'whispered', vIng: 'whispering', vS: 'whispers', isRegular: true, definition: 'To speak very softly into someone\'s ear', example: 'She whispers a secret.'),
      const VerbModel(v1: 'carry', v2: 'carried', v3: 'carried', vIng: 'carrying', vS: 'carries', isRegular: true, definition: 'To hold and transport something from one place to another', example: 'He carries his backpack.'),
      const VerbModel(v1: 'drop', v2: 'dropped', v3: 'dropped', vIng: 'dropping', vS: 'drops', isRegular: true, definition: 'To let something fall down', example: 'Careful not to drop the glass.'),
      const VerbModel(v1: 'fix', v2: 'fixed', v3: 'fixed', vIng: 'fixing', vS: 'fixes', isRegular: true, definition: 'To repair something that is broken', example: 'Dad fixes the bicycle.'),
      const VerbModel(v1: 'mix', v2: 'mixed', v3: 'mixed', vIng: 'mixing', vS: 'mixes', isRegular: true, definition: 'To combine different ingredients together', example: 'We mix flour and sugar.'),
      const VerbModel(v1: 'save', v2: 'saved', v3: 'saved', vIng: 'saving', vS: 'saves', isRegular: true, definition: 'To keep something safe or store money', example: 'He saves his pocket money.'),
      const VerbModel(v1: 'score', v2: 'scored', v3: 'scored', vIng: 'scoring', vS: 'scores', isRegular: true, definition: 'To earn points or a goal in a game', example: 'The player scores a goal.'),
    ];
    registerVerbs(builtIn);
  }

  /// Infers a regular VerbModel for an unknown action word typed in a custom sentence.
  static VerbModel inferRegularVerb(String rawWord) {
    final lower = rawWord.replaceAll(RegExp(r'[^a-zA-Z]'), '').toLowerCase();
    String base = lower;

    if (lower.endsWith('ies') && lower.length > 4) {
      base = '${lower.substring(0, lower.length - 3)}y';
    } else if (lower.endsWith('ied') && lower.length > 4) {
      base = '${lower.substring(0, lower.length - 3)}y';
    } else if (lower.endsWith('ing') && lower.length > 4) {
      base = lower.substring(0, lower.length - 3);
      if (base.length >= 2 && base[base.length - 1] == base[base.length - 2]) {
        base = base.substring(0, base.length - 1);
      }
    } else if (lower.endsWith('ed') && lower.length > 3) {
      base = lower.substring(0, lower.length - 2);
      if (base.length >= 2 && base[base.length - 1] == base[base.length - 2]) {
        base = base.substring(0, base.length - 1);
      }
    } else if (lower.endsWith('es') &&
        lower.length > 3 &&
        (lower.endsWith('shes') ||
            lower.endsWith('ches') ||
            lower.endsWith('xes') ||
            lower.endsWith('zes') ||
            lower.endsWith('sses') ||
            lower.endsWith('oes'))) {
      base = lower.substring(0, lower.length - 2);
    } else if (lower.endsWith('s') && !lower.endsWith('ss') && lower.length > 2) {
      base = lower.substring(0, lower.length - 1);
    }

    if (base.isEmpty) base = lower;

    String v2;
    if (base.endsWith('y') &&
        base.length > 1 &&
        !'aeiou'.contains(base[base.length - 2])) {
      v2 = '${base.substring(0, base.length - 1)}ied';
    } else if (base.endsWith('e')) {
      v2 = '${base}d';
    } else {
      v2 = '${base}ed';
    }

    String vIng;
    if (base.endsWith('e') && !base.endsWith('ee') && base.length > 2) {
      vIng = '${base.substring(0, base.length - 1)}ing';
    } else {
      vIng = '${base}ing';
    }

    String vS;
    if (base.endsWith('y') &&
        base.length > 1 &&
        !'aeiou'.contains(base[base.length - 2])) {
      vS = '${base.substring(0, base.length - 1)}ies';
    } else if (base.endsWith('s') ||
        base.endsWith('sh') ||
        base.endsWith('ch') ||
        base.endsWith('x') ||
        base.endsWith('z') ||
        base.endsWith('o')) {
      vS = '${base}es';
    } else {
      vS = '${base}s';
    }

    return VerbModel(
      v1: base,
      v2: v2,
      v3: v2,
      vIng: vIng,
      vS: vS,
      isRegular: true,
      definition: 'Custom action word',
      example: 'Lily $vS happily.',
    );
  }
}
