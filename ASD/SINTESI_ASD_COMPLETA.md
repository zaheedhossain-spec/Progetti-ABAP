# SINTESI COMPLETA ASD — Esame Ca' Foscari (Bercu 2022-23)

Ultimo aggiornamento: Ottobre 2026. Prossimo tentativo: Gennaio 2027.
Obiettivo: 20-22/30.

---

## STRUTTURA ESAME

- **Parte 1** (3 esercizi): teoria, Master Theorem, NP-completezza, grafi, hash
- **Parte 2** (4 esercizi): C++/pseudocodice su alberi, ordinamento, ricorrenze, grafi

---

## FREQUENZA ARGOMENTI (su 20 sessioni 2021-2026)

| Argomento | Frequenza | Punti tipici |
|-----------|-----------|-------------|
| Master Theorem | 20/20 | 3-4 |
| Dijkstra | 18/20 | 5-6 |
| NP-completezza V/F | 16/20 | 3-4 |
| Prim/Kruskal (MST) | 11/20 | 5-6 |
| Floyd-Warshall | 8/20 | 3-5 |
| Hash doppio hashing | 4/20 | 3 |
| Bellman-Ford | 3-4/20 | 3 |
| DP (LCS/LPS/Trekking) | 3/20 | 5-6 |

**Strategia:** Master Theorem + Dijkstra + NP = ~12 punti quasi garantiti. Aggiungere Prim o Floyd-Warshall per arrivare a 20+.

---

## 1. TEOREMA MASTER

Data una ricorrenza: **T(n) = a * T(n/b) + f(n)** con a >= 1, b > 1

Calcolare: **n^(log_b(a))**

### I 3 casi

| Caso | Condizione | Risultato |
|------|-----------|-----------|
| 1 | f(n) = O(n^(log_b(a) - epsilon)) per qualche epsilon > 0 | T(n) = Theta(n^(log_b(a))) |
| 2 | f(n) = Theta(n^(log_b(a))) | T(n) = Theta(n^(log_b(a)) * log n) |
| 3 | f(n) = Omega(n^(log_b(a) + epsilon)) e a*f(n/b) <= c*f(n) | T(n) = Theta(f(n)) |

### Procedura meccanica

1. Identifica a, b, f(n)
2. Calcola log_b(a)
3. Confronta f(n) con n^(log_b(a)):
   - f(n) cresce PIU LENTO → Caso 1, risultato = n^(log_b(a))
   - f(n) cresce UGUALE → Caso 2, risultato = n^(log_b(a)) * log n
   - f(n) cresce PIU VELOCE → Caso 3, risultato = f(n)

### Esempi ricorrenti all'esame

| Ricorrenza | a | b | log_b(a) | f(n) | Caso | Risultato |
|------------|---|---|----------|------|------|-----------|
| T=16T(n/2)+3n^4 | 16 | 2 | 4 | n^4 | 2 | Theta(n^4 log n) |
| T=4T(n/2)+3n^2 | 4 | 2 | 2 | n^2 | 2 | Theta(n^2 log n) |
| T=3T(n/2)+3n^2 | 3 | 2 | 1.58 | n^2 | 3 | Theta(n^2) |
| T=16T(n/4)+5n | 16 | 4 | 2 | n | 1 | Theta(n^2) |
| T=9T(n/3)+7n | 9 | 3 | 2 | n | 1 | Theta(n^2) |
| T=7T(n/2)+n^2 | 7 | 2 | 2.81 | n^2 | 1 | Theta(n^2.81) |
| T=9T(n/2)+n^2 | 9 | 2 | 3.17 | n^2 | 1 | Theta(n^3.17) |

### Domanda tipica di confronto

Dopo il Master Theorem, l'esame chiede: "E' preferibile usare questo algoritmo rispetto a [Dijkstra/Floyd-Warshall/Kruskal]?"

