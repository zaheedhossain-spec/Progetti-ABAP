# Complessità e Ricorrenze — ASD Ca' Foscari
### Sintesi completa pp. 1–49 | Obiettivo esame: 20–22/30

---

## 1. NOTAZIONI ASINTOTICHE

Descrivono come cresce il tempo di esecuzione al crescere di n.

| Notazione | Significato | Analogia matematica |
|-----------|-------------|---------------------|
| `O(g)` | cresce **al massimo** come g | f ≤ g (a meno di costante) |
| `Ω(g)` | cresce **almeno** come g | f ≥ g (a meno di costante) |
| `Θ(g)` | cresce **esattamente** come g | f = g (a meno di costante) |
| `o(g)` | cresce **strettamente meno** di g | f < g |
| `ω(g)` | cresce **strettamente più** di g | f > g |

### Definizioni formali

- `f(n) = O(g(n))` → esistono c > 0 e n₀ tali che **f(n) ≤ c·g(n)** per ogni n ≥ n₀
- `f(n) = Ω(g(n))` → esistono c > 0 e n₀ tali che **f(n) ≥ c·g(n)** per ogni n ≥ n₀
- `f(n) = Θ(g(n))` → vale sia O che Ω: **c₁·g(n) ≤ f(n) ≤ c₂·g(n)**

### Ordine di crescita (dal più lento al più veloce)

```
Θ(1) < Θ(log n) < Θ(n) < Θ(n log n) < Θ(n²) < Θ(n³) < Θ(2ⁿ) < Θ(n!)
```

### Regole pratiche

1. Le costanti moltiplicative si eliminano: `Θ(3n²) = Θ(n²)`
2. Vince il termine dominante: `Θ(n² + n) = Θ(n²)`
3. Somma: `O(f) + O(g) = O(max(f, g))`
4. Prodotto: `O(f) · O(g) = O(f·g)`

---

## 2. CALCOLO DELLA COMPLESSITÀ SUL CODICE

### Ciclo singolo → Θ(n)
```
for (int i = 0; i < n; i++)
    operazione;          // Θ(1) per iterazione → totale Θ(n)
```

### Ciclo doppio annidato → Θ(n²)
```
for (int i = 0; i < n; i++)
    for (int j = 0; j < n; j++)
        operazione;      // n × n = Θ(n²)
```

### Ciclo che dimezza → Θ(log n)
```
for (int i = n; i > 1; i = i/2)
    operazione;          // quante volte dimezzi n prima di arrivare a 1? log₂n volte
```

### Ciclo dipendente dall'esterno → Θ(n²)
```
for (int i = 0; i < n; i++)
    for (int j = 0; j < i; j++)   // j va da 0 a i-1
        operazione;
// Totale: 0+1+2+...+(n-1) = n(n-1)/2 = Θ(n²)
```

### Chiamata ricorsiva → si scrive una ricorrenza e si risolve

---

## 3. RICORRENZE — COS'È E COME SI SCRIVE

Una **ricorrenza** descrive il tempo di un algoritmo ricorsivo.

Forma generale:
```
T(n) = a · T(n/b) + f(n)
       ↑         ↑     ↑
  n. sottoprobl  dim.  costo
                ridotta extra
```

**Esempio — Merge Sort:**
```
T(n) = 2·T(n/2) + n
```
- Divide in 2 sottoproblemi di dimensione n/2
- Il merge costa Θ(n)

**Caso base:** sempre `T(1) = Θ(1)` (o T(1) = 1)

---

## 4. METODO 1 — MASTER THEOREM (più veloce)

### Quando si applica
Solo per ricorrenze della forma `T(n) = a·T(n/b) + f(n)` con **a ≥ 1, b > 1**.

**NON si applica** se il secondo argomento è `n−1`, `n−k`, ecc. (usa iterazione).

### I 3 passi

**Passo 1:** identifica a, b, f(n)

**Passo 2:** calcola `p = log_b(a)` → questo è l'esponente della ricorsione

**Passo 3:** confronta f(n) con n^p e applica il caso

