# INTEGRAZIONI AL FORMULARIO ASD

## MIN-HEAP

Proprietà: A[Parent(i)] ≤ A[i]    A[1] = minimo

```
BUILD-MIN-HEAP(A):
  A.heap_size = A.length
  for i = ⌊A.length/2⌋ down to 1:
    MIN-HEAPIFY(A, i)

MIN-HEAPIFY(A, i):
  l = 2i;  r = 2i+1;  smallest = i
  if l ≤ A.heap_size and A[l] < A[i]:  smallest = l
  if r ≤ A.heap_size and A[r] < A[smallest]:  smallest = r
  if smallest ≠ i:
    scambia A[i] e A[smallest]
    MIN-HEAPIFY(A, smallest)

MIN-HEAP-EXTRACT-MIN(A):
  if A.heap_size < 1: error
  min = A[1]
  A[1] = A[A.heap_size]
  A.heap_size--
  MIN-HEAPIFY(A, 1)
  return min
```

## MAX-HEAP — Operazioni mancanti

```
MAX-HEAP-INSERT(A, key):
  A.heap_size++
  A[A.heap_size] = -∞
  HEAP-INCREASE-KEY(A, A.heap_size, key)

HEAP-INCREASE-KEY(A, i, key):
  if key < A[i]: error
  A[i] = key
  while i > 1 and A[⌊i/2⌋] < A[i]:
    scambia A[i] e A[⌊i/2⌋]
    i = ⌊i/2⌋

HEAP-MAXIMUM(A): return A[1]    // O(1)
```

---

## ALBERO BINARIO DI RICERCA (BST)

Proprietà: sottoalbero sx ≤ nodo ≤ sottoalbero dx

```
TREE-SEARCH(x, k):
  if x == NIL or k == x.key: return x
  if k < x.key: return TREE-SEARCH(x.left, k)
  else: return TREE-SEARCH(x.right, k)

TREE-MINIMUM(x):
  while x.left ≠ NIL: x = x.left
  return x

TREE-MAXIMUM(x):
  while x.right ≠ NIL: x = x.right
  return x

TREE-SUCCESSOR(x):
  if x.right ≠ NIL: return TREE-MINIMUM(x.right)
  y = x.p
  while y ≠ NIL and x == y.right:
    x = y;  y = y.p
  return y

TREE-INSERT(T, z):
  y = NIL;  x = T.root
  while x ≠ NIL:
    y = x
    if z.key < x.key: x = x.left
    else: x = x.right
  z.p = y
  if y == NIL: T.root = z
  elif z.key < y.key: y.left = z
  else: y.right = z

TREE-DELETE(T, z):
  if z.left == NIL: TRANSPLANT(T, z, z.right)
  elif z.right == NIL: TRANSPLANT(T, z, z.left)
  else:
    y = TREE-MINIMUM(z.right)
    if y.p ≠ z:
      TRANSPLANT(T, y, y.right)
      y.right = z.right;  y.right.p = y
    TRANSPLANT(T, z, y)
    y.left = z.left;  y.left.p = y

TRANSPLANT(T, u, v):
  if u.p == NIL: T.root = v
  elif u == u.p.left: u.p.left = v
  else: u.p.right = v
  if v ≠ NIL: v.p = u.p
```

**Complessità BST (altezza h):** tutte O(h). Bilanciato: O(log n). Degenere: O(n).

---

## VISITE ALBERO BINARIO

```
PREORDER(x):           INORDER(x):            POSTORDER(x):
  if x ≠ NIL:            if x ≠ NIL:              if x ≠ NIL:
    visita x               INORDER(x.left)            POSTORDER(x.left)
    PREORDER(x.left)       visita x                   POSTORDER(x.right)
    PREORDER(x.right)      INORDER(x.right)           visita x

BFS(T):
  Q = coda vuota
  enqueue(Q, T.root)
  while Q ≠ vuota:
    x = dequeue(Q)
    visita x
    if x.left ≠ NIL: enqueue(Q, x.left)
    if x.right ≠ NIL: enqueue(Q, x.right)
```