Confronta il risultato con:
- Dijkstra: O(m log n) con heap binario, O(n^2) con array
- Floyd-Warshall: Theta(n^3)
- Kruskal: O(m log m) = O(m log n)
- Bellman-Ford: O(n * m)

---

## 2. DIJKSTRA — Cammini Minimi da Sorgente Singola (SSSP)

### Quando si usa
Grafo orientato/non orientato con **pesi NON negativi** (w(u,v) >= 0 per ogni arco).

### Pseudocodice

```
DIJKSTRA(G, w, s)
1. INIT-SINGLE-SOURCE(G, s)         // d[s]=0, d[v]=inf, pi[v]=NIL per ogni v
2. S = vuoto                         // insieme vertici con d finale
3. Q = V                             // coda di priorita con tutti i vertici
4. while Q != vuoto
5.     u = EXTRACT-MIN(Q)            // estrai vertice con d minimo
6.     S = S unione {u}
7.     for each v in Adj[u]          // per ogni arco uscente da u
8.         RELAX(u, v, w)            // se d[u] + w(u,v) < d[v]: aggiorna
```

### RELAX(u, v, w)
```
if d[v] > d[u] + w(u, v)
    d[v] = d[u] + w(u, v)
    pi[v] = u
```

### Complessita
- Con Min-Heap binario: **O((V + E) log V)** = O(E log V) se connesso
- Con array lineare: **O(V^2)**

### Correttezza (9 osservazioni + dimostrazione per assurdo)

Le 9 osservazioni chiave:
1. d[v] >= delta(s,v) sempre (d non scende mai sotto il vero cammino minimo)
2. Se non c'e cammino, d[v] = inf
3. Se (u,v) e un arco e u e gia in S, dopo RELAX: d[v] <= d[u] + w(u,v)
4. d[v] non aumenta mai (solo diminuisce o resta uguale)
5. Dopo l'inserimento in S, d[u] non cambia piu
6. Dopo i passi, almeno i vertici piu vicini sono corretti
7. I vertici in S hanno d[v] = delta(s,v) (corretto)
8. Vertice estratto: se d[u] < inf, esiste un cammino s→u
9. Se tutti i pesi >= 0, i d dei vertici estratti sono non decrescenti

**Dimostrazione per assurdo:**
- Supponiamo che quando estraiamo u, d[u] != delta(s,u)
- Allora d[u] > delta(s,u) (per oss. 1)
- Consideriamo il cammino minimo s→...→x→y→...→u dove x in S, y non in S
- d[y] = delta(s,y) perche x in S e RELAX gia fatto su (x,y)
- delta(s,y) <= delta(s,u) <= d[u] (pesi non negativi)
- Ma u e stato estratto prima di y, quindi d[u] <= d[y]
- Contraddizione!

### Procedura simulazione esame

Dato il grafo e la sorgente s:
1. Init: d[s]=0, tutti gli altri d=inf, pi=NIL
2. Scegli il vertice con d minimo nella coda (a parita, ordine alfabetico/numerico)
3. Per ogni arco uscente, fai RELAX
4. Segna il vertice come "estratto" (entra in S)
5. Ripeti

**Formato tabella:**

| Passo | Estratto | d[a] | d[b] | d[c] | ... | pi[a] | pi[b] | pi[c] | ... |
|-------|----------|------|------|------|-----|-------|-------|-------|-----|
| Init  | -        | 0    | inf  | inf  | ... | NIL   | NIL   | NIL   | ... |
| 1     | a        | 0    | ...  | ...  | ... | ...   | ...   | ...   | ... |

### Numero di RELAX
Il numero totale di operazioni RELAX = **m** (numero di archi), perche ogni arco viene rilassato esattamente una volta quando il suo vertice sorgente viene estratto.

---

## 3. NP-COMPLETEZZA

### Definizioni

- **P**: problemi decidibili in tempo polinomiale da una TM deterministica
- **NP**: problemi verificabili in tempo polinomiale (dato un certificato)
- **NPC** (NP-Completo): problemi in NP tali che ogni problema in NP si riduce ad essi in tempo polinomiale