### I 3 Casi

| Caso | Condizione | Risultato | Chi vince |
|------|-----------|-----------|-----------|
| **1** | f(n) = O(n^(p−ε)) per ε > 0 | `T(n) = Θ(n^p)` | La ricorsione |
| **2** | f(n) = Θ(n^p · log^k n) | `T(n) = Θ(n^p · log^(k+1) n)` | Pari → +log |
| **3** | f(n) = Ω(n^(p+ε)) + regolarità | `T(n) = Θ(f(n))` | Il lavoro extra |

> **Caso 2 base (k=0):** f(n) = Θ(n^p) → T(n) = Θ(n^p · log n)

> **Condizione di regolarità nel Caso 3:** devi verificare che `a·f(n/b) ≤ c·f(n)` per c < 1. In quasi tutti gli esercizi vale automaticamente — scrivila comunque.

### Tabella esempi pronti

| Ricorrenza | a | b | p = log_b(a) | f(n) | Caso | Risultato |
|-----------|---|---|:---:|------|:---:|-----------|
| T(n) = 2T(n/2) + n | 2 | 2 | 1 | n = Θ(n¹) | 2 | **Θ(n log n)** |
| T(n) = 4T(n/2) + n | 4 | 2 | 2 | n = O(n^(2-1)) | 1 | **Θ(n²)** |
| T(n) = 4T(n/2) + n³ | 4 | 2 | 2 | n³ = Ω(n^(2+1)) | 3 | **Θ(n³)** |
| T(n) = 4T(n/2) + n² | 4 | 2 | 2 | n² = Θ(n²) | 2 | **Θ(n² log n)** |
| T(n) = 2T(n/2) + n log n | 2 | 2 | 1 | n·log¹n | 2 esteso | **Θ(n log² n)** |
| T(n) = 3T(n/3) + n | 3 | 3 | 1 | n = Θ(n¹) | 2 | **Θ(n log n)** |
| T(n) = 9T(n/3) + n | 9 | 3 | 2 | n = O(n^(2-1)) | 1 | **Θ(n²)** |

### Algoritmi noti e loro ricorrenza

| Algoritmo | Ricorrenza | Complessità |
|-----------|-----------|-------------|
| Merge Sort | T(n) = 2T(n/2) + n | Θ(n log n) |
| Binary Search | T(n) = T(n/2) + 1 | Θ(log n) |
| Strassen | T(n) = 7T(n/2) + n² | Θ(n^2.81) |

---

## 5. METODO 2 — ITERAZIONE (espansione)

### Idea
Espandi la ricorrenza ripetendo la sostituzione finché vedi uno schema, poi sommi.

### Procedura passo per passo

1. Scrivi T(n) in termini di T(n/b)
2. Sostituisci T(n/b) con la sua espansione
3. Ripeti k volte finché vedi il pattern
4. Esprimi in termini di k
5. Scegli k tale che arrivi al caso base (es: n/2^k = 1 → k = log n)
6. Sostituisci k e semplifica

### Esempio 1 — T(n) = 2T(n/2) + n

```
T(n) = 2T(n/2) + n
     = 2[2T(n/4) + n/2] + n      = 4T(n/4) + n + n
     = 4[2T(n/8) + n/4] + 2n     = 8T(n/8) + n + n + n
     = ...
     = 2^k · T(n/2^k) + k·n
```

Caso base: n/2^k = 1 → **k = log₂n**

```
T(n) = 2^(log n) · T(1) + n·log n
     = n · 1 + n·log n
     = Θ(n log n)   ✓
```

### Esempio 2 — T(n) = T(n−1) + 1 (sottrazione — MT non vale!)

```
T(n) = T(n-1) + 1
     = T(n-2) + 1 + 1 = T(n-2) + 2
     = T(n-3) + 3
     = ...
     = T(n-k) + k
```

Caso base: n−k = 1 → **k = n−1**

```
T(n) = T(1) + (n-1) = 1 + n - 1 = n → Θ(n)
```

### Esempio 3 — T(n) = T(n−1) + n

