# Indice ESAMI_Soluzioni.pdf

File: `ESAMI_Soluzioni.pdf` — Soluzioni complete di esami ASD (Ca' Foscari, Bercu), anni 2021–2026.

---

## Struttura degli esami

Ogni sessione è organizzata in **Parte 1** (teoria/algoritmi) e **Parte 2** (programmazione/strutture dati).

---

## Indice per data

### 2021_06_14
**Parte 1**
- ESE 1 — Visite albero binario (preordine, simmetrico, postordine, ampiezza) — pag. 1
- ESE 2 — Teorema Master su T(n)=16T(n/2)+3n⁴+2n³ → Θ(n⁴ log n); confronto con Bellman-Ford — pag. 3
- ESE 3 — NP-completezza: riduzioni CLIQUE ≤P GI e GI ≤P CICLO-NEGATIVO; P=NP? — pag. 4

**Parte 2**
- ESE 1 — Heap ternario: vettore, altezza Θ(log₃ n), heap-extract-max(), max-heap-insert() — pag. 6
- ESE 2 — Fibonacci con programmazione dinamica bottom-up O(n) — pag. 8
- ESE 3 — MyAlgorithm su grafo orientato: problema risolto (grafo fortemente connesso?), complessità O(n³) — pag. 9
- ESE 4 — Algoritmo di Prim: pseudocodice, correttezza, complessità, simulazione su grafo 5 nodi — pag. 11

---

### 2021_06_30
**Parte 1**
- ESE 1 — Tabelle Hash doppio hashing m=8, h1=k mod 8, h2=1+2·(k mod 5): inserimento 25,41,68,19 — pag. 15
- ESE 2 — Master su T(m)=4T(m/2)+7(m²+1)+5 log m → Θ(m² log m); confronto con Kruskal — pag. 17
- ESE 3 — Riduzioni polinomiali e NPC: affermazioni V/F su P≤P Q — pag. 18

**Parte 2**
- ESE 1 — albero binario: aggiungiFigli() con somma cammino, C, complessità Θ(n) — pag. 19
- ESE 2 — Array con intervallo [n²+1, n²+n]: trovare k elementi mancanti in Θ(n) — pag. 22
- ESE 3 — MyAlgorithm1 (Bellman-Ford SSSP) e MyAlgorithm2 (Floyd-Warshall); output su grafo — pag. 23
- ESE 4 — Prim su grafo aeroporti (6 città), tabella key/π, MST unico? — pag. 26

---

### 2021_08_26
**Parte 1**
- ESE 1 — Build-Min-Heap: pseudocodice, simulazione su <35,42,2,-1,27> — pag. 29
- ESE 2 — Master su T(n)=3T(n/2)+3n² → Θ(n²); confronto Floyd-Warshall Θ(n³) — pag. 30

**Parte 2** (stessa data)
- ESE 3 — Prim su grafo 5 nodi: ordine estrazione, tabella d/π — pag. 32

---

### 2022_01_17
**Parte 1**
- ESE 1 — Tabella complessità dizionario: array ordinato, BST, Hash ind. aperto — pag. 43
- ESE 2 — Verificare se archi in grassetto formano MST (grafo a/b): proprietà ciclo — pag. 44
- ESE 3 — NPC: P≤P Q con P NPC ⟹ Q NPC? E se Q≤P P? — pag. 46

**Parte 2**
- ESE 1 — blackHeight(u): C++, altezza nera albero rosso-nero, complessità Θ(n) — pag. 48
- ESE 2 — Differenza(H1,H2): Max-Heap, pseudocodice, complessità Θ(n1 log n1 + n2 log n2) — pag. 50
- ESE 3 — Due ricorrenze A1=4T(n/4)+n², A2=T(n/4)+T(3n/4)+n: preferibile A2 Θ(n log n) — pag. 52
- ESE 4 — Floyd-Warshall: cammini con vertici intermedi ≤n−1, complessità Θ(n³) — pag. 54

---

### 2022_06_06
**Parte 1**
- ESE 1 — Visite albero binario (preordine, simmetrico, postordine, ampiezza) — pag. 57
- ESE 2 — Master su T(n)=4T(n/2)+3n² → Θ(n² log n); Dijkstra preferibile — pag. 58
- ESE 3 — Dijkstra con sorgente a e sorgente f: ordine estrazione, operazioni relax — pag. 60

**Parte 2**
- ESE 1 — BST da preordine 30,25,21,40,35,45; stampare nodi con |sx|>|dx|; C++ — pag. 62
- ESE 2 — LPS (longest palindromic substring): caratterizzazione ricorsiva, top-down DP Θ(n²) — pag. 64
- ESE 3 — Prim su grafo 6 nodi: pseudocodice, correttezza, complessità, tabella key/π — pag. 66
- ESE 4 — Matrice adiacenza A²,A³: significato; MyAlgorithm (cicli lunghezza 3) — pag. 68

---

### 2022_06_20
**Parte 1**
- ESE 1 — Max-heap + Min-heap: costo trovare/eliminare minimo (caso A<B e A>B) — pag. 72
- ESE 2 — NPC: GI≤P CLIQUE è banale; P=NP? No — pag. 73
- ESE 3 — Dijkstra: numero esatto di relax = m; possibile ridurli con destinazione specifica — pag. 74

**Parte 2**
- ESE 1 — BST: eliminare chiavi < k (C++, complessità Θ(n)) — pag. 76
- ESE 2 — Ordinare array di interi con somma interi adiacenti decrescente (MergeSort + costruzione) — pag. 78
- ESE 3 — Ricorrenze: a) albero di ricorsione T=2T(n/2)+n³ → Θ(n³); b) iterazione T=2T(n/2)+1 → Θ(n) — pag. 81
- ESE 4 — Floyd-Warshall variante: vertici intermedi ≤k — pag. 83