**Nota BST:** INORDER di un BST restituisce le chiavi in ordine NON DECRESCENTE.

---

## TABELLA COMPLESSITÀ STRUTTURE DATI

| Struttura | Ricerca | Minimo | Predecessore | Costruzione |
|---|:---:|:---:|:---:|:---:|
| Array ordinato crescente | Θ(log n) | Θ(1) | Θ(1) | Θ(n log n) |
| BST (altezza h) | O(h) | O(h) | O(h) | Θ(n log n) |
| Hash indirizzamento aperto (caso medio) | O(1/(1-α)) | O(m) | O(m) | O(n/(1-α)) |
| Hash indirizzamento aperto (caso peggiore) | O(n) | O(m) | O(m) | O(n²) |
| Max-Heap | O(n) | O(n) | O(n) | Θ(n) |

*α = n/m fattore di carico. Predecessore: si assume di essere sull'elemento x.*

---

## ALGORITMI SU ALBERI GENERALI (left-child, right-sib)

```cpp
// Template visita albero generale
void visita(PNodeG u) {
    if (u == nullptr) return;
    // elabora u
    visita(u->left_child);   // primo figlio
    visita(u->right_sib);    // fratello successivo
}
// Complessità: Θ(n)
```

---

## PROGRAMMAZIONE DINAMICA — LCS (Top-Down)

```
// Ricorrenza:
lung[i,j] = 0                         se i=0 o j=0
lung[i,j] = lung[i-1,j-1] + 1        se X[i] = Y[j]
lung[i,j] = max(lung[i-1,j], lung[i,j-1])  altrimenti

LCS-TOP-DOWN(X, Y, i, j, memo):
  if i=0 or j=0: return 0
  if memo[i][j] ≠ -1: return memo[i][j]
  if X[i] = Y[j]:
    memo[i][j] = LCS-TOP-DOWN(X,Y,i-1,j-1,memo) + 1
  else:
    memo[i][j] = max(LCS-TOP-DOWN(X,Y,i-1,j,memo),
                     LCS-TOP-DOWN(X,Y,i,j-1,memo))
  return memo[i][j]
// Complessità: Θ(m·n) tempo e spazio
```

---

## RICOSTRUZIONE BST DA VISITA

**Da post-ordine:** l'ultimo elemento è la radice. Dividi i restanti in < radice (sx) e > radice (dx). Riapplica ricorsivamente.

**Da pre-ordine:** il primo elemento è la radice. Trova il primo elemento > radice: tutto prima è sx, tutto dopo è dx.

---

## PROPRIETÀ MST — INVARIANZA PESI

| Trasformazione w → | MST cambia? |
|---|:---:|
| w + c (costante) | NO |
| c·w (c > 0) | NO |
| log(w) (w > 0) | NO |
| w² (w > 0) | NO |
| 1/w | **SÌ** → diventa Max ST |

**MST unico:** se tutti i pesi sono distinti → unico MST.

---

## DIJKSTRA vs PRIM — differenza chiave

| | Dijkstra | Prim |
|---|---|---|
| Aggiornamento | d[v] = d[u] + w(u,v) | key[v] = w(u,v) |
| Calcola | distanza totale da s | peso singolo arco |
| Risultato | cammini minimi | MST |

---

## MASTER THEOREM — casi rapidi

T(n) = aT(n/b) + f(n),   p = log_b(a)

| Caso | Condizione | Risultato |
|:---:|---|---|
| 1 | f(n) = O(n^(p−ε)) | T(n) = Θ(n^p) |
| 2 | f(n) = Θ(n^p · log^k n) | T(n) = Θ(n^p · log^(k+1) n) |
| 3 | f(n) = Ω(n^(p+ε)) + regolarità | T(n) = Θ(f(n)) |

**Regolarità Caso 3:** a·f(n/b) ≤ c·f(n) per c < 1.  
**Errore comune:** invertire log_b(a) → scrivere sempre p = log_b(a) esplicitamente.
