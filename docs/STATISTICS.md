# PhraseFlow statisztikák

Ez a dokumentum összefoglalja a jelenlegi Statistics képernyő működését, az egyes mutatók számítását, valamint a választott megoldások mögötti okokat.

## Alapelvek

A statisztikák célja nem a lehető legtöbb adat megjelenítése, hanem három egyszerű kérdés megválaszolása:

1. Mit végeztem el ma?
2. Mekkora és milyen állapotban van a phrase library?
3. Mely phrase-ek igényelnek több figyelmet?

A képernyő kizárólag a helyi SQLite-adatbázisból dolgozik. Nem igényel internetkapcsolatot, külső analitikai szolgáltatást vagy új chart dependency-t.

## Adatforrások

### `flashcards` tábla

A teljes phrase library és a tanulási állapot tárolására szolgál.

A statisztikák által használt fontosabb mezők:

- `last_reviewed_at`: volt-e már sikeresen gyakorolva a phrase;
- `next_review_at`: mikor válik újra esedékessé;
- `correct_count`: sikeres visszaidézések száma;
- `incorrect_count`: sikertelen próbálkozások száma.

### `daily_sessions` tábla

Minden helyi naptári naphoz legfeljebb egy napi session tartozik.

A statisztikák által használt mezők:

- `selected_ids`: az adott napra kiválasztott egyedi flashcardok;
- `completed_ids`: aznap sikeresen teljesített flashcardok;
- `correct_attempts`: a `Got it` válaszok száma;
- `incorrect_attempts`: az `Again` válaszok száma;
- `session_date`: a session helyi naptári dátuma.

## Today

### Completed

Formátuma:

```text
teljesített flashcardok / napi session mérete
```

Például a `4 / 10` azt jelenti, hogy a napi session tíz egyedi phrase-ből áll, amelyek közül négyet sikerült teljesíteni.

Az `Again` nem növeli a completed értéket, mert a flashcard visszakerül a napi queue végére. A számláló csak `Got it` után változik.

### Recall rate

Számítása:

```text
correct attempts / (correct attempts + incorrect attempts) × 100
```

Az eredményt egész százalékra kerekítjük. Ha még nem történt próbálkozás, az érték `0%`.

Ez jelenleg session-alapú pontosságot mutat. Egy többször elrontott, majd sikeresen teljesített phrase ezért csökkenti a napi recall rate-et, ami jól jelzi a tényleges visszaidézési nehézséget.

## Phrase library

### Total

A `flashcards` tábla összes rekordjának száma. A napi gyakorlási limit nincs hatással erre az értékre.

### New

Minden olyan flashcard új, amelynek `last_reviewed_at` értéke `NULL`. Egy phrase egészen az első sikeres `Got it` eredményig újnak számít.

### Due

Egy korábban gyakorolt phrase akkor esedékes, ha:

- már rendelkezik `last_reviewed_at` értékkel; és
- a `next_review_at` korábbi, mint a következő helyi naptári nap kezdete.

Ez azt jelenti, hogy a mai napra vagy korábbra ütemezett phrase-ek due állapotúak. A jövőre ütemezett phrase-ek nem jelennek meg ebben a számban.

## Last 7 days

A diagram a mai napot és az azt megelőző hat helyi naptári napot jeleníti meg.

Minden oszlop magassága az adott napi sessionben sikeresen teljesített egyedi flashcardok számát jelöli. Nem az összes próbálkozást mutatja, ezért az `Again` ismétlések nem növelik az oszlopot.

A diagram natív Flutter widgetekből épül fel:

- nincs külső chart csomag;
- kisebb marad az alkalmazás és a dependency-k száma;
- a megjelenés egyszerűen illeszkedik a PhraseFlow témájához;
- a hét napos, kis adatmennyiséghez nincs szükség összetett chart könyvtárra.

Ha egy napon nem volt session vagy teljesített phrase, az oszlop alapállapotban, visszafogott szürke színnel jelenik meg.

## Needs attention

Ez a lista legfeljebb három olyan phrase-t mutat, amelyhez már tartozik sikertelen próbálkozás.

Rendezés:

1. magasabb `incorrect_count` kerül előre;
2. azonos hibaszám esetén a legutóbb gyakorolt phrase kerül előre.

A piros körben látható szám az összes eddigi `Again` választ jelöli az adott phrase-nél.

Ez szándékosan egyszerű rangsorolás. Jelenleg nem számítunk nehézségi pontszámot, időbeli súlyozást vagy hibaarányt, mert ezek egy későbbi spaced repetition rendszerrel együtt lennének igazán pontosak.

## Frissítés

A statisztikák akkor töltődnek újra, amikor a felhasználó megnyitja a Statistics navigációs célpontot. A képernyő lefelé húzással manuálisan is frissíthető.

Ez biztosítja, hogy:

- a friss gyakorlási eredmények megjelenjenek;
- az újonnan hozzáadott phrase-ek bekerüljenek a library számokba;
- ne fusson felesleges adatbázis-lekérdezés, amikor a Statistics képernyő nincs használatban.

## Új phrase-ek kezelése

Az Add phrase képernyőn mentett új mondat azonnal bekerül a helyi SQLite phrase library-be. Alapállapotban:

- `reviewLevel = 0`;
- `correctCount = 0`;
- `incorrectCount = 0`;
- nincs `lastReviewedAt` és `nextReviewAt` értéke;
- ezért a Statistics képernyőn a **New** kategóriába számít bele.

Az új phrase nem kerül bele automatikusan a már létrehozott aznapi sessionbe. Ez megakadályozza, hogy egy folyamatban lévő gyakorlás mérete vagy sorrendje phrase-ek hozzáadásakor váratlanul megváltozzon.

A következő napi session generálásakor az alkalmazás:

1. először az esedékes, korábban már gyakorolt phrase-eket választja ki;
2. a fennmaradó helyeket új phrase-ekkel tölti fel;
3. naponta legfeljebb 3 új phrase-t vezet be;
4. összesen legfeljebb 10 egyedi flashcardot helyez a napi sessionbe;
5. lehetőség szerint azonos patternhöz tartozó új phrase-eket választ együtt.

Ha tíz vagy több esedékes review van, aznap nem kerül új phrase a sessionbe. Ha kevés eligible phrase érhető el, a napi session tíznél kisebb is lehet.

### `Again` egy új phrase-nél

Az `Again` választás:

- növeli az `incorrectCount` értéket;
- visszateszi a flashcardot az aktuális queue végére;
- nem növeli a teljesített kártyák számát;
- a phrase továbbra is az aktuális session része marad.

### `Got it` egy új phrase-nél

Az első sikeres `Got it` választás:

- növeli a `correctCount` és `reviewLevel` értékét;
- beállítja a `lastReviewedAt` időpontját;
- a következő helyi naptári napra állítja a `nextReviewAt` értékét;
- teljesítettként jelöli a phrase-t az aktuális napi sessionben;
- megszünteti a phrase **New** státuszát.

Ennek eredményeként a library akár több száz vagy több ezer phrase-t is tartalmazhat anélkül, hogy a napi tanulási terhelés automatikusan megnőne.

## Bonus replay – Practice again

A napi session sikeres befejezése után a completion képernyőn megjelenik egy **Practice again** gomb. Ezzel ugyanazok a napi flashcardok újra gyakorolhatók anélkül, hogy az eredeti napi session állapota elveszne.

A bonus replay:

- ugyanazokat a flashcardokat tölti vissza, amelyek az eredeti napi sessionben szerepeltek;
- új, ideiglenes queue-t és progresszt indít `0 / session size` állapotból;
- külön számolja az aktuális bonus kör próbálkozásait;
- az alkalmazás bezárásakor nem írja felül a már completed napi sessiont.

### Mit nem módosít a bonus replay?

A bonus körben adott `Again` és `Got it` válaszok nem módosítják:

- a phrase `correctCount` és `incorrectCount` értékeit;
- a `reviewLevel` értéket;
- a `lastReviewedAt` időpontot;
- a `nextReviewAt` ütemezést;
- az eredeti napi session correct és incorrect attempt számait;
- a Statistics képernyő napi completed és recall rate értékeit.

Erre azért van szükség, mert a bonus replay önkéntes extra gyakorlás. Ha minden ismételt kör új review eseményként számítana, mesterségesen javítaná vagy torzítaná a statisztikákat, és ugyanazon a napon többször növelné a tanulási szintet.

### Törlés bonus replay közben

Ha egy phrase-t bonus replay közben törölnek, az alkalmazás eltávolítja az ideiglenes queue-ból és az eredeti napi session hivatkozásai közül is. A már rögzített napi attempt statisztikák ettől nem nullázódnak.

A bonus replay befejezése után a **Practice again** újra elérhető, így ugyanaz a napi csomag tetszőleges alkalommal gyakorolható.

## Architektúra

Az implementáció fő részei:

- `StatisticsSnapshot`: a UI számára szükséges, már összesített adatmodell;
- `StatisticsRepository`: a statisztikai adatforrás absztrakciója;
- `SqfliteStatisticsRepository`: SQLite-lekérdezések és összesítés;
- `StatisticsScreen`: kizárólag a megjelenítésért és frissítésért felel.

Az adatbázis-lekérdezések nincsenek közvetlenül a widgetekben. Emiatt a számítások később módosíthatók anélkül, hogy a felület szerkezetét át kellene írni.

## Jelenlegi egyszerűsítések

Ebben a fázisban szándékosan nem készült el:

- streak számláló;
- heti vagy havi időszakválasztás;
- részletes pattern-statisztika;
- összetett nehézségi pontszám;
- interaktív chart és tooltip;
- advanced spaced repetition elemzés.

Ezek több adatot, összetettebb számításokat vagy új UI-elemeket igényelnének. A jelenlegi verzió kis költséggel ad közvetlenül használható visszajelzést, és stabil alapot biztosít a későbbi bővítéshez.

## Lehetséges következő lépések

Ha a jelenlegi statisztikák a mindennapi használatban hasznosnak bizonyulnak, érdemes lehet később hozzáadni:

1. gyakorlási streaket;
2. 30 napos aktivitási nézetet;
3. patternenkénti recall rate-et;
4. javuló vagy romló phrase-ek felismerését;
5. a spaced repetition algoritmus eredményeinek vizualizálását.

Ezeket csak akkor érdemes bevezetni, amikor már elegendő valódi használati adat áll rendelkezésre.