---

### 2022_09_12
**Parte 1**
- ESE 1 — Min-heap: ordinamento O(n log n), k-esimo minimo O(k log n), eliminare H[i] O(log n) — pag. 86
- ESE 2 — NPC: CLIQUE≤P 3-SAT-FNC esiste per definizione; affermazione falsa — pag. 87
- ESE 3 — Bellman-Ford: numero relax = (n−1)·m; relax in più non compromette correttezza — pag. 88

**Parte 2**
- ESE 1 — Albero generale (left-child/right-sib): contaFoglie(), C++, Θ(n) — pag. 90
- ESE 2 — Stampare elementi con frequenza ≥ ⌈n/k⌉: MergeSort + scan lineare, Θ(n log n) — pag. 91
- ESE 3 — Dijkstra completo: pseudocodice, complessità, correttezza, simulazione — pag. 93
- ESE 4 — Affermazioni MST V/F: arco leggero unico su taglio → a) MST unico FALSO b) tutti MST hanno arco VERO c) esiste MST con arco VERO — pag. 96

---

### 2023_01_10
**Parte 1**
- ESE 1 — Doppio hashing m=8: inserimento 10,66,71,157 — pag. 99
- ESE 2 — Grafo 10 vertici 8 archi pesi uguali: non ha MST (disconnesso) — pag. 101
- ESE 3 — Dijkstra su grafo 6 nodi (a,b,c,d,e,f): ordine estrazione con sorgente a e sorgente f — pag. 102

**Parte 2**
- ESE 1 — k_compreso(): C++, verifica che somma sottoalbero sia in [−k,k], Θ(n) con sostituzione — pag. 104
- ESE 2 — Ordinamento per resto mod 3: in-loco Θ(n), non stabile — pag. 106
- ESE 3 — Tre algoritmi: A=5T(n/2)+n → Θ(n^log₂5); B=2T(n−1)+1 → Θ(2ⁿ); C=9T(n/3)+n² → Θ(n² log n); preferibile C — pag. 108
- ESE 4 — Definizioni P/NP/NPC + teorema fondamentale; affermazioni su P≤P Q — pag. 110

---

