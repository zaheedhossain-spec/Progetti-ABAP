# Piano di Studio — Algoritmi e Strutture Dati
### Ca' Foscari · Corso Bercu 2022-23
**Basato su: 20 esami reali analizzati + Knowledge Base completa**
**Obiettivo: 20–22/30 · Esame: 30 Giugno / 14 Luglio 2026**
*Rendere meccanico ogni pattern. Zero sprechi di tempo.*

---

## 1. STRUTTURA DELL'ESAME — cosa ti aspetta

| PARTE | DURATA | N. DOMANDE | PUNTI CADAUNA | TOTALE |
|-------|--------|:----------:|:-------------:|:------:|
| Parte I (quiz) | 30 min | 3 domande | 2 pt | 6 pt |
| Parte II (esercizi) | 2h 30min | 4 domande | 6 pt | 24 pt |
| **TOTALE** | | | | **30 pt** |

**Strategia per 20–22:** Parte I decente (4 pt) + 2 esercizi Parte II completi (12 pt) + 1–2 esercizi parziali (4–6 pt) = 20–22 pt.
Non devi essere perfetto su tutto. Devi essere **solido sui 3 argomenti OBBL. più frequenti** e raccogliere punti parziali su tutto il resto.

---

## 2. MAPPA PRIORITÀ — cosa studiare e cosa saltare

Dati dall'analisi di 20 esami reali. Pagine riferite agli appunti Ca' Foscari.

| PRIORITÀ | ARGOMENTO | FREQ. | PAGINE APPUNTI | VALE |
|----------|-----------|:-----:|----------------|:----:|
| **OBBL.** | Dijkstra (simula tabella + pseudocodice) | 18/20 | pp. 217–224 | 6+2 pt |
| **OBBL.** | Master Theorem / Complessità | 20/20 | pp. 25–28 + 46–49 | 2 pt |
| **OBBL.** | NP-completezza (P/NP/NPC + V/F) | 16/20 | pp. 249–256 | 2+2 pt |
| **OBBL.** | Floyd-Warshall (simula matrice) | 8/20 | pp. 231–237 | 6+2 pt |
| **OBBL.** | Prim (simula tabella + pseudocodice) | 11/20 | pp. 204–206 | 6+2 pt |
| **ALTA** | Alberi binari / generali (codice C++) | 15/20 | pp. 60–62 + 63–69 | 6 pt |
| **ALTA** | Hash Table (doppio hashing) | 10/20 | pp. 149–158 | 2+6 pt |
| **ALTA** | BST (costruzione, cancellazione) | 9/20 | pp. 70–85 | 6+2 pt |
| **ALTA** | Heap (max/min, operazioni, Build) | 13/20 | pp. 105–117 | 2+6 pt |
| **ALTA** | Kruskal + invarianza pesi MST | 9/20 | pp. 196–203 | 2+6 pt |
| **MEDIA** | Programmazione Dinamica (LCS) | 8/20 | pp. 169–175 | 6 pt |
| **MEDIA** | Counting Sort / Radix Sort | 6/20 | pp. 126–139 | 6 pt |
| **MEDIA** | Bellman-Ford | 3/20 | pp. 225–230 | 2 pt |
| **BASSA** | AVL / B-Alberi / RB-Tree | 1/20 | pp. 86–87 | SALTA |
| **BASSA** | Analisi ammortizzata | 0/20 | pp. 41–45 | SALTA |

> **Nota rispetto alla strategia 17 pt:** il tuo collega mirava a passare. Tu miri al massimo.
> Questo significa: non saltare Kruskal, non saltare Hash Table come esercizio (solo 2 pt), e padroneggiare
> le domande V/F di NP-completezza che valgono 2 pt extra in Parte I.

---

## 3. CALENDARIO 6 GIORNI — Obiettivo 17–20/30 (aggiornato 17/09/2026)

**Stato attuale:** fatto fino al Merge Sort (pp. ~140 circa).
**Strategia:** 2 giorni per finire il libro veloce → 4 giorni per meccanizzare gli argomenti degli esami.
Ogni giorno: **2–3 ore**. Schema: 50% lettura rapida → 50% esercizio su esami reali.

