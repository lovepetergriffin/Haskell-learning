# Lecture 6 - Working Class Hero

## 1. Type Class 的核心思想

前面学过：

```haskell
(==) :: Eq a => a -> a -> Bool
```

含义：

- `a` 必须属于 `Eq`
- 只有支持相等比较的类型才能使用 `==`

例如：

```haskell
1 == 1
True == False
```

都合法。

而：

```haskell
(\x -> x+1) == (\x -> x+2)
```

不合法，因为函数类型没有 `Eq` 实例。

---

## 2. Class 与 Instance

### 定义类型类（Class）

```haskell
class Size a where
    size :: a -> Int
```

含义：

- 创建一个名为 `Size` 的类型类
- 所有属于 `Size` 的类型都必须实现：

```haskell
size :: a -> Int
```

---

### 定义实例（Instance）

```haskell
instance Size Int where
    size x = abs x
```

表示：

```text
Int 属于 Size
```

---

再例如：

```haskell
instance Size [a] where
    size xs = length xs
```

表示：

```text
所有列表都属于 Size
```

---

### 使用

```haskell
size (-5)
```

结果：

```haskell
5
```

---

```haskell
size [1,2,3]
```

结果：

```haskell
3
```

---

## 3. Type Inference 与 Constraint

Haskell 会自动推断约束。

例如：

```haskell
doubleSize x = size x * 2
```

自动推断：

```haskell
doubleSize :: Size a => a -> Int
```

含义：

```text
任何属于 Size 的类型
都可以调用 doubleSize
```

---

## 4. Default Implementations（默认实现）

### 问题

下面两个实例中：

```haskell
sameSize x y = size x == size y
```

完全一样。

```haskell
instance Size (Maybe a) where
    ...
```

```haskell
instance Size [a] where
    ...
```

重复代码很多。

---

### 解决方案

直接写在 class 里面：

```haskell
class Size a where

    size :: a -> Int

    sameSize :: a -> a -> Bool

    sameSize x y =
        size x == size y
```

---

### 效果

实例可以不写：

```haskell
instance Size [a] where
    size = length
```

自动获得：

```haskell
sameSize
```

---

## 5. 默认实现的相互依赖

标准库 `Eq`：

```haskell
class Eq a where

    (==) :: a -> a -> Bool
    x == y = not (x /= y)

    (/=) :: a -> a -> Bool
    x /= y = not (x == y)
```

这里：

```text
== 默认调用 /=

/= 默认调用 ==
```

属于相互依赖定义。

---

### 问题

如果什么都不实现：

```haskell
instance Eq Color where
```

那么：

```text
==
调用 /=

/=
调用 ==

==
调用 /=

...
```

无限递归。

---

### Minimal Complete Definition

因此文档规定：

```text
Eq:
至少实现

==
或者

/=
```

二选一。

---

### Ord 也是类似

```haskell
class Eq a => Ord a where

    compare :: a -> a -> Ordering

    (<)
    (<=)
    (>)
    (>=)

    max
    min
```

大量默认实现互相依赖。

文档规定：

```text
Minimal complete definition:

compare

或者

<=
```

---

## 6. Deriving

自动生成实例。

例如：

```haskell
data Color
    = Black
    | White
    deriving (Show, Eq)
```

自动获得：

```haskell
instance Show Color
instance Eq Color
```

---

### Show

```haskell
Black
```

输出：

```text
Black
```

---

### Eq

```haskell
Black == White
```

结果：

```haskell
False
```

---

## 7. Deriving Ord

例子：

```haskell
data Person
    = Dead
    | Alive String Int
    deriving (Show, Eq, Ord)
```

---

### 规则1：构造器顺序

定义：

```haskell
Dead
Alive
```

因此：

```haskell
Dead < Alive "Bob" 20
```

结果：

```haskell
True
```

---

### 规则2：字段顺序

```haskell
Alive "Barbara" 35
<
Alive "Clive" 17
```

比较名字：

```text
Barbara < Clive
```

结果：

```haskell
True
```

---

### 规则3：前面相同时比较后面

```haskell
Alive "Clive" 17
<
Alive "Clive" 30
```

比较年龄：

```text
17 < 30
```

结果：

```haskell
True
```

---

## 8. GHCi 查看 Type Class

查看类型：

```haskell
:t (==)
```

结果：

```haskell
(==) :: Eq a => a -> a -> Bool
```

---

查看类定义：

```haskell
:i Eq
```

查看：

- 类中的函数
- 默认实现
- 已有实例

---

查看：

```haskell
:i Ord
```

可以看到：

```haskell
class Eq a => Ord a where
```

---

## 9. Hierarchies（层级结构）

Lecture 6 最重要内容。

---

# 9.1 Instance Hierarchy

实例依赖实例。

---

例子：

```haskell
data Pair a =
    MakePair a a
```

希望：

```haskell
Pair a
```

也支持比较。

---

错误写法：

```haskell
instance Eq (Pair a) where
```

编译器报错：

```text
No instance for Eq a
```

---

因为：

```haskell
x == y
```

需要：

```haskell
Eq a
```

---

正确写法：

```haskell
instance Eq a
      => Eq (Pair a)
where
    ...
```

---

含义：

```text
如果 a 属于 Eq

那么 Pair a
也属于 Eq
```

---

图：

```text
Eq a
 │
 ▼
Eq (Pair a)
```

---

再例如：

```haskell
instance Show a
      => Show [a]
```

```haskell
instance Ord a
      => Ord [a]
```

---

## 9.2 Class Hierarchy

类依赖类。

---

例子：

```haskell
class Size a where
    size :: a -> Int
```

---

定义：

```haskell
class Size a
      => SizeBoth a
where

    sizeBoth :: a -> a -> Int

    sizeBoth x y =
        size x + size y
```

---

含义：

```text
想成为 SizeBoth

必须先属于 Size
```

---

图：

```text
Size
 │
 ▼
SizeBoth
```

---

## 标准库例子

### Ord 继承 Eq

```haskell
class Eq a
      => Ord a
```

含义：

```text
会比较大小

必须先会判断相等
```

---

图：

```text
Eq
 │
 ▼
Ord
```

---

### Fractional 继承 Num

```haskell
class Num a
      => Fractional a
```

含义：

```text
会除法

必须先会加减乘
```

---

图：

```text
Num
 │
 ▼
Fractional
```

---

# 10. Lecture 6 总结

## class

定义能力：

```haskell
class Size a where
    size :: a -> Int
```

---

## instance

实现能力：

```haskell
instance Size Int where
    size = abs
```

---

## Default Implementation

默认实现：

```haskell
sameSize x y =
    size x == size y
```

---

## Minimal Complete Definition

至少实现一部分核心函数：

```text
Eq:
== 或 /=

Ord:
compare 或 <=
```

---

## Deriving

自动生成：

```haskell
deriving Show
deriving Eq
deriving Ord
```

---

## Instance Hierarchy

实例依赖实例：

```haskell
instance Eq a
      => Eq (Pair a)
```

---

## Class Hierarchy

类依赖类：

```haskell
class Eq a
      => Ord a
```

---

## 一句话总结

```text
Lecture 5：
定义数据长什么样（Type）

Lecture 6：
定义数据能做什么（Type Class）

class     -> 定义能力
instance  -> 实现能力
deriving  -> 自动生成能力
hierarchy -> 描述能力之间的依赖关系
```