### 2023_06_05
**Parte 1**
- ESE 1 — Max-heap: affermazioni V/F (ricerca O(log n) FALSO, chiavi ripetute VERO, min in foglia VERO, min in H[heapsize] FALSO) — pag. 112
- ESE 2 — Master su T(m)=16T(m/4)+5m+7 → Θ(m²); preferibile Kruskal — pag. 113
- ESE 3 — Kruskal su grafo con pesi trasformati: quali trasformazioni preservano MST — pag. 114

**Parte 2**
- ESE 1 — BST da preordine; creaBSTInterval(t,k) C++, Θ(n) — pag. 116
- ESE 2 — LCS (Longest Common Subsequence): caratterizzazione, top-down, Θ(m·n) — pag. 118
- ESE 3 — Diametro grafo: Floyd-Warshall + max, Θ(n³) — pag. 120
- ESE 4 — Dijkstra completo su grafo lista adiacenza 8 vertici — pag. 123

---

### 2023_06_20
**Parte 1**
- ESE 1 — Affermazioni su QuickSort/Partition/Heap-Increase-Key/CountingSort: V/F — pag. 127
- ESE 2 — Floyd-Warshall: formula aggiornamento; diagonale principale sempre nulla — pag. 129
- ESE 3 — Riduzioni NP: T_Q(n)=O(n³)⟹T_P(n)=O(n³) FALSO; Q∈P⟹P∈P VERO; P∈NPC⟹Q∈NPC VERO — pag. 130

**Parte 2**
- ESE 1 — BST: Modify_key(t,x,key), verifica proprietà BST, C++, Θ(n) — pag. 132
- ESE 2 — Ordinamento array con campi value/color (bianco<nero): due soluzioni Θ(n) — pag. 134
- ESE 3 — MyAlgorithm (ciclo minimo orientato): identificazione, correttezza, O(n³), simulazione — pag. 137
- ESE 4 — Venezia: MST con Kruskal, formulazione, simulazione 6 sestieri — pag. 140

---

### 2023_09_11
**Parte 1**
- ESE 1 — BST da post-ordine 1,12,7,16,19,25,20,13; cancellazione nodo 13 — pag. 144
- ESE 2 — Master su T(m)=16T(m/4)+16m → Θ(m²); non preferibile a Kruskal — pag. 146
- ESE 3 — Floyd-Warshall su grafo 5 nodi: matrice D(0) e D(1) dopo prima iterazione — pag. 147

**Parte 2**
- ESE 1 — Albero generale: isNonDec(r), C++, Θ(n) — pag. 149
- ESE 2 — Fusione due Max-Heap H1,H2 in H1 ordinato: HeapSort + ordinamento, Θ(n log n) — pag. 151
- ESE 3 — MyAlgorithm (Insieme Indipendente Massimale): identificazione, correttezza O(n²), simulazione, numerazione ottimale — pag. 153
- ESE 4 — Dijkstra completo su grafo 5 nodi: pseudocodice, correttezza, complessità, tabella — pag. 155

---

### 2024_01_08
**Parte 1**
- ESE 1 — Max-heap: H[2i]<H[2i+1] ⟹ BST? NO; heapsize max se chiavi potenze di 2; occorrenze massime di H[1] — pag. 159
- ESE 2 — Clique number ω(G): ω≥3⟹ciclico VERO; ω<3⟹aciclico FALSO; albero⟹ω=2 VERO — pag. 160
- ESE 3 — Prima iterazione Floyd-Warshall su grafo (a,b,c,d,e,f) — pag. 162

**Parte 2**
- ESE 1 — Albero ternario completo: set_fruitful(r,k) C++, Θ(n) con Master T=3T(n/3)+Θ(1) — pag. 164
- ESE 2 — Problema Carlotta libri: two-pointer su array ordinato, QuickSort, O(n log n) — pag. 166
- ESE 3 — Due algoritmi: MyAlg1=3T(n/2)+n → Θ(n^log₂3); MyAlg2=7T(n/3)+n²; preferibile MyAlg1 — pag. 168
- ESE 4 — Definizioni P/NP/NPC + teorema; affermazioni Q∈P⟹P∉NPC? P∈P⟹Q∈P? P∈NPC⟹Q∈NPC — pag. 171

---

