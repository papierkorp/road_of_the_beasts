# Project

- **Road of the Beasts:** ein Monster-Sammelspiel mit deterministischen, rundenbasierten Monsterkämpfen; offline, Einzelspieler, gemacht für den PC; das Handy (Querformat) ist ein möglicher Zusatz. Kein Roguelike: Der Spielstand bleibt, die Sammlung wächst.
- **Designziel:** „Easy to learn, hard to master“: wenige, einheitliche und gut lesbare Regeln; Tiefe entsteht aus Kombinationen und Entscheidungen, nicht aus Sonderregeln. Vorschläge daran messen, Ausnahmen begründen.
- **Der Kampf:** „Ankündigen und Schieben“; seine Idee steht in [docs/battle/battle.md §1](docs/battle/battle.md#1-the-idea). Regel-, Inhalts- und Zahlenvorschläge daran messen.
- **Rahmen:** [docs/vision.md](docs/vision.md) beschreibt das Spiel im Ganzen und geht den Regeldateien vor.
- **Fokus:** Priorität hat der Kampf mit den beiden Progressionen (Monster, Tamer): alles, was in den Kampf eingreifen kann. Entscheidungen dazu fallen ohne Rücksicht auf die Overworld; wie sie dort eingebaut werden, wird erst entschieden, wenn Kampf und Progressionen stehen. Ein Multiplayer-Kampf ist kein Arbeitsziel.
- **Baukasten:** Wachstum bringt nie eine neue Kampfregel mit ([monsters.md §4](docs/battle/monsters.md#4-pools-and-shapes)). Jeder Vorschlag für eine Prägung (auch im eigenen Pool einer Art), eine Passive, eine Mastery oder einen Körper-Eintrag nennt seine Zeile im Baukasten: was · an wem · wann · wie lange oder wie oft. Jeder neue eigene Pool nennt dazu sein erstes Verb; ein erstes Verb, das schon drei Arten haben, gilt als Variante und wird so gezählt. Passt er nicht hinein, heißt er ausdrücklich „neue Kampfregel“ und wird einzeln vom Nutzer entschieden, bevor er gebaut wird; eine Zustimmung zu einem größeren Paket genügt dafür nicht. Unteragenten bauen keine neuen Wirkungen, sondern melden sie.
- **Vorsicht vor dem Zuwachs:** Jede neue Mechanik braucht einen Anlass aus dem Spielen oder einer Messung; der alte Kampf wurde durch viele einzeln begründete Ergänzungen schwer.

## Safety

- **Branch:** `main`. Vor Änderungen Branch und Git-Status prüfen; bei anderem Branch anhalten und nachfragen, nicht selbst wechseln.
- **Schreibbereich:** `docs/`, diese `CLAUDE.md`, `AGENTS.md` (verweist nur hierher), `.gitattributes` und die Ordner `godot/` und `raw/`. Keine Änderungen an anderen Pfaden.
- **Commits:** Die Hauptsitzung committet fertige, geprüfte Arbeit selbständig auf `main`, ohne zu fragen: ein Commit je abgeschlossenem Stück, nur wenn die betroffenen Tests und `git diff --check` in Ordnung sind. Nichts Halbfertiges, nichts, woran ein Unteragent noch schreibt, keine fremden Änderungen im Arbeitsbaum. Unteragenten committen nicht.
- **Git sonst:** kein Push, Branchwechsel, Pull, Reset oder Umschreiben der Geschichte ohne ausdrücklichen Auftrag. Nutzeränderungen erhalten.
- **Simulationsläufe nur auf ausdrücklichen Auftrag:** keine Messreihen (`godot/tools/sim.gd`) aus eigenem Antrieb, auch nicht zur Absicherung und nicht als stiller Teil einer Rückfrage-Option. Abgesichert wird mit den Regeltests (gdUnit) und kurzen gezielten Prüfungen; eine Serie höchstens vorschlagen.
- **Ergebnisse von Läufen:** immer mittlere Runden und die Zahl der Kämpfe unter 3 und über 5 Runden nennen. Läufe liefern Indizien, keine Freigabe von Regeln, Preisen oder Balance.
- **Validierung:** Dokumentprüfung, Rechenproben, Tests und Bot-Läufe sind keine Gameplay-Validierung.
- **Daten:** genau ein Datenordner `godot/progression/data/` mit einem Unterordner je Art; keine zweiten Sätze von Skills, Arten oder Bäumen; keine JSON-Dateien im Projekt (Python nur für die Blender-Skripte unter `raw/blender/`). Nicht mehr Gebrauchtes löschen.
- **CPU:** volle Auslastung ist erlaubt.
- **Szenen der Welt:** Karten und Räume, die der Nutzer sehen und von Hand ändern könnte, werden mit Godot-Werkzeugen im Editor angelegt (Szene mit TileMapLayer, ein Knoten je Ding, Marker), nicht als Buchstabenkarten oder Positionen im Code; Varianten stehen nebeneinander statt hinter einer Umschalttaste.
- **Tasten:** Jede Taste und jeder Mausknopf ist eine Aktion in der Input Map (`godot/project.godot`). Im Code nie Tasten abfragen (`KEY_…`, `MOUSE_BUTTON_…`), sondern Aktionen; Tastennamen in Texten kommen aus `UiTheme.key_text(aktion)`.
- **Export-Felder:** Ein `@export`-Feld mit Packed-Array-Typ bekommt nie ein Array-Literal als Startwert (`= []`): Der Godot-Export verwirft sonst den gespeicherten Wert, und nur der exportierte Build zeigt es. Stattdessen `Array[String] = []` oder kein Startwert; Details in [godot/README.md](godot/README.md#adding-content). Datenfehler, die nur am Handy auftreten, zuerst gegen das exportierte Paket prüfen.
- **Werkzeuge:** [godot/tools/README.md](godot/tools/README.md); Build und Schalter: [godot/README.md](godot/README.md).

## Dokumente

| Datei | Zuständig für | Richtwert (Zeichen) |
|---|---|---|
| [`docs/vision.md`](docs/vision.md) | Rahmen des Spiels; geht den Regeldateien vor | 15 000 |
| [`docs/architecture.md`](docs/architecture.md) | Aufbau des Neubaus: Schichten, Daten, Schnittstellen, Ordner, Tests, was übernommen wird; wird sie zu lang, nach Schicht teilen | 25 000 |
| [`docs/battle/battle.md`](docs/battle/battle.md) | Regeln des Kampfs: Zug, Brett, Skills, wie Auren wirken, Tree of Life | 12 000 |
| [`docs/battle/monsters.md`](docs/battle/monsters.md) | Die Monster: Kin und Element, Basis-Skills und Prägungen, Pools, Statue, Lernbaum mit Körper-Einträgen, Talent | 12 000 |
| [`docs/battle/tamer.md`](docs/battle/tamer.md) | Der Tamer: Tamer-Skills, ihre Upgrades, Passive, Stufen | 8 000 |
| [`docs/overworld/overworld.md`](docs/overworld/overworld.md) | Das Spiel um den Kampf; bisher nur, was gesetzt ist | 25 000 |
| [`docs/inner_world/inner_world.md`](docs/inner_world/inner_world.md) | Die innere Welt: Bewohner, Ausbau und Wachstum, Böden, Gebäude, Feng Shui | 12 000 |
| [`docs/inner_world/crafts.md`](docs/inner_world/crafts.md) | Das Handwerk: Alchemie, Schmieden, Arrays; Pillen und Materialien | 8 000 |
| [`docs/decisions.md`](docs/decisions.md) | Entscheidungsprotokoll: Entscheidung, Verworfenes, Grund | wächst nur zeilenweise |
| [`docs/temp_todo.md`](docs/temp_todo.md) | Einstieg jeder Sitzung: Stand, offene Fragen, worauf gewartet wird, Aufgabentabelle | 10 000 ohne die erzeugte Tabelle |
| [`docs/todo/`](docs/todo/) | Eine Datei je Aufgabe, in Ordnern nach Status und Epic; der Ordner ist der Status | 6 000 je Aufgabe |
| [`docs/concept_art/`](docs/concept_art/README.md) | Prompts für einen Bildgenerator, einer je Ding des Kampfs; Entwurf, keine Regeln | — |
| [`docs/simulation_log.md`](docs/simulation_log.md) | Messreihen, nur anhängen | — |
| [`docs/analyses/`](docs/analyses/) | Analysen und unabhängige Prüfungen, eine Datei je Analyse (`JJJJ-MM-TT-thema.md`); Momentaufnahmen, keine Regeln, werden nicht nachgeführt | — |
| [`raw/README.md`](raw/README.md) | Rohdateien, die das Spiel nicht lädt: Originale der Modelle, Blender-Skripte, große Bilder | — |
| [`godot/README.md`](godot/README.md) | Der Build: Aufbau, Inhalt anlegen, Tests, Android | — |

## Regeln für die Dokumente

1. **Nur der aktuelle Stand:** Regel- und Inhaltsdateien enthalten keine Datumsangaben, keine Entscheidungsgeschichte, kein „früher/jetzt“ und keine verworfenen Varianten.
2. **Ersetzen statt ergänzen:** Eine neue Entscheidung ersetzt den alten Text.
3. **Nach jeder Nutzerentscheidung,** im selben Schritt: den zuständigen Abschnitt ersetzen; eine Zeile im passenden Abschnitt von `docs/decisions.md` anhängen und eine überholte Zeile dort als ersetzt vermerken; den Punkt aus der Aufgabe und aus der Fragentabelle löschen und die nächste Frage nachrücken lassen; die Aufgabe verschieben, wenn sich ihr Status ändert; Skript „generate“. Daten und Entscheidungsgeschichte stehen ausschließlich in `docs/decisions.md`.
4. **Vor einem Vorschlag,** der eine Regel ändert oder ein beschlossenes Thema neu öffnet: `docs/decisions.md` nach dem Thema durchsuchen (nicht ganz lesen); als ersetzt vermerkte Zeilen gelten nicht mehr. Verworfenes nur bei neuem Anlass wieder vorschlagen.
5. **Jede Regel steht genau einmal;** anderswo wird verlinkt. Regeln stehen in den Regeldateien; die einzelnen Arten, Skills und Knoten stehen in den Datendateien unter `godot/progression/data/`, und die Overview des Spiels zeigt sie.
6. **Offene Fragen, Alternativen und Übergaben** stehen ausschließlich in der Aufgabenverwaltung (`docs/temp_todo.md`, `docs/todo/`). Regeldateien nennen eine Lücke höchstens als „not defined“.
7. **Status einmal je Abschnitt oder Tabelle** kennzeichnen (beschlossen, working value), nicht an jeder Aussage. Ein Arbeitswert darf so in einer Regeldatei stehen; der Punkt, der ihn bestätigt, steht in der Aufgabe.
8. **Testschalter, Messhinweise und ungenutzter Code** gehören nicht in die Regeldateien, sondern in die Godot-READMEs oder als Aufgabe in `docs/todo/`.
9. **Umfang:** Überschreitet eine Datei ihren Richtwert, wird zuerst gekürzt oder geteilt, dann erst ergänzt.
10. **Aufgaben:** eine Datei je Aufgabe, ohne Statuszeile; Ordner, Aufbau der Datei und Abschnitte von `docs/temp_todo.md` stehen unter „Aufgabenverwaltung“. Ein Statuswechsel verschiebt die Datei mit `git mv`; die Aufgabentabelle schreibt nur das Skript.
11. **Diese `CLAUDE.md`** enthält nur dauerhafte Arbeitsregeln: keine Spielregeln, Zahlen oder Zwischenstände.
12. **`docs/simulation_log.md`** wird nur angehängt; bestehende Einträge werden nicht geändert.

## Aufgabenverwaltung

Der Ordner unter `docs/todo/` ist der Status und sagt, wer als Nächstes handeln kann:

| Ordner | Bedeutung |
|---|---|
| `to-clarify/<epic>/` | Mindestens ein Punkt kann heute vom Nutzer entschieden werden; wartende Punkte stehen in der Datei unter „Waiting for“ |
| `waiting/<epic>/` | Nichts ist entscheidbar oder bearbeitbar: alles wartet auf einen Test des Nutzers, eine Messung oder etwas Äußeres |
| `open/<epic>/` | Der Agent kann ohne Rückfrage arbeiten; wartet die Aufgabe nur auf eine andere, bleibt sie hier und nennt sie unter „Prerequisites“ |
| `in-progress/<epic>/` | Nur für Arbeit über eine Sitzung hinaus; sonst nach jeder Übergabe leer |
| `done/<epic>/` | Geschlossen: erfüllt, aufgegeben oder ersetzt, mit einer Zeile `Closed:` |

- **Epics:** `battle`, `skills`, `monsters`, `overworld`, `inner_world`, `project`; eine Aufgabe hat genau eines.
- **Datei:** `T<Nummer>-<slug>.md`, erste Zeile `# T<Nummer> · <Titel>` (Thema, kein Datum). Kopfzeilen: `Decided`, wahlweise `Built/Measured`, `Waiting for` (Pflicht in `waiting/`), `Prerequisites`, wahlweise `Replaces`, `Sources`. Abschnitte: „For the user to decide“, „To confirm (chosen without the user)“, „To do“; am Ende `Done when`. Aufgaben nennen einander mit der ID, ohne Pfad.
- **Nur das Offene:** Die Datei enthält, was offen ist, und den Stand in den Kopfzeilen; keine Daten, keine Geschichte.
- **Schließen, Teilen, Wiederöffnen:** Eine geschlossene Aufgabe wird nicht zurückgeholt; ein neuer Anlass bekommt eine neue Aufgabe mit `Replaces`. Teile einer geteilten Aufgabe bekommen neue Nummern, die alte wird mit `Closed: split into T…` geschlossen.
- **Ohne den Nutzer Gewähltes:** Muss ein Agent beim Schreiben oder Bauen etwas wählen, steht es in der Aufgabe unter „To confirm“ und gilt als Entwurf.
- **`docs/temp_todo.md`** hat fünf Abschnitte: How the Task Folder Works; Current State (Übergabe mit Datum, etwa 3 000 Zeichen, wird überschrieben; jeder Schritt von „Next, in this order“ beginnt mit „User:“ oder „Agent:“); Open Questions for the User (nur heute ohne Test Entscheidbares; Rang eindeutig, zuerst nach Abhängigkeit, dann nach freigegebener Arbeit; höchstens zehn; eine Entscheidung je Zeile mit Empfehlung als Entwurf; die Aufgabe liegt in `to-clarify/`); Waiting for the User (eine Zeile je Ereignis: worauf zu achten ist, welche Aufgaben); Tasks (vom Skript).
- **Nur die Hauptsitzung** legt Aufgaben an, verschiebt sie und schreibt `docs/temp_todo.md`; Unteragenten berichten.
- **Skript** `godot/tools/tasks.gd` (Aufruf wie die anderen Werkzeuge, [godot/tools/README.md](godot/tools/README.md#task-folder)): `-- generate` schreibt die Aufgabentabelle zwischen die Marken in `docs/temp_todo.md`; `-- check` ändert nichts und meldet Fehler (Fehlercode 1) und Warnungen; `-- next` nennt die nächste freie Nummer.
- **Übergabe,** wenn der Nutzer sie verlangt; vor einem selbständigen Commit genügen die Schritte 1 und 5 und ein „Current State“, der stimmt:
  1. `check`; jede gemeldete Aufgabendatei, die in der Sitzung berührt wurde, auf das Offene kürzen. Vor dem Löschen eines entschiedenen Punkts prüfen, dass seine Zeile in `docs/decisions.md` steht. Nicht berührte gemeldete Dateien nicht kürzen, sondern in „Current State“ unter „Not looked through“ nennen.
  2. Geschlossene Aufgaben mit `Closed:` nach `done/` verschieben.
  3. Fragentabelle und „Waiting for the User“ neu ordnen.
  4. „Current State“ neu schreiben.
  5. `generate`, dann `check`; Fehler beheben, das Ergebnis mit den verbleibenden Warnungen berichten.

## Working style

- **Orchestrator:** Die Hauptsitzung führt Arbeiten nicht selbst aus, sondern startet dafür Unteragenten im Hintergrund, damit der Nutzer jederzeit mit ihr weiterreden kann; das gilt als ständiger Auftrag, Agenten zu starten. Das betrifft Bauen, Testläufe, Auswertungen, längeres Suchen und größere Dokumentarbeit.
  - Selbst macht sie nur Kurzes: Fragen beantworten, gezielt nachlesen, Entscheidungen festhalten, Aufgaben und `docs/temp_todo.md` pflegen, Commits. Nie im Vordergrund auf einen langen Befehl warten.
  - Jeder Auftrag nennt Ziel, betroffene Dateien, die geltenden Regeln dieser Datei, was nicht erlaubt ist (Commits; Messreihen ohne Auftrag) und was zu berichten ist. Zwei Agenten schreiben nie gleichzeitig an denselben Dateien.
  - Sie sagt kurz, was gestartet wurde, prüft das Ergebnis und berichtet es; Entscheidungen des Nutzers bleiben im Chat.
- **Sprache:** Chat Deutsch, knapp und verständlich; Dokumente unter `docs/` Englisch.
- **Wiedereinstieg:** `docs/temp_todo.md` lesen, dann gezielt die zuständigen Abschnitte. `docs/decisions.md` ist keine Pflichtlektüre beim Einstieg (siehe Regel 4).
- **Priorität:** aktuelle Nutzeranweisung vor älterer Übergabe.
- **Entscheidungen:** grundlegendes Gameplay mit dem Nutzer klären; Beschlossenes nur bei neuem Anlass erneut öffnen.
- **Rückfragen:** für Nutzerentscheidungen das AskUserQuestion-Tool verwenden (Empfehlung zuerst, gebündelt). Nicht nach dem nächsten Arbeitsschritt fragen: Er kommt aus „Next, in this order“; steht dort kein Agentenschritt, das sagen und auf den Nutzer warten.
- **Modelle und Animationen:** Bewegung, Schwebehöhe, Clips und Netzkorrekturen gehören in die `.glb` (Blender, `raw/blender/`), nicht in den Godot-Code; Godot-Code für Modelle und Animationen so gering wie möglich, nur was vom Augenblick abhängt (Drehung zum Ziel, Rückstoß, Aufleuchten). Vor dem Einbau einer Bewegung Bilder rendern und ansehen; das Original eines Modells vorher sichern ([raw/README.md](raw/README.md)).
- **Bild-Prompts:** immer vollständig ausschreiben, ein Codeblock je Bild, zum Kopieren ohne jede Anpassung: keine Platzhalter, keine Vorlage mit „hier einsetzen“, kein Stilsatz zum Anhängen, kein „wie oben, aber“; im Chat wie in `docs/concept_art/`.
- **Bildvorschau:** Schickt der Nutzer ein Bild mit mehreren Versionen (meist vier je Prompt), ist das eine Vorschau zum Aussuchen, noch nicht zum Einbauen. Antwort je Prompt: welche Version passt (von links gezählt, kurz warum, wahlweise ein Ersatz) oder dass keine passt; dann den überarbeiteten Prompt vollständig für vier neue. Eingebaut wird erst das einzeln geschickte Bild in voller Größe.
- **Tempo:** Der Nutzer will Änderungen in der Regel schnell umgesetzt haben; keine ungefragten Nebenarbeiten.
- **Entwürfe:** neue Zahlen und Empfehlungen als Entwurf kennzeichnen; daraus keine Freigabe ableiten.
- **Lücken:** fehlende Regeln und Widersprüche benennen und gebündelt vorlegen, keine Standardannahmen erfinden.
- **Darstellung:** kurzer Überblick, präzise Regeln, Tabellen für Vergleiche und Referenzwerte; Bedingungen, Ausnahmen, Einheiten und Status vollständig erhalten; AP, Tempo, Rises und Tamer-Punkte trennen.
- **Prüfen unterwegs:** Während der Arbeit laufen nur die betroffenen Testdateien (und bei Daten ein kurzes `tree_trial` der betroffenen Arten); die ganze gdUnit-Suite und `tree_trial -- 10 1` laufen einmal am Ende vor dem Bericht. `--import` nur nach einem neuen Skript mit `class_name` oder neuen Ressourcen.
- **Abschluss:** Aufgaben erst bei erfüllter Abschlussbedingung nach `done/` verschieben. Vor dem Bericht Links, `git diff --check` und betroffene Tests prüfen und berichten, was tatsächlich geprüft wurde.