---

### FASE 1 — Finisci il libro (Giorni 1–2)

Lettura veloce: pseudocodice + complessità. **Niente approfondimento teorico.**

| GIORNO | DATA | ARGOMENTO | PAGINE | OBIETTIVO |
|--------|------|-----------|--------|-----------|
| 1 | 17 Set | Quick Sort · Heap Sort · Counting Sort · Radix Sort | pp. 120–139 | Pseudocodice + complessità a memoria. Sapere PERCHÉ Counting è Θ(n). |
| 2 | 18 Set | Grafi: BFS/DFS · Bellman-Ford · Dijkstra · Floyd-Warshall · Prim · Kruskal · DP (LCS) · NP | pp. 180–256 | Lettura rapida. Non simulare ancora — lo fai nella Fase 2. |

> **Regola Fase 1:** se una pagina non ha pseudocodice o tabella di complessità, saltala.

---

### FASE 2 — Meccanizza gli esami (Giorni 3–6)

Solo gli argomenti che compaiono in quasi ogni esame. Ogni sessione: leggi il pattern → simula su un esame reale.

| GIORNO | DATA | ARGOMENTO | PATTERN DA MECCANIZZARE | PUNTI IN GIOCO |
|--------|------|-----------|-------------------------|:--------------:|
| 3 | 19 Set | **Dijkstra** (priorità assoluta) | Tabella d[v]/π[v] passo per passo su grafo dato | 6 pt |
| 3 | 19 Set | **Prim** | Tabella key[v]/π[v] — differenza con Dijkstra | 6 pt |
| 4 | 20 Set | **Master Theorem** | Classificare T(n) in 3 mosse. Ricorrenze con iterazione | 2 pt |
| 4 | 20 Set | **NP-completezza** | V/F con 1 riga di giustificazione. Riduzioni P≤ₚQ | 2–4 pt |
| 5 | 21 Set | **Floyd-Warshall** | Simulazione matrice k=1..n passo per passo | 6 pt |
| 5 | 21 Set | **Alberi C++** | Template ricorsivo: conta nodi, altezza, somma, countGT | 6 pt |
| 6 | 22 Set | **SIMULAZIONE ESAME COMPLETO** | Esame 2024_06_12 o 2023_06_14 — cronometrato 30+150 min | verifica |

> **Target simulazione:** arrivare a 17 pt. Se ci sei → sei pronto. Se sei sotto 14 → identifica l'argomento carente e ripassa solo quello.

---

### Strategia punteggio 17–20

| FONTE | PUNTI REALISTICI |
|-------|:----------------:|
| Master Theorem (Parte I) | +2 |
| NP V/F con giustificazione (Parte I) | +2 |
| Heap o BST (Parte I) | +2 |
| Dijkstra completo con tabella (Parte II) | +6 |
| Prim o Floyd parziale (Parte II) | +3–4 |
| Alberi C++ parziale (Parte II) | +2 |
| **TOTALE** | **17–18** |

Un esercizio in più fatto bene → 20. **Non serve essere perfetto su tutto.**

---

## 4. PATTERN MECCANICI — come risolvere ogni esercizio

Memorizza il pattern, non la teoria. Alla sbarra conta la velocità di esecuzione.

---

### 4.1 Master Theorem

**Appunti: pp. 25–28 | Esercizi: pp. 46–49**

Forma: `T(n) = a·T(n/b) + f(n)`. Calcola `p = log_b(a)` e confronta con `f(n)`.

| PASSO | COSA FAI | ESEMPIO T(n)=4T(n/2)+n² |
|-------|----------|--------------------------|
| 1 | Identifica a, b, f(n) | a=4, b=2, f(n)=n² |
| 2 | Calcola p = log_b(a) | p = log_2(4) = 2 → n² |
| 3 | Confronta f(n) con n^p | f(n)=n² = n^p → stesso ordine |
| 4 | Applica il caso | Caso 2: T(n) = Θ(n² log n) |