### 2024_05_29
**Parte 1**
- ESE 1 — Visite albero 100-70-205-27-61-85-120-300-340; è BST? NO — pag. 173
- ESE 2 — Master su T(n)=7T(n/2)+n² → Θ(n^log₂7 ≈ n^2.81); preferibile a Floyd-Warshall — pag. 175
- ESE 3 — Clique massima: algoritmo Θ(n² log n) per problema NPC implausibile — pag. 176

**Parte 2**
- ESE 1 — BST completo in vettore heap: maxBST Θ(log n); mergeBST con fillTree Θ(n) — pag. 177
- ESE 2 — Radix Sort decrescente per matricole "S######", Θ(n) — pag. 180
- ESE 3 — MyAlgorithm con Union-Find: connettività grafo, TRUE⟺grafo connesso, simulazione — pag. 182
- ESE 4 — Dijkstra su grafo 5 nodi (sorgente 1): tabella d/π, ordine estrazione — pag. 185

---

### 2024_06_12
**Parte 1**
- ESE 1 — Tabella complessità dizionario: Hash liste collisione, Max-Heap — pag. 188
- ESE 2 — Affermazioni su grafo n vertici m archi: m≥n−1⟹connesso FALSO; m=n−1⟹albero FALSO; m≤n−1⟹aciclico FALSO — pag. 189
- ESE 3 — Master su T(m)=3T(m/3)+m/3 → Θ(m log m); non preferibile a Kruskal (stesso O) — pag. 190

**Parte 2**
- ESE 1 — BST: MergeBST(T1,T2) tutte chiavi T1<T2, C++, worst O(n1) best O(log n1) — pag. 191
- ESE 2 — Trekking altitudini: Longest Non-Increasing Subsequence, DP bottom-up Θ(n²) — pag. 193
- ESE 3 — MyAlgorithm1 (Bellman-Ford SSSP) e MyAlgorithm2 (Floyd-Warshall) su grafo 4 nodi — pag. 196
- ESE 4 — MyAlgorithm3(A): calcola A²,A³; traccia→cicli di lunghezza 3; simulazione su G1,G2,G3 — pag. 199

---

### 2024_09_09
**Parte 1**
- ESE 1 — Doppio hashing m=13, h1=k mod 13, h2=1+(k mod 11): inserimento 42,16,7,85 — pag. 202
- ESE 2 — Affermazione |E|≥|V|−k con k componenti: VERA, dimostrazione — pag. 204
- ESE 3 — Master su T(n)=9T(n/2)+9n²+2 log n → Θ(n^log₂9); non preferibile a Floyd-Warshall — pag. 205

**Parte 2**
- ESE 1 — Due alberi binari completi stessa struttura: sottrazione_alberi() C++, Θ(n) — pag. 206
- ESE 2 — Interi con stesse occorrenze: a) gen. MergeSort+scan Θ(n log n); b) c costante Θ(n) — pag. 208
- ESE 3 — MyAlgorithm (Insieme Indipendente Massimale): correttezza, O(n²), simulazione, numerazione ottimale 3 vertici — pag. 211
- ESE 4 — Dijkstra su grafo lista adiacenza 6 nodi (sorgente 0 e sorgente 5) — pag. 213

---

### 2025_01_16
**Parte 1**
- ESE 1 — Build-Max-Heap su <−37,−9,15,8,70>: pseudocodice simulazione → <70,8,15,−37,−9> — pag. 217
- ESE 2 — Master su T(m)=9T(m/3)+7m+log m → Θ(m²); non preferibile a Kruskal — pag. 218
- ESE 3 — Affermazioni grafi V/F: aciclico⟹unico cammino VERO; connesso⟹altri cammini FALSO; albero⟹cammini dipendono da archi FALSO — pag. 220

**Parte 2**
- ESE 1 — lessHeight(u): conta nodi con key ≤ altezza, C++, post-ordine, Θ(n) — pag. 221
- ESE 2 — Insertion Sort ricorsivo: pseudocodice, ricorrenza caso peggiore Θ(n²), caso migliore Θ(n) — pag. 223
- ESE 3 — Torre di Hanoi: T(n)=2T(n−1)+c → Θ(2ⁿ) dimostrazione per iterazione — pag. 224
- ESE 4 — Dijkstra su grafo 5 nodi (sorgente 1): pseudocodice, correttezza, tabella d/π — pag. 226