### Riduzione polinomiale
P <=P Q significa: esiste una funzione f calcolabile in tempo polinomiale tale che x in P sse f(x) in Q.
"Se so risolvere Q, so risolvere anche P."

### Teorema fondamentale
Se un qualsiasi problema NPC e risolvibile in tempo polinomiale, allora **P = NP**.

### Regole per le domande V/F (schema ricorrente)

Data P <=P Q:

| Affermazione | V/F | Ragionamento |
|-------------|-----|-------------|
| Q in P => P in P | **VERO** | Se Q e facile, e P si riduce a Q, allora anche P e facile |
| P in P => Q in P | **FALSO** | Non posso dire nulla su Q dal fatto che P e facile |
| P in NPC => Q in NPC | **VERO** (se Q in NP) | Tutti i problemi NP si riducono a P, e P si riduce a Q |
| Q in NPC => P in NPC | **FALSO** | P potrebbe essere in P |
| T_Q(n) = O(n^3) => T_P(n) = O(n^3) | **FALSO** | La riduzione aggiunge il proprio costo |
| Q in P => P in NPC e FALSO | **VERO** | Se Q in P e P <=P Q, allora P in P, e P non NPC (salvo P=NP) |

### Problemi NPC noti
CLIQUE, SAT, 3-SAT, VERTEX-COVER, INDEPENDENT-SET, SUBSET-SUM, HAMILTONIAN-CYCLE, TSP

### Domanda tipica plausibilita
"Esiste un algoritmo Theta(n^2 log n) per CLIQUE?" → **NO** (implausibile), perche CLIQUE e NPC e un algoritmo polinomiale implicherebbe P = NP.

---

## 4. PRIM — Minimum Spanning Tree

### Quando si usa
Grafo **non orientato, connesso, pesato**. Trova il MST (albero di copertura di peso minimo).

### Pseudocodice

```
PRIM(G, w, r)
1. for each u in V
2.     key[u] = inf
3.     pi[u] = NIL
4. key[r] = 0
5. Q = V                          // coda di priorita
6. while Q != vuoto
7.     u = EXTRACT-MIN(Q)          // estrai vertice con key minima
8.     for each v in Adj[u]
9.         if v in Q and w(u,v) < key[v]
10.            pi[v] = u
11.            key[v] = w(u,v)
```

### Differenza con Dijkstra
- Dijkstra: d[v] = distanza totale dalla sorgente (d[u] + w(u,v))
- Prim: key[v] = peso del singolo arco (w(u,v) direttamente)

### Teorema del Taglio (Correttezza)
Dato un taglio (S, V-S) che rispetta un insieme A di archi sicuri, un arco leggero (peso minimo) che attraversa il taglio e **sicuro** per A (puo essere aggiunto al MST).

### Complessita
- Con Min-Heap binario: **O(E log V)**
- Con array: **O(V^2)**

### Simulazione esame
Tabella con key/pi, stessa struttura di Dijkstra ma con key invece di d:

| Passo | Estratto | key[a] | key[b] | ... | pi[a] | pi[b] | ... |
|-------|----------|--------|--------|-----|-------|-------|-----|

---

## 5. FLOYD-WARSHALL — All-Pairs Shortest Paths

### Quando si usa
Cammini minimi tra **tutte** le coppie di vertici. Ammette pesi negativi (ma non cicli negativi).

### Formula
```
d(k)[i][j] = min( d(k-1)[i][j], d(k-1)[i][k] + d(k-1)[k][j] )
```

Dove d(k)[i][j] = peso cammino minimo da i a j usando solo vertici intermedi in {1, ..., k}.

### Pseudocodice
```
FLOYD-WARSHALL(W)
1. D(0) = W                         // matrice dei pesi
2. for k = 1 to n
3.     for i = 1 to n
4.         for j = 1 to n
5.             d(k)[i][j] = min( d(k-1)[i][j], d(k-1)[i][k] + d(k-1)[k][j] )
6. return D(n)
```

