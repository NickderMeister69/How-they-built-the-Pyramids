# Bericht 0.9.30 – Fayenceofen mit Welle

## Was ist neu
- Der Fayenceofen kann jetzt an eine Welle angeschlossen werden, so wie das Schleifrad.
  - Ohne Antrieb brennt er wie bisher (3,0 s je Ziegel auf Stufe 1).
  - Mit Welle wird er um den Faktor 1 + U/min ÷ 32 schneller. Bei 32 U/min oder mehr ist er doppelt so schnell. Je U/min braucht er 4 Belastung [V vI].
  - Bei Überlast brennt er ohne Antrieb weiter.
- Der Tooltip zeigt, ob eine Welle dranhängt, wie schnell sie dreht und welches Tempo daraus wird.
- Protokoll 42.

## Zum Prüfen
Eine Handkurbel bauen, eine Welle bis an den Ofen legen und kurbeln. Der Tooltip zeigt dann „Welle 8 U/min → Tempo ×1,25 · braucht 32 Belastung“, und der Ofen brennt alle 2,4 s statt alle 3 s.

## Tests
Logik 672/672, Netzwerk 196/196, Netzwerktest mit der EXE 196/196.
