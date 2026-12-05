import 'package:flutter/material.dart';

part 'app_translations.dart';
part 'app_translations_de_zh.dart';

enum AppLanguage {
  english('en', 'English'),
  hungarian('hu', 'Hungarian'),
  french('fr', 'French'),
  czech('cs', 'Czech'),
  german('de', 'German'),
  chinese('zh', 'Simplified Chinese');

  const AppLanguage(this.code, this.label);
  final String code;
  final String label;
  Locale get locale => Locale(code);
}

const welcomeMessage = 'You are using CHECKLIST version {version} '
    '(build {build}).\n\nDesigned by Ákos Nemes using Codex AI.';

const _hungarian = <String, String>{
  "Redesigned Blue milk and engraved its reminder clock.":
      "Megújult a Blue milk téma, az emlékeztető órája pedig vésett számokat kapott.",
  "calendar view": "naptárnézet",
  "week": "hét",
  "month": "hónap",
  "years": "évek",
  "previous week": "előző hét",
  "next week": "következő hét",
  "previous year": "előző év",
  "next year": "következő év",
  "Added calendar views and refined the Cyberpunk theme.":
      "Új naptárnézetek és finomított Cyberpunk téma.",
  "calendar": "naptár",
  "add new checklist": "új lista hozzáadása",
  "open it": "megnyitás",
  "Added a calendar for checklists and reminders.":
      "Naptárat adtam a listákhoz és az emlékeztetőkhöz.",
  "Fixed asterisks in Notes and updated the app icon.":
      "Javítottam a csillagok kezelését a jegyzetekben és frissítettem az alkalmazás ikonját.",
  "Notes now saves pending edits when you leave the app.":
      "Az alkalmazás elhagyásakor a jegyzetek függő módosításai mentésre kerülnek.",
  'Renamed Milk to Blue milk and refreshed its controls and sidebar.':
      'A Milk új neve Blue milk, és megújultak a gombjai és az oldalsávja.',
  'Updated the font credits.': 'Frissültek a betűtípusok szerzői adatai.',
  'Reminder saved. Allow notifications in iPhone Settings to receive it.':
      'Az emlékeztető mentve. Engedélyezd az értesítéseket az iPhone beállításaiban.',
  'Reminder saved, but the notification could not be scheduled.':
      'Az emlékeztető mentve, de az értesítést nem sikerült ütemezni.',
  "Redesigned Milk with matte surfaces, Manrope and lavender accents.":
      "A Milk matt felületekkel, Manrope betűtípussal és levendulaszínű kiemelésekkel újult meg.",
  "Added new fonts and pixel buttons to SV.":
      "Az SV új betűtípusokat és pixelgombokat kapott.",
  "Refined Cyberpunk’s TV noise.": "Finomodott a Cyberpunk tévézaja.",
  "Added Milk formatting glow and spaced out its popups.":
      "A Milk aktív formázógombjai világítanak, az ablakok pedig tágasabbak.",
  "Renamed Pastel to Milk and softened its surfaces.":
      "A Pastel új neve Milk, lágyabb felületekkel.",
  "Added the SV theme.": "Új SV téma.",
  "Updated the font credits and added sources.":
      "Frissültek a betűtípusok kreditjei és forrásai.",
  "font source · Google Fonts": "betűtípus forrása · Google Fonts",
  "Added a blue focus glow and animated grain to Cyberpunk.":
      "Kék fókuszfény és mozgó szemcsézettség a Cyberpunk témában.",
  "Updated the Cyberpunk reminder calendar.":
      "Frissült a Cyberpunk emlékeztetőnaptára.",
  "Settings now closes with the sidebar.":
      "Az oldalsáv bezárásakor a Beállítások is bezárul.",
  "{font} font design for {theme}":
      "{font} betűtípus tervezése a(z) {theme} témához",
  "Improved Pastel contrast and updated the 0.5.7 app icon.":
      "Javult a Pastel téma kontrasztja, és frissült a 0.5.7-es alkalmazásikon.",
  "Refined sidebar Settings and added roomier Pastel calendar and priority controls.":
      "Finomodott az oldalsáv beállításainak megjelenése, a Pastel naptára és prioritásgombjai pedig több helyet kaptak.",
  "Pastel progress has a recessed track and a raised green fill.":
      "A Pastel folyamatjelző süllyesztett vájatot és kiemelkedő zöld kitöltést kapott.",
  "Aligned task checkboxes and refined the Pastel, Pixel and Cyberpunk controls.":
      "A feladatok jelölőnégyzetei a szöveghez igazodnak, a Pastel, Pixel és Cyberpunk vezérlői finomodtak.",
  "Pastel uses soft raised and recessed surfaces with inward button motion.":
      "A Pastel lágyan kiemelkedő és süllyesztett felületeket kapott, a gombok lenyomáskor besüllyednek.",
  "The Notes camera orients sideways photos for text recognition.":
      "A Jegyzetek kamerája a szövegfelismeréshez elforgatja a fekvő helyzetben készült képeket.",
  "Pixel adds pixel-art formatting, category and photo icons.":
      "A Pixel témában a formázás, a kategória és a fénykép ikonjai pixelgrafikát kaptak.",
  "Task controls align with their rows, with refined Cyberpunk, Pixel and Pastel styling.":
      "A feladatok vezérlői a sorokhoz igazodnak, a Cyberpunk, Pixel és Pastel megjelenése finomodott.",
  "Updated the launcher icon to show version 0.5.6.":
      "Az alkalmazásikonon most a 0.5.6-os verzió látható.",
  "- note": "- jegyzet",
  "Added a task menu action to unlink notes.":
      "A feladatmenüből leválaszthatók a jegyzetek.",
  "Pixel and Cyberpunk have new control and background effects.":
      "A Pixel és a Cyberpunk új gomb- és háttéreffekteket kapott.",
  "Pastel has rounded, softly raised surfaces and new fonts.":
      "A Pastel lekerekített, finoman kiemelt felületeket és új betűtípusokat kapott.",
  "Cyberpunk has layered popups, fine grain and softly glowing edges.":
      "A Cyberpunk felugró ablakai rétegenként nyílnak meg, a felületek finoman szemcsézettek, a szélek pedig lágyan világítanak.",
  "Cyberpunk has glowing blue borders and Pastel has raised panels and Nunito text.":
      "A Cyberpunk keretei kéken világítanak, a Pastel kiemelt paneleket és Nunito betűtípust kapott.",
  "Cyberpunk adds a blue cut-corner new-note button.":
      "A Cyberpunk új jegyzet gombja kék színt és levágott sarkot kapott.",
  "Cyberpunk progress glows on the yellow fill.":
      "A Cyberpunk folyamatjelző sárga része világít.",
  "Theme backgrounds reach the system bars, and the launcher icon is updated.":
      "A témák háttere a rendszersávok mögé ér, és megújult az alkalmazásikon.",
  "Cyberpunk opens directly and adds neon progress and priority controls.":
      "A Cyberpunk azonnal elindul, és világító folyamatjelzőt és prioritásgombokat kapott.",
  "Reduced top spacing and removed the Glass theme.":
      "Csökkent a felső térköz, a Glass téma megszűnt.",
  "Moved the website globe beside the Notes formatting controls.":
      "A webhelyek földgömbje a jegyzetformázó gombok mellé került.",
  "Added the Cyberpunk theme.": "Új Cyberpunk téma.",
  "Added rolling credits in About and updated the launcher icon.":
      "A Névjegy gördülő stáblistát kapott, és megújult az alkalmazásikon.",
  "designed by {name}": "tervezte: {name}",
  "credits": "stáblista",
  "design": "tervezés",
  "development": "fejlesztés",
  "Notes extend to the status bar and use a solid writing surface.":
      "A Jegyzetek háttere az állapotsávig ér, az írófelület pedig egyszínű.",
  "Pixel has CRT noise and theme changes draw from bottom to top.":
      "A Pixel témában megjelenik a CRT-zaj, témaváltáskor az elemek alulról felfelé rajzolódnak ki.",
  "The version fades out when Settings opens.":
      "A Beállítások megnyitásakor a verziószám elhalványul.",
  "Added the Pixel and Glass themes.": "Új Pixel és Glass témák.",
  "Added separate colour customisation for each theme.":
      "A témák színei külön-külön testreszabhatók.",
  "customise": "testreszabás",
  "customise colours": "színek testreszabása",
  "reset colours": "színek visszaállítása",
  "app background": "alkalmazás háttere",
  "panels and fields": "panelek és mezők",
  "sidebar": "oldalsáv",
  "text": "szöveg",
  "buttons": "gombok",
  "borders": "keretek",
  "checklist accent": "ellenőrzőlista kiemelése",
  "notes accent": "jegyzetek kiemelése",
  "note links": "jegyzethivatkozások",
  "low priority": "alacsony prioritás",
  "medium priority": "közepes prioritás",
  "high priority": "magas prioritás",
  "hue": "árnyalat",
  "saturation": "telítettség",
  "value": "fényesség",
  "could not save theme colours": "Nem sikerült menteni a téma színeit.",
  'Gave Black Metal blood-red controls and a faster steel glint.':
      'A Black Metal vérvörös gombokat és gyorsabb fémes felvillanást kapott.',
  'Added Black Metal with distressed panels and a soft moving shine.':
      'Az új Black Metal témában koptatott panelek és finoman mozgó fények jelennek meg.',
  'Renamed Goth to Copper and removed the circular artwork.':
      'A Goth téma új neve Copper, a kör alakú díszítés eltűnt.',
  'Photo imports preserve detected bold, italic, and underlined text.':
      'A fényképek importálása megőrzi a felismert félkövér, dőlt és aláhúzott szöveget.',
  'The launcher icon lettering is centred.':
      'Az alkalmazásikon felirata középre került.',
  'German': 'Német',
  'Simplified Chinese': 'Egyszerűsített kínai',
  'website links': 'webhelyhivatkozások',
  'no website links yet': 'még nincsenek webhelyhivatkozások',
  'loading preview…': 'előnézet betöltése…',
  'preview unavailable': 'az előnézet nem érhető el',
  'Popup frames draw in before their contents fade in.':
      'Az ablakok kerete a tartalom megjelenése előtt rajzolódik ki.',
  'Linked notes show formatting and open hyperlinks.':
      'A csatolt jegyzetekben látható a formázás, a hivatkozások megnyithatók.',
  'Saved note links can be browsed with website screenshots.':
      'A jegyzetek hivatkozásai webhely-előnézetekkel böngészhetők.',
  'German and Simplified Chinese are available.':
      'A német és az egyszerűsített kínai elérhető.',
  '+ note': '+ jegyzet',
  'Add a cover image': 'Borítókép hozzáadása',
  'Backup exported successfully.': 'A biztonsági mentés elkészült.',
  'Backup imported successfully.': 'A biztonsági mentés importálva.',
  'Boi': 'Boi',
  'Cancel': 'Mégse',
  'CHECKLIST': 'CHECKLIST',
  'Checklist name': 'Lista neve',
  'Delete': 'Törlés',
  'Delete checklist?': 'Törlöd a listát?',
  'Edit task': 'Feladat szerkesztése',
  'English': 'Angol',
  'Hungarian': 'Magyar',
  'Makers: Ákos Nemes · Codex AI': 'Készítők: Ákos Nemes · Codex AI',
  'NOTES': 'NOTES',
  'Pastel': 'Pastel',
  'Pencil': 'Pencil',
  'Remove cover image': 'Borítókép eltávolítása',
  'Rename checklist': 'Lista átnevezése',
  'Set priority': 'Prioritás beállítása',
  'Task details': 'Feladat részletei',
  'Task options': 'Feladat beállításai',
  'This cover image is no longer available.':
      'Ez a borítókép már nem érhető el.',
  'Try again': 'Újra',
  'YOUR CHECKLISTS': 'LISTÁID',
  'YOUR NOTES': 'JEGYZETEID',
  'Your checklists could not be loaded.': 'A listákat nem sikerült betölteni.',
  'about': 'névjegy',
  'add a task…': 'feladat hozzáadása…',
  'add a task…  (enter to add · shift+enter for a new line)':
      'feladat hozzáadása…  (Enter: hozzáadás · Shift+Enter: új sor)',
  'add picture': 'kép hozzáadása',
  'add text from a picture': 'szöveg hozzáadása képről',
  'a–z': 'a–z',
  'backup': 'biztonsági mentés',
  'bold': 'félkövér',
  'browse': 'tallózás',
  'build': 'build',
  'camera': 'kamera',
  'cancel': 'mégse',
  'category': 'kategória',
  'category name': 'kategória neve',
  'category settings': 'kategóriabeállítások',
  'category · a–z': 'kategória · a–z',
  'change category': 'kategória módosítása',
  'change reminder': 'emlékeztető módosítása',
  'checklist name': 'lista neve',
  'checklist options': 'lista beállításai',
  'choose a checklist': 'válassz egy listát',
  'choose your cover': 'válassz borítóképet',
  'close': 'bezárás',
  'close settings': 'beállítások bezárása',
  'colour': 'szín',
  'continue': 'tovább',
  'create': 'létrehozás',
  'current': 'jelenlegi',
  'date · newest': 'dátum · legújabb',
  'date · oldest': 'dátum · legrégebbi',
  'delete': 'törlés',
  'delete note?': 'Törlöd a jegyzetet?',
  'done': 'kész',
  'drag to move • pinch or scroll to zoom':
      'húzd a mozgatáshoz • csippents vagy görgess a nagyításhoz',
  'edit': 'szerkesztés',
  'edit category': 'kategória szerkesztése',
  'empty note': 'üres jegyzet',
  'export': 'exportálás',
  'export data': 'adatok exportálása',
  'features': 'funkciók',
  'high': 'magas',
  'implemented changes': 'megvalósított változtatások',
  'import': 'importálás',
  'import / export': 'importálás / exportálás',
  'import data': 'adatok importálása',
  'italic': 'dőlt',
  'language': 'nyelv',
  'link a note': 'jegyzet csatolása',
  'link detected': 'hivatkozás észlelve',
  'low': 'alacsony',
  'make a note': 'jegyzet készítése',
  'medium': 'közepes',
  'maximize or restore': 'maximalizálás vagy visszaállítás',
  'minimize': 'minimalizálás',
  'new': 'új',
  'new category': 'új kategória',
  'new checklist': 'új lista',
  'new note': 'új jegyzet',
  'no categories yet': 'még nincs kategória',
  'no category': 'nincs kategória',
  'no notes yet': 'még nincs jegyzet',
  'note name': 'jegyzet neve',
  'note options': 'jegyzet beállításai',
  'open menu': 'menü megnyitása',
  'open settings': 'beállítások megnyitása',
  'past reminder': 'elmúlt emlékeztető',
  'priority · high first': 'prioritás · magas elöl',
  'QR link detected': 'QR-hivatkozás észlelve',
  'read less': 'kevesebb',
  'read more': 'tovább',
  'reminder': 'emlékeztető',
  'remove': 'eltávolítás',
  'remove category': 'kategória eltávolítása',
  'rename': 'átnevezés',
  'rename note': 'jegyzet átnevezése',
  'save': 'mentés',
  'settings': 'beállítások',
  'set reminder': 'emlékeztető beállítása',
  'sort checklists': 'listák rendezése',
  'sort notes': 'jegyzetek rendezése',
  'start writing…': 'kezdj írni…',
  'switch to back camera': 'váltás a hátlapi kamerára',
  'switch to front camera': 'váltás az előlapi kamerára',
  'take a photo': 'fénykép készítése',
  'take photo': 'fénykép készítése',
  'themes': 'témák',
  'this note is empty': 'ez a jegyzet üres',
  'underline': 'aláhúzott',
  'upcoming reminder': 'közelgő emlékeztető',
  'use crop': 'kivágás használata',
  'welcome to CHECKLIST': 'üdv a CHECKLIST alkalmazásban',
  'your list starts here': 'a listád itt kezdődik',
  'Added animated checklist progress and sidebar entry transitions.':
      'Animált lista-előrehaladás és oldalsávi átmenetek.',
  'Added Hungarian language support across the interface.':
      'Magyar nyelvi támogatás az egész felületen.',
  'Added portable checklist and note import/export.':
      'Hordozható lista- és jegyzetimportálás/exportálás.',
  'Improved the task checkmark touch target.':
      'Nagyobb és könnyebben érinthető feladatjelölő.',
  'Moved 140 ms task reordering onto the text area only.':
      'A 140 ms-os feladatrendezés csak a szövegterületen működik.',
  'Made the sticky-note icon open linked notes after a blue-to-purple cue.':
      'A cetliikon kékből lilára vált, majd megnyitja a csatolt jegyzetet.',
  'Added dedicated high, medium, and low priority colours to Pastel.':
      'A Pastel téma külön magas, közepes és alacsony prioritásszíneket kapott.',
  'Aligned the sidebar mode checkmark with its wordmark.':
      'Az oldalsáv módjelölő pipája a felirathoz igazodik.',
  'Moved linked-note icons below their task checkboxes.':
      'A csatolt jegyzet ikonja a feladat jelölőnégyzete alá került.',
  'Added dedicated Pencil priority colours.':
      'A Pencil téma külön prioritásszíneket kapott.',
  'Made note formatting render bold, italic, and underlined text.':
      'A jegyzetformázás félkövér, dőlt és aláhúzott szöveget jelenít meg.',
  'Added a borderless selection toolbar with editing and formatting actions.':
      'Keret nélküli kijelölési eszköztár került be szerkesztési és formázási műveletekkel.',
  'Kept bottom controls above Android system navigation bars.':
      'Az alsó vezérlők az Android rendszernavigációs sávja fölött maradnak.',
  'Aligned linked-task checkboxes with every other task checkbox.':
      'A csatolt jegyzetes feladatok jelölőnégyzetei a többihez igazodnak.',
  'Made Notes leave edit mode when tapping outside the editor.':
      'A Jegyzetek kilép a szerkesztési módból, ha a szerkesztőn kívülre koppintasz.',
  'Changed the rename-note window to pale pastel blue.':
      'A jegyzetátnevező ablak halvány pasztellkék lett.',
  'Updated the Android launcher icon with the new safe CHECKLIST logo.':
      'Az Android indítóikon az új, biztonságos CHECKLIST logót használja.',
  'Extended app backgrounds behind gesture navigation while keeping controls safe.':
      'Az alkalmazás háttere a gesztusnavigáció mögé is kinyúlik, a vezérlők pedig biztonságos helyen maradnak.',
  'Removed the white strip beneath the sidebar at the gesture navigation area.':
      'Eltűnt az oldalsáv alatti fehér csík a gesztusnavigáció területéről.',
  'Notes open links in the default browser or an installed app.':
      'A jegyzetek az alapértelmezett böngészőben vagy egy telepített alkalmazásban nyitják meg a hivatkozásokat.',
  'Website addresses recognised in photos become tappable links.':
      'A fotókon felismert webcímek megnyitható hivatkozásokká válnak.',
  'Could not open that link.': 'Nem sikerült megnyitni a hivatkozást.',
  'open linked note': 'csatolt jegyzet megnyitása',
  'French': 'Francia',
  'Czech': 'Cseh',
  'create a note from the sidebar': 'hozz létre jegyzetet az oldalsávból',
  'reminder time': 'emlékeztető időpontja',
  'No text was found in that image.': 'A képen nem található szöveg.',
  'Text added to your note.': 'A szöveg bekerült a jegyzetbe.',
  'Could not recognise that image.':
      'A képen lévő szöveget nem sikerült felismerni.',
  'Photo text is available on Android.': 'A képfelismerés Androidon érhető el.',
  'Could not save language setting:':
      'A nyelvi beállítást nem sikerült menteni:',
  'Could not save the theme setting:': 'A témát nem sikerült menteni:',
  'Could not add that image:': 'A képet nem sikerült hozzáadni:',
  'Could not take that photo:': 'A fényképet nem sikerült elkészíteni:',
  'Could not load your checklists:': 'A listákat nem sikerült betölteni:',
  'Cover updated, but the old image could not be removed.':
      'A borító frissült. A korábbi képet nem sikerült eltávolítani.',
  'No camera is available.': 'Nem érhető el kamera.',
  'No picture picker is available.': 'Nem érhető el képválasztó.',
  'Another image is already being processed.':
      'Egy másik kép feldolgozása folyamatban van.',
  'Choose a picture or take a photo.':
      'Válassz egy képet vagy készíts fényképet.',
  'The selected image could not be opened.':
      'A kiválasztott képet nem sikerült megnyitni.',
  'The selected picture could not be opened.':
      'A kiválasztott képet nem sikerült megnyitni.',
  'The selected image is no longer available.':
      'A kiválasztott kép már nem érhető el.',
  'The selected image is empty.': 'A kiválasztott kép üres.',
  'The image is empty.': 'A kép üres.',
  'The camera photo could not be opened.':
      'A fényképet nem sikerült megnyitni.',
  'The camera photo is no longer available.': 'A fénykép már nem érhető el.',
  'The image import was interrupted.': 'A kép importálása megszakadt.',
  'Choose an image smaller than 40 MB.': 'Válassz 40 MB-nál kisebb képet.',
  'The selected image format could not be read.':
      'A kiválasztott kép formátuma nem olvasható.',
  'The offline image reader could not start.':
      'Az offline képfelismerést nem sikerült elindítani.',
  'Could not turn that image into text.':
      'A képet nem sikerült szöveggé alakítani.',
  'Camera permission is needed to take a cover photo.':
      'A borítóképhez engedélyezd a kamera használatát.',
  'Camera permission is needed to take a photo.':
      'A fénykép készítéséhez engedélyezd a kamera használatát.',
  'The camera could not be opened.': 'A kamerát nem sikerült megnyitni.',
  'The crop is not ready.': 'A kivágás még nincs készen.',
  'The crop could not be saved.': 'A kivágást nem sikerült menteni.',
  'The backup file is empty.': 'A biztonsági mentés fájlja üres.',
  'This is not a supported CHECKLIST backup.':
      'Ez a CHECKLIST biztonsági mentés nem támogatott.',
  '{date}  ·  {done}/{tasks} done': '{date}  ·  {done}/{tasks} kész',
  '{date}  ·  {tasks} task  ·  {done} completed':
      '{date}  ·  {tasks} feladat  ·  {done} kész',
  '{date}  ·  {tasks} tasks  ·  {done} completed':
      '{date}  ·  {tasks} feladat  ·  {done} kész',
  '“{name}” will be removed.': 'A(z) „{name}” jegyzet törölve lesz.',
  '“{name}” and its tasks will be removed.':
      'A(z) „{name}” lista és feladatai törölve lesznek.',
  'Replace this installation with {checklists} checklist(s) and {notes} note(s)?':
      'Lecseréled a telepítés adatait {checklists} listára és {notes} jegyzetre?',
  welcomeMessage: 'A használt alkalmazás: CHECKLIST version {version} '
      '(build {build}).\n\nTervezte: Ákos Nemes a Codex AI használatával.',
  'Selected checklist and note content now fades in from top to bottom.':
      'A kiválasztott listák és jegyzetek tartalma felülről lefelé jelenik meg.',
  'Updated dropdown frames and Pastel note selection and links.':
      'Frissültek a legördülő menük keretei, valamint a Pastel téma jegyzetkijelölései és hivatkozásai.',
  'Note formatting can be combined and toggled from the right side of the category row.':
      'A jegyzetformázás kombinálható és a kategóriasor jobb oldalán kapcsolható.',
  'Settings text lights up when pressed, and French and Czech are available.':
      'A beállítások feliratai megnyomáskor felvillannak, és elérhető a francia és a cseh nyelv.',
  'Could not clean up the cover image:':
      'A borítóképet nem sikerült eltávolítani:',
  'Could not export your data:': 'Az adatokat nem sikerült exportálni:',
  'Could not import that backup:':
      'A biztonsági mentést nem sikerült importálni:',
  'Could not recognise that image:': 'A képet nem sikerült felismerni:',
  'Could not remember that note:': 'A jegyzetet nem sikerült megjegyezni:',
  'Could not remember that selection:':
      'A kijelölést nem sikerült megjegyezni:',
  'Could not save changes:': 'A módosításokat nem sikerült menteni:',
  'Could not save note categories:':
      'A jegyzetkategóriákat nem sikerült menteni:',
  'Could not save the heart animation:':
      'A szívanimációt nem sikerült menteni:',
  'Could not save the note sort order:':
      'A jegyzetrendezést nem sikerült menteni:',
  'Could not save the sort order:': 'A rendezést nem sikerült menteni:',
  'Could not save your notes:': 'A jegyzeteket nem sikerült menteni:',
};

