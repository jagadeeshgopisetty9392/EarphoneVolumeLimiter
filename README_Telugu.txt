Earphone Volume Limiter
=======================

ఇయర్‌ఫోన్స్ కనెక్ట్ చేసినప్పుడు మాత్రమే వాల్యూమ్ లిమిట్ దాటకుండా ఆపుతుంది.
ల్యాప్‌టాప్ స్పీకర్స్‌కి ఏ లిమిట్ ఉండదు.

ఫైల్స్
-----
Start.bat            - ఇన్‌స్టాల్ చేసి స్టార్ట్ చేస్తుంది (ఒక్కసారి డబుల్ క్లిక్ చాలు)
Stop.bat             - ఇప్పుడు ఆపేస్తుంది (మళ్ళీ ల్యాప్‌టాప్ ఆన్ అయినప్పుడు స్టార్ట్ అవుతుంది)
Uninstall.bat        - పూర్తిగా తీసేస్తుంది
EarphoneLimiter.ps1  - అసలు ప్రోగ్రామ్ (దీన్ని డైరెక్ట్‌గా ఓపెన్ చేయొద్దు)

అన్ని ఫైల్స్ ఒకే ఫోల్డర్‌లో ఉండాలి.

ఎలా వాడాలి
----------
1. Start.bat మీద డబుల్ క్లిక్ చేయండి.
2. టాస్క్‌బార్‌లో హెడ్‌ఫోన్ ఐకాన్ వస్తుంది.
   ఆకుపచ్చ = ON, బూడిద రంగు + ఎర్ర గీత = OFF
3. ఐకాన్ మీద క్లిక్ చేస్తే, లేదా Ctrl+Alt+H నొక్కితే ON/OFF అవుతుంది.
4. ఐకాన్ మీద రైట్ క్లిక్ చేస్తే ఆప్షన్స్:
   - Max volume          : 10% నుంచి 100% వరకు లిమిట్
   - Night mode          : రాత్రి 10 నుంచి ఉదయం 6 వరకు లిమిట్ ఇంకా తక్కువ
   - Break reminder      : ఇన్ని నిమిషాలకు ఒకసారి చెవులకు బ్రేక్ తీసుకోమని గుర్తు
   - Show notifications  : ఇయర్‌ఫోన్స్ కనెక్ట్ అయినప్పుడు వచ్చే మెసేజ్ ఆన్/ఆఫ్
   - Start with Windows  : ల్యాప్‌టాప్ ఆన్ అవ్వగానే ఆటోమేటిక్ స్టార్ట్ ఆన్/ఆఫ్
   - Open Sound settings
   - Exit

మీ సెట్టింగ్స్ రీస్టార్ట్ అయినా గుర్తుంటాయి.
కొత్త వెర్షన్ వస్తే, మళ్ళీ Start.bat డబుల్ క్లిక్ చేస్తే చాలు.

ఐకాన్ కనిపించకపోతే: టాస్క్‌బార్‌లో ^ బాణం మీద క్లిక్ చేసి, ఐకాన్‌ని టాస్క్‌బార్ మీదకు లాగండి.

ఇయర్‌ఫోన్స్ పెట్టినా లిమిట్ పనిచేయకపోతే: మీ ఇయర్‌ఫోన్స్ పేరులో "Speaker" అనే పదం ఉండొచ్చు.
రైట్ క్లిక్ మెనూ పైన డివైస్ పేరు కనిపిస్తుంది. EarphoneLimiter.ps1 లో
$SPEAKER_WORD = "Speaker" అనే లైన్ మార్చి, మళ్ళీ Start.bat రన్ చేయండి.

------------------------------------------------------------
English
-------
Start.bat      : install / update and start (double-click once)
Stop.bat       : stop now (it starts again with Windows)
Uninstall.bat  : remove everything
Click the headphone icon or press Ctrl+Alt+H to turn the limiter ON/OFF.
Right-click the icon for: Max volume, Night mode, Break reminder,
notifications, Start with Windows, Sound settings, Exit.