```
T(n) = T(n-1) + n
     = T(n-2) + (n-1) + n
     = T(n-3) + (n-2) + (n-1) + n
     = ...
     = T(1) + 2 + 3 + ... + n
     = 1 + n(n+1)/2 - 1
     = Θ(n²)
```

### Esempio 4 — T(n) = 2T(n/2) + 1

```
T(n) = 2T(n/2) + 1
     = 2[2T(n/4) + 1] + 1 = 4T(n/4) + 2 + 1
     = 8T(n/8) + 4 + 2 + 1
     = ...
     = 2^k · T(n/2^k) + (2^k - 1)
```

Caso base: k = log n

```
T(n) = n · T(1) + (n - 1)
     = n + n - 1 = Θ(n)
```

---

## 6. METODO 3 — ALBERO DI RICORSIONE

### Idea
Disegna l'albero delle chiamate. Calcola il costo per livello. Somma tutti i livelli.

### Struttura dell'albero

```
Livello 0:           problema di dim n           costo: f(n)
                    /              \
Livello 1:      n/b              n/b             costo: a·f(n/b)
               / \              / \
Livello 2:  n/b²...           n/b²...            costo: a²·f(n/b²)
...
Livello k:  a^k nodi da n/b^k ciascuno           costo: a^k·f(n/b^k)
...
Livello h:  foglie (caso base)                   costo: a^h · T(1)
```

Numero di livelli: **h = log_b(n)**
Numero di foglie: **a^h = a^(log_b n) = n^(log_b a) = n^p**

### Esempio — T(n) = 2T(n/2) + n

```
Livello 0:              n                 → n
Livello 1:          n/2   n/2             → n
Livello 2:        n/4 n/4 n/4 n/4         → n
...
Livello log n:   n foglie da 1 ciascuna   → n
```

Ogni livello costa n. Ci sono log n livelli.
```
Totale = n · log n = Θ(n log n)   ✓
```

### Esempio — T(n) = T(n/3) + T(2n/3) + n (due rami diversi)

Questo NON si risolve col Master Theorem. Si usa l'albero.

```
Livello 0:              n                        → n
Livello 1:          n/3    2n/3                  → n
Livello 2:       n/9 2n/9  2n/9 4n/9             → n
...
```

Ogni livello costa n. Il ramo più lungo (sempre 2/3) ha altezza log_{3/2}(n).

```
Totale = n · log_{3/2}(n) = Θ(n log n)
```

---

## 7. METODO 4 — SOSTITUZIONE (Induzione)

### Idea
Ipotizzi la forma della soluzione, poi la verifichi formalmente per induzione.

### Procedura

1. **Indovina** la soluzione (dal MT, dall'iterazione, o dall'esperienza)
2. **Ipotesi induttiva:** T(k) ≤ c·g(k) per ogni k < n
3. **Sostituisci** l'ipotesi nella ricorrenza
4. **Verifica** che T(n) ≤ c·g(n) per una scelta di c opportuna

### Esempio — T(n) = 2T(n/2) + n, dimostra T(n) = O(n log n)

**Ipotesi:** T(n) ≤ c·n·log n

**Dimostrazione:**
```
T(n) = 2T(n/2) + n
     ≤ 2 · [c·(n/2)·log(n/2)] + n     (per ipotesi induttiva)
     = c·n·log(n/2) + n
     = c·n·(log n − 1) + n
     = c·n·log n − c·n + n
     = c·n·log n − n(c − 1)
     ≤ c·n·log n                        (vero se c ≥ 1)   ✓
```

**Conclusione:** T(n) = O(n log n) per c ≥ 1, confermato.

### Trappola comune — dimenticare la costante sottrattiva

**SBAGLIATO:**
```
T(n) ≤ c·(n/2) + c·(n/2) + n = c·n + n = (c+1)·n   ← non è ≤ c·n!
```

**GIUSTO:** ipotizza T(n) ≤ c·n − d per qualche d > 0. La costante sottrattiva "assorbe" il termine extra.

---