**I 3 CASI in 10 secondi:**
- Caso 1: f(n) cresce MENO di n^p → `T(n) = Θ(n^p)`
- Caso 2: f(n) = Θ(n^p) → `T(n) = Θ(n^p · log n)`
- Caso 3: f(n) cresce PIÙ di n^p → `T(n) = Θ(f(n))` [verifica condizione di regolarità!]

> **Caso 2 esteso:** se f(n) = n^p · log^k(n) → `T(n) = Θ(n^p · log^(k+1)(n))`

**Errori che fanno perdere punti:**
- Dimenticare la verifica regolarità nel Caso 3: `a·f(n/b) ≤ c·f(n)` per c < 1
- Confondere log_b(a) con log_a(b)

---

### 4.2 Dijkstra — Cammini Minimi

**Appunti: pp. 217–224 | Esercizio tipo: p. 223**

| PASSO | AZIONE |
|-------|--------|
| 1. Setup | Tabella: nodo \| d[v] \| π[v]. Sorgente s: d[s]=0, tutti ∞, π=NIL. S={}, Q=V |
| 2. Scegli | Estrai da Q il nodo u con d[u] minimo |
| 3. Visita | Aggiungi u a S |
| 4. Rilassa | Per ogni v ∈ Adj[u]: se d[u]+w(u,v) < d[v] → d[v]=d[u]+w(u,v), π[v]=u |
| 5. Ripeti | Torna al passo 2 finché Q vuoto |
| 6. Risultato | d[v] = distanza minima. Segui π[] a ritroso per il cammino |

**Pseudocodice da scrivere all'esame:**
```
DIJKSTRA(G, s):
  per ogni v in V: d[v] = ∞; π[v] = NIL
  d[s] = 0
  S = {}; Q = V
  mentre Q ≠ {}:
    u = EXTRACT-MIN(Q)
    S = S ∪ {u}
    per ogni v adiacente a u:
      se d[u] + w(u,v) < d[v]:
        d[v] = d[u] + w(u,v)
        π[v] = u
```

**Errori che fanno perdere punti:**
- Non aggiornare π[v] quando rilassi
- Rilassare nodi già in S (Dijkstra non lo fa)
- Applicare con pesi negativi (usa Bellman-Ford)
- Non mostrare la tabella per passi → dimezzamento punteggio

---

### 4.3 Prim — MST

**Appunti: pp. 204–206 | Esercizio tipo: p. 206**

| PASSO | AZIONE |
|-------|--------|
| 1. Setup | Scegli radice r. key[r]=0, key[v]=∞ per tutti. π[v]=NIL. Q=V |
| 2. Scegli | Estrai da Q il nodo u con key[u] minimo |
| 3. Aggiorna | Per ogni v ∈ Adj[u] NON estratto: se w(u,v) < key[v] → key[v]=w(u,v), π[v]=u |
| 4. Ripeti | Torna al passo 2 finché Q vuoto |
| 5. MST | Archi MST = {(π[v], v) per ogni v ≠ r} |

**Differenza CRITICA Dijkstra vs Prim:**
- Dijkstra: `d[v] = d[u] + w(u,v)` — distanza TOTALE dalla sorgente
- Prim: `key[v] = w(u,v)` — peso del SINGOLO arco che connette v

---

### 4.4 Floyd-Warshall — All Pairs Shortest Paths

**Appunti: pp. 231–237 | Esercizio tipo: p. 236**

| PASSO | AZIONE |
|-------|--------|
| 1. Matrice D⁰ | D[i][i]=0, D[i][j]=w(i,j) se arco, ∞ altrimenti |
| 2. Itera k=1..n | Per ogni coppia (i,j): D[i][j] = min(D[i][j], D[i][k] + D[k][j]) |
| 3. Risultato | D[i][j] = cammino minimo da i a j |

**Trucco all'esame:** quando k=X, la riga X e la colonna X rimangono invariate. Aggiorna solo le celle dove `D[i][k] + D[k][j] < D[i][j]`.

**Proprietà da sapere a memoria:**
- `D[i][i] < 0` dopo FW → ciclo negativo ✅ VERO
- Ciclo positivo → `D[i][i] > 0` → **FALSO** (rimane 0, min() preferisce il cammino nullo)