### Inizializzazione D(0)
- d[i][j] = w(i,j) se esiste arco (i,j)
- d[i][i] = 0
- d[i][j] = inf se non esiste arco

### Complessita
**Theta(n^3)** tempo, **Theta(n^2)** spazio

### Simulazione esame
Di solito chiedono solo D(0) e D(1) (prima iterazione con k=1).
Per D(1): per ogni cella, controlla se passare per il vertice 1 migliora il cammino:
`d(1)[i][j] = min(d(0)[i][j], d(0)[i][1] + d(0)[1][j])`

### Proprieta diagonale
- d[i][i] < 0 dopo Floyd-Warshall → esiste un **ciclo negativo** passante per i (VERO)
- Esiste ciclo positivo passante per i → d[i][i] > 0 (FALSO, resta 0 perche il cammino vuoto e meglio)

---

## 6. BELLMAN-FORD — SSSP con pesi negativi

### Quando si usa
Cammini minimi da sorgente singola. Ammette **pesi negativi**. Rileva cicli negativi.

### Pseudocodice
```
BELLMAN-FORD(G, w, s)
1. INIT-SINGLE-SOURCE(G, s)
2. for i = 1 to |V| - 1
3.     for each (u, v) in E
4.         RELAX(u, v, w)
5. for each (u, v) in E          // check cicli negativi
6.     if d[v] > d[u] + w(u, v)
7.         return FALSE
8. return TRUE
```

### Complessita
**O(V * E)** = O(n * m)

### Numero di RELAX
Totale = (n-1) * m

### Domanda esame tipica
"Le operazioni di relax in piu non compromettono la correttezza" → **VERO**, una relax su un arco gia ottimale semplicemente non cambia nulla.

---

## 7. HASH — Doppio Hashing

### Formula
```
h(k, i) = (h1(k) + i * h2(k)) mod m
```

Dove i = 0, 1, 2, ... (numero di tentativi)

### Procedura inserimento
Per inserire chiave k:
1. Calcola h1(k) e h2(k)
2. Prova posizione h(k, 0) = h1(k) mod m
3. Se occupata, prova h(k, 1) = (h1(k) + h2(k)) mod m
4. Se occupata, prova h(k, 2) = (h1(k) + 2*h2(k)) mod m
5. Continua fino a trovare posizione libera

### Esempio tipico esame
m=13, h1(k) = k mod 13, h2(k) = 1 + (k mod 11)

Inserire k=42:
- h1(42) = 42 mod 13 = 3
- h2(42) = 1 + (42 mod 11) = 1 + 9 = 10
- i=0: posizione 3. Se libera → inserisci.
- i=1: (3 + 10) mod 13 = 0. Se libera → inserisci.
- i=2: (3 + 20) mod 13 = 10. Ecc.

---

## 8. PROGRAMMAZIONE DINAMICA

### Concetto chiave
Risolvere sottoproblemi **una sola volta**, memorizzando i risultati per evitare ricalcoli.

Due approcci:
- **Bottom-Up**: riempi la tabella dai casi base verso il problema completo
- **Top-Down (Memoization)**: ricorsione + cache dei risultati

### 8.1 Fibonacci (Bottom-Up)

```
FIBONACCI-DP(n)
1. sia f[0...n] un nuovo vettore
2. f[0] = 0
3. f[1] = 1
4. if n == 0 then return f[0]
5. for i = 2 to n
6.     f[i] = f[i-1] + f[i-2]
7. return f[n]
```

Complessita: Theta(n) tempo, Theta(n) spazio.
Senza DP (ricorsione naive): Theta(2^n) — esponenziale!

### 8.2 LCS — Longest Common Subsequence

Date due sequenze X[1..m] e Y[1..n], trovare la piu lunga sottosequenza comune.