const _calendarTranslations =
    <String, (String, String, String, String, String)>{
  'donate': ('adományozás', 'faire un don', 'přispět', 'spenden', '捐赠'),
  'Open Ko-fi in browser': (
    'Ko-fi megnyitása böngészőben',
    'Ouvrir Ko-fi dans le navigateur',
    'Otevřít Ko-fi v prohlížeči',
    'Ko-fi im Browser öffnen',
    '在浏览器中打开 Ko-fi',
  ),
  'Framed the Donate page and added the Ko-fi logo and email link.': (
    'Az Adományozás oldal keretet, Ko-fi-logót és e-mail-hivatkozást kapott.',
    'La page de dons a reçu un cadre, le logo Ko-fi et un lien e-mail.',
    'Stránka pro dary dostala rámeček, logo Ko-fi a odkaz na e-mail.',
    'Die Spendenseite hat einen Rahmen, das Ko-fi-Logo und einen E-Mail-Link erhalten.',
    '为捐赠页面添加了边框、Ko-fi 标志和电子邮件链接。',
  ),
  'Added a Donate page in Settings with a secure Ko-fi widget.': (
    'A Beállításokban új Adományozás oldal található, biztonságos Ko-fi modullal.',
    'Une page de dons avec un module Ko-fi sécurisé a été ajoutée aux paramètres.',
    'V nastavení přibyla stránka pro dary se zabezpečeným panelem Ko-fi.',
    'In den Einstellungen gibt es eine Spendenseite mit einem sicheren Ko-fi-Widget.',
    '设置中新增了捐赠页面，内嵌安全的 Ko-fi 小组件。',
  ),
  'week {number}': (
    '{number}. hét',
    'semaine {number}',
    '{number}. týden',
    'KW {number}',
    '第{number}周'
  ),
  'Started weekly calendars on Monday and added week numbers to calendars and reminders.':
      (
    'A heti naptár hétfővel kezdődik, és a naptárban, valamint az emlékeztetőknél megjelenik a hét száma.',
    'La semaine commence le lundi. Les numéros de semaine figurent dans le calendrier et les rappels.',
    'Týden začíná v pondělí a čísla týdnů se zobrazují v kalendáři i v připomínkách.',
    'Die Woche beginnt am Montag. Kalender und Erinnerungen zeigen Kalenderwochen an.',
    '周视图从星期一开始，日历和提醒日期选择器会显示周数。',
  ),
  'Softened the Cyberpunk backdrop and refined Scribble Valley hills, rows and water.':
      (
    'Visszafogottabb lett a Cyberpunk háttere, és finomodtak a Scribble Valley dombjai, sorai és vízeffektusa.',
    'Le fond de Cyberpunk a été adouci, et les collines, les lignes et l’eau de Scribble Valley ont été retravaillées.',
    'Pozadí Cyberpunku je jemnější a motiv Scribble Valley má upravené kopce, řádky a vodu.',
    'Der Cyberpunk-Hintergrund ist dezenter. Hügel, Zeilen und Wasser in Scribble Valley wurden überarbeitet.',
    '淡化了 Cyberpunk 的背景，并改进了 Scribble Valley 的山丘、列表行和水面效果。',
  ),
  'Calendar days highlight by theme, with a vertical week view, entry notes and optional alarms.':
      (
    'A naptár témához illő kiemelést, függőleges heti nézetet, jegyzeteket és választható riasztásokat kapott.',
    'Le calendrier affiche des jours mis en valeur selon le thème, une semaine verticale, des notes et des alarmes facultatives.',
    'Kalendář má zvýraznění podle motivu, svislý týdenní přehled, poznámky a volitelné budíky.',
    'Der Kalender bietet farblich passende Tagesmarkierungen, eine vertikale Wochenansicht, Notizen und optionale Alarme.',
    '日历新增主题高亮、纵向周视图、条目备注和可选闹钟。',
  ),
  'note': ('jegyzet', 'note', 'poznámka', 'Notiz', '备注'),
  'set time': (
    'idő beállítása',
    'régler l’heure',
    'nastavit čas',
    'Uhrzeit einstellen',
    '设置时间'
  ),
  'clear time': (
    'idő törlése',
    'effacer l’heure',
    'smazat čas',
    'Uhrzeit löschen',
    '清除时间'
  ),
  'alarm': ('riasztás', 'alarme', 'budík', 'Alarm', '闹钟'),
  'Choose an alarm time in the future.': (
    'Válassz jövőbeli időpontot a riasztáshoz.',
    'Choisissez une heure d’alarme à venir.',
    'Zvolte čas budíku v budoucnosti.',
    'Wähle eine Uhrzeit für den Alarm in der Zukunft.',
    '请选择未来的闹钟时间。',
  ),
  'Alarm saved. Allow exact alarms in Android Settings to schedule it.': (
    'A riasztást elmentettük. Engedélyezd a pontos riasztásokat az Android-beállításokban.',
    'Alarme enregistrée. Autorisez les alarmes exactes dans les paramètres Android.',
    'Budík byl uložen. Povolte přesné budíky v nastavení Androidu.',
    'Alarm gespeichert. Erlaube genaue Alarme in den Android-Einstellungen.',
    '闹钟已保存。请在 Android 设置中允许精确闹钟。',
  ),
  'Alarm saved, but Android could not schedule it.': (
    'A riasztást elmentettük, de az Android nem tudta ütemezni.',
    'Alarme enregistrée. Android n’a pas pu la programmer.',
    'Budík byl uložen, ale Android jej nemohl naplánovat.',
    'Alarm gespeichert. Android konnte ihn nicht planen.',
    '闹钟已保存，但 Android 无法安排响铃。',
  ),
  'Refined Cyberpunk, Pixel, Copper and Scribble Valley, and added the version to About.':
      (
    'Finomodott a Cyberpunk, a Pixel, a Copper és a Scribble Valley, és a verziószám bekerült a névjegybe.',
    'Les thèmes Cyberpunk, Pixel, Copper et Scribble Valley ont été affinés, et la version figure dans À propos.',
    'Motivy Cyberpunk, Pixel, Copper a Scribble Valley byly upraveny a verze je uvedena v sekci O aplikaci.',
    'Cyberpunk, Pixel, Copper und Scribble Valley wurden überarbeitet. Unter Info steht jetzt die Version.',
    '优化了 Cyberpunk、Pixel、Copper 和 Scribble Valley 主题，并在“关于”中添加了版本号。',
  ),
  'Added a red Meltdown backdrop and refined Cyberpunk and Pixel controls.': (
    'Piros Meltdown háttéranimáció került az alkalmazásba, és finomodtak a Cyberpunk és Pixel vezérlői.',
    'Ajout d’un fond Meltdown rouge et amélioration des commandes de Cyberpunk et Pixel.',
    'Přibylo červené pozadí Meltdown a upravily se ovládací prvky motivů Cyberpunk a Pixel.',
    'Roter Meltdown-Hintergrund und überarbeitete Bedienelemente für Cyberpunk und Pixel.',
    '新增红色 Meltdown 背景，并优化了 Cyberpunk 和 Pixel 主题的控件。',
  ),
  'Unified Scribble Valley dialog text and adjusted Cyberpunk’s hologram and screen glitch.':
      (
    'Egységes lett a Scribble Valley ablakainak betűmérete, és finomodott a Cyberpunk hologramja és képernyőeffektusa.',
    'La typographie des fenêtres de Scribble Valley a été harmonisée, et l’hologramme et le glitch de Cyberpunk ont été ajustés.',
    'Text v oknech Scribble Valley byl sjednocen a hologram i obrazové rušení Cyberpunku byly upraveny.',
    'Scribble Valley hat einheitliche Dialogschrift. Cyberpunks Hologramm und Bildstörung wurden angepasst.',
    '统一了 Scribble Valley 的弹窗文字，并调整了 Cyberpunk 的全息图和屏幕故障效果。',
  ),
  'Tightened task line spacing and made Scribble Valley’s priority button smaller.':
      (
    'Kisebb lett a feladatok sorköze és a Scribble Valley prioritásgombja.',
    'L’interligne des tâches a été réduit et le bouton de priorité de Scribble Valley est plus petit.',
    'Řádky úkolů mají menší rozestupy a tlačítko priority v motivu Scribble Valley je menší.',
    'Aufgaben haben weniger Zeilenabstand, und die Prioritätstaste in Scribble Valley ist kleiner.',
    '缩小了任务文本的行距和 Scribble Valley 的优先级按钮。',
  ),
  'Refined Cyberpunk’s upright hologram and upward pixel distortion.': (
    'Megújult a Cyberpunk álló hologramja és felfelé futó pixeltorzítása.',
    'L’hologramme vertical et la distorsion ascendante des pixels de Cyberpunk ont été affinés.',
    'Cyberpunk má vylepšený svislý hologram a stoupající deformaci pixelů.',
    'Cyberpunks aufrechtes Hologramm und die aufwärts laufende Pixelverzerrung wurden verfeinert.',
    '改进了 Cyberpunk 的竖立全息图和向上移动的像素失真效果。',
  ),
  'Doubled Scribble Valley popup text and made its reminders taller.': (
    'A Scribble Valley felugró ablakainak betűmérete megduplázódott, az emlékeztetők pedig magasabbak lettek.',
    'Le texte des fenêtres de Scribble Valley a doublé de taille et les rappels sont plus hauts.',
    'Text v oknech Scribble Valley je dvakrát větší a dialog připomínek je vyšší.',
    'Die Dialogtexte in Scribble Valley sind doppelt so groß, und das Erinnerungsfenster ist höher.',
    'Scribble Valley 的弹窗文字加倍放大，提醒窗口也更高了。',
  ),
  'Added a red laser hologram and an upward glitch to Cyberpunk.': (
    'A Cyberpunk piros lézerhologramot és felfelé futó digitális zavart kapott.',
    'Un hologramme laser rouge et un effet de glitch ascendant ont été ajoutés à Cyberpunk.',
    'Cyberpunk má červený laserový hologram a stoupající digitální rušení.',
    'Cyberpunk hat ein rotes Laserhologramm und einen aufwärts laufenden Glitch.',
    'Cyberpunk 新增了红色激光全息图和向上移动的故障效果。',
  ),
  'Added themed cover photo frames, copper checkmarks, and new launcher artwork.':
      (
    'Újdonság a témához illő borítókeret, a rézszínű pipa és az új alkalmazásikon.',
    'Nouveaux cadres de couverture assortis, coches cuivrées et nouvelle icône de lancement.',
    'Přibyly tematické rámečky titulních fotek, měděné fajfky a nová ikona aplikace.',
    'Titelfotos haben passende Rahmen. Dazu kommen kupferne Häkchen und ein neues App-Symbol.',
    '新增主题封面相框、铜色勾选标记和新的应用图标。',
  ),
  'Added a kookaburra and larger calendar editor text in Scribble Valley.': (
    'A Scribble Valley témába egy repülő kookaburra és nagyobb betűk kerültek a naptárszerkesztőbe.',
    'Un martin-chasseur et des textes agrandis dans l’éditeur du calendrier ont été ajoutés à Scribble Valley.',
    'Do motivu Scribble Valley přibyl ledňák a větší písmo v editoru kalendáře.',
    'Scribble Valley hat einen Kookaburra und größere Schrift im Kalendereditor erhalten.',
    'Scribble Valley 新增了飞翔的笑翠鸟，并放大了日历编辑器的文字。',
  ),
  'Copper frames follow device motion, with priority lighting and a Settings shine.':
      (
    'A Copper keretei követik a készülék mozgását, a háttérfény a prioritást jelzi, a beállításikonok pedig megcsillannak.',
    'Les cadres Copper réagissent aux mouvements, le fond s’illumine selon la priorité et les icônes des réglages brillent.',
    'Rámečky Copper reagují na pohyb zařízení, záře pozadí odpovídá prioritě a ikony nastavení se zalesknou.',
    'Copper-Rahmen folgen der Gerätebewegung, der Hintergrund leuchtet je nach Priorität und die Einstellungssymbole glänzen.',
    'Copper 边框随设备移动反光，背景光随优先级变化，设置图标会闪亮。',
  ),
  'Refined calendar controls and added a rainbow colour icon.': (
    'Finomodtak a naptár vezérlői, és szivárványszínű lett a szín ikonja.',
    'Les commandes du calendrier ont été affinées et une icône de couleur arc-en-ciel a été ajoutée.',
    'Ovládání kalendáře bylo vylepšeno a přibyla duhová ikona barvy.',
    'Die Kalendersteuerung wurde überarbeitet und ein Regenbogen-Farbsymbol hinzugefügt.',
    '优化了日历控件，并加入了彩虹颜色图标。',
  ),
  'theme colours': (
    'témaszínek',
    'couleurs du thème',
    'barvy motivu',
    'Designfarben',
    '主题颜色'
  ),
  'custom colours': (
    'egyéni színek',
    'couleurs personnalisées',
    'vlastní barvy',
    'Eigene Farben',
    '自定义颜色'
  ),
  'theme colour {slot}': (
    'témaszín {slot}',
    'couleur du thème {slot}',
    'barva motivu {slot}',
    'Designfarbe {slot}',
    '主题颜色 {slot}'
  ),
  'custom colour {slot}': (
    'egyéni szín {slot}',
    'couleur personnalisée {slot}',
    'vlastní barva {slot}',
    'Eigene Farbe {slot}',
    '自定义颜色 {slot}'
  ),
  'Added colour-coded calendar bars, Scribble Valley, and themed icons.': (
    'Színes naptársávok, Scribble Valley és témához illő ikonok érkeztek.',
    'Ajout des barres colorées du calendrier, de Scribble Valley et des icônes adaptées aux thèmes.',
    'Přidány barevné pruhy kalendáře, Scribble Valley a ikony podle motivu.',
    'Farbige Kalenderbalken, Scribble Valley und Designsymbole hinzugefügt.',
    '新增彩色日历条、Scribble Valley 主题和主题图标。',
  ),
  'calendar settings': (
    'naptárbeállítások',
    'paramètres du calendrier',
    'nastavení kalendáře',
    'Kalendereinstellungen',
    '日历设置'
  ),
  'export calendar': (
    'naptár exportálása',
    'exporter le calendrier',
    'exportovat kalendář',
    'Kalender exportieren',
    '导出日历'
  ),
  'import calendar': (
    'naptár importálása',
    'importer le calendrier',
    'importovat kalendář',
    'Kalender importieren',
    '导入日历'
  ),
  'Calendar exported.': (
    'A naptár exportálva.',
    'Calendrier exporté.',
    'Kalendář byl exportován.',
    'Kalender exportiert.',
    '日历已导出。'
  ),
  'Calendar imported.': (
    'A naptár importálva.',
    'Calendrier importé.',
    'Kalendář byl importován.',
    'Kalender importiert.',
    '日历已导入。'
  ),
  'Could not import calendar.': (
    'Nem sikerült importálni a naptárt.',
    'Impossible d’importer le calendrier.',
    'Kalendář se nepodařilo importovat.',
    'Kalender konnte nicht importiert werden.',
    '无法导入日历。'
  ),
  'Could not export calendar.': (
    'Nem sikerült exportálni a naptárt.',
    'Impossible d’exporter le calendrier.',
    'Kalendář se nepodařilo exportovat.',
    'Kalender konnte nicht exportiert werden.',
    '无法导出日历。'
  ),
  'Add calendar entries and scheduled checklists from this file? Existing items will be kept.':
      (
    'Hozzáadod a fájl naptárbejegyzéseit és ütemezett listáit? A meglévő elemek megmaradnak.',
    'Ajouter les entrées du calendrier et les listes planifiées de ce fichier ? Les éléments existants seront conservés.',
    'Přidat položky kalendáře a naplánované seznamy z tohoto souboru? Stávající položky zůstanou zachovány.',
    'Kalendereinträge und geplante Checklisten aus dieser Datei hinzufügen? Vorhandene Einträge bleiben erhalten.',
    '添加此文件中的日历条目和已安排的清单？现有项目将保留。',
  ),
  'Could not save calendar entry.': (
    'Nem sikerült menteni a naptárbejegyzést.',
    'Impossible d’enregistrer l’entrée du calendrier.',
    'Položku kalendáře se nepodařilo uložit.',
    'Kalendereintrag konnte nicht gespeichert werden.',
    '无法保存日历条目。'
  ),
  'add task or event': (
    'feladat vagy esemény hozzáadása',
    'ajouter une tâche ou un événement',
    'přidat úkol nebo událost',
    'Aufgabe oder Termin hinzufügen',
    '添加任务或活动'
  ),
  'edit calendar entry': (
    'naptárbejegyzés szerkesztése',
    'modifier l’entrée du calendrier',
    'upravit položku kalendáře',
    'Kalendereintrag bearbeiten',
    '编辑日历条目'
  ),
  'task': ('feladat', 'tâche', 'úkol', 'Aufgabe', '任务'),
  'event': ('esemény', 'événement', 'událost', 'Termin', '活动'),
  'title': ('cím', 'titre', 'název', 'Titel', '标题'),
  'start date': (
    'kezdődátum',
    'date de début',
    'datum zahájení',
    'Startdatum',
    '开始日期'
  ),
  'end date': (
    'befejezési dátum',
    'date de fin',
    'datum ukončení',
    'Enddatum',
    '结束日期'
  ),
  'same day': (
    'ugyanaz a nap',
    'même jour',
    'stejný den',
    'gleicher Tag',
    '同一天'
  ),
  'completed': ('kész', 'terminée', 'dokončeno', 'erledigt', '已完成'),
  'Added offline calendar tasks and events, date ranges, and calendar files.': (
    'Offline naptárfeladatok és események, dátumtartományok és naptárfájlok érkeztek.',
    'Ajout des tâches et événements hors ligne, des plages de dates et des fichiers de calendrier.',
    'Přidány offline úkoly a události, rozsahy dat a soubory kalendáře.',
    'Offline-Aufgaben und Termine, Datumsbereiche und Kalenderdateien hinzugefügt.',
    '新增离线日历任务、活动、日期范围和日历文件。',
  ),
};

