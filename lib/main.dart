import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // TODO: Nez utana hogy itt miert nem mukodik es a time flowban pedig igen

  /*
Alap gondolat, hogyan tovabb az ismetlessel :-) 

Pontosan 🙂 Ez szerintem is a következő igazán érdekes lépés. Két külön problémát érdemes majd szétválasztani:
- Mikor térjen vissza egy már tanult mondat?
  Például siker esetén 1 → 3 → 7 → 14 → 30 nap múlva, hibánál pedig vissza rövidebb időközre.
- Milyen új mondatokat vezessünk be?
  Itt jöhetnek a témák, patternek és nehézségi szintek: például néhány napig „étterem”, azon belül pedig összetartozó nyelvtani szerkezetek.
Én egy egyszerű, jól kiszámítható első verziót választanék:
1. Az esedékes ismétlések mindig elsőbbséget kapnak.
2. A napi csomag kb. 70% ismétlésből és 30% új anyagból áll.
3. Az új anyag egy kiválasztott témából érkezik.
4. Egy témán belül az azonos pattern mondatok kisebb, 2–3 darabos csoportokban jönnek.
5. A következő ismétlés időpontját a sikerességi sorozat határozza meg.
6. Ha túl nagy az elmaradás, az alkalmazás nem zárja ki teljesen az új anyagot, csak napi 1-re csökkenti.
Így nem lenne túl bonyolult, de már nem ismételtetné minden mondatot mindennap, és a tanulásnak lenne egy érezhető tematikus íve. Később erre rá lehetne építeni egy komolyabb SM-2 vagy FSRS jellegű algoritmust is.

A témákhoz valószínűleg érdemes lenne külön mezőt bevezetni, például topic, mert a jelenlegi pattern inkább nyelvtani szerkezetet jelöl. Tehát például:
- téma: Utazás
- altéma: Repülőtér
- pattern: Could you tell me where…?
- nehézség: A2
Ez már elég adatot adna egy intelligensebb, mégis átlátható adagoláshoz. És igen: a nehéz része nem feltétlenül a kódolás lesz, hanem annak eldöntése, hogy a rendszer mennyire legyen kötött, és mennyi választást adjunk a tanulónak.
*/

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  runApp(const PhraseFlowApp());
}