---

### 4.5 NP-Completezza — Solo quello che chiede l'esame

**Appunti: pp. 249–256**

| CLASSE | DEFINIZIONE | ESEMPI |
|--------|-------------|--------|
| P | Risolvibili in tempo polinomiale | Dijkstra, Ordinamento, MST |
| NP | Soluzione verificabile in tempo polinomiale | SAT, Clique, Hamilton |
| NPC | In NP + NP-Hard. Se ne risolvi uno in P → P=NP | 3-SAT, Clique, Vertex Cover |

**Implicazioni V/F — schema da memorizzare (dato P ≤ₚ Q):**

| Affermazione | Risposta | Perché |
|---|:---:|---|
| Q ∈ P → P ∈ P | **VERO** | Composizione polinomi è polinomiale |
| P ∈ NPC → Q ∈ NPC (se Q∈NP) | **VERO** | Transitività riduzioni |
| TQ=O(n³) → TP=O(n³) | **FALSO** | Riduzione può amplificare: O((n²)³)=O(n⁶) |
| P ∈ P → Q ∈ P | **FALSO** | Vale il contrario |
| CLIQUE ≤ₚ 3-SAT | **VERO** | Per definizione NPC (tutti riducibili tra loro) |

**Regola d'oro:** Rispondendo V/F a NP senza giustificazione → 0 punti anche se corretto.

---

### 4.6 Hash Table — Doppio Hashing

**Appunti: pp. 149–158**

**Formula:**
```
h(k, i) = ( h1(k) + i · h2(k) ) mod m
```
dove i = tentativo (0,1,2,...), `h1(k) = k mod m`, `h2(k) = 1 + (k mod (m-2))`

**Pattern per inserire:**
1. Calcola h1(k) e h2(k)
2. i=0: posizione = h1(k) mod m
3. Se occupata, i=1: posizione = (h1+h2) mod m
4. Continua con i=2,3,... finché libera

**Errori tipici:** usare m invece di m-2 (o m-1) in h2 · dimenticare il mod m a ogni step

---

### 4.7 BST — Albero Binario di Ricerca

**Appunti: pp. 70–85**

| OPERAZIONE | LOGICA MECCANICA |
|-----------|-----------------|
| SEARCH(k) | Radice → se k<nodo: sx. Se k>nodo: dx. Ripeti. |
| INSERT(k) | Come SEARCH fino a NIL. Inserisci lì. |
| MINIMUM | Scendi sempre a sinistra. Ultimo nodo = minimo. |
| SUCCESSOR(x) | Se x ha figlio dx → MIN(sottoalbero dx). Altrimenti → sali finché sei figlio sx del padre. |
| DELETE(x) | 1) foglia: rimuovi. 2) 1 figlio: collega. 3) 2 figli: sostituisci con SUCCESSOR poi cancella successor. |

**Visita in-order BST → chiavi in ordine crescente** (chiesto spesso in Parte I)

---

### 4.8 Heap — Struttura e Operazioni

**Appunti: pp. 105–117**

Formule (array 1-based): Padre = ⌊i/2⌋ · Figlio sx = 2i · Figlio dx = 2i+1

```
MAX-HEAPIFY(A, i):
  l=2i; r=2i+1; largest=i
  se l≤heap-size e A[l]>A[largest]: largest=l
  se r≤heap-size e A[r]>A[largest]: largest=r
  se largest≠i: scambia A[i]↔A[largest]; MAX-HEAPIFY(A,largest)

BUILD-MAX-HEAP(A):
  per i = ⌊n/2⌋ scendendo fino a 1: MAX-HEAPIFY(A,i)
```

**Complessità da sapere:** BUILD-MAX-HEAP = Θ(n) (NON n log n — somma telescopica).

---

### 4.9 Kruskal + Invarianza Pesi MST

**Appunti: pp. 196–203**

```
KRUSKAL(G,w):
  A = ∅
  per ogni v: MAKE-SET(v)
  Ordina archi per peso crescente
  per ogni (u,v) in ordine:
    se FIND-SET(u) ≠ FIND-SET(v):
      A = A ∪ {(u,v)}; UNION(u,v)
  return A
```