---

### 2025_06_04
**Parte 1**
- ESE 1 — BST da post-ordine 10,21,41,39,45,47,43,35; Tree-Delete di 35 — pag. 230
- ESE 2 — T(n)=3T(n/2)+n² vs Iterated_BF=Θ(n²·m): preferibile per grafi densi — pag. 231
- ESE 3 — Ciclo Hamiltoniano: T(n)=3T(n/2)+n²→Θ(n²), algoritmo NPC implausibile — pag. 233

**Parte 2**
- ESE 1 — Albero generale: nodi "intermedi" (somma sottoalbero = somma cammino radice), C++, Θ(n) — pag. 234
- ESE 2 — Max-Heap definizione; Intersezione(H1,H2) con min k1,k2 occorrenze: HeapSort+merge, Θ(n1 log n1 + n2 log n2) — pag. 236
- ESE 3 — Rete ferroviaria: Dijkstra con carburante C=18, simulazione, correttezza — pag. 239
- ESE 4 — Prim completo su grafo 5 nodi: pseudocodice, teorema taglio, O(m log n), tabella key/π — pag. 242

---

### 2025_06_18
**Parte 1**
- ESE 1 — Hash concatenamento e doppio hashing m=13: inserimento 57,96,14 — pag. 246
- ESE 2 — Clique number: ω≥3⟹ciclico VERO; ω<3⟹aciclico FALSO (C4); albero⟹ω=2 VERO — pag. 247
- ESE 3 — Prima iterazione Floyd-Warshall su grafo lista adiacenza 6 nodi — pag. 248

**Parte 2**
- ESE 1 — BST: maxOcc(t) chiave più frequente, in-order C++, Θ(n) — pag. 250
- ESE 2 — Vettore 2n: prima metà [0,n), seconda metà zeri → Counting Sort in-loco Θ(n), non stabile — pag. 252
- ESE 3 — MyAlgorithm Insieme Indipendente Massimale: correttezza O(n²), simulazione 6 vertici — pag. 254
- ESE 4 — Arco unico peso minimo → appartiene a TUTTI gli MST: VERO, dimostrazione per assurdo — pag. 257

---

### 2025_09_24
**Parte 1**
- ESE 1 — Tabella complessità: BST O(h); Hash ind. aperto caso medio/peggiore — pag. 259
- ESE 2 — |E|≥|V|−k con k componenti connesse: VERA (stessa dim precedente) — pag. 260
- ESE 3 — T(n)=9T(n/2)+n²+n log n → Θ(n^log₂9 ≈ n^3.17); non preferibile a Floyd-Warshall — pag. 261

**Parte 2**
- ESE 1 — Moda in vettore (valore più alto in caso di parità): HeapSort+scan, Θ(n log n) — pag. 262
- ESE 2 — Due Min-Heap completi stessa altezza h: a) fusione Θ(n) spazio Θ(n); b) fusione O(log n) spazio O(1) — pag. 265
- ESE 3 — MyAlgorithm Insieme Indipendente Massimale: problema, correttezza, O(n²), numerazione ottimale — pag. 268
- ESE 4 — Dijkstra su grafo lista adiacenza 6 nodi (sorgente 0 e 5): tabella d/π — pag. 272

---

### 2026_02_26
**Parte 1**
- ESE 1 — Visite albero (330,210,150,753,900,435,−37,237,585) — pag. 276
- ESE 2 — Grafo A e B: archi grassetto = spanning tree? MST? Verifica proprietà ciclo — pag. 278
- ESE 3 — Riduzioni NP: T_Q=O(n³)⟹T_P? FALSO; T_Q=O(3ⁿ)? FALSO; Q∈P⟹P∈P VERO; P∈NPC⟹Q∈NPC VERO — pag. 280

