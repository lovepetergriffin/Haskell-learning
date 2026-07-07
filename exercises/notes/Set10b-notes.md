# Set10b 笔记：惰性求值与强制求值

## 背景：Haskell 的惰性求值 (Lazy Evaluation)

Haskell 默认采用**惰性求值**策略。表达式在被实际需要之前不会被计算，而是以 **thunk**（延迟计算）的形式存在。

### 关键概念

#### Thunk

```haskell
let x = 2 + 3   -- x 没有被立即计算，只是一个 "承诺"（thunk）
-- 只有在 x 被模式匹配或输出时，2+3 才会被真正计算
```

#### WHNF（Weak Head Normal Form，弱首范式）

一个表达式处于 WHNF 意味着其**最外层构造器**已知，但内部参数可能仍未求值：

```haskell
(1+2) : []        -- WHNF ✓  最外层是 (:) 构造器
[undefined]       -- WHNF ✓  即 undefined : []，最外层仍是 (:)
True              -- WHNF ✓  布尔值本身就是构造器
undefined         -- ✗ 不是 WHNF，求值即报错
```

#### `seq` 函数

```haskell
seq :: a -> b -> b
```

`seq` 是 Haskell 中引入严格性的原始机制。它将第一个参数求值到 **WHNF**，然后返回第二个参数。`seq` 无法用纯 Haskell 实现，它是 GHC 的内建 primitive。

#### `case` 表达式的求值规则

> `case` 表达式会将其 **scrutinee（被匹配的表达式）求值到 WHNF**，然后再进行模式匹配。

这是本次练习的核心机制——在 `seq` 不可用的情况下，我们利用 `case` 来手动强制求值。

### 本次练习的约束

通过 `Mooc.VeryLimitedPrelude` 只提供：
- 类型：`Int`、`Bool(..)`、列表
- 函数：`Num(..)`、`otherwise`、`undefined`、`even`、`odd`

**`seq` 不可用**，必须通过**模式匹配**来强制求值。

---

## 练习 1：`|||` — 改变求值顺序

### 题目

定义一个运算符 `|||`，行为类似 `||`（逻辑或），但强制求值的是**右参数**而非左参数。

### 普通 `||` 的行为

```haskell
True  || _ = True   -- 左参数为 True → 直接返回 True，右参数不被求值
False || x = x      -- 左参数为 False → 才去求值右参数
```

`||` 通过模式匹配左参数来决定是否需要右参数，所以**左参数先被求值**。

### 解答

```haskell
(|||) :: Bool -> Bool -> Bool
x ||| y = case y of
  True  -> True
  False -> x
```

### 解析

通过 `case y of`，我们**首先将 `y` 求值到 WHNF**：
- `y` 是 `True` → 直接返回 `True`（`x` 可能根本未被触碰）
- `y` 是 `False` → 返回 `x`（此时才去求值 `x`）

```haskell
undefined ||| True   ==>  True     -- 右参数 True 先匹配成功，左参数 undefined 从未被碰
False ||| undefined  ==>  *** Exception: Prelude.undefined  -- 右参数 undefined，case 强制求值 → 爆炸
```

---

## 练习 2：`boolLength` — 强制求值列表元素

### 题目

计算 `[Bool]` 列表的长度，同时**强制求值每一个元素**。

### 普通 `length` 的行为

```haskell
length [False, undefined] ==> 2    -- 完全不触碰元素内容，只数 cons 单元格
```

普通 `length` 用通配符 `_` 忽略元素，所以不会强制求值它们。

### 解答

```haskell
boolLength :: [Bool] -> Int
boolLength [] = 0
boolLength (True:xs)  = 1 + boolLength xs
boolLength (False:xs) = 1 + boolLength xs
```

### 解析

关键点：用 `True` 和 `False` 做显式模式匹配，**而不是**使用通配符 `_`。

Haskell 必须将列表头部元素求值到 WHNF，才能判断它匹配 `True` 还是 `False`：

```haskell
-- 如果用通配符：
boolLength (_:xs) = ...    -- 不强制求值元素，和普通 length 一样

-- 显式匹配 True/False：
boolLength (True:xs)  = ...  -- 每个元素被触碰，必须求值
boolLength (False:xs) = ...
```

```haskell
boolLength [False, undefined]  ==>  *** Exception: Prelude.undefined
-- 遍历到第二个元素 undefined 时，case 匹配强制求值 → 报错
```