**Invarianza trasformazioni (MOLTO chiesta):**

| Trasformazione | MST cambia? |
|---|:---:|
| w → w + c (costante) | NO — ordine invariato |
| w → c·w (c>0) | NO — ordine invariato |
| w → log(w) | NO — funzione monotona crescente |
| w → w² (con w>0) | NO — funzione monotona crescente |
| w → 1/w | **SÌ** — funzione decrescente → calcola Max Spanning Tree |

---

### 4.10 Algoritmi su Alberi — Pattern C++ Universale

**Appunti: pp. 60–62 + 63–69**

```cpp
// Template universale
int funzione(PNode u) {
    if (u == nullptr) return /* caso base */;
    int sx = funzione(u->left);
    int dx = funzione(u->right);
    return /* combina sx, dx, u->key */;
}
// Complessità: SEMPRE Θ(n)
```

**Varianti tipiche all'esame:**
- Conta nodi: `return 1 + f(sx) + f(dx)`
- Altezza: `return 1 + max(f(sx), f(dx))`
- Somma: `return u->key + f(sx) + f(dx)`
- CountGT(k): `return (u->key>k?1:0) + f(sx,k) + f(dx,k)`

---

### 4.11 Programmazione Dinamica — LCS

**Appunti: pp. 169–175**

Crea tabella (m+1)×(n+1). Riga 0 e colonna 0 = 0.

```
Per ogni cella (i,j):
  se X[i] == Y[j]:  C[i][j] = C[i-1][j-1] + 1
  altrimenti:        C[i][j] = max(C[i-1][j], C[i][j-1])

LCS length = C[m][n]
```

Per ricostruire: dalla cella [m][n], se X[i]==Y[j] → includi e vai in diagonale. Altrimenti vai verso il max.

---

## 5. COSA SALTARE — non perdere tempo qui

| ARGOMENTO | PAGINE | PERCHÉ |
|-----------|--------|--------|
| AVL, B-Alberi, Red-Black Tree | pp. 86–87 | 1/20 esami. Nessun esercizio pratico. |
| Analisi ammortizzata | pp. 41–45 | 0/20 esami. Mai chiesta come esercizio. |
| Dimostrazione Master Theorem | pp. 28–33 | Quasi mai chiesta. Chiede applicazione, non proof. |
| Greedy - Selezione attività | pp. 238–242 | Raro. Studia solo se hai tempo dopo il 14 luglio. |
| Bellman-Ford (approfondimento) | pp. 225–230 | 3/20 esami. Solo nozione base (numero RELAX = (V-1)·E). |
| Clique massima specifica | pp. 243–245 | Non generalizzabile come pattern d'esame. |
| Appendice teorica | pp. 262–270 | Mai chiesta. |

---

## 6. INDICE RAPIDO — pagine da studiare

| PRIORITÀ | ARGOMENTO | PAGINE DA STUDIARE | PAGINE DA SALTARE |
|----------|-----------|-------------------|-------------------|
| 1° | Master Theorem | 25–28 (teorema), 46–49 (esercizi) | 28–33 (dimostrazione) |
| 2° | Dijkstra | 217–224 | 225+ (Bellman-Ford) |
| 3° | Prim | 204–206 | — |
| 4° | Floyd-Warshall | 231–237 | 230 |
| 5° | NP-completezza | 249–256 | 246–248 (intro), 257–261 |
| 6° | Alberi (visite + codice) | 60–62 + 63–69 | 50–59 |
| 7° | Hash Table | 149–158 | 140–148, 158–159 |
| 8° | BST | 70–80 + 81–85 | 86–87 (AVL/RB) |
| 9° | Heap | 105–117 + 118–119 | — |
| 10° | Kruskal | 196–203 | — |
| 11° | LCS | 169–175 | 160–168 (taglio aste) |
| 12° | Counting + Radix Sort | 126–139 | — |

---

## 7. REGOLE D'ESAME E CONSIGLI PRATICI

### Gestione del tempo