**Caratterizzazione ricorsiva:**
```
        | 0                          se i=0 o j=0
c[i,j] = | c[i-1, j-1] + 1            se X[i] = Y[j]
        | max(c[i-1,j], c[i,j-1])    se X[i] != Y[j]
```

**Complessita:** Theta(m * n) tempo e spazio.

### 8.3 LPS — Longest Palindromic Substring

Data una stringa S[1..n], trovare la piu lunga sottostringa palindroma.

**Caratterizzazione ricorsiva:**
```
        | TRUE                                    se i = j (singolo carattere)
P[i,j] = | S[i] = S[j]                             se j = i+1 (due caratteri)
        | S[i] = S[j] AND P[i+1, j-1]             se j > i+1
```

Se P[i,j] = TRUE, la lunghezza e j - i + 1. Tieni traccia del massimo.

**Complessita:** Theta(n^2)

### 8.4 Trekking (Longest Non-Increasing Subsequence)

Date altitudini a[1..n], trovare la piu lunga sottosequenza non crescente.

**Caratterizzazione:**
```
L[i] = 1 + max{ L[j] : j < i e a[j] >= a[i] }
```
(Se nessun j soddisfa, L[i] = 1)

Risultato = max(L[i]) per i = 1..n.

**Complessita:** Theta(n^2) bottom-up.

---

## 9. KRUSKAL — MST alternativo a Prim

### Pseudocodice
```
KRUSKAL(G, w)
1. A = vuoto
2. for each v in V
3.     MAKE-SET(v)
4. ordina archi per peso crescente
5. for each (u, v) in E (in ordine di peso)
6.     if FIND-SET(u) != FIND-SET(v)
7.         A = A unione {(u,v)}
8.         UNION(u, v)
9. return A
```