---

## 练习 3：`validate` — 强制求值但不使用结果

### 题目

`validate` 接受一个谓词和一个值，返回该值。但同时必须强制求值 `predicate value` 的结果。

### 解答

```haskell
validate :: (a -> Bool) -> a -> a
validate predicate value = case predicate value of
  True  -> value
  False -> value
```

### 解析

通过 `case (predicate value) of` 强制将谓词应用的**结果**求值到 WHNF。无论匹配到哪个分支，都返回原来的 `value`。

```haskell
validate even 3               ==>  3      -- even 3 = False，匹配成功，返回 3
validate (\x -> undefined) 3  ==>  *** Exception: Prelude.undefined
-- predicate value = undefined，case 强制求值 → 爆炸
```

### 实际应用场景

在返回缓存结果前先验证数据完整性——校验逻辑被强制执行，但校验结果不影响返回值。

---

## 练习 4：`MySeq` — 为具体类型手动实现 `seq`

### 题目

为 `Bool`、`Int` 和 `[a]` 三个类型实现 `myseq`，行为等同于内建的 `seq`：

```haskell
class MySeq a where
  myseq :: a -> b -> b
```

### 核心思想

`seq` 是 GHC 内建 primitive，无法用纯 Haskell 编写一个对所有类型通用的 `seq`。但利用 `case` 强制求值的特性，可以**为每个具体类型手写一个 `seq`**。

### Bool 实例

```haskell
instance MySeq Bool where
  myseq x y = case x of
    True  -> y
    False -> y
```

Bool 只有两个构造器。`case x of ...` 将 `x` 求值到 WHNF（也就是完全求值，因为 Bool 没有子表达式），然后返回 `y`。

### Int 实例

```haskell
instance MySeq Int where
  myseq x y = case x of
    0 -> y
    _ -> y
```

`Int` 是原始类型，有无限多个可能的值，不能穷举。技巧：用一个具体的 literal pattern（如 `0`）触发求值，用通配符 `_` 兜底。

- 要判断 `x` 是否等于 `0`，必须先将 `x` 求值到 WHNF
- 通配符分支捕获所有非零值，同样返回 `y`

### [a] 列表实例 — WHNF 的关键演示

```haskell
instance MySeq [a] where
  myseq x y = case x of
    []     -> y
    (_:_)  -> y
```

这是最能体现 **WHNF 只到最外层构造器**的实例。`(_:_)` 匹配任何非空列表——但 `_` 通配符**不强制求值**头元素和尾列表：

```haskell
myseq [1,2] 'z'               ==>  'z'   -- [1,2] 最外层是 (:)，已是 WHNF
myseq [undefined] 'z'          ==>  'z'   -- [undefined] = undefined : []
                                          -- 最外层是 (:) 构造器，已是 WHNF
myseq (1:undefined) 'z'        ==>  'z'   -- 最外层是 (:)，已是 WHNF
myseq (undefined:[2,3]) 'z'    ==>  'z'   -- 最外层是 (:)，已是 WHNF
myseq [1..] 'z'                ==>  'z'   -- 无穷列表最外层也是 (:)
myseq (undefined::[Int]) 'z'   ==>  *** Exception: Prelude.undefined
                                          -- undefined 不是任何构造器
```

### WHNF 图解

```
表达式                         最外层构造器    处于 WHNF?
──────────────────────────────────────────────────────────
42                             （原始值）        ✓
True                           True             ✓
(1+2) : []                     (:)              ✓   (1+2 还是 thunk)
undefined : []                 (:)              ✓   (元素是 undefined 但没被碰)
1 : (2 : undefined)            (:)              ✓   (尾部的 undefined 没被碰)
[]                             []               ✓
[1..]                          (:)              ✓   (1 : [2..])
undefined                      （无）            ✗   一碰就炸
```

---

## 核心要点总结

| 概念 | 说明 |
|------|------|
| **惰性求值** | 表达式在需要之前不计算 |
| **Thunk** | 尚未计算的延迟表达式 |
| **WHNF** | 最外层构造器已知，内部可能还是 thunk |
| **`case` 规则** | `case e of ...` 将 `e` 求值到 WHNF 再匹配 |
| **`_` 通配符** | 匹配时不强制求值对应的子表达式 |
| **显式构造器模式** | 强制求值到该构造器的深度 |
| **`seq` 不可用时** | 通过 `case` + 构造器模式手写严格性 |