const _financeTranslations = <String, (String, String, String, String, String)>{
  'finance': ('pénzügyek', 'finances', 'finance', 'Finanzen', '财务'),
  'week numbers': (
    'hetek számai',
    'numéros de semaine',
    'čísla týdnů',
    'Kalenderwochen',
    '周数'
  ),
  'Could not save calendar settings.': (
    'Nem sikerült menteni a naptárbeállításokat.',
    'Impossible d’enregistrer les paramètres du calendrier.',
    'Nastavení kalendáře se nepodařilo uložit.',
    'Kalendereinstellungen konnten nicht gespeichert werden.',
    '无法保存日历设置。'
  ),
  'Added offline Finance, Monday-first months and a week-number switch.': (
    'Új offline Pénzügyek, hétfővel kezdődő hónapnézet és kapcsolható hétszámok.',
    'Finances hors ligne, mois commençant le lundi et numéros de semaine réglables.',
    'Offline finance, měsíce od pondělí a přepínač čísel týdnů.',
    'Offline-Finanzen, Monatsansicht ab Montag und umschaltbare Kalenderwochen.',
    '新增离线财务、周一开始的月视图和周数开关。'
  ),
  'activity': ('tételek', 'opérations', 'transakce', 'Buchungen', '交易'),
  'budgets': ('költségkeretek', 'budgets', 'rozpočty', 'Budgets', '预算'),
  'charts': ('diagramok', 'graphiques', 'grafy', 'Diagramme', '图表'),
  'currency': ('pénznem', 'devise', 'měna', 'Währung', '币种'),
  'income': ('bevétel', 'revenu', 'příjem', 'Einnahmen', '收入'),
  'expenses': ('kiadások', 'dépenses', 'výdaje', 'Ausgaben', '支出'),
  'expense': ('kiadás', 'dépense', 'výdaj', 'Ausgabe', '支出'),
  'balance': ('egyenleg', 'solde', 'zůstatek', 'Saldo', '结余'),
  'add transaction': (
    'tétel hozzáadása',
    'ajouter une opération',
    'přidat transakci',
    'Buchung hinzufügen',
    '添加交易'
  ),
  'edit transaction': (
    'tétel szerkesztése',
    'modifier l’opération',
    'upravit transakci',
    'Buchung bearbeiten',
    '编辑交易'
  ),
  'transaction options': (
    'tételbeállítások',
    'options de l’opération',
    'možnosti transakce',
    'Buchungsoptionen',
    '交易选项'
  ),
  'Delete transaction?': (
    'Törlöd a tételt?',
    'Supprimer l’opération ?',
    'Odstranit transakci?',
    'Buchung löschen?',
    '删除交易？'
  ),
  'all transactions': (
    'minden tétel',
    'toutes les opérations',
    'všechny transakce',
    'alle Buchungen',
    '全部交易'
  ),
  'No transactions to show.': (
    'Nincs megjeleníthető tétel.',
    'Aucune opération à afficher.',
    'Žádné transakce k zobrazení.',
    'Keine Buchungen vorhanden.',
    '没有可显示的交易。'
  ),
  'set budget': (
    'keret beállítása',
    'définir un budget',
    'nastavit rozpočet',
    'Budget festlegen',
    '设置预算'
  ),
  'edit budget': (
    'keret szerkesztése',
    'modifier le budget',
    'upravit rozpočet',
    'Budget bearbeiten',
    '编辑预算'
  ),
  'overall budget': (
    'teljes költségkeret',
    'budget global',
    'celkový rozpočet',
    'Gesamtbudget',
    '总预算'
  ),
  'Set a limit for the month or a spending category.': (
    'Állíts be keretet a hónapra vagy egy kiadási kategóriára.',
    'Fixez une limite pour le mois ou une catégorie de dépenses.',
    'Nastavte limit pro měsíc nebo kategorii výdajů.',
    'Lege ein Limit für den Monat oder eine Ausgabenkategorie fest.',
    '为本月或某类支出设定限额。'
  ),
  '{spent} of {limit}': (
    '{spent} / {limit}',
    '{spent} sur {limit}',
    '{spent} z {limit}',
    '{spent} von {limit}',
    '{spent} / {limit}'
  ),
  '{amount} left': (
    '{amount} maradt',
    '{amount} restants',
    'Zbývá {amount}',
    '{amount} übrig',
    '剩余 {amount}'
  ),
  '{amount} over budget': (
    '{amount} túllépés',
    'Budget dépassé de {amount}',
    'Překročeno o {amount}',
    '{amount} über dem Budget',
    '超出预算 {amount}'
  ),
  'income and expenses': (
    'bevételek és kiadások',
    'revenus et dépenses',
    'příjmy a výdaje',
    'Einnahmen und Ausgaben',
    '收入与支出'
  ),
  'spending by category': (
    'kiadások kategóriánként',
    'dépenses par catégorie',
    'výdaje podle kategorie',
    'Ausgaben nach Kategorie',
    '按类别统计支出'
  ),
  'No expenses this month.': (
    'Ebben a hónapban nincs kiadás.',
    'Aucune dépense ce mois-ci.',
    'Tento měsíc nemá žádné výdaje.',
    'Keine Ausgaben in diesem Monat.',
    '本月没有支出。'
  ),
  'Could not save finance data.': (
    'Nem sikerült menteni a pénzügyi adatokat.',
    'Impossible d’enregistrer les données financières.',
    'Finanční údaje se nepodařilo uložit.',
    'Finanzdaten konnten nicht gespeichert werden.',
    '无法保存财务数据。'
  ),
  'Could not open finance data. Tap to retry.': (
    'Nem sikerült megnyitni a pénzügyi adatokat. Koppints az újrapróbálkozáshoz.',
    'Impossible d’ouvrir les données financières. Touchez pour réessayer.',
    'Finanční údaje nelze otevřít. Klepněte pro opakování.',
    'Finanzdaten konnten nicht geöffnet werden. Zum Wiederholen tippen.',
    '无法打开财务数据。点击重试。'
  ),
  'amount': ('összeg', 'montant', 'částka', 'Betrag', '金额'),
  'Enter an amount with up to two decimal places.': (
    'Adj meg egy összeget legfeljebb két tizedesjeggyel.',
    'Saisissez un montant avec au plus deux décimales.',
    'Zadejte částku nejvýše se dvěma desetinnými místy.',
    'Gib einen Betrag mit bis zu zwei Nachkommastellen ein.',
    '请输入最多两位小数的金额。'
  ),
  'choose category': (
    'kategória kiválasztása',
    'choisir une catégorie',
    'vybrat kategorii',
    'Kategorie auswählen',
    '选择类别'
  ),
  'Enter a category.': (
    'Adj meg egy kategóriát.',
    'Saisissez une catégorie.',
    'Zadejte kategorii.',
    'Gib eine Kategorie ein.',
    '请输入类别。'
  ),
  'food': ('étel', 'alimentation', 'jídlo', 'Lebensmittel', '餐饮'),
  'housing': ('lakhatás', 'logement', 'bydlení', 'Wohnen', '住房'),
  'transport': ('közlekedés', 'transport', 'doprava', 'Verkehr', '交通'),
  'shopping': ('vásárlás', 'achats', 'nákupy', 'Einkäufe', '购物'),
  'health': ('egészség', 'santé', 'zdraví', 'Gesundheit', '医疗健康'),
  'entertainment': ('szórakozás', 'loisirs', 'zábava', 'Freizeit', '娱乐'),
  'salary': ('fizetés', 'salaire', 'mzda', 'Gehalt', '工资'),
  'gifts': ('ajándékok', 'cadeaux', 'dárky', 'Geschenke', '礼物'),
  'other income': (
    'egyéb bevétel',
    'autres revenus',
    'ostatní příjmy',
    'sonstige Einnahmen',
    '其他收入'
  ),
  'transactions': ('tételek', 'opérations', 'transakce', 'Buchungen', '交易'),
  'stats': ('statisztika', 'statistiques', 'statistiky', 'Statistik', '统计'),
  'daily': ('napi nézet', 'par jour', 'denní', 'Täglich', '每日'),
  'monthly': ('havi', 'mensuel', 'měsíční', 'Monatlich', '每月'),
  'yearly': ('éves', 'annuel', 'roční', 'Jährlich', '每年'),
  'total': ('összesen', 'total', 'celkem', 'Gesamt', '合计'),
  'notes': ('jegyzetek', 'notes', 'poznámky', 'Notizen', '备注'),
  'accounts': ('számlák', 'comptes', 'účty', 'Konten', '账户'),
  'account': ('számla', 'compte', 'účet', 'Konto', '账户'),
  'cash': ('készpénz', 'espèces', 'hotovost', 'Bargeld', '现金'),
  'bank': ('bankszámla', 'banque', 'banka', 'Bank', '银行账户'),
  'card': ('kártya', 'carte', 'karta', 'Karte', '银行卡'),
  'account name': (
    'számlanév',
    'nom du compte',
    'název účtu',
    'Kontoname',
    '账户名称'
  ),
  'add account': (
    'számla hozzáadása',
    'ajouter un compte',
    'přidat účet',
    'Konto hinzufügen',
    '添加账户'
  ),
  'edit account': (
    'számla szerkesztése',
    'modifier le compte',
    'upravit účet',
    'Konto bearbeiten',
    '编辑账户'
  ),
  'assets': ('eszközök', 'actifs', 'aktiva', 'Vermögen', '资产'),
  'liabilities': ('tartozások', 'dettes', 'závazky', 'Verbindlichkeiten', '负债'),
  'net worth': (
    'nettó vagyon',
    'patrimoine net',
    'čisté jmění',
    'Nettovermögen',
    '净资产'
  ),
  'opening balance': (
    'nyitóegyenleg',
    'solde initial',
    'počáteční zůstatek',
    'Anfangssaldo',
    '期初余额'
  ),
  'negative opening balance': (
    'negatív nyitóegyenleg',
    'solde initial négatif',
    'záporný počáteční zůstatek',
    'Negativer Anfangssaldo',
    '负期初余额'
  ),
  'transfer': ('átutalás', 'virement', 'převod', 'Umbuchung', '转账'),
  'transfers': ('átutalások', 'virements', 'převody', 'Umbuchungen', '转账'),
  'from account': (
    'forrásszámla',
    'compte source',
    'zdrojový účet',
    'Quellkonto',
    '转出账户'
  ),
  'to account': (
    'célszámla',
    'compte destinataire',
    'cílový účet',
    'Zielkonto',
    '转入账户'
  ),
  'Choose an account.': (
    'Válassz számlát.',
    'Choisissez un compte.',
    'Vyberte účet.',
    'Wähle ein Konto.',
    '请选择账户。'
  ),
  'saved transactions': (
    'mentett tételek',
    'opérations favorites',
    'uložené transakce',
    'Gespeicherte Buchungen',
    '收藏交易'
  ),
  'Star a transaction to reuse it here.': (
    'Jelölj meg egy tételt csillaggal az újrafelhasználáshoz.',
    'Ajoutez une opération aux favoris pour la réutiliser ici.',
    'Označte transakci hvězdičkou, abyste ji zde mohli použít znovu.',
    'Markiere eine Buchung als Favorit, um sie hier erneut zu verwenden.',
    '收藏一笔交易即可在此重复使用。'
  ),
  'save as favourite': (
    'mentés kedvencként',
    'ajouter aux favoris',
    'uložit do oblíbených',
    'Als Favorit speichern',
    '收藏'
  ),
  'search transactions': (
    'tételek keresése',
    'rechercher des opérations',
    'hledat transakce',
    'Buchungen suchen',
    '搜索交易'
  ),
  'filter transactions': (
    'tételek szűrése',
    'filtrer les opérations',
    'filtrovat transakce',
    'Buchungen filtern',
    '筛选交易'
  ),
  'stats period': (
    'statisztikai időszak',
    'période des statistiques',
    'období statistik',
    'Statistikzeitraum',
    '统计周期'
  ),
  'income by category': (
    'bevétel kategóriánként',
    'revenus par catégorie',
    'příjmy podle kategorie',
    'Einnahmen nach Kategorie',
    '按类别统计收入'
  ),
  'No income this month.': (
    'Ebben a hónapban nincs bevétel.',
    'Aucun revenu ce mois-ci.',
    'Tento měsíc nemá žádné příjmy.',
    'Keine Einnahmen in diesem Monat.',
    '本月没有收入。'
  ),
  'yearly spending': (
    'éves kiadások',
    'dépenses annuelles',
    'roční výdaje',
    'Jährliche Ausgaben',
    '年度支出'
  ),
  'highest spending': (
    'legmagasabb kiadás',
    'dépenses les plus élevées',
    'nejvyšší výdaje',
    'Höchste Ausgaben',
    '最高支出'
  ),
  'No expenses this year.': (
    'Ebben az évben nincs kiadás.',
    'Aucune dépense cette année.',
    'Letos nejsou žádné výdaje.',
    'Keine Ausgaben in diesem Jahr.',
    '本年没有支出。'
  ),
  'balance trend': (
    'egyenleg alakulása',
    'évolution du solde',
    'vývoj zůstatku',
    'Saldoentwicklung',
    '余额趋势'
  ),
  'categories': ('kategóriák', 'catégories', 'kategorie', 'Kategorien', '类别'),
  'subcategories': (
    'alkategóriák',
    'sous-catégories',
    'podkategorie',
    'Unterkategorien',
    '子类别'
  ),
  'parent category': (
    'főkategória',
    'catégorie parente',
    'nadřazená kategorie',
    'Übergeordnete Kategorie',
    '父类别'
  ),
  'add category': (
    'kategória hozzáadása',
    'ajouter une catégorie',
    'přidat kategorii',
    'Kategorie hinzufügen',
    '添加类别'
  ),
  'edit category': (
    'kategória szerkesztése',
    'modifier la catégorie',
    'upravit kategorii',
    'Kategorie bearbeiten',
    '编辑类别'
  ),
  'This category already exists.': (
    'Ez a kategória már létezik.',
    'Cette catégorie existe déjà.',
    'Tato kategorie již existuje.',
    'Diese Kategorie gibt es bereits.',
    '该类别已存在。'
  ),
  'none': ('nincs', 'aucune', 'žádná', 'Keine', '无'),
  'hidden': ('rejtett', 'masquée', 'skrytá', 'Ausgeblendet', '已隐藏'),
  'move up': (
    'mozgatás feljebb',
    'déplacer vers le haut',
    'posunout nahoru',
    'Nach oben verschieben',
    '上移'
  ),
  'show category': (
    'kategória megjelenítése',
    'afficher la catégorie',
    'zobrazit kategorii',
    'Kategorie anzeigen',
    '显示类别'
  ),
  'hide category': (
    'kategória elrejtése',
    'masquer la catégorie',
    'skrýt kategorii',
    'Kategorie ausblenden',
    '隐藏类别'
  ),
  'pets': ('háziállatok', 'animaux', 'domácí mazlíčci', 'Haustiere', '宠物'),
  'education': ('oktatás', 'éducation', 'vzdělávání', 'Bildung', '教育'),
  'other': ('egyéb', 'autre', 'ostatní', 'Sonstiges', '其他'),
  'tags': ('címkék', 'étiquettes', 'štítky', 'Schlagwörter', '标签'),
  'separate tags with commas': (
    'vesszővel válaszd el a címkéket',
    'séparez les étiquettes par des virgules',
    'oddělte štítky čárkami',
    'Schlagwörter durch Kommas trennen',
    '用逗号分隔标签'
  ),
  'description': ('leírás', 'description', 'popis', 'Beschreibung', '描述'),
  'attach receipt': (
    'nyugta csatolása',
    'joindre un reçu',
    'připojit účtenku',
    'Beleg anhängen',
    '附加收据'
  ),
  'remove receipt': (
    'nyugta eltávolítása',
    'retirer le reçu',
    'odebrat účtenku',
    'Beleg entfernen',
    '移除收据'
  ),
  'Could not open this receipt photo.': (
    'Nem sikerült megnyitni ezt a nyugtafotót.',
    'Impossible d’ouvrir cette photo de reçu.',
    'Fotografii účtenky nelze otevřít.',
    'Dieses Belegfoto konnte nicht geöffnet werden.',
    '无法打开这张收据照片。'
  ),
  'calculator': ('számológép', 'calculatrice', 'kalkulačka', 'Rechner', '计算器'),
  'schedule': ('ütemezés', 'planification', 'plán', 'Zeitplan', '计划'),
  'once': ('egyszer', 'une fois', 'jednou', 'Einmalig', '一次'),
  'repeat monthly': (
    'havi ismétlés',
    'répéter chaque mois',
    'opakovat měsíčně',
    'Monatlich wiederholen',
    '每月重复'
  ),
  'monthly instalments': (
    'havi részletek',
    'mensualités',
    'měsíční splátky',
    'Monatliche Raten',
    '按月分期'
  ),
  'number of payments': (
    'fizetések száma',
    'nombre de paiements',
    'počet plateb',
    'Anzahl der Zahlungen',
    '付款次数'
  ),
  'The schedule needs a valid date and a positive amount for each payment.': (
    'Az ütemezéshez érvényes dátum és fizetésenként pozitív összeg kell.',
    'Choisissez une date valide et un montant positif pour chaque paiement.',
    'Pro plán zadejte platné datum a kladnou částku každé platby.',
    'Der Zeitplan braucht ein gültiges Datum und für jede Zahlung einen positiven Betrag.',
    '请为计划选择有效日期，并确保每笔付款金额大于零。'
  ),
  'account type': (
    'számlatípus',
    'type de compte',
    'typ účtu',
    'Kontotyp',
    '账户类型'
  ),
  'Expanded the Finance calendar and animated its view switches.': (
    'Bővült a Pénzügyek naptára, és animált lett a nézetváltás.',
    'Le calendrier de Finances s’agrandit et les changements de vue sont animés.',
    'Kalendář Financí je větší a přepínání zobrazení je animované.',
    'Der Finanzkalender ist größer und Ansichtswechsel sind animiert.',
    '财务日历已扩展，视图切换新增动画。',
  ),
  'Refined Finance navigation, entry controls and chart tabs.': (
    'Finomodott a Pénzügyek navigációja, beviteli vezérlése és diagramfülei.',
    'Navigation, saisie et onglets des graphiques améliorés dans Finances.',
    'Vylepšena navigace, zadávání a karty grafů ve Financích.',
    'Navigation, Eingabefelder und Diagrammreiter in Finanzen überarbeitet.',
    '改进了财务导航、录入控件和图表选项卡。',
  ),
  'Expanded Finance with accounts, transfers and monthly and yearly charts.': (
    'A Pénzügyek számlákkal, átutalásokkal, havi és éves diagramokkal bővült.',
    'Finances propose des comptes, des virements et des graphiques mensuels et annuels.',
    'Finance mají účty, převody a měsíční i roční grafy.',
    'Finanzen bietet jetzt Konten, Umbuchungen sowie Monats- und Jahresdiagramme.',
    '财务新增账户、转账、月度和年度图表。'
  ),
};

