# KNOWLEDGE BASE ESAME — Algoritmi e Strutture Dati
### Ca' Foscari University | Corso di Daniel Andrei Bercu | 2022-23

---

## INDICE

1. [Mappa dei Contenuti del Corso](#mappa-contenuti)
2. [Analisi degli Esami (2021-2026)](#analisi-esami)
3. [Statistiche di Frequenza per Argomento](#statistiche-frequenza)
4. [Argomenti del Corso — Teoria](#argomenti-teoria)
5. [Formule e Algoritmi Chiave](#formule-chiave)
6. [Errori Comuni agli Esami](#errori-comuni)
7. [Quick Revision](#quick-revision)
8. [Piano di Studio 10 Giorni](#piano-studio)
9. [Fase 5 — Flashcard & Active Recall](#flashcard)
10. [Fase 6 — Simulazioni Esame](#simulazioni)
11. [Fase 7 — Strategia Voto Massimo](#strategia)
4. [Argomenti del Corso — Teoria](#argomenti-teoria)
5. [Formule e Algoritmi Chiave](#formule-chiave)
6. [Errori Comuni agli Esami](#errori-comuni)
7. [Quick Revision](#quick-revision)
8. [Piano di Studio 10 Giorni](#piano-studio)

---

## 1. MAPPA DEI CONTENUTI DEL CORSO {#mappa-contenuti}

```
ASD Ca' Foscari
│
├── COMPLESSITÀ
│   ├── Classi asintotiche: O, Ω, Θ, o, ω
│   ├── Calcolo di complessità (cicli, ricorsione)
│   ├── Ricorrenze: sostituzione, iterazione, albero
│   └── Teorema Master (3 casi)
│
├── STRUTTURE DATI
│   ├── Dizionari: array ordinati, liste, BST, hash
│   ├── Heap (Max/Min) — vettore
│   ├── Code di priorità
│   └── Union-Find (Disjoint Set)
│
├── ALBERI
│   ├── Alberi binari: visite (pre/in/post/BFS)
│   ├── BST: search, insert, delete, successor
│   ├── Alberi generali (left-child right-sib)
│   └── Red-Black Trees (black-height)
│
├── ORDINAMENTO
│   ├── Insertion Sort, Merge Sort, Quick Sort, Heap Sort
│   ├── Counting Sort, Radix Sort (lineari)
│   └── Limiti inferiori ordinamento per confronti
│
├── HASH TABLES
│   ├── Concatenamento (chaining)
│   └── Indirizzamento aperto (lineare, doppio hashing)
│
├── PROGRAMMAZIONE DINAMICA
│   ├── Rod cutting, Fibonacci
│   ├── LCS (Longest Common Subsequence)
│   └── Sottostringa palindroma massima
│
├── GRAFI
│   ├── Rappresentazioni (matrice, liste adiacenza)
│   ├── BFS, DFS
│   ├── MST: Kruskal, Prim
│   ├── Cammini minimi: Dijkstra, Bellman-Ford, Floyd-Warshall
│   └── Cicli negativi, grafo fortemente connesso
│
├── ALGORITMI GREEDY
│   ├── Activity Selection
│   └── Proprietà del taglio (MST)
│
└── NP-COMPLETEZZA
    ├── Classi P, NP, NPC
    ├── Riduzioni polinomiali
    ├── Teorema fondamentale
    └── Problemi: CLIQUE, 3-SAT, Ciclo Hamiltoniano
```

---

## 2. ANALISI DEGLI ESAMI (2021–2026) {#analisi-esami}

### Struttura tipica di ogni esame
- **Parte 1** (3 esercizi): Teoria + Analisi complessità
- **Parte 2** (3-4 esercizi): Implementazione C/C++ + Algoritmi su grafi

### Esami analizzati (date disponibili nel file)
```
2021_06_14, 2021_06_30, 2021_08_26
2022_01_17, 2022_06_06, 2022_06_20, 2022_09_12
2023_01_10, 2023_06_05, 2023_06_20, 2023_09_11
2024_01_08, 2024_05_29, 2024_06_12, 2024_09_09
2025_01_16, 2025_06_04, 2025_06_18, 2025_09_24
2026_02_26
```
**TOTALE: ~20 esami analizzati**

---

## 3. STATISTICHE DI FREQUENZA PER ARGOMENTO {#statistiche-frequenza}

### ⭐⭐⭐ ALTISSIMA FREQUENZA (compare in quasi ogni esame)

| Argomento | Frequenza stimata | Note |
|-----------|:-----------------:|------|
| **Dijkstra** (algoritmo + simulazione) | ~90% | Sempre con tabella d/π |
| **Teorema Master** | ~85% | Confronto con algo noto |
| **Visite alberi** (pre/in/post/BFS) | ~80% | Spesso con BST |
| **Prim o Kruskal** (MST) | ~75% | Simulazione + correttezza |
| **Floyd-Warshall** | ~65% | Simulazione + matrice |
| **NP-completezza** (classi P/NP/NPC) | ~80% | Affermazioni V/F + teorema |
| **Hash Tables** (doppio hashing) | ~70% | Inserimento sequenza chiavi |
| **Programmazione su alberi** C++ | ~80% | Funzione ricorsiva + complessità |

### ⭐⭐ ALTA FREQUENZA (compare in molti esami)

| Argomento | Frequenza stimata |
|-----------|:-----------------:|
| Heap (Build, Heapify, proprietà) | ~65% |
| Bellman-Ford (relax, complessità) | ~50% |
| Ricorrenze (iterazione/albero) | ~60% |
| LCS / Programmazione Dinamica | ~45% |
| BST (costruzione, cancellazione, proprietà) | ~55% |
| Riduzione polinomiale (V/F implicazioni) | ~70% |
| Complessità dizionari (tabella) | ~40% |

### ⭐ MEDIA FREQUENZA

| Argomento | Frequenza stimata |
|-----------|:-----------------:|
| Counting Sort / Radix Sort | ~35% |
| Union-Find (algoritmo + simulazione) | ~30% |
| Red-Black Trees (black-height) | ~25% |
| Algoritmo Greedy (Insieme Indipendente) | ~40% |
| Trasformazioni pesi MST (Kruskal invarianza) | ~25% |

---

## 4. ARGOMENTI DEL CORSO — TEORIA {#argomenti-teoria}

---

### 4.1 CLASSI ASINTOTICHE

**Definizioni:**
- `f(n) = O(g(n))` → ∃ c, n₀ : f(n) ≤ c·g(n) per n ≥ n₀ (limite superiore)
- `f(n) = Ω(g(n))` → ∃ c, n₀ : f(n) ≥ c·g(n) per n ≥ n₀ (limite inferiore)
- `f(n) = Θ(g(n))` → f(n) = O(g(n)) AND f(n) = Ω(g(n))
- `f(n) = o(g(n))` → lim f(n)/g(n) = 0 (strettamente più piccola)
- `f(n) = ω(g(n))` → lim f(n)/g(n) = ∞

**Gerarchia:** O(1) ⊂ O(log n) ⊂ O(n) ⊂ O(n log n) ⊂ O(n²) ⊂ O(n³) ⊂ O(2ⁿ)

---

### 4.2 TEOREMA MASTER

**Forma:** T(n) = aT(n/b) + f(n), con a ≥ 1, b > 1

| Caso | Condizione | Risultato |
|------|-----------|-----------|
| **Caso 1** | f(n) = O(n^(log_b a - ε)) | T(n) = Θ(n^(log_b a)) |
| **Caso 2** | f(n) = Θ(n^(log_b a)) | T(n) = Θ(n^(log_b a) · log n) |
| **Caso 3** | f(n) = Ω(n^(log_b a + ε)) + regolarità | T(n) = Θ(f(n)) |

**Regolarità Caso 3:** a·f(n/b) ≤ c·f(n) per c < 1

**Esempi frequenti agli esami:**
```
T(n) = 4T(n/2) + n²    → log_2(4)=2, f(n)=Θ(n²) → CASO 2 → Θ(n² log n)
T(n) = 9T(n/3) + n     → log_3(9)=2, f(n)=O(n^1) → CASO 1 → Θ(n²)
T(n) = 3T(n/2) + n²    → log_2(3)≈1.58, f(n)=Θ(n²) → CASO 3 → Θ(n²)
T(n) = 8T(n/2) + n³    → log_2(8)=3, f(n)=Θ(n³) → CASO 2 → Θ(n³ log n)
T(n) = 16T(n/4) + n⁴   → log_4(16)=2, f(n)=Θ(n⁴) → CASO 3 → Θ(n⁴)
T(n) = 7T(n/2) + n²    → log_2(7)≈2.81, f(n)=O(n²) → CASO 1 → Θ(n^log₂7)
```

---

### 4.3 ALGORITMO DI DIJKSTRA ⭐⭐⭐

**Pseudocodice:**
```
DIJKSTRA(G, w, s)
1. INIT-SINGLE-SOURCE(G, s)   // d[v]=∞, π[v]=NIL, d[s]=0
2. S = ∅
3. Q = G.V                    // Coda di priorità
4. while Q ≠ ∅
5.   u = EXTRACT-MIN(Q)
6.   S = S ∪ {u}
7.   for each v ∈ Adj[u]
8.     RELAX(u, v, w)         // if d[v] > d[u]+w(u,v): d[v]=d[u]+w(u,v), π[v]=u
```

**Complessità:**
- Array lineare: O(V²)
- Heap binario: O(E log V)
- Heap di Fibonacci: O(E + V log V)

**Correttezza (per assurdo):**
Sia u il primo nodo estratto con d[u] ≠ δ(s,u). Esiste arco (x,y) con x∈S, y∈Q nel cammino minimo. 
Poiché x estratto correttamente: d[y] = δ(s,y) ≤ δ(s,u) ≤ d[u] ≤ d[y]. Contraddizione.

**Numero di RELAX:** esattamente m (tutti gli archi uscenti)

**⚠️ Non funziona con pesi negativi!**

---

### 4.4 FLOYD-WARSHALL ⭐⭐⭐

**Pseudocodice:**
```
FLOYD-WARSHALL(W)
1. D = W    // d[i][i]=0, d[i][j]=w(i,j) se arco, ∞ altrimenti
2. for k = 1 to n
3.   for i = 1 to n
4.     for j = 1 to n
5.       D[i][j] = min(D[i][j], D[i][k] + D[k][j])
6. return D
```

**Complessità:** Θ(n³) tempo, Θ(n²) spazio

**Proprietà diagonale:**
- dᵢᵢ = 0 sempre (dimostrazione per induzione, in assenza di cicli negativi)
- Se dᵢᵢ < 0 → ciclo negativo (VERO ⭐)
- Se grafo ha ciclo positivo → dᵢᵢ > 0 → **FALSO** (il min mantiene 0)

---

### 4.5 ALGORITMO DI PRIM ⭐⭐⭐

**Pseudocodice:**
```
PRIM(G, w, r)
1. for each u ∈ V: key[u]=∞, π[u]=NIL
2. key[r] = 0
3. Q = V
4. while Q ≠ ∅
5.   u = EXTRACT-MIN(Q)
6.   for each v ∈ Adj[u]
7.     if v ∈ Q and w(u,v) < key[v]
8.       key[v] = w(u,v), π[v] = u
```

**Correttezza:** Teorema del Taglio (arco leggero = arco sicuro per A)

**Complessità con heap binario:** O(E log V)

---

### 4.6 ALGORITMO DI KRUSKAL ⭐⭐

**Pseudocodice:**
```
KRUSKAL(G, w)
1. A = ∅
2. for each v: MAKE-SET(v)
3. Ordina archi per peso crescente
4. for each (u,v) in ordine:
5.   if FIND-SET(u) ≠ FIND-SET(v):
6.     A = A ∪ {(u,v)}
7.     UNION(u,v)
8. return A
```

**Complessità:** O(E log E) = O(E log V)

**Invarianza trasformazione pesi (Kruskal):**
- w → w + c : STESSO MST (traslazione costante, ordine preservato)
- w → c·w (c>0) : STESSO MST (moltiplicazione positiva)
- w → log(w) : STESSO MST (funzione monotona crescente)
- w → w² : STESSO MST (w>0, funzione monotona crescente)
- w → 1/w : MST DIVERSO (funzione decrescente → calcola MST massimo!)

---

### 4.7 BELLMAN-FORD ⭐⭐

```
BELLMAN-FORD(G, w, s)
1. INIT-SINGLE-SOURCE(G, s)
2. for i = 1 to |V|-1:
3.   for each (u,v) ∈ E: RELAX(u,v,w)
4. for each (u,v) ∈ E:
5.   if d[v] > d[u] + w(u,v): return FALSE  // ciclo negativo
6. return TRUE
```

**Complessità:** Θ(V·E)
**Numero esatto di RELAX:** (V-1)·E
**Fare più RELAX:** non compromette la correttezza

---

### 4.8 NP-COMPLETEZZA ⭐⭐⭐

**Definizioni:**
- **P** = problemi decisionali risolvibili in tempo polinomiale
- **NP** = problemi con certificato verificabile in tempo polinomiale
- **NPC** = Q ∈ NP AND ∀P'∈NP: P' ≤ₚ Q

**Teorema Fondamentale:** Se ∃P ∈ NPC ∩ P → P = NP

**Riduzione P ≤ₚ Q:** f calcolabile in tempo polinomiale O(nᵏ)
→ TP(n) = O(nᵏ) + TQ(O(nᵏ))

**Implicazioni CRUCIALI (domande frequentissime):**

Dato P ≤ₚ Q:

| Affermazione | Risposta | Giustificazione |
|---|:---:|---|
| TQ=O(n³) → TP=O(n³) | **FALSO** | Riduzione può essere quadratica → TP=O(n⁶) |
| TQ=O(3ⁿ) → TP=O(3ⁿ) | **FALSO** | f può amplificare l'esponente |
| Q ∈ P → P ∈ P | **VERO** | Composizione polinomi è polinomio |
| P ∈ NPC → Q ∈ NPC | **VERO** | Transitività: ∀P'∈NP: P'≤ₚP≤ₚQ |
| P ∈ NPC → Q ∉ NPC | **FALSO** | (opposto del punto sopra) |
| Q ∈ P, P ∉ NPC (P=P≤ₚQ, Q∈P) | **FALSO** | P potrebbe essere NPC (implicherebbe P=NP) |

**Problemi NPC noti:**
- 3-SAT-FNC (Cook, teorema fondamentale)
- CLIQUE (riduzione da 3-SAT)
- CICLO HAMILTONIANO
- VERTEX COVER

**⚠️ Tutti i problemi NPC sono riducibili l'uno all'altro!**
→ CLIQUE ≤ₚ 3-SAT-FNC (e viceversa) è SEMPRE VERO

---

### 4.9 HASH TABLES ⭐⭐⭐

**Doppio Hashing:**
```
h(k,i) = (h1(k) + i·h2(k)) mod m
```
Con h1(k) = k mod m, h2(k) = 1 + (k mod (m-2))

**Procedura inserimento:** partire da i=0, incrementare i a ogni collisione

**Complessità (indirizzamento aperto):**
- Caso medio ricerca: O(1/(1-α)) dove α = n/m
- Caso peggiore: O(n)
- Costruzione (caso medio): O(n/(1-α))
- Minimo/Predecessore: O(m) (nessun ordine!)

**Concatenamento:**
- Ricerca: O(1+α)
- Costruzione: Θ(n)
- Minimo/Predecessore: O(m+n)

---

### 4.10 HEAP ⭐⭐

**Proprietà Max-Heap:** A[parent(i)] ≥ A[i]

**Build-Max-Heap:** Θ(n) (non O(n log n) come sembrerebbe!)
```
BUILD-MAX-HEAP(A)
  A.heap_size = A.length
  for i = floor(n/2) down to 1:
    MAX-HEAPIFY(A, i)
```

**Proprietà importanti:**
- Elemento **massimo** in A[1]: O(1)
- Elemento **minimo** tra le foglie (posizioni n/2+1 ... n): O(n)
- **Ricerca** elemento generico: O(n) (non ordinato!)
- Incremento chiave (Heap-Increase-Key): O(log n) — risale verso radice
- Cancellazione elemento in posizione i: O(log n)
- **Build-Max-Heap** da array non ordinato: Θ(n)

**H[2] < H[3] per tutti gli i ≤ heapsize/2 → BST? NO!**
Esempio: il figlio sinistro sarebbe H[6] < H[7], ma H[6] e H[7] non hanno relazione con il nonno H[3]

---

### 4.11 BST — ALBERO BINARIO DI RICERCA ⭐⭐⭐

**Proprietà:** ∀ nodo x: chiavi sx ≤ key(x) ≤ chiavi dx

**Operazioni:** O(h) dove h = altezza
- Caso peggiore (degenere): h = n → O(n)
- Caso medio/bilanciato: h = log n → O(log n)

**Tree-Delete (cancellazione con 2 figli):**
1. Trova successore y = minimo del sottoalbero destro
2. Se y non è figlio diretto: y.right diventa figlio sinistro del padre di y
3. y prende la posizione di z (eredita figli)

**Visita in-order di BST → chiavi in ordine crescente** ⭐

**ATTENZIONE ai quiz:**
- "Se G aciclico → unico cammino tra u e v" → **VERO**
- "Se G connesso → altri cammini tra u e v" → **FALSO** (albero è connesso con unico cammino)
- "Se albero → numero cammini dipende da |E|" → **FALSO** (sempre esattamente 1)

---

### 4.12 ALGORITMI SU ALBERI — IMPLEMENTAZIONE C++ ⭐⭐⭐

**Pattern tipico** richiesto agli esami:

```cpp
// Struttura nodo
struct Node {
    int key;
    Node *left, *right, *p;  // a volte solo left/right
};
typedef Node* PNode;
typedef Node* PTree;  // o struct Tree { PNode root; }

// Funzione ausiliaria (post-order per calcoli bottom-up)
int auxFn(PNode u, /* parametri */, /* output refs */) {
    if (u == nullptr) return /* base case */;
    
    int left_result = auxFn(u->left, ...);
    int right_result = auxFn(u->right, ...);
    
    // elaborazione nodo corrente usando risultati figli
    // ...
    
    return /* risultato del sottoalbero */;
}

// Funzione principale
int mainFn(PTree t) {
    return auxFn(t, ...);
}
```

**Complessità:** SEMPRE T(n) = T(k) + T(n-k-1) + Θ(1) → **Θ(n)**

**Alberi generali (left-child right-sib):**
```cpp
struct NodeG {
    int key;
    NodeG *left_child;   // primo figlio
    NodeG *right_sib;    // fratello successivo
};
typedef NodeG* PNodeG;
```

---

### 4.13 PROGRAMMAZIONE DINAMICA ⭐⭐

**LCS (Longest Common Subsequence):**
```
lung[i,j] = 0                          se i=0 o j=0
           = lung[i-1,j-1] + 1        se xi = yj
           = max(lung[i,j-1], lung[i-1,j])  altrimenti
```
**Complessità:** Θ(m·n) tempo e spazio

**Fibonacci Bottom-Up:** Θ(n) tempo, Θ(n) spazio
```
F[0]=0, F[1]=1, F[i] = F[i-1] + F[i-2]
```

**Torre di Hanoi:**
T(n) = 2T(n-1) + 1 → T(n) = Θ(2ⁿ)

---

### 4.14 ALGORITMO GREEDY — INSIEME INDIPENDENTE MASSIMALE ⭐⭐

**MyAlgorithm (frequente agli esami):**
```
S = ∅
for i = 1 to n:
    if MyFunction(S, i):  // i non adiacente a nessun j∈S
        S = S ∪ {i}
return S
```

**Problema risolto:** Insieme Indipendente **Massimale** (non massimo!)

**Complessità:** O(n²)

**Il risultato dipende dalla numerazione dei vertici!**
→ Per massimizzare |S|: numerare prima i nodi periferici (basso grado)
→ Per minimizzare |S|: numerare prima i nodi centrali (alto grado)

---

## 5. FORMULE E ALGORITMI CHIAVE {#formule-chiave}

### Complessità Dizionari (tabella riassuntiva)

| Struttura | Ricerca | Minimo | Predecessore | Costruzione |
|-----------|---------|--------|--------------|-------------|
| Array ordinato | Θ(log n) | Θ(1) | Θ(1) | Θ(n log n) |
| BST | O(h) | O(h) | O(h) | Θ(n log n) |
| Hash (chain, caso medio) | O(1+α) | O(m+n) | O(m+n) | Θ(n) |
| Hash (ind. aperto, caso medio) | O(1/(1-α)) | O(m) | O(m) | O(n/(1-α)) |
| Hash (ind. aperto, caso peg.) | O(n) | O(m) | O(m) | O(n²) |
| Max-Heap | O(n) | O(n) | O(n) | Θ(n) |

*Per Max-Heap: Massimo = Θ(1), Cancellazione = O(log n)*

### Complessità Algoritmi di Ordinamento

| Algoritmo | Caso Migliore | Caso Medio | Caso Peggiore | Spazio | Stabile |
|-----------|:---:|:---:|:---:|:---:|:---:|
| Insertion Sort | O(n) | O(n²) | O(n²) | O(1) | Sì |
| Merge Sort | Θ(n log n) | Θ(n log n) | Θ(n log n) | O(n) | Sì |
| Quick Sort | Ω(n log n) | Θ(n log n) | O(n²) | O(log n) | No |
| Heap Sort | Ω(n log n) | Θ(n log n) | O(n log n) | O(1) | No |
| Counting Sort | — | Θ(n+k) | Θ(n+k) | Θ(n+k) | Sì |
| Radix Sort | — | Θ(d(n+k)) | Θ(d(n+k)) | Θ(n+k) | Sì |

---

## 6. ERRORI COMUNI AGLI ESAMI {#errori-comuni}

### ❌ Errori Teorema Master
- Dimenticare di verificare la **condizione di regolarità** nel Caso 3
- Confondere log_b(a) con log_a(b)
- Non semplificare f(n) prima di applicare il teorema (es. 7m + log m → Θ(m))

### ❌ Errori Dijkstra
- Applicare Dijkstra con **pesi negativi** (non funziona!)
- Dimenticare di aggiornare π[v] nel RELAX
- Confondere Prim con Dijkstra (Prim aggiorna key[v] = w(u,v), non d[u]+w(u,v))

### ❌ Errori Floyd-Warshall
- Credere che d[i][i] > 0 se c'è un ciclo positivo → **FALSO** (rimane 0)
- Dimenticare che la prima riga/colonna k rimane invariata nell'iterazione k

### ❌ Errori NP-Completezza
- Credere che P ∈ P implichi Q ∈ P (vale il contrario: Q ∈ P → P ∈ P)
- Credere che GI ≤ₚ CLIQUE dimostri P=NP (è banalmente vero per definizione di NPC!)
- Confondere "riducibile a" con "più difficile di"

### ❌ Errori Hash Table (doppio hashing)
- Calcolare h2(k) con m invece di m-2 (o il valore corretto fornito)
- Dimenticare di usare h(k,i) = (h1(k) + i·h2(k)) **mod m** a ogni passo

### ❌ Errori Grafi/MST
- Usare Dijkstra per grafi non orientati senza verificare i pesi
- Non verificare la **proprietà del ciclo** per l'MST (arco pesante in ciclo → non è MST)
- Confondere MST massimale con massimo (Kruskal restituisce sempre un singolo MST)

### ❌ Errori Implementazione C++
- Non gestire il caso base (nullptr) nella ricorsione
- Restituire solo la somma senza aggiornare il max (errore in funzioni ausiliarie)
- Dimenticare `&` per parametri passati per riferimento

---

## 7. QUICK REVISION {#quick-revision}

### 🔥 Cose da sapere a memoria

**Teorema Master — i 3 casi:**
1. f(n) cresce MENO di n^(log_b a) → risultato: n^(log_b a)
2. f(n) cresce UGUALE a n^(log_b a) → risultato: n^(log_b a) · log n
3. f(n) cresce PIÙ di n^(log_b a) + regolarità → risultato: f(n)

**log₂3 ≈ 1.58, log₂7 ≈ 2.81, log₂9 = log₃9·(log₂3) — ma log₃9 = 2!**

**Complessità fondamentali:**
- Floyd-Warshall: Θ(n³)
- Dijkstra (heap): O(E log V)
- Prim (heap): O(E log V)
- Kruskal: O(E log E)
- Bellman-Ford: Θ(VE)
- Build-Max-Heap: Θ(n)
- BST (bilanciato): O(log n)

**NPC check:**
- CLIQUE ∈ NPC ✓
- CICLO HAMILTONIANO ∈ NPC ✓
- 3-SAT ∈ NPC ✓
- Ricerca in array ∈ P ✓
- Cammini minimi (Dijkstra) ∈ P ✓

**Domande vero/falso più frequenti:**

| Domanda | Risposta |
|---------|:--------:|
| G aciclico → unico cammino u-v | ✅ VERO |
| G connesso → più cammini u-v | ❌ FALSO |
| Se G albero → ω(G) = 2 | ✅ VERO |
| Se ω(G) ≥ 3 → G ciclico | ✅ VERO |
| Se ω(G) < 3 → G aciclico | ❌ FALSO (C4 ha ω=2 ma è ciclico) |
| d[i][i] < 0 → ciclo negativo (FW) | ✅ VERO |
| Ciclo positivo → d[i][i] > 0 (FW) | ❌ FALSO |
| P ≤ₚ Q, Q∈P → P∈P | ✅ VERO |
| P ≤ₚ Q, P∈P → Q∈P | ❌ FALSO |
| P ≤ₚ Q, P∈NPC → Q∈NPC | ✅ VERO |
| CLIQUE ≤ₚ 3-SAT esiste | ✅ VERO (per def. NPC) |

---

## 8. PIANO DI STUDIO 10 GIORNI {#piano-studio}

### Schema generale
```
GIORNI 1-2: COMPLESSITÀ + TEOREMA MASTER
GIORNI 3-4: STRUTTURE DATI + ALBERI + IMPLEMENTAZIONI C++
GIORNI 5-6: GRAFI — CAMMINI MINIMI (Dijkstra, Bellman-Ford, Floyd-Warshall)
GIORNI 7-8: MST (Prim, Kruskal) + NP-COMPLETEZZA
GIORNI 9:   HASH TABLES + ORDINAMENTO + PROGRAMMAZIONE DINAMICA
GIORNO 10:  SIMULAZIONE ESAME COMPLETO
```

### Giorno 1-2: Complessità + Teorema Master
**Obiettivi:**
- [ ] Conoscere le 5 classi asintotiche (O, Ω, Θ, o, ω)
- [ ] Applicare Teorema Master a qualsiasi ricorrenza
- [ ] Metodo dell'iterazione (srotolamento)
- [ ] Metodo dell'albero di ricorsione

**Esercizi da fare:**
- Risolvere le ricorrenze degli esami 2021_08_26, 2022_01_17 (ESE3), 2023_01_10 (ESE3)
- Confrontare sempre con Floyd-Warshall, Kruskal, Dijkstra

### Giorno 3-4: Strutture Dati + Alberi
**Obiettivi:**
- [ ] Visite alberi (pre/in/post/BFS) — saper fare a mano
- [ ] BST: costruzione da visita, cancellazione con successore
- [ ] Heap: Build-Max-Heap simulazione
- [ ] Implementare funzioni ricorsive su alberi in C++

**Esercizi da fare:**
- Ricostruire BST da visita post-ordine (2023_09_11, 2025_06_04)
- Implementare funzione che conta/verifica proprietà su nodi

### Giorno 5-6: Cammini Minimi
**Obiettivi:**
- [ ] Simulare Dijkstra con tabella d/π (deve essere automatico!)
- [ ] Simulare Floyd-Warshall con matrici
- [ ] Sapere correttezza Dijkstra (dimostrazione per assurdo)
- [ ] Bellman-Ford: quando usarlo, numero di RELAX

**Esercizi da fare:**
- Almeno 3 simulazioni complete di Dijkstra da esami diversi
- Almeno 2 simulazioni Floyd-Warshall

### Giorno 7-8: MST + NP-Completezza
**Obiettivi:**
- [ ] Simulare Prim con tabella key/π
- [ ] Simulare Kruskal con Union-Find
- [ ] Verificare se un insieme di archi è MST (proprietà ciclo)
- [ ] Dimostrare il Teorema Fondamentale NP-completezza
- [ ] Rispondere a domande V/F su riduzioni polinomiali

**Esercizi da fare:**
- Simulazioni Prim/Kruskal (2021_06_14, 2021_06_30, 2026_02_26)
- Tutte le domande NP degli esami

### Giorno 9: Hash + Sorting + DP
**Obiettivi:**
- [ ] Inserire sequenza con doppio hashing
- [ ] LCS ricorrenza + algoritmo top-down
- [ ] Counting Sort e Radix Sort

### Giorno 10: Simulazione Esame
- Scegliere un esame a caso tra quelli analizzati
- Risolvere in 2 ore senza consultare appunti
- Correggere con la knowledge base

---

## NOTE FINALI

**I 5 argomenti più probabili nel prossimo esame:**
1. Dijkstra (simulazione con tabella)
2. Teorema Master (confronto con algoritmo noto)
3. NP-completezza (affermazioni V/F + teorema)
4. Implementazione C++ su alberi (funzione ricorsiva)
5. Floyd-Warshall O Prim/Kruskal (simulazione)

**Strategia massimo voto:**
- Nella Parte 1: rispondere a TUTTI gli esercizi, anche parzialmente
- Nella Parte 2: per gli algoritmi su grafi, mostrare SEMPRE la tabella delle iterazioni
- Per le implementazioni C++: scrivere SEMPRE la relazione di ricorrenza e la sua soluzione
- Per le domande V/F: fornire SEMPRE la dimostrazione o il controesempio

---

*Knowledge base creata il 13/09/2026 — Analisi di ~20 esami Ca' Foscari 2021-2026*

---

## 9. FASE 5 — FLASHCARD & ACTIVE RECALL {#flashcard}

---

### 📇 MAZZO 1 — CLASSI ASINTOTICHE & TEOREMA MASTER

**FC-01**
> **D:** Qual è la differenza tra O e Θ?
> **R:** O è limite superiore (f ≤ c·g), Θ è limite stretto (sia O che Ω). Se f(n) = Θ(g(n)) allora sicuramente f(n) = O(g(n)), ma non viceversa. Es: n = O(n²) ma n ≠ Θ(n²).

**FC-02**
> **D:** Enuncia il Teorema Master. Quanti casi esistono?
> **R:** T(n) = aT(n/b) + f(n), a≥1, b>1. Tre casi basati su confronto tra f(n) e n^(log_b a):
> - Caso 1: f "più piccola" → T=Θ(n^(log_b a))
> - Caso 2: f "uguale" → T=Θ(n^(log_b a)·log n)
> - Caso 3: f "più grande" + regolarità → T=Θ(f(n))

**FC-03**
> **D:** T(n) = 4T(n/2) + n³ — quale caso del Teorema Master?
> **R:** log_2(4)=2, f(n)=n³=Ω(n^(2+1)). Caso 3. Verifica regolarità: 4·(n/2)³ = n³/2 ≤ c·n³ ✓ → **T(n)=Θ(n³)**

**FC-04**
> **D:** T(n) = 2T(n/2) + n log n — quale caso?
> **R:** log_2(2)=1, f(n)=n log n. Confronto con n¹: n log n è "lievemente" maggiore di n, ma NON Ω(n^(1+ε)) per ε>0 fisso. Il Teorema Master standard **non si applica**. (Caso "gap")

**FC-05**
> **D:** Qual è la complessità del metodo dell'iterazione applicato a T(n) = T(n-1) + n?
> **R:** Srotolando: n + (n-1) + (n-2) + … + 1 = n(n+1)/2 → **Θ(n²)**

**FC-06**
> **D:** Nell'albero di ricorsione di T(n) = 2T(n/2) + n, quanti livelli ci sono?
> **R:** log₂n livelli. Costo per livello = n (costante). Totale = n·log₂n → **Θ(n log n)**

---

### 📇 MAZZO 2 — DIJKSTRA

**FC-07**
> **D:** Dijkstra funziona con pesi negativi?
> **R:** **NO.** L'assunzione fondamentale è che i pesi siano non negativi. Con pesi negativi la greedy property decade: estrarre il minimo dalla coda non garantisce che sia definitivo.

**FC-08**
> **D:** Qual è la complessità di Dijkstra con heap binario?
> **R:** O(E log V). V EXTRACT-MIN da O(log V) ciascuna + E RELAX con possibile DECREASE-KEY O(log V) ciascuno.

**FC-09**
> **D:** Qual è il numero esatto di operazioni RELAX eseguite da Dijkstra?
> **R:** Esattamente **|E|** (tutti gli archi vengono rilassati una volta, quando l'estremo di partenza viene estratto da Q).

**FC-10**
> **D:** Come funziona RELAX(u, v, w)?
> **R:** `if d[v] > d[u] + w(u,v): d[v] = d[u] + w(u,v); π[v] = u`

**FC-11**
> **D:** Descrivi in 3 passi la dimostrazione di correttezza di Dijkstra.
> **R:** (Per assurdo) Sia u il primo nodo estratto con d[u] ≠ δ(s,u). Allora esiste un cammino minimo con un arco (x,y) dove x∈S, y∉S. Siccome x è stato estratto correttamente: d[y] ≤ d[u]. Ma u è stato estratto prima di y → d[u] ≤ d[y]. Quindi d[u] = d[y] = δ(s,u). Contraddizione.

**FC-12**
> **D:** Qual è la differenza tra Dijkstra e Prim?
> **R:** Dijkstra aggiorna `d[v] = d[u] + w(u,v)` (cammino minimo). Prim aggiorna `key[v] = w(u,v)` (peso dell'arco singolo). Strutturalmente identici, semanticamente diversi.

---

### 📇 MAZZO 3 — FLOYD-WARSHALL

**FC-13**
> **D:** Floyd-Warshall risolve quale problema?
> **R:** **All-pairs shortest paths** (cammini minimi tra tutte le coppie di nodi). Funziona anche con pesi negativi (ma non cicli negativi).

**FC-14**
> **D:** Cosa indica d[i][i] < 0 dopo Floyd-Warshall?
> **R:** **Ciclo negativo** raggiungibile da i. ✅ VERO

**FC-15**
> **D:** Se il grafo ha un ciclo di peso positivo, d[i][i] > 0 dopo Floyd-Warshall?
> **R:** **FALSO.** Floyd-Warshall prende sempre il minimo. Il cammino "non muoversi" (lunghezza 0) viene sempre preferito a qualsiasi ciclo positivo. Quindi d[i][i] rimane 0.

**FC-16**
> **D:** Complessità di Floyd-Warshall in tempo e spazio?
> **R:** Tempo: **Θ(n³)**. Spazio: **Θ(n²)** (matrice n×n).

**FC-17**
> **D:** Quanti cicli annidati ha Floyd-Warshall e cosa rappresentano gli indici?
> **R:** 3 cicli for: k (nodo intermedio, da 1 a n), i (sorgente), j (destinazione). D[i][j] = min(D[i][j], D[i][k]+D[k][j]).

---

### 📇 MAZZO 4 — MST (PRIM & KRUSKAL)

**FC-18**
> **D:** Enuncia il Teorema del Taglio (Cut Property).
> **R:** Dato un taglio (S, V\S), se l'arco (u,v) è il **leggero** (peso minimo) che attraversa il taglio, allora (u,v) è sicuro per qualsiasi insieme A ⊆ MST che non taglia S.

**FC-19**
> **D:** Kruskal usa quale struttura dati internamente?
> **R:** **Union-Find** (Disjoint Set) con MAKE-SET, FIND-SET, UNION. Serve per verificare se due nodi sono già nello stesso albero (evitare cicli).

**FC-20**
> **D:** Trasformazione pesi w → 1/w. Il MST cambia?
> **R:** **SÌ, cambia.** La funzione f(x)=1/x è decrescente, quindi inverte l'ordine: Kruskal su w→1/w calcola il **Maximum Spanning Tree** del grafo originale.

**FC-21**
> **D:** Quali trasformazioni dei pesi lasciano invariato il MST di Kruskal?
> **R:** Qualsiasi funzione **monotona crescente**: w+c, c·w (c>0), log(w), w², ecc. Preservano l'ordinamento relativo degli archi.

**FC-22**
> **D:** Complessità di Kruskal vs Prim?
> **R:** Kruskal: O(E log E) = O(E log V). Prim con heap binario: O(E log V). Asintoticamente uguali, ma Kruskal è migliore su grafi sparsi, Prim su grafi densi.

---

### 📇 MAZZO 5 — NP-COMPLETEZZA

**FC-23**
> **D:** Enuncia il Teorema Fondamentale di NP-completezza.
> **R:** Se ∃ problema Q tale che Q ∈ NPC ∩ P, allora **P = NP**. (Tutti i problemi NP diventerebbero risolvibili in tempo polinomiale.)

**FC-24**
> **D:** Dato P ≤ₚ Q e Q ∈ P, cosa possiamo concludere su P?
> **R:** **P ∈ P.** La riduzione è polinomiale, quindi la composizione di due algoritmi polinomiali è polinomiale.

**FC-25**
> **D:** Dato P ≤ₚ Q e P ∈ NPC, cosa possiamo concludere su Q?
> **R:** **Q ∈ NPC** (se Q ∈ NP). Qualsiasi problema NP si riduce a P che si riduce a Q → Q è NP-hard. Se Q ∈ NP anche Q ∈ NPC.

**FC-26**
> **D:** Se Q risolve in O(n³), allora anche P risolve in O(n³) (dato P ≤ₚ Q)?
> **R:** **FALSO.** La riduzione f può avere complessità O(n²), quindi l'input a Q può avere dimensione O(n²), rendendo P risolvibile in O((n²)³) = O(n⁶).

**FC-27**
> **D:** CLIQUE ≤ₚ 3-SAT è vero o falso?
> **R:** **VERO.** Per definizione di NPC: tutti i problemi NPC sono riducibili polinomialmente l'uno all'altro (e ogni problema NP si riduce a qualsiasi problema NPC).

**FC-28**
> **D:** 3-SAT ∈ NPC. Questo dimostra P=NP?
> **R:** **NO.** NPC significa che è il "più difficile" in NP, non che sia in P. Per dimostrare P=NP dovresti trovare un algoritmo polinomiale per 3-SAT (o qualsiasi NPC).

---

### 📇 MAZZO 6 — HASH TABLES

**FC-29**
> **D:** Formula del doppio hashing?
> **R:** `h(k,i) = (h₁(k) + i·h₂(k)) mod m` con `h₁(k) = k mod m`, `h₂(k) = 1 + (k mod (m-2))`. L'offset iniziale è i=0, si incrementa a ogni collisione.

**FC-30**
> **D:** Con indirizzamento aperto, α = 0.5. Qual è il costo medio di una ricerca senza successo?
> **R:** O(1/(1-α)) = O(1/(0.5)) = **O(2)** = O(1) in media. Con α→1 il costo esplode.

**FC-31**
> **D:** Qual è il costo di trovare il minimo in una Hash Table con indirizzamento aperto?
> **R:** **O(m)** — bisogna scansionare tutte le m celle, non esiste struttura d'ordine.

**FC-32**
> **D:** Differenza di complessità costruzione: concatenamento vs indirizzamento aperto?
> **R:** Concatenamento: **Θ(n)**. Indirizzamento aperto: **O(n/(1-α))** caso medio, **O(n²)** caso peggiore.

---

### 📇 MAZZO 7 — HEAP & ORDINAMENTO

**FC-33**
> **D:** Complessità di BUILD-MAX-HEAP? Perché non è O(n log n)?
> **R:** **Θ(n).** Anche se MAX-HEAPIFY è O(log n), i nodi profondi eseguono meno lavoro. La somma telescopica converge a Θ(n).

**FC-34**
> **D:** Dove si trovano gli elementi minimi in un Max-Heap?
> **R:** Tra le **foglie** (posizioni n/2+1 … n). Non c'è garanzia su quale sia il minimo — va trovato in O(n).

**FC-35**
> **D:** Quick Sort è stabile?
> **R:** **NO.** L'operazione PARTITION può spostare elementi uguali. Merge Sort è stabile.

**FC-36**
> **D:** Limite inferiore per l'ordinamento per confronti?
> **R:** **Ω(n log n).** Qualsiasi algoritmo basato su confronti deve eseguire almeno n log n confronti nel caso peggiore (albero decisionale con n! foglie).

---

### 📇 MAZZO 8 — BST & ALBERI

**FC-37**
> **D:** La visita in-order di un BST produce quale risultato?
> **R:** Le chiavi in **ordine crescente**. (In-order: visita sx, radice, dx — nel BST la proprietà garantisce che sx < radice < dx.)

**FC-38**
> **D:** Come si esegue la cancellazione di un nodo con 2 figli in un BST?
> **R:** Trovare il **successore** (minimo del sottoalbero destro), copiarne la chiave nel nodo da cancellare, poi cancellare il successore (che ha al più 1 figlio).

**FC-39**
> **D:** Complessità di tutte le operazioni BST in termini di altezza h?
> **R:** **O(h)** per search, insert, delete, min, max, successor. Con h=O(log n) bilanciato → O(log n). Con h=n degenere → O(n).

**FC-40**
> **D:** Struttura "left-child right-sibling": cosa rappresentano i due puntatori?
> **R:** `left_child` → primo figlio. `right_sib` → fratello successivo (stesso livello). Permette di rappresentare alberi con grado arbitrario come alberi binari.

---

### 📇 MAZZO 9 — GRAFI & PROPRIETÀ

**FC-41**
> **D:** Un grafo G è aciclico. Vale che tra ogni coppia u,v esiste esattamente un cammino?
> **R:** **Solo se G è anche connesso** (cioè è un albero). Se G è aciclico ma non connesso, alcune coppie non hanno cammino.

**FC-42**
> **D:** ω(G) < 3 implica G aciclico?
> **R:** **FALSO.** Il ciclo C₄ (quadrato) ha ω(C₄)=2 ma è ciclico.

**FC-43**
> **D:** Bellman-Ford in quante iterazioni garantisce i cammini minimi?
> **R:** **|V|-1 iterazioni** (ogni iterazione rilassa tutti gli archi E). Totale RELAX = (V-1)·E.

**FC-44**
> **D:** Come Bellman-Ford rileva cicli negativi?
> **R:** Dopo V-1 iterazioni, esegue un'ulteriore scansione: se esiste ancora un arco (u,v) con d[v] > d[u]+w(u,v) → ciclo negativo raggiungibile.

---

### 📇 MAZZO 10 — IMPLEMENTAZIONE C++

**FC-45**
> **D:** Qual è il pattern standard per una funzione ausiliaria su alberi in C++?
> **R:** Funzione ricorsiva con parametro `PNode u`. Base case: `if (u == nullptr) return ...`. Ricorsione: calcola risultati su `u->left` e `u->right`, poi combina.

**FC-46**
> **D:** Complessità di qualsiasi funzione che visita ogni nodo dell'albero esattamente una volta?
> **R:** **Θ(n).** La ricorrenza T(n) = T(k) + T(n-k-1) + O(1) si risolve sempre in Θ(n) per qualsiasi valore di k.

**FC-47**
> **D:** Come si passa un parametro per output in C++?
> **R:** Usando il passaggio per **riferimento**: `void fn(int& result)`. Alternativa: puntatore `int* result`. Mai dimenticare `&` quando si vuole modificare il valore.

---

### 🎯 MINI QUIZ — VERO/FALSO RAPIDO

Rispondi V o F prima di guardare la risposta:

```
1. f(n) = Θ(g(n)) → f(n) = O(g(n))                          [V]
2. f(n) = O(g(n)) → f(n) = Θ(g(n))                          [F]
3. Dijkstra funziona con archi a peso negativo                [F]
4. Build-Max-Heap ha complessità Θ(n)                         [V]
5. La visita in-order BST dà elementi in ordine crescente     [V]
6. Merge Sort è stabile                                       [V]
7. Quick Sort è stabile                                       [F]
8. Floyd-Warshall: ciclo positivo → d[i][i] > 0              [F]
9. Floyd-Warshall: d[i][i] < 0 → ciclo negativo              [V]
10. P ≤ₚ Q, Q∈P → P∈P                                        [V]
11. P ≤ₚ Q, P∈P → Q∈P                                        [F]
12. CLIQUE ≤ₚ 3-SAT è sempre vero                            [V]
13. Se G albero connesso → unico cammino tra u,v              [V]
14. G connesso → più cammini tra u,v                          [F]
15. ω(G) < 3 → G aciclico                                     [F]
16. h₂(k) nel doppio hashing usa m-2 (non m)                  [V]
17. Kruskal: w→w² lascia invariato il MST (se w>0)            [V]
18. Kruskal: w→1/w lascia invariato il MST                    [F]
```

---

### 🎯 DOMANDE DA ORALE

1. Perché Dijkstra non funziona con pesi negativi? Dai un controesempio.
2. Dimostra che Build-Max-Heap è Θ(n) e non O(n log n).
3. Enuncia e dimostra il Teorema Fondamentale dell'NP-completezza.
4. Qual è la differenza tra NP e NPC?
5. Perché Kruskal usa Union-Find? Cosa succede senza?
6. Spiega la differenza tra Prim e Dijkstra — codice e semantica.
7. Perché il limite inferiore dell'ordinamento per confronti è Ω(n log n)?
8. In Floyd-Warshall, perché la diagonale rimane 0 anche con cicli positivi?
9. Cosa succede se eseguiamo più di V-1 iterazioni di Bellman-Ford?
10. Implementa una funzione C++ che calcola l'altezza di un albero binario.

---

## 10. FASE 6 — SIMULAZIONI ESAME {#simulazioni}

---

### 🧪 SIMULAZIONE A — Stile 2024/2025

**Tempo: 2 ore | Punteggio: 30/30**

---

**PARTE 1 — Teoria e Complessità**

**Esercizio 1 (6 pt): Classi asintotiche e Teorema Master**

(a) Ordina le seguenti funzioni per crescita asintotica:
```
f₁(n) = n^(1.5)
f₂(n) = n·log²n
f₃(n) = 2^(log n)    [hint: 2^(log₂n) = n]
f₄(n) = n·log(n²)
f₅(n) = n^(log₂3)
```

(b) Risolvi le ricorrenze con il Teorema Master (o giustifica se non applicabile):
```
T₁(n) = 3T(n/3) + n
T₂(n) = 5T(n/4) + n²
T₃(n) = 8T(n/2) + n³·log n
T₄(n) = T(n/2) + 1
```

---

**Esercizio 2 (8 pt): NP-Completezza**

Sia P ≤ₚ Q. Per ciascuna affermazione indica VERO o FALSO con giustificazione:

(a) Se Q è risolvibile in O(n⁴), allora P è risolvibile in O(n⁴).

(b) Se P ∈ NPC, allora Q ∈ NPC.

(c) Se Q ∈ P, allora P = NP.

(d) Se P ∈ NPC e Q ∈ NP, allora Q ∈ NPC.

(e) CLIQUE ≤ₚ CICLO-HAMILTONIANO è sempre vero.

---

**Esercizio 3 (6 pt): Hash Table con doppio hashing**

Sia m = 11, h₁(k) = k mod 11, h₂(k) = 1 + (k mod 9).

Inserisci in ordine le chiavi: **27, 38, 16, 49, 60, 5, 22**

Mostra la tabella finale e per ogni chiave che genera collisione indica quante probe sono state necessarie.

---

**PARTE 2 — Algoritmi**

**Esercizio 4 (5 pt): Cammini minimi — Dijkstra**

Dato il grafo orientato con nodi {s, A, B, C, D} e archi:
```
s→A: 4    s→C: 2
A→B: 3    A→C: 1
C→A: 1    C→D: 5
B→D: 2    D→B: 1
```
Esegui Dijkstra dalla sorgente s. Mostra la tabella con d[v] e π[v] dopo ogni iterazione.

---

**Esercizio 5 (5 pt): Programmazione su alberi — C++**

Data la struttura:
```cpp
struct Node { int key; Node *left, *right; };
typedef Node* PNode;
```

Implementa la funzione:
```cpp
int countGT(PNode root, int k);
```
che ritorna il numero di nodi con chiave strettamente maggiore di k.

Specifica: (a) complessità temporale, (b) relazione di ricorrenza.

---

### 🧪 SIMULAZIONE B — Stile 2022/2023

**Tempo: 2 ore | Punteggio: 30/30**

---

**PARTE 1**

**Esercizio 1 (6 pt): Teorema Master + Iterazione**

(a) Risolvi con il Teorema Master:
```
T(n) = 9T(n/3) + n²·log n
```

(b) Risolvi con il metodo dell'iterazione (srotolamento):
```
T(n) = 2T(n-1) + 1,  T(1) = 1
```

---

**Esercizio 2 (8 pt): Grafi — Floyd-Warshall**

Dato il grafo con matrice dei pesi iniziale:
```
     1    2    3    4
1  [ 0    3    ∞    7  ]
2  [ 8    0    2    ∞  ]
3  [ 5    ∞    0    1  ]
4  [ 2    ∞    ∞    0  ]
```

(a) Esegui Floyd-Warshall. Mostra la matrice D dopo k=1 e dopo k=4.

(b) La diagonale dopo l'esecuzione ha tutti zeri? Perché?

(c) Come rilevare la presenza di un ciclo negativo con questo algoritmo?

---

**Esercizio 3 (6 pt): MST — Kruskal**

Grafo non orientato con archi (e pesi): {(A,B,4), (A,C,2), (B,C,5), (B,D,10), (C,D,3), (C,E,7), (D,E,6)}.

(a) Esegui Kruskal. Mostra ogni passo con Union-Find.

(b) Il risultato cambia se trasformi i pesi con w → w + 100? Perché?

(c) Il risultato cambia se trasformi con w → 1/w? Perché?

---

**PARTE 2**

**Esercizio 4 (5 pt): Implementazione C++ — Alberi**

Implementa:
```cpp
bool isSymmetric(PNode root);
```
che ritorna true se l'albero è simmetrico (speculare rispetto alla radice).
Suggerimento: usa una funzione ausiliaria `isMirror(PNode a, PNode b)`.

---

**Esercizio 5 (5 pt): Heap**

(a) Dato l'array A = [3, 9, 2, 1, 4, 7, 8, 6, 5], esegui BUILD-MAX-HEAP. Mostra l'albero finale.

(b) Esegui EXTRACT-MAX. Mostra il nuovo heap.

(c) Qual è la complessità di trovare il terzo elemento più grande in un Max-Heap?

---

### ✅ SOLUZIONI SIMULAZIONE A

**ES1(a) — Ordinamento funzioni:**
```
2^(log₂n) = n = f₃
n·log(n²) = 2n·log n = f₄    (stessa classe di n log n)
n·log²n = f₂                  (n log²n)
n^(log₂3) ≈ n^1.58 = f₅
n^1.5 = f₁                    (uguale a n^1.5 ≈ f₅? NO: log₂3≈1.585 > 1.5!)

Ordine crescente: f₃ < f₄ = f₂* < f₁ < f₅
(*f₂ e f₄ stessa classe asintotica: entrambe Θ(n log n))
Corretto: n < n log n < n log²n < n^1.5 < n^log₂3
```

**ES1(b) — Teorema Master:**
```
T₁: a=3,b=3, log₃3=1, f(n)=n=Θ(n¹) → Caso 2 → Θ(n log n)
T₂: a=5,b=4, log₄5≈1.16, f(n)=n²=Ω(n^(1.16+ε)) → Caso 3
    Verifica: 5·(n/4)²=5n²/16 ≤ c·n² (c=5/16<1) ✓ → Θ(n²)
T₃: a=8,b=2, log₂8=3, f(n)=n³log n non è Θ(n³) puro → gap, non applicabile
T₄: a=1,b=2, log₂1=0, f(n)=1=Θ(n⁰) → Caso 2 → Θ(log n)
```

**ES2 — NP-completezza:**
```
(a) FALSO — la riduzione può espandere l'input, es. O(n²) → TP=O(n⁸)
(b) VERO — transitività delle riduzioni + Q∈NP
(c) FALSO — Q∈P → P∈P (non implica P=NP, a meno che P∈NPC)
(d) FALSO — serve anche che ∀P'∈NP: P'≤ₚQ, che non è garantito solo da P∈NPC
(e) VERO — tutti i problemi NPC sono riducibili l'uno all'altro per definizione
```

**ES3 — Hash Table (m=11, h₁=k mod 11, h₂=1+(k mod 9)):**
```
k=27: h₁=5, h₂=1+(27 mod 9)=1+0=1 → pos 5 (libera) → cella 5
k=38: h₁=5, h₂=1+(38 mod 9)=1+2=3 → pos 5 (piena), i=1→pos 8 → cella 8
k=16: h₁=5, h₂=1+(16 mod 9)=1+7=8 → pos 5 (piena), i=1→pos 13 mod 11=2 → cella 2
k=49: h₁=5, h₂=1+(49 mod 9)=1+4=5 → pos 5,10,4,9,3,8,... → scorrere
      i=0→5(piena), i=1→10, i=2→4, ... lib=10 → cella 10
k=60: h₁=5, h₂=1+(60 mod 9)=1+6=7 → i=0→5(piena), i=1→12 mod 11=1 → cella 1
k=5:  h₁=5, h₂=1+(5 mod 9)=1+5=6  → i=0→5(piena), i=1→11 mod 11=0 → cella 0
k=22: h₁=0, h₂=1+(22 mod 9)=1+4=5 → i=0→0(piena), i=1→5(piena), i=2→10(piena)
      i=3→15 mod 11=4 → cella 4

Tabella finale:
[0]=22 [1]=60 [2]=16 [3]=_ [4]=22* [5]=27 [6]=_ [7]=_ [8]=38 [9]=_ [10]=49
```

**ES4 — Dijkstra:**
```
Init: d[s]=0, tutti ∞. π tutti NIL.

Iter 1: Estrai s(0). Rilassa s→A: d[A]=4,π=s. Rilassa s→C: d[C]=2,π=s.
Iter 2: Estrai C(2). Rilassa C→A: d[A]=min(4,2+1)=3,π=A. Rilassa C→D: d[D]=7,π=C.
Iter 3: Estrai A(3). Rilassa A→B: d[B]=6,π=A. Rilassa A→C: già estratto.
Iter 4: Estrai B(6). Rilassa B→D: d[D]=min(7,6+2)=7 (no change, uguale).
Iter 5: Estrai D(7). Rilassa D→B: d[B]=min(6,7+1)=6 (no change).

Risultato: d[s]=0,d[A]=3,d[B]=6,d[C]=2,d[D]=7
π: π[A]=C, π[B]=A, π[C]=s, π[D]=C
```

**ES5 — countGT:**
```cpp
int countGT(PNode root, int k) {
    if (root == nullptr) return 0;
    int count = (root->key > k) ? 1 : 0;
    return count + countGT(root->left, k) + countGT(root->right, k);
}
```
Complessità: T(n) = T(k) + T(n-k-1) + Θ(1) → **Θ(n)**

---

### ✅ SOLUZIONI SIMULAZIONE B

**ES1(a):**
```
T(n)=9T(n/3)+n²log n: log₃9=2, f(n)=n²log n vs n²
f(n) = n²log n non è Θ(n²) puro, né Ω(n^(2+ε))
→ Il Teorema Master standard non si applica (caso gap logaritmico)
→ Risposta: T(n) = Θ(n² log²n) [estensione del Caso 2 con termine log]
```

**ES1(b):**
```
T(n) = 2T(n-1)+1, T(1)=1
Srotolamento: T(n) = 2T(n-1)+1 = 2(2T(n-2)+1)+1 = 4T(n-2)+3
= 2^k·T(n-k) + 2^k - 1
Stop quando n-k=1 → k=n-1:
T(n) = 2^(n-1)·T(1) + 2^(n-1) - 1 = 2^(n-1) + 2^(n-1) - 1 = 2^n - 1 → Θ(2^n)
```

**ES2 — Floyd-Warshall k=1:**
```
D⁰ (iniziale):         D¹ (dopo k=1, nodo intermedio=1):
  1  2  3  4            1   2   3   4
1[0  3  ∞  7]         1[0   3   ∞   7 ]
2[8  0  2  ∞]         2[8   0   2   ∞ ] → d[2,2]=min(0,8+3)=0; d[2,4]=min(∞,8+7)=15
3[5  ∞  0  1]         3[5   8   0   1 ] → d[3,2]=min(∞,5+3)=8
4[2  ∞  ∞  0]         4[2   5   ∞   0 ] → d[4,2]=min(∞,2+3)=5

D⁴ (finale):
  1  2  3  4
1[0  3  5  6]
2[7  0  2  3]
3[3  6  0  1]
4[2  5  7  0]

(b) Sì, la diagonale rimane 0: Floyd-Warshall prende il minimo, e il cammino "rest in place" ha costo 0, sempre preferito.
(c) Se d[i][i] < 0 dopo l'esecuzione → ciclo negativo.
```

**ES3 — Kruskal:**
```
Archi ordinati: (A,C,2),(C,D,3),(A,B,4),(B,C,5),(D,E,6),(C,E,7),(B,D,10)

1. (A,C,2): FIND(A)≠FIND(C) → UNION → A={A,C}
2. (C,D,3): FIND(C)≠FIND(D) → UNION → A={A,C,D}
3. (A,B,4): FIND(A)≠FIND(B) → UNION → A={A,B,C,D}
4. (B,C,5): FIND(B)=FIND(C) → SKIP (ciclo!)
5. (D,E,6): FIND(D)≠FIND(E) → UNION → A={A,B,C,D,E}
MST = {(A,C,2),(C,D,3),(A,B,4),(D,E,6)} peso=15

(b) w→w+100: STESSO MST. Traslazione costante, ordine invariato.
(c) w→1/w: MST DIVERSO. 1/w è decrescente → ordine invertito → Maximum Spanning Tree.
```

**ES4 — isSymmetric:**
```cpp
bool isMirror(PNode a, PNode b) {
    if (a == nullptr && b == nullptr) return true;
    if (a == nullptr || b == nullptr) return false;
    return (a->key == b->key)
        && isMirror(a->left, b->right)
        && isMirror(a->right, b->left);
}

bool isSymmetric(PNode root) {
    if (root == nullptr) return true;
    return isMirror(root->left, root->right);
}
```

**ES5 — Heap:**
```
(a) A=[3,9,2,1,4,7,8,6,5] → heap_size=9
BUILD-MAX-HEAP: heapify da i=4 a i=1
i=4: A[4]=1, figli A[8]=6,A[9]=5 → scambia 1↔6 → [3,9,2,6,4,7,8,1,5]
i=3: A[3]=2, figli A[6]=7,A[7]=8 → scambia 2↔8 → [3,9,8,6,4,7,2,1,5]
i=2: A[2]=9, figli A[4]=6,A[5]=4 → 9 già max, niente
i=1: A[1]=3, figli A[2]=9,A[3]=8 → scambia 3↔9 → [9,3,8,6,4,7,2,1,5]
     heapify su pos 2: A[2]=3, figli 6,4 → scambia 3↔6 → [9,6,8,3,4,7,2,1,5]
     heapify su pos 4: A[4]=3, figli 1,5 → scambia 3↔5 → [9,6,8,5,4,7,2,1,3]
Heap finale: [9,6,8,5,4,7,2,1,3]

(b) EXTRACT-MAX: togli 9, metti 3 in cima → [3,6,8,5,4,7,2,1]
    heapify: 3↔8 → [8,6,3,5,4,7,2,1] → 3↔7 → [8,6,7,5,4,3,2,1]
    Nuovo heap: [8,6,7,5,4,3,2,1]

(c) Terzo elemento più grande: O(1) — è uno dei nodi al secondo livello
    (radice = max, figli radice sono i due candidati successivi).
    Il terzo max è uno tra: A[2], A[3], A[4] → scansione O(1) su 3 elementi = O(1).
```

---

## 11. FASE 7 — STRATEGIA VOTO MASSIMO {#strategia}

---

### 🥇 ARGOMENTI ASSOLUTAMENTE DA PADRONEGGIARE (non uscire senza saperli)

| # | Argomento | Probabilità uscita | Punti tipici |
|---|-----------|:------------------:|:------------:|
| 1 | **Dijkstra** — simulazione + tabella d/π | ~90% | 5-6 pt |
| 2 | **NP-completezza** — V/F + Teorema Fondamentale | ~80% | 6-8 pt |
| 3 | **Teorema Master** — 3 casi + esempi | ~85% | 4-6 pt |
| 4 | **Implementazione C++ alberi** — funzione ricorsiva | ~80% | 5 pt |
| 5 | **Floyd-Warshall** — simulazione + proprietà diagonale | ~65% | 5-6 pt |

**Se sai questi 5 argomenti perfettamente → hai già ~25-26 punti.**

---

### 📈 ARGOMENTI AD ALTO RENDIMENTO (studio/guadagno ottimale)

| Argomento | Frequenza | Difficoltà | Rapporto stu/ris |
|-----------|:---------:|:----------:|:----------------:|
| Hash Table (doppio hashing) | ~70% | Media | ⭐⭐⭐⭐ |
| Prim/Kruskal simulazione | ~75% | Media | ⭐⭐⭐⭐ |
| Invarianza trasformazioni Kruskal | ~50% | Bassa | ⭐⭐⭐⭐⭐ |
| Domande V/F su grafi/MST | ~60% | Bassa | ⭐⭐⭐⭐⭐ |
| Build-Max-Heap + proprietà heap | ~65% | Media | ⭐⭐⭐ |
| Bellman-Ford (numero RELAX) | ~50% | Bassa | ⭐⭐⭐⭐ |

---

### 📉 ARGOMENTI A BASSO RENDIMENTO (studia solo se hai tempo)

| Argomento | Frequenza | Note |
|-----------|:---------:|------|
| Red-Black Trees (black-height) | ~25% | Molto teorico, pochi punti |
| Union-Find (simulazione) | ~30% | Parte di Kruskal |
| LCS top-down completo | ~30% | Spesso solo la ricorrenza |
| Counting/Radix Sort (simulazione) | ~35% | Meccanico, pochi punti |

---

### 🎲 PROBABILITÀ DI USCITA (prossimo esame)

Basata sui trend 2024-2026:

```
Dijkstra (simulazione)           ████████████████████  95%
NP-completezza (V/F)             ██████████████████    90%
Teorema Master                   █████████████████     85%
Implementazione C++ alberi       █████████████████     85%
Floyd-Warshall O Prim/Kruskal    █████████████         70%
Hash Table                       █████████████         65%
Heap (Build/proprietà)           ████████████          60%
Bellman-Ford                     ██████████            50%
LCS / Prog. Dinamica             ████████              40%
Ordinamento (counting/radix)     ███████               35%
```

---

### ⚠️ GLI ERRORI PIÙ PERICOLOSI (quelli che fanno perdere punti sicuri)

1. **NP-completezza:** Non giustificare V/F → 0 punti anche se risposta giusta
2. **Dijkstra:** Non mostrare la tabella per passi → dimezzamento del punteggio
3. **Teorema Master:** Non verificare la condizione di regolarità nel Caso 3
4. **Floyd-Warshall:** Affermare d[i][i] > 0 con ciclo positivo → errore grave
5. **C++ alberi:** Dimenticare il caso base `nullptr` → funzione non compila
6. **Hash doppio hashing:** Usare m invece di m-2 in h₂ → risultato sbagliato
7. **Kruskal:** Non scrivere i passi Union-Find → punteggio parziale

---

### ✅ CHECKLIST GIORNO PRIMA DELL'ESAME

- [ ] Teorema Master: tutti e 3 i casi con esempi numerici
- [ ] Dijkstra: simulazione completa su grafo inventato
- [ ] Floyd-Warshall: proprietà diagonale a memoria
- [ ] NP-completezza: tabella V/F implicazioni riduzioni
- [ ] Hash Table: formula doppio hashing + 1 esempio
- [ ] Prim vs Dijkstra: differenza semantica (key vs d)
- [ ] Kruskal: invarianza trasformazioni (saper dire quale cambia e perché)
- [ ] C++ alberi: scrivere countGT o altezza senza appunti
- [ ] Bellman-Ford: numero RELAX = (V-1)·E
- [ ] Build-Max-Heap: Θ(n) e PERCHÉ non O(n log n)

---

### ✅ CHECKLIST ULTIMA ORA PRIMA DELL'ESAME

- [ ] log₂3 ≈ 1.58, log₂7 ≈ 2.81 (a memoria)
- [ ] Dijkstra: d[s]=0, tutti ∞, poi EXTRACT-MIN loop
- [ ] Floyd-Warshall: 3 cicli k,i,j — D[i][j] = min(D[i][j], D[i][k]+D[k][j])
- [ ] NPC: P≤ₚQ + Q∈P → P∈P. P≤ₚQ + P∈NPC → Q∈NPC
- [ ] Kruskal: w→1/w **cambia** MST. w→w+c **non cambia**.
- [ ] C++ nullptr check come prima riga di ogni funzione ricorsiva
- [ ] Risposta V/F: **sempre** motivare con dimostrazione o controesempio
- [ ] Nelle simulazioni: **mostrare SEMPRE la tabella delle iterazioni**

---

### 🧠 STUDY PROGRESS

| Argomento | Stato | Livello (1-5) | Note |
|-----------|:-----:|:-------------:|------|
| Classi asintotiche | ⬜ | — | |
| Teorema Master | ⬜ | — | |
| Dijkstra | ⬜ | — | |
| Floyd-Warshall | ⬜ | — | |
| Prim | ⬜ | — | |
| Kruskal | ⬜ | — | |
| Bellman-Ford | ⬜ | — | |
| NP-completezza | ⬜ | — | |
| Hash Tables | ⬜ | — | |
| Heap | ⬜ | — | |
| BST | ⬜ | — | |
| C++ Alberi | ⬜ | — | |
| Prog. Dinamica | ⬜ | — | |
| Ordinamento | ⬜ | — | |

*Legenda: ⬜ Non iniziato | 🟡 In corso | ✅ Completato*

---

*Ultima modifica: 13/09/2026 — Knowledge base completa con Fasi 5-6-7*