- **Parte I (30 min):** ~10 min per domanda. Se non sai, metti la risposta più plausibile e vai avanti.
- **Parte II (2h 30min):** ~35 min per esercizio. Inizia SEMPRE da Dijkstra o Prim se ci sono.
- Se un esercizio si blocca: lascia spazio, passa al successivo, torna dopo.
- Scrivi SEMPRE qualcosa anche se parziale. Punti parziali esistono.

### Pseudocodice all'esame

- Non serve sintassi precisa. Usa linguaggio naturale + struttura algoritmica.
- Scrivi sempre: nome funzione, parametri, caso base, caso ricorsivo/iterativo.
- Per grafi: specifica la rappresentazione (lista adiacenza o matrice).
- Se non ricordi esattamente: scrivi il ragionamento in italiano strutturato.
- Per C++: SEMPRE prima riga `if (u == nullptr) return ...`

### Differenza tra 17 e 22

| Obiettivo 17 | Obiettivo 22 |
|---|---|
| Dijkstra parziale va bene | Dijkstra **completo** con tabella per passi (6 pt pieni) |
| Master Theorem meccanico | Master Theorem + **un esercizio ricorrenza extra** |
| V/F NP senza giustificazione | V/F NP con **1 riga di motivazione** (vale 2 pt invece di 0) |
| Skip Floyd-Warshall | Floyd-Warshall: **simulazione meccanica** (6 pt disponibili) |
| Skip Heap come esercizio | Heap: **Build-Max-Heap a mano** (vale 6 pt in Parte II) |
| Skip Kruskal | Kruskal: **solo la simulazione**, non la dimostrazione |

La differenza tra 17 e 22 è quasi tutta in **2 argomenti**: Floyd-Warshall e NP-completezza con giustificazione.
Sono entrambi meccanici — non richiedono creatività, solo pratica del pattern.

### Strategia per arrivare a 20–22

Scenario realistico con i 3 argomenti OBBL. prioritari:

- Master Theorem (Parte I): **+2 pt**
- NP-completezza con giustificazione (Parte I): **+2 pt**
- Heap o BST (Parte I): **+2 pt**
- Dijkstra completo (Parte II): **+6 pt**
- Floyd-Warshall o Prim parziale (Parte II): **+4 pt**
- Alberi C++ o Hash parziale (Parte II): **+2–4 pt**

**TOTALE STIMATO: 18–22 pt** — un esercizio in più fatto bene porta a 22.

> **Focus principale:** non sprecare i 6 pt di Dijkstra e non lasciare i 2 pt NP senza motivazione.
> Questi due errori da soli fanno la differenza tra 14 e 20.

---

## 8. SIMULAZIONE ESAME — come usare gli esami passati

Hai 20 esami passati. Usali così:

- Giorni 1–13: studia per argomento come da calendario
- Giorno 14–15: simula 1 esame completo cronometrato (30+150 min)
- Giorno 16 (29 giugno): ripasso veloce pattern, niente studio nuovo

**Ordine consigliato:** inizia dagli esami più recenti (2025_06_04, 2024_06_12) — più simili allo stile attuale del professore.

Le 2 simulazioni complete sono già nella Knowledge Base (Sezione 10): usale prima di fare gli esami reali per calibrarti.
**Target simulazione: arrivare a 20 pt.** Se ci arrivi → sei pronto. Se sei sotto 16 → identifica quale argomento ti manca e ripassa solo quello.

---

## 9. QUICK REFERENCE — numeri da sapere a memoria

```
log₂3 ≈ 1.58        log₂7 ≈ 2.81        log₃9 = 2

Floyd-Warshall:   Θ(n³) tempo,  Θ(n²) spazio
Dijkstra (heap):  O(E log V)
Prim (heap):      O(E log V)
Kruskal:          O(E log E) = O(E log V)
Bellman-Ford:     Θ(V·E),  numero RELAX = (V-1)·E
Build-Max-Heap:   Θ(n)   ← NON n log n!
BST bilanciato:   O(log n)
LCS:              Θ(m·n) tempo e spazio
```

---

*Piano generato il 13/09/2026 — calibrato per obiettivo 28-30/30*
*Knowledge Base completa disponibile in: knowledge_base_esame.md*