### Complessita
O(E log E) = O(E log V) (dominata dall'ordinamento)

### Union-Find
- MAKE-SET(x): crea insieme {x}
- FIND-SET(x): restituisce il rappresentante dell'insieme di x
- UNION(x, y): unisce i due insiemi

---

## 10. ORDINAMENTI — Tabella proprieta

| Algoritmo | Caso Peggiore | Caso Medio | Caso Migliore | Stabile | In-Place |
|-----------|--------------|-----------|--------------|---------|---------|
| InsertionSort | Theta(n^2) | Theta(n^2) | Theta(n) | Si | Si |
| MergeSort | Theta(n log n) | Theta(n log n) | Theta(n log n) | Si | No |
| HeapSort | Theta(n log n) | Theta(n log n) | Theta(n log n) | No | Si |
| QuickSort | Theta(n^2) | Theta(n log n) | Theta(n log n) | No | Si |
| CountingSort | Theta(n + k) | Theta(n + k) | Theta(n + k) | Si | No |
| RadixSort | Theta(d(n + k)) | Theta(d(n + k)) | Theta(d(n + k)) | Si | No |

### Limiti inferiori
- Ordinamento per confronti: Omega(n log n) nel caso peggiore
- CountingSort/RadixSort non sono basati su confronti → possono fare meglio

---

## 11. HEAP

### Proprieta Max-Heap
- Albero binario quasi completo
- A[PARENT(i)] >= A[i] per ogni nodo i
- PARENT(i) = floor(i/2), LEFT(i) = 2i, RIGHT(i) = 2i+1

### Operazioni e complessita

| Operazione | Complessita |
|-----------|------------|
| BUILD-MAX-HEAP | O(n) |
| MAX-HEAPIFY | O(log n) |
| HEAP-EXTRACT-MAX | O(log n) |
| HEAP-INCREASE-KEY | O(log n) |
| MAX-HEAP-INSERT | O(log n) |

### BUILD-MAX-HEAP
```
BUILD-MAX-HEAP(A)
1. heap-size = A.length
2. for i = floor(A.length / 2) downto 1
3.     MAX-HEAPIFY(A, i)
```

Parte da floor(n/2) perche le foglie (da floor(n/2)+1 a n) sono gia heap triviali.

### Domande V/F frequenti
- "Cercare un elemento in un Max-Heap costa O(log n)" → **FALSO**, costa O(n)
- "Chiavi ripetute in un Max-Heap" → **VERO**, ammesse
- "Il minimo e sempre in H[heapsize]" → **FALSO**, il minimo e in una foglia qualsiasi
- "Il minimo e in una foglia" → **VERO**

---

## 12. BST — Binary Search Tree

### Proprieta
Per ogni nodo x: chiavi nel sottoalbero sinistro <= x.key <= chiavi nel sottoalbero destro.

### Visite
- **Preordine**: radice, sinistro, destro
- **Simmetrico (inorder)**: sinistro, radice, destro → stampa chiavi in ordine crescente
- **Postordine**: sinistro, destro, radice
- **Ampiezza (BFS)**: livello per livello

### Operazioni e complessita
Tutte O(h) dove h = altezza. Se BST bilanciato h = O(log n), se sbilanciato h = O(n).

### Cancellazione nodo z
1. z senza figli: elimina direttamente
2. z con un figlio: sostituisci z col figlio
3. z con due figli: trova il successore y (minimo del sottoalbero destro), copia key di y in z, elimina y

---

## 13. CONSIGLI STRATEGIA ESAME

### Prima dell'esame
1. Ripassa pseudocodice Dijkstra e Prim (escono quasi sempre)
2. Fai 2-3 simulazioni Master Theorem a mano
3. Memorizza le regole V/F per NP-completezza
4. Pratica almeno una simulazione Floyd-Warshall (D(0) → D(1))

### Durante l'esame
1. Inizia dagli esercizi che sai fare meglio
2. Master Theorem: scrivi SEMPRE a, b, log_b(a) e il confronto
3. Dijkstra/Prim: fai la tabella completa, non saltare passi
4. NP: leggi bene la direzione della riduzione (P <=P Q, chi e P e chi e Q?)
5. NON lasciare esercizi in bianco — anche una risposta parziale prende punti

### Errori comuni da evitare
- Confondere Dijkstra (d = distanza totale) con Prim (key = peso singolo arco)
- Master Theorem: confrontare f(n) con n^(log_b(a)), NON con a o b
- NP: la riduzione P <=P Q va da P a Q, non il contrario
- Floyd-Warshall: la diagonale parte da 0, non da inf
- Hash: i parte da 0, non da 1

---

## FILE DI RIFERIMENTO

- `ESAMI_Soluzioni.pdf` — Soluzioni complete 20 sessioni (290 pagine)
- `ESAMI_Soluzioni_Indice.md` — Indice per data e per argomento
- `complessita_ricorrenze.html` — Materiale interattivo completo
- `knowledge_base_esame.md` — Knowledge base con flashcard e simulazioni

---

## ESERCIZI DA FARE (rimasti in sospeso)

### Priorita ALTA
- [ ] Dijkstra simulazione: 2023_01_10 pag. 102 (6 nodi, sorgente a e f)
- [ ] Dijkstra simulazione: 2024_05_29 pag. 185 (5 nodi, sorgente 1)
- [ ] Master Theorem: fanne 5 a mano dal PDF
- [ ] NP V/F: 2023_06_20 pag. 130, 2026_02_26 pag. 280

### Priorita MEDIA
- [ ] Prim simulazione: 2025_06_04 pag. 242 (5 nodi)
- [ ] Floyd-Warshall D(0)→D(1): 2023_09_11 pag. 147, 2024_01_08 pag. 162
- [ ] DP — LCS: 2023_06_05 pag. 118
- [ ] DP — Trekking: 2024_06_12 pag. 193
- [ ] DP — LPS: 2022_06_06 pag. 64

### Priorita BASSA
- [ ] Doppio hashing: 2024_09_09 pag. 202, 2025_06_18 pag. 246
- [ ] Bellman-Ford: 2022_09_12 pag. 88