**Parte 2**
- ESE 1 — BST: verificadistanza(t,k) in-order C++, Θ(n) — pag. 281
- ESE 2 — Intervalli a due a due disgiunti: Heapsort + scan lineare, O(n log n) — pag. 283
- ESE 3 — Due algoritmi: MyAlg1=3T(n/2)+n² e MyAlg2=7T(n/3)+n² → entrambi Θ(n²), preferibile Alg1 — pag. 285
- ESE 4 — Floyd-Warshall completo: pseudocodice, Θ(n³), simulazione 5 nodi; affermazioni diagonale: a) w_ii<0⟹ciclo negativo VERO; b) ciclo positivo⟹w_ii>0 FALSO — pag. 287

---

## Indice per argomento

### Strutture Dati
| Argomento | Sessioni |
|-----------|---------|
| **Max/Min-Heap** (proprietà, operazioni) | 2021-08, 2022-09, 2023-06-05, 2024-01, 2025-01, 2025-06-18 |
| **Build-Max-Heap** (pseudocodice+simulazione) | 2021-08, 2025-01 |
| **Heap ternario** | 2021-06-14 P2 |
| **Tabella Hash concatenamento** | 2025-06-18 |
| **Tabella Hash doppio hashing** | 2021-06-30, 2023-01, 2024-09, 2025-06-18 |
| **BST** (visite, cancellazione, ricerca) | 2023-09, 2025-06-04 P1, 2026-02 P1/P2 |
| **BST completo in vettore heap** | 2024-05 |
| **Albero generale (left-child/right-sib)** | 2022-09, 2023-09, 2025-06-04, 2025-09 |

### Algoritmi di Ordinamento
| Argomento | Sessioni |
|-----------|---------|
| **HeapSort** | 2022-09, 2025-09, 2026-02 |
| **MergeSort** | 2021-06-30, 2022-09, 2026-02 |
| **QuickSort / Partition** | 2023-06-20 P1, 2024-01, 2024-06 |
| **CountingSort / RadixSort** | 2024-05, 2025-06-18 |
| **Insertion Sort ricorsivo** | 2025-01 |

### Grafi — Cammini Minimi
| Argomento | Sessioni |
|-----------|---------|
| **Dijkstra** (pseudocodice, correttezza, complessità, simulazione) | 2022-06, 2022-09, 2023-01, 2023-06, 2024-05, 2024-09, 2025-01, 2025-06-04, 2026-02 |
| **Floyd-Warshall** (APSP) | 2021-06-14, 2022-01, 2022-06, 2023-09, 2024-01, 2024-06, 2025-06-04, 2025-06-18, 2026-02 |
| **Bellman-Ford** | 2021-06-14 P2, 2022-09, 2024-06 |
| **Numero di relax** | 2022-06, 2022-09 |

### Grafi — MST
| Argomento | Sessioni |
|-----------|---------|
| **Prim** (pseudocodice, correttezza, simulazione) | 2021-06-14, 2021-06-30, 2022-06, 2025-06-04 |
| **Kruskal** | 2023-06-20, 2024-05, 2025-06-04 |
| **Proprietà MST / arco sicuro / taglio** | 2022-06, 2022-09, 2025-06-18 |
| **Verifica MST da archi in grassetto** | 2022-01, 2026-02 |
| **Trasformazioni pesi e MST** | 2023-06-05 |

### Complessità — Teorema Master
| Ricorrenza → risultato | Sessioni |
|------------------------|---------|
| T=16T(n/2)+3n⁴ → Θ(n⁴ log n) | 2021-06-14 |
| T=4T(m/2)+7m² → Θ(m² log m) | 2021-06-30 |
| T=3T(n/2)+3n² → Θ(n²) vs Floyd | 2021-08 |
| T=4T(n/2)+3n² → Θ(n² log n) | 2022-06 |
| T=16T(m/4)+5m → Θ(m²) | 2023-06-05 |
| T=9T(m/3)+7m → Θ(m²) | 2025-01 |
| T=3T(n/2)+n² → Θ(n²) | 2025-06-04 |
| T=7T(n/2)+n² → Θ(n^2.81) | 2024-05 |
| T=8T(n/2)+n³ → Θ(n³ log n) | 2025-06-04 |
| T=9T(n/2)+n² → Θ(n^3.17) | 2024-09, 2025-09 |
| T=3T(n/2)+n²,7T(n/3)+n² → Θ(n²) | 2024-01, 2026-02 |