String? _translation(String language, String text) {
  final translated = _financeTranslations[text] ?? _calendarTranslations[text];
  return switch (language) {
    'hu' => translated?.$1 ?? _hungarian[text],
    'fr' => translated?.$2 ?? _frenchAndCzech[text]?.$1,
    'cs' => translated?.$3 ?? _frenchAndCzech[text]?.$2,
    'de' => translated?.$4 ?? _germanAndChinese[text]?.$1,
    'zh' => translated?.$5 ?? _germanAndChinese[text]?.$2,
    _ => null,
  };
}

final _argument = RegExp(r'\{([a-z]+)\}');

String localizeText(BuildContext context, String text,
    [Map<String, Object> arguments = const {}]) {
  final language = Localizations.localeOf(context).languageCode;
  final exact = _translation(language, text);
  if (arguments.isNotEmpty) {
    return (exact ?? text).replaceAllMapped(
      _argument,
      (part) => arguments[part[1]]?.toString() ?? part[0]!,
    );
  }
  if (exact != null) return exact;
  if (language == 'en') return text;

  // Translate the app's error summary and retain an unrecognised diagnostic.
  final separator = text.indexOf(': ');
  if (separator < 0) return text;
  final summary = _translation(language, text.substring(0, separator + 1));
  final detail = text.substring(separator + 2);
  if (summary != null) return '$summary ${localizeText(context, detail)}';
  return switch (text.substring(0, separator)) {
    'Bad state' || 'FormatException' => _translation(language, detail) ?? text,
    _ => text,
  };
}

class AppText extends StatelessWidget {
  // The visible Text owns the supplied key so existing widget contracts keep
  // pointing at the rendered text rather than this localization wrapper.
  // ignore: use_key_in_widget_constructors
  const AppText(
    this.data, {
    Key? key,
    this.style,
    this.arguments = const {},
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.semanticsIdentifier,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : textKey = key;

  final String data;
  final Map<String, Object> arguments;
  final Key? textKey;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final String? semanticsIdentifier;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  @override
  Widget build(BuildContext context) {
    return Text(
      localizeText(context, data, arguments),
      key: textKey,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel == null
          ? null
          : localizeText(context, semanticsLabel!),
      semanticsIdentifier: semanticsIdentifier,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}