## 8. QUANDO USARE QUALE METODO

| Ricorrenza | Metodo | Perché |
|-----------|--------|--------|
| `a·T(n/b) + f(n)` — forma standard | **Master Theorem** | Più veloce, meccanico |
| Stessa forma, vuoi capire | **Albero** o **Iterazione** | Più visivo |
| `T(n-1) + f(n)` — sottrazione | **Iterazione** | MT non vale |
| `T(n/3) + T(2n/3) + n` — due rami | **Albero** | MT non vale |
| Vuoi dimostrare formalmente | **Sostituzione** | Rigore matematico |

---

## 9. ESERCIZI RISOLTI — Pattern da memorizzare

### Serie 1 — Master Theorem diretto

**Es. 1:** `T(n) = 8T(n/2) + n²`
- a=8, b=2, p=log₂8=**3**, f(n)=n²=O(n^(3-1))
- **Caso 1** → `T(n) = Θ(n³)`

**Es. 2:** `T(n) = 2T(n/4) + √n`
- a=2, b=4, p=log₄2=**1/2**, f(n)=√n=n^(1/2)=Θ(n^p)
- **Caso 2** → `T(n) = Θ(√n · log n)`

**Es. 3:** `T(n) = 3T(n/3) + n·log n`
- a=3, b=3, p=log₃3=**1**, f(n)=n·log¹n=n^p·log¹n
- **Caso 2 esteso (k=1)** → `T(n) = Θ(n log² n)`

**Es. 4:** `T(n) = 2T(n/2) + n²`
- a=2, b=2, p=**1**, f(n)=n²=Ω(n^(1+1))
- **Caso 3** — verifica regolarità: 2·(n/2)²=n²/2 ≤ c·n² per c=1/2 ✓
- → `T(n) = Θ(n²)`

### Serie 2 — Iterazione

**Es. 5:** `T(n) = T(n/2) + 1` (Binary Search)
```
T(n) = T(n/2) + 1
     = T(n/4) + 1 + 1
     = T(n/2^k) + k
k = log n → T(n) = T(1) + log n = Θ(log n)
```

**Es. 6:** `T(n) = 2T(n-1) + 1`
```
T(n) = 2T(n-1) + 1
     = 2[2T(n-2) + 1] + 1 = 4T(n-2) + 2 + 1
     = 8T(n-3) + 4 + 2 + 1
     = 2^k · T(n-k) + (2^k - 1)
k = n-1 → T(n) = 2^(n-1) · T(1) + 2^(n-1) - 1 = Θ(2ⁿ)
```

---

## 10. ERRORI TIPICI ALL'ESAME

| Errore | Conseguenza | Come evitarlo |
|--------|-------------|---------------|
| Calcolare log_a(b) invece di log_b(a) | Caso sbagliato → tutto sbagliato | Scrivi sempre `p = log_b(a)` esplicitamente |
| Non verificare regolarità nel Caso 3 | −1 pt | Scrivi sempre `a·f(n/b) ≤ c·f(n)` anche se ovvio |
| Applicare MT a T(n) = T(n-1) + ... | Risposta errata | Controlla: secondo argomento è n/b? Se è n-k usa iterazione |
| Fermarsi al termine dominante sbagliato | Risultato errato | Verifica l'ordine: n^p vs f(n) con ε > 0 |
| Dimenticare il log nel Caso 2 | −1 pt facile | Caso 2: si aggiunge SEMPRE un log |

---

## 11. QUICK REFERENCE — numeri utili

```
log₂ 2 = 1        log₂ 4 = 2        log₂ 8 = 3
log₂ 3 ≈ 1.58     log₂ 7 ≈ 2.81
log₃ 3 = 1        log₃ 9 = 2        log₄ 2 = 1/2
log₄ 16 = 2       log₈ 2 = 1/3

n^(1/2) = √n
n^(log₂ 7) ≈ n^2.81   (Strassen)
```

---

*Generato il 13/09/2026 — ASD Ca' Foscari | Obiettivo 20–22/30*
*File principale: knowledge_base_esame.md*
