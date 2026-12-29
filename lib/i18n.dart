/// Textes de l'interface en arabe, français et anglais.
/// Le contenu des leçons, lui, reste dans la langue de chaque matière.
class Tr {
  static const langs = ['ar', 'fr', 'en'];

  static const Map<String, Map<String, String>> _s = {
    // Accueil et histoire
    'pickLanguage': {
      'ar': 'أهلًا! بأي لغة تريد استعمال التطبيق؟',
      'fr': 'Coucou ! Dans quelle langue veux-tu utiliser l\'application ?',
      'en': 'Hello! Which language do you want to use?',
    },
    'continue': {'ar': 'متابعة', 'fr': 'Continuer', 'en': 'Continue'},
    'next': {'ar': 'التالي', 'fr': 'Suivant', 'en': 'Next'},
    'skip': {'ar': 'تخطَّ', 'fr': 'Passer', 'en': 'Skip'},
    'letsGo': {'ar': 'هيا بنا!', 'fr': 'C\'est parti !', 'en': 'Let\'s go!'},
    'story1Title': {
      'ar': 'مرحبًا، أنا لَيْث!',
      'fr': 'Bonjour, je suis Layth !',
      'en': 'Hi, I\'m Layth!',
    },
    'story1': {
      'ar': 'أنا شبل صغير، وأحمل معي فانوسًا سحريًا.',
      'fr': 'Je suis un petit lion, et je porte une lanterne magique.',
      'en': 'I\'m a little lion, and I carry a magic lantern.',
    },
    'story2Title': {
      'ar': 'فانوسي يحبّ التعلّم',
      'fr': 'Ma lanterne aime apprendre',
      'en': 'My lantern loves learning',
    },
    'story2': {
      'ar': 'كلما تعلّمتَ شيئًا جديدًا، ازداد نور الفانوس.',
      'fr':
          'Chaque fois que tu apprends quelque chose, elle brille un peu plus.',
      'en': 'Every time you learn something new, it shines a little brighter.',
    },
    'story3Title': {
      'ar': 'هل تساعدني؟',
      'fr': 'Tu m\'aides ?',
      'en': 'Will you help me?',
    },
    'story3': {
      'ar': 'تعلَّمْ معي قليلًا كل يوم، ليبقى فانوسنا مضيئًا.',
      'fr': 'Apprends avec moi un peu chaque jour pour que notre lanterne reste allumée.',
      'en': 'Learn with me a little every day to keep our lantern lit.',
    },
    'startAdventure': {
      'ar': 'لنبدأ المغامرة',
      'fr': 'Commencer l\'aventure',
      'en': 'Start the adventure',
    },
    'askName': {
      'ar': 'ما اسمك؟',
      'fr': 'Comment t\'appelles-tu ?',
      'en': 'What\'s your name?',
    },
    'nameHint': {
      'ar': 'اسمك أو الاسم الذي نناديك به',
      'fr': 'Ton prénom ou ton surnom',
      'en': 'Your name or nickname',
    },
    'askGender': {
      'ar': 'سعيد بلقائك يا {name}! هل أنت ولد أم بنت؟',
      'fr': 'Enchanté, {name} ! Tu es un garçon ou une fille ?',
      'en': 'Nice to meet you, {name}! Are you a boy or a girl?',
    },
    'boy': {'ar': 'ولد', 'fr': 'Garçon', 'en': 'Boy'},
    'girl': {'ar': 'بنت', 'fr': 'Fille', 'en': 'Girl'},
    'askLevel': {
      'ar': 'رائع يا {name}! في أي مستوى تدرس؟',
      'fr': 'Super, {name} ! Tu es dans quelle classe ?',
      'en': 'Great, {name}! Which class are you in?',
    },
    'soon': {'ar': 'قريبًا', 'fr': 'Bientôt', 'en': 'Soon'},
    'askAvatar': {
      'ar': 'اختر شخصيتك',
      'fr': 'Choisis ton personnage',
      'en': 'Choose your character',
    },
    'parentTitle': {
      'ar': 'والآن، اطلب من أحد والديك إكمال التسجيل',
      'fr': 'Maintenant, demande à un adulte de terminer l\'inscription',
      'en': 'Now ask a grown-up to finish signing up',
    },
    'parentWhy': {
      'ar': 'الحساب يحفظ التقدّم ويسمح للأولياء بمتابعته.',
      'fr':
          'Le compte garde la progression et permet aux parents de la suivre.',
      'en': 'The account saves progress so parents can follow it.',
    },
    'withGoogle': {
      'ar': 'المتابعة باستخدام Google',
      'fr': 'Continuer avec Google',
      'en': 'Continue with Google',
    },
    'withEmail': {
      'ar': 'التسجيل بالبريد الإلكتروني',
      'fr': 'S\'inscrire avec un e-mail',
      'en': 'Sign up with e-mail',
    },
    'later': {
      'ar': 'لاحقًا، أريد أن أبدأ الآن',
      'fr': 'Plus tard, je commence maintenant',
      'en': 'Later, start now',
    },
    'accountSoon': {
      'ar': 'إنشاء الحساب سيتوفّر في نسخة قادمة.',
      'fr': 'La création de compte arrive dans une prochaine version.',
      'en': 'Account creation is coming in a next version.',
    },
    // Accueil
    'hello': {
      'ar': 'مرحبًا يا {name}',
      'fr': 'Bonjour {name}',
      'en': 'Hi {name}',
    },
    'dailyChallenge': {
      'ar': 'تحدّي اليوم',
      'fr': 'Défi du jour',
      'en': 'Daily challenge',
    },
    'dailyChallengeText': {
      'ar': 'احصل على أكثر من 80% في 3 سلاسل!',
      'fr': 'Obtiens plus de 80 % dans 3 séries !',
      'en': 'Score over 80% in 3 series!',
    },
    'reward': {'ar': 'المكافأة', 'fr': 'Récompense', 'en': 'Reward'},
    'xpPoints': {'ar': 'نقطة خبرة', 'fr': 'points d\'XP', 'en': 'XP'},
    'pickSubject': {
      'ar': 'اختر مادتك',
      'fr': 'Choisis ta matière',
      'en': 'Pick a subject',
    },
    'navHome': {'ar': 'الرئيسية', 'fr': 'Accueil', 'en': 'Home'},
    'navLibrary': {'ar': 'المكتبة', 'fr': 'Bibliothèque', 'en': 'Library'},
    'library': {'ar': 'المكتبة', 'fr': 'Bibliothèque', 'en': 'Library'},
    'libraryHint': {
      'ar': 'ملخّصات الدروس ووثائق للطباعة، حسب المادة.',
      'fr': 'Les fiches de leçons et les documents à imprimer, par matière.',
      'en': 'Lesson sheets and printable documents, by subject.',
    },
    'lessonSheets': {
      'ar': 'ملخّصات الدروس',
      'fr': 'Fiches de leçons',
      'en': 'Lesson sheets',
    },
    'printables': {'ar': 'للطباعة', 'fr': 'À imprimer', 'en': 'To print'},
    'printablesSoon': {
      'ar': 'الوثائق القابلة للطباعة قادمة قريبًا.',
      'fr': 'Les documents à imprimer arrivent bientôt.',
      'en': 'Printable documents are coming soon.',
    },
    'kind_lessons': {
      'ar': 'ملخّصات',
      'fr': 'Rappels de cours',
      'en': 'Lesson notes',
    },
    'kind_exercises': {'ar': 'تمارين', 'fr': 'Exercices', 'en': 'Exercises'},
    'kind_exam': {
      'ar': 'نماذج امتحانات',
      'fr': 'Exemples d\'examens',
      'en': 'Sample exams',
    },
    'kind_corrections': {
      'ar': 'التصحيح',
      'fr': 'Corrigés',
      'en': 'Answer keys',
    },
    'openFailed': {
      'ar': 'تعذّر فتح الوثيقة.',
      'fr': 'Impossible d\'ouvrir le document.',
      'en': 'Could not open the document.',
    },
    'navRewards': {'ar': 'المكافآت', 'fr': 'Récompenses', 'en': 'Rewards'},
    'navChallenges': {'ar': 'التحديات', 'fr': 'Défis', 'en': 'Challenges'},
    'navProfile': {'ar': 'ملفي', 'fr': 'Profil', 'en': 'Profile'},
    'tour1': {
      'ar': 'مرحبًا يا {name}! سأعرّفك على التطبيق في دقيقة.',
      'fr': 'Bonjour {name} ! Je te fais visiter l\'application en une minute.',
      'en': 'Hi {name}! Let me show you around in one minute.',
    },
    'tour2': {
      'ar': 'هذا فانوسك: يضيء أكثر مع كل يوم تتعلّم فيه.',
      'fr': 'Voici ta lanterne : elle brille plus fort chaque jour où tu apprends.',
      'en': 'This is your lantern: it shines brighter every day you learn.',
    },
    'tour3': {
      'ar': 'كل يوم، تحدٍّ جديد تربح فيه نقاط الخبرة!',
      'fr': 'Chaque jour, un nouveau défi pour gagner des points d\'XP !',
      'en': 'Every day, a new challenge to earn XP!',
    },
    'tour4': {
      'ar': 'اختر المادة التي تريد أن تتعلّمها.',
      'fr': 'Choisis la matière que tu veux travailler.',
      'en': 'Choose the subject you want to learn.',
    },
    'tour5': {
      'ar': 'في الأسفل: الرئيسية، المكتبة، مكافآتك، التحديات وملفك.',
      'fr': 'En bas : l\'accueil, la bibliothèque, tes récompenses, tes défis et ton profil.',
      'en':
          'At the bottom: home, library, rewards, challenges and your profile.',
    },
    'skipTour': {
      'ar': 'تخطَّ الجولة',
      'fr': 'Passer la visite',
      'en': 'Skip tour',
    },
    'otherSubjects': {
      'ar': 'مواد أخرى حسب المستوى',
      'fr': 'D\'autres matières selon le niveau',
      'en': 'More subjects by level',
    },
    'levelSoon': {
      'ar': 'دروس هذا المستوى قادمة قريبًا.',
      'fr': 'Les leçons de ce niveau arrivent bientôt.',
      'en': 'Lessons for this level are coming soon.',
    },
    // Matière
    'play': {'ar': 'العب', 'fr': 'Jouer', 'en': 'Play'},
    'review': {'ar': 'راجع', 'fr': 'Réviser', 'en': 'Review'},
    'all': {'ar': 'الكل', 'fr': 'Tout', 'en': 'All'},
    'lesson': {'ar': 'الدرس', 'fr': 'La leçon', 'en': 'Lesson'},
    'locked': {
      'ar': 'أكمل الدرس السابق لفتح هذا الدرس.',
      'fr': 'Termine la leçon d\'avant pour ouvrir celle-ci.',
      'en': 'Finish the previous lesson to open this one.',
    },
    'sample': {'ar': 'مثال', 'fr': 'Exemple', 'en': 'Sample'},
    'noCards': {
      'ar': 'لا توجد بطاقات لهذا الدرس بعد.',
      'fr': 'Pas encore de cartes pour cette leçon.',
      'en': 'No cards for this lesson yet.',
    },
    'startSeries': {
      'ar': 'ابدأ السلسلة',
      'fr': 'Commencer la série',
      'en': 'Start the series',
    },
    // Exercices
    'check': {'ar': 'تحقّق', 'fr': 'Vérifier', 'en': 'Check'},
    'goodJob': {
      'ar': 'أحسنت! لَيْث فخور بك',
      'fr': 'Bravo ! Layth est fier de toi',
      'en': 'Well done! Layth is proud of you',
    },
    'notQuite': {
      'ar': 'ليس تمامًا… لنرَ لماذا',
      'fr': 'Pas tout à fait… voyons pourquoi',
      'en': 'Not quite… let\'s see why',
    },
    'explanation': {'ar': 'الشرح', 'fr': 'Explication', 'en': 'Explanation'},
    'rightAnswer': {
      'ar': 'الجواب الصحيح',
      'fr': 'La bonne réponse',
      'en': 'Right answer',
    },
    'gotIt': {'ar': 'فهمت!', 'fr': 'J\'ai compris !', 'en': 'Got it!'},
    'quitTitle': {
      'ar': 'هل تريد التوقف؟',
      'fr': 'Tu veux arrêter ?',
      'en': 'Do you want to stop?',
    },
    'quitText': {
      'ar': 'لن تُحفظ هذه السلسلة.',
      'fr': 'Cette série ne sera pas enregistrée.',
      'en': 'This series won\'t be saved.',
    },
    'stay': {'ar': 'أكمل', 'fr': 'Je continue', 'en': 'Keep going'},
    'quit': {'ar': 'توقّف', 'fr': 'Arrêter', 'en': 'Stop'},
    'tapToFill': {
      'ar': 'اضغط على كلمة لتملأ الفراغ',
      'fr': 'Touche une étiquette pour remplir le trou',
      'en': 'Tap a word to fill the gap',
    },
    'tapInOrder': {
      'ar': 'اضغط على العناصر بالترتيب',
      'fr': 'Touche les étiquettes dans l\'ordre',
      'en': 'Tap the items in order',
    },
    'tapPairs': {
      'ar': 'اضغط على عنصر ثم على ما يناسبه',
      'fr': 'Touche un élément puis celui qui va avec',
      'en': 'Tap an item, then its match',
    },
    // Fin de série
    'seriesDone': {
      'ar': 'أحسنت! أنهيت السلسلة',
      'fr': 'Bravo ! Série terminée',
      'en': 'Well done! Series complete',
    },
    'score': {'ar': 'النتيجة', 'fr': 'Score', 'en': 'Score'},
    'time': {'ar': 'الوقت', 'fr': 'Temps', 'en': 'Time'},
    'xpWon': {'ar': 'الخبرة', 'fr': 'XP', 'en': 'XP'},
    'coinsWon': {'ar': 'القطع', 'fr': 'Pièces', 'en': 'Coins'},
    'newBadge': {
      'ar': 'شارة جديدة!',
      'fr': 'Nouveau badge !',
      'en': 'New badge!',
    },
    'again': {'ar': 'أعد السلسلة', 'fr': 'Rejouer', 'en': 'Play again'},
    'backHome': {'ar': 'العودة', 'fr': 'Retour', 'en': 'Back'},
    'streakTitle': {
      'ar': 'فانوسك يضيء!',
      'fr': 'Ta lanterne brille !',
      'en': 'Your lantern shines!',
    },
    'streakDay1': {
      'ar': 'يوم واحد متتالٍ',
      'fr': '1 jour d\'affilée',
      'en': '1 day in a row',
    },
    'streakDays': {
      'ar': '{n} يوم متتالٍ',
      'fr': '{n} jours d\'affilée',
      'en': '{n} days in a row',
    },
    'streakText': {
      'ar': 'رائع! عد غدًا ليبقى فانوسك مضيئًا.',
      'fr': 'Super ! Reviens demain pour garder ta lanterne allumée.',
      'en': 'Great! Come back tomorrow to keep your lantern lit.',
    },
    // Révision
    'flip': {
      'ar': 'اقلب البطاقة',
      'fr': 'Retourner la carte',
      'en': 'Flip the card',
    },
    'bravo': {'ar': 'أحسنت!', 'fr': 'Bravo !', 'en': 'Well done!'},
    'reviewFinished': {
      'ar': 'أنهيت المراجعة',
      'fr': 'Révision terminée',
      'en': 'Review complete',
    },
    'reviewDone': {
      'ar': 'أحسنت! أنهيت المراجعة',
      'fr': 'Bravo ! Révision terminée',
      'en': 'Well done! Review complete',
    },
    'reviewDoneText': {
      'ar': 'لقد راجعت كل البطاقات',
      'fr': 'Tu as révisé toutes les cartes',
      'en': 'You reviewed all the cards',
    },
    // Récompenses
    'badges': {'ar': 'الشارات', 'fr': 'Badges', 'en': 'Badges'},
    'catDiscovery': {'ar': 'الاكتشاف', 'fr': 'Découverte', 'en': 'Discovery'},
    'catProgress': {'ar': 'التقدّم', 'fr': 'Progrès', 'en': 'Progress'},
    'catPerformance': {
      'ar': 'الأداء',
      'fr': 'Performance',
      'en': 'Performance',
    },
    'catSteady': {'ar': 'المواظبة', 'fr': 'Assiduité', 'en': 'Consistency'},
    // Défis
    'challengesToday': {
      'ar': 'تحديات اليوم',
      'fr': 'Défis du jour',
      'en': 'Today\'s challenges',
    },
    'ch1': {
      'ar': 'أنجز سلسلة واحدة',
      'fr': 'Termine une série',
      'en': 'Finish one series',
    },
    'ch2': {
      'ar': 'احصل على أكثر من 80% في 3 سلاسل',
      'fr': 'Plus de 80 % dans 3 séries',
      'en': 'Over 80% in 3 series',
    },
    'ch3': {
      'ar': 'راجع بطاقات درس واحد',
      'fr': 'Révise les cartes d\'une leçon',
      'en': 'Review one lesson\'s cards',
    },
    'done': {'ar': 'تمّ', 'fr': 'Fait', 'en': 'Done'},
    // Profil
    'changeAvatar': {
      'ar': 'غيّر صورتي',
      'fr': 'Changer mon avatar',
      'en': 'Change avatar',
    },
    'statStreak': {
      'ar': 'أيام متتالية',
      'fr': 'Jours d\'affilée',
      'en': 'Day streak',
    },
    'statLessons': {
      'ar': 'دروس مكتملة',
      'fr': 'Leçons faites',
      'en': 'Lessons done',
    },
    'myLevel': {'ar': 'مستواي', 'fr': 'Mon niveau', 'en': 'My level'},
    'toDiscover': {
      'ar': 'لم يبدأ بعد',
      'fr': 'à découvrir',
      'en': 'to discover',
    },
    'statGrade': {
      'ar': 'المستوى العام',
      'fr': 'Niveau global',
      'en': 'Overall level',
    },
    'statPerfect': {
      'ar': 'سلاسل كاملة',
      'fr': 'Sans-faute',
      'en': 'Perfect series',
    },
    'gradeWord': {'ar': 'النقطة', 'fr': 'Note', 'en': 'Grade'},
    'gVeryGood': {
      'ar': 'إتقان ممتاز',
      'fr': 'Très bonne maîtrise',
      'en': 'Excellent mastery',
    },
    'gGood': {'ar': 'إتقان جيد', 'fr': 'Bonne maîtrise', 'en': 'Good mastery'},
    'gOk': {'ar': 'مُرضٍ', 'fr': 'Satisfaisant', 'en': 'Satisfactory'},
    'gFragile': {'ar': 'غير ثابت بعد', 'fr': 'Fragile', 'en': 'Fragile'},
    'gRework': {
      'ar': 'يحتاج إلى مراجعة',
      'fr': 'À retravailler',
      'en': 'Needs work',
    },
    'weekChange': {
      'ar': 'هذا الأسبوع: {d}',
      'fr': 'Cette semaine : {d}',
      'en': 'This week: {d}',
    },
    'statXp': {'ar': 'نقاط الخبرة', 'fr': 'Points d\'XP', 'en': 'XP points'},
    'statCoins': {'ar': 'قطع نقدية', 'fr': 'Pièces', 'en': 'Coins'},
    'statStars': {'ar': 'نجوم', 'fr': 'Étoiles', 'en': 'Stars'},
    'statBadges': {'ar': 'شارات', 'fr': 'Badges', 'en': 'Badges'},
    'switchChild': {
      'ar': 'تغيير الطفل',
      'fr': 'Changer d\'enfant',
      'en': 'Switch child',
    },
    'whoPlays': {
      'ar': 'من سيتعلّم الآن؟',
      'fr': 'Qui apprend maintenant ?',
      'en': 'Who is learning now?',
    },
    'addChild': {
      'ar': 'إضافة طفل',
      'fr': 'Ajouter un enfant',
      'en': 'Add a child',
    },
    'deleteChild': {
      'ar': 'حذف ملف هذا الطفل',
      'fr': 'Supprimer le profil de cet enfant',
      'en': 'Delete this child\'s profile',
    },
    'deleteChildConfirm': {
      'ar': 'سيتم حذف ملف {name} وكل تقدّمه. هل أنت متأكد؟',
      'fr': 'Le profil de {name} et toute sa progression seront effacés. Vous confirmez ?',
      'en': '{name}\'s profile and all progress will be erased. Are you sure?',
    },
    'parentsSpace': {
      'ar': 'فضاء الأولياء',
      'fr': 'Espace parents',
      'en': 'Parents\' area',
    },
    'replayTour': {
      'ar': 'أعد الجولة التعريفية',
      'fr': 'Revoir la visite guidée',
      'en': 'Replay the tour',
    },
    'appLanguage': {
      'ar': 'لغة التطبيق',
      'fr': 'Langue de l\'application',
      'en': 'App language',
    },
    // Parents
    'gateTitle': {
      'ar': 'للأولياء فقط',
      'fr': 'Réservé aux parents',
      'en': 'Parents only',
    },
    'gateQuestion': {
      'ar': 'كم يساوي {a} × {b}؟',
      'fr': 'Combien font {a} × {b} ?',
      'en': 'What is {a} × {b}?',
    },
    'gateWrong': {
      'ar': 'جواب خاطئ، حاول مرة أخرى.',
      'fr': 'Mauvaise réponse, réessaie.',
      'en': 'Wrong answer, try again.',
    },
    'followChild': {
      'ar': 'متابعة طفلك',
      'fr': 'Suivi de votre enfant',
      'en': 'Your child\'s progress',
    },
    'thisWeek': {'ar': 'هذا الأسبوع', 'fr': 'Cette semaine', 'en': 'This week'},
    'activeDays': {
      'ar': 'أيام نشاط',
      'fr': 'Jours actifs',
      'en': 'Active days',
    },
    'activities': {
      'ar': 'أنشطة منجزة',
      'fr': 'Activités faites',
      'en': 'Activities',
    },
    'minutes': {'ar': 'دقائق', 'fr': 'Minutes', 'en': 'Minutes'},
    'bySubject': {
      'ar': 'المتابعة حسب المادة',
      'fr': 'Suivi par matière',
      'en': 'By subject',
    },
    'notStarted': {
      'ar': 'لم يبدأ بعد',
      'fr': 'Pas encore commencé',
      'en': 'Not started yet',
    },
    'lessonsOf': {
      'ar': '{a} من {b} دروس',
      'fr': '{a} sur {b} leçons faites',
      'en': '{a} of {b} lessons',
    },
    'avgScore': {
      'ar': 'المعدل {n}%',
      'fr': 'Moyenne {n} %',
      'en': 'Average {n}%',
    },
    'settings': {'ar': 'الإعدادات', 'fr': 'Réglages', 'en': 'Settings'},
    'changeLevel': {
      'ar': 'تغيير المستوى',
      'fr': 'Changer de niveau',
      'en': 'Change level',
    },
    'resetProgress': {
      'ar': 'مسح التقدّم',
      'fr': 'Effacer la progression',
      'en': 'Reset progress',
    },
    'resetConfirm': {
      'ar': 'سيتم حذف كل تقدّم هذا الطفل ونقاطه. هل أنت متأكد؟',
      'fr': 'Toute la progression et les points de cet enfant seront effacés. Vous confirmez ?',
      'en': 'All of this child\'s progress and points will be erased. Are you sure?',
    },
    'reminders': {
      'ar': 'تذكيرات يومية',
      'fr': 'Rappels quotidiens',
      'en': 'Daily reminders',
    },
    'remindersHint': {
      'ar': 'إشعار لطيف يذكّر طفلك بالتعلّم.',
      'fr': 'Une notification douce pour penser à apprendre.',
      'en': 'A gentle notification to remember to learn.',
    },
    'dictation': {'ar': 'إملاء', 'fr': 'Dictée', 'en': 'Dictation'},
    'courseSummary': {
      'ar': 'ملخص الدروس، يُقرأ في التطبيق',
      'fr': 'Résumé de cours, à lire dans l\'app',
      'en': 'Course summary, read in the app',
    },
    'rereadText': {
      'ar': 'إعادة قراءة النص',
      'fr': 'Relire le texte',
      'en': 'Read the text again',
    },
    'reminderTime': {
      'ar': 'وقت التذكير',
      'fr': 'Heure du rappel',
      'en': 'Reminder time',
    },
    'reminderTitle': {
      'ar': 'حان وقت فانوسي!',
      'fr': 'C\'est l\'heure de Fanoosi !',
      'en': 'Time for Fanoosi!',
    },
    'reminderBody': {
      'ar': 'ليث ينتظرك لنُضيء الفانوس معًا.',
      'fr': 'Layth t\'attend pour allumer ta lanterne.',
      'en': 'Layth is waiting to light your lantern.',
    },
    'remindersOff': {
      'ar': 'الإشعارات غير متوفّرة بعد في هذه النسخة.',
      'fr': 'Les notifications ne sont pas encore disponibles dans cette version.',
      'en': 'Notifications are not available in this version yet.',
    },
    'remindersDenied': {
      'ar': 'لم يُسمح بالإشعارات. يمكنك تفعيلها من إعدادات الهاتف.',
      'fr': 'Les notifications ont été refusées. Vous pouvez les autoriser dans les réglages du téléphone.',
      'en': 'Notifications were denied. You can allow them in the phone settings.',
    },
    'cancel': {'ar': 'إلغاء', 'fr': 'Annuler', 'en': 'Cancel'},
    'confirm': {'ar': 'تأكيد', 'fr': 'Confirmer', 'en': 'Confirm'},
  };

  static String t(String key, String lang, [Map<String, Object>? args]) {
    var s = _s[key]?[lang] ?? _s[key]?['fr'] ?? key;
    args?.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    return s;
  }

  static const weekdays = {
    'ar': [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ],
    'fr': ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
    'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  };
}