### Complessità — Metodo iterazione/albero ricorsione
| Argomento | Sessioni |
|-----------|---------|
| T=2T(n/2)+n³ → Θ(n³) albero ricorsione | 2022-06-20 |
| T=2T(n/2)+1 → Θ(n) iterazione | 2022-06-20 |
| T=2T(n−1)+c → Θ(2ⁿ) Tower of Hanoi | 2025-01 |
| Insertion sort ricorsivo Θ(n²)/Θ(n) | 2025-01 |

### NP-Completezza
| Argomento | Sessioni |
|-----------|---------|
| Definizioni P/NP/NPC + Teorema fondamentale | 2021-08, 2022-01, 2023-01, 2024-01 |
| Riduzioni polinomiali: affermazioni V/F su P≤P Q | 2021-06-30, 2022-01, 2023-01, 2023-06-20, 2024-01, 2026-02 |
| Plausibilità algoritmi polinomiali per NPC | 2024-05, 2025-06-04 |
| Clique, 3-SAT, GI, Ciclo Hamiltoniano | 2021-06-14, 2021-06-30, 2022-09, 2024-09 |

### Programmazione Dinamica
| Argomento | Sessioni |
|-----------|---------|
| Fibonacci bottom-up O(n) | 2021-06-14 |
| LCS (Longest Common Subsequence) | 2023-06-05 |
| LPS (Longest Palindromic Substring) | 2022-06-06 |
| Trekking (Longest Non-Increasing Subseq) | 2024-06 |
| Floyd-Warshall (vedi sopra) | — |

### Algoritmi su Alberi (C/C++)
| Funzione | Sessioni |
|---------|---------|
| `aggiungiFigli(u)` — somma cammino root→foglia | 2021-06-30 |
| `blackHeight(u)` — altezza nera albero RN | 2022-01 |
| `bal(u)` — 3-bilanciato | 2021-08 |
| `lessHeight(u)` — nodi con key ≤ altezza | 2025-01 |
| `k_compreso(u,k)` — somma sottoalbero in [−k,k] | 2023-01 |
| `countAndPrint(u)` — stampa se |sx|>|dx| | 2022-06 |
| `isNonDec(r)` — figli non decrescenti | 2023-09 |
| `contaFoglie(r)` — albero generale | 2022-09 |
| `intermedi(u)` — nodi con somma sottoalbero = somma cammino | 2025-06-04 |
| `maxOcc(t)` — chiave più frequente | 2025-06-18 |
| `verificadistanza(t,k)` — coppie a distanza ≥ k | 2026-02 |
| `set_fruitful(r,k)` — albero ternario | 2024-01 |
| `MergeBST(T1,T2)` — fusione BST | 2024-05, 2024-06 |
| `sottrazione_alberi(r1,r2)` — sottrai chiavi | 2024-09 |
| `creaBSTInterval(t,k)` — intervallo [root,k] | 2023-06-05 |

### Algoritmi su Grafi (vari)
| Argomento | Sessioni |
|-----------|---------|
| Grafo fortemente connesso (MyAlgorithm) | 2021-06-14 P2 |
| Insieme Indipendente Massimale (MIS) | 2023-09, 2024-09, 2025-06-18, 2025-09 |
| Union-Find / Connettività | 2024-05 |
| Diametro grafo | 2023-06-05 |
| Ciclo minimo orientato | 2023-06-20 |
| Rete ferroviaria con vincolo carburante | 2025-06-04 |

---

## Note d'uso

- Per ritrovare un esercizio specifico: cerca per **data** (es. `2023_01`) o per **argomento** nella tabella.
- Ogni riga della tabella riporta la **sessione** — cerca quella sessione nella sezione "Indice per data" per trovare la descrizione e la pagina corrispondente nel PDF.
- Il PDF non ha segnalibri: usa la ricerca testuale del viewer per navigare rapidamente.
