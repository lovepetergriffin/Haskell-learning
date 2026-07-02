## **0. Lecture 7 总览**

Lecture 7 的主题是：

Design Patterns for Typed Functional Programming
类型化函数式编程中的设计模式

前面 Lecture 1-6 主要学的是 Haskell 的基础工具：

- 函数
- 递归
- 高阶函数
- 类型系统
- 代数数据类型 ADT
- Type Class
- Monoid / Semigroup

Lecture 7 开始讲：

如何用这些工具设计更安全、更清晰的程序。

核心思想：

```text
不要只是让程序“能运行”，
而是让类型系统帮助我们排除错误。
```

---

# **7.1 Modeling with Boxes**

## **1. 核心思想**

有时候底层数据虽然都是 `String` 或 `Int`，但它们在业务含义上完全不同。

例如：

```haskell
registerCar :: String -> String -> CarRegistry -> CarRegistry
```

两个 `String` 分别表示：

```text
车型
车牌号
```

但是调用时很容易写反：

```haskell
registerCar "ABC-123" "Toyota" registry
```

编译器不会报错，因为两个参数都是 `String`。

---

## **2. 用 Box 解决**

定义一个新类型：

```haskell
data Plate = Plate String
    deriving (Show, Eq)
```

现在函数类型可以写成：

```haskell
registerCar :: String -> Plate -> CarRegistry -> CarRegistry
```

调用时必须写：

```haskell
registerCar "Toyota" (Plate "ABC-123") registry
```

如果写成：

```haskell
registerCar "ABC-123" "Toyota" registry
```

会报错，因为：

```text
String ≠ Plate
```

---

## **3. Money 例子**

如果用 `Int` 表示钱：

```haskell
type Money = Int
```

那么下面这种操作也能通过编译：

```haskell
100 * 200
```

但现实中：

```text
钱 × 钱
```

通常没有意义。

更好的方式：

```haskell
data Money = Money Int
    deriving Show
```

然后只暴露合法操作：

```haskell
(+!) :: Money -> Money -> Money
(Money a) +! (Money b) = Money (a + b)
```

例如：

```haskell
Money 100 +! Money 150
```

结果：

```haskell
Money 250
```

而：

```haskell
Money 100 * Money 150
```

不能用，因为没有定义这种操作。

---

## **4. 和 Java 的关系**

这很像 Java 里的封装。

Java 可能写：

```java
class Money {
    private int cents;

    public Money(int cents) {
        this.cents = cents;
    }

    public Money add(Money other) {
        return new Money(this.cents + other.cents);
    }
}
```

Haskell 写：

```haskell
data Money = Money Int

(+!) :: Money -> Money -> Money
(Money a) +! (Money b) = Money (a+b)
```

共同点：

```text
把底层表示隐藏起来，
只暴露有意义的操作。
```

---

## **5. 一句话总结**

```text
Modeling with Boxes
=
给普通类型套一个业务含义明确的外壳，
防止把不同概念混用。
```

典型例子：

```haskell
data Plate = Plate String
data Money = Money Int
```

---

# **7.2 Modeling with Cases**

## **1. 核心思想**

如果一个值只有有限几种合法情况，不要用 `String` 或 `Bool` 表示，而应该定义 ADT。

---

## **2. 排序例子**

其他语言中可能写：

```text
sortPersons(persons, "name", true)
```

问题：

```text
"name" 可能拼错
true 不知道表示升序还是降序
```

例如：

```text
"nmae"
```

这种错误编译器发现不了。

---

## **3. Haskell 写法**

定义排序字段：

```haskell
data SortField
    = Name
    | Age
```

定义排序方向：

```haskell
data SortOrder
    = Ascending
    | Descending
```

定义 Person：

```haskell
data Person = Person
    { name :: String
    , age  :: Int
    }
    deriving Show
```

排序函数：

```haskell
sortPersons :: SortField -> SortOrder -> [Person] -> [Person]
```

调用：

```haskell
sortPersons Name Ascending persons
sortPersons Age Descending persons
```

可读性很强。

---

## **4. 为什么更安全？**

如果写：

```haskell
sortPersons "name" Ascending persons
```

报错，因为：

```text
String ≠ SortField
```

如果写：

```haskell
sortPersons Height Ascending persons
```

报错，因为：

```text
Height 不是 SortField 的构造器
```

---

## **5. NonEmpty 例子**

普通列表：

```haskell
[a]
```

可能为空：

```haskell
[]
```

也可能非空：

```haskell
[1,2,3]
```

所以：

```haskell
head []
```

运行时报错。

---

## **6. NonEmpty 的定义**

```haskell
data NonEmpty a = a :| [a]
```

含义：

```text
一个必须存在的头元素
+
后面若干元素
```

例如：

```haskell
1 :| [2,3,4]
1 :| []
```

都合法。

但空列表无法表示。

---

## **7. 安全的 head**

```haskell
neHead :: NonEmpty a -> a
neHead (x :| _) = x
```

不需要处理空列表情况，因为 `NonEmpty a` 保证一定有元素。

---

## **8. 普通列表转 NonEmpty**

```haskell
nonEmpty :: [a] -> Maybe (NonEmpty a)

nonEmpty []     = Nothing
nonEmpty (x:xs) = Just (x :| xs)
```

为什么返回 `Maybe`？

因为普通列表可能为空。

---

## **9. NonEmpty 转普通列表**

```haskell
toList :: NonEmpty a -> [a]
toList (x :| xs) = x : xs
```

---

## **10. 7.2 总结**

```text
Modeling with Cases
=
把所有合法情况写进类型里，
让非法情况无法表示。
```

典型思想：

```text
Make illegal states unrepresentable
让非法状态不可表示
```

---

# **7.3 Monoids**

## **1. Monoid 的直觉**

Monoid 不是 Monad。

Monoid 的核心是：

```text
可以合并的东西
```

比如：

```haskell
1 + 2 + 3
"ab" ++ "cd"
[1,2] ++ [3,4]
```

它们都有“组合”的感觉。

---

# **7.3.1 Associative Operations**

## **1. 结合律**

结合律：

```haskell
(a <> b) <> c = a <> (b <> c)
```

意思是：

```text
括号怎么放，结果都一样。
```

---

## **2. 满足结合律的例子**

加法：

```haskell
(1 + 2) + 3 = 1 + (2 + 3)
```

列表拼接：

```haskell
([1] ++ [2]) ++ [3]
=
[1] ++ ([2] ++ [3])
```

函数组合：

```haskell
(head . tail) . tail
=
head . (tail . tail)
```

---

## **3. 不满足结合律的例子**

减法：

```haskell
(1 - 2) - 3 = -4
1 - (2 - 3) = 2
```

结果不同。

幂运算：

```haskell
(2^3)^2 = 64
2^(3^2) = 512
```

结果也不同。

---

## **4. 为什么结合律重要？**

因为如果满足结合律，程序可以安全地重新组合计算顺序。

这对：

- fold
- 并行计算
- MapReduce
- mconcat

都很重要。

---

# **7.3.2 Semigroup**

## **1. Semigroup 定义**

```haskell
class Semigroup a where
    (<>) :: a -> a -> a
```

含义：

```text
一个类型如果有一种明确的结合律合并操作，
它就可以是 Semigroup。
```

---

## **2. List 是 Semigroup**

```haskell
[1] <> [2,3] <> [4]
```

等价于：

```haskell
[1] ++ [2,3] ++ [4]
```

结果：

```haskell
[1,2,3,4]
```

---

## **3. 为什么 Int 不直接作为 Semigroup？**

因为 `Int` 有多种结合律操作：

```haskell
+
*
max
min
```

如果写：

```haskell
3 <> 5
```

编译器不知道你想要：

```text
3 + 5
3 * 5
max 3 5
min 3 5
```

所以不能直接让 `Int` 作为 Semigroup。

---

## **4. 用 Box 解决歧义**

### **Sum**

```haskell
data Sum a = Sum a
```

表示：

```text
这个数字用于加法合并
```

Semigroup：

```haskell
Sum 3 <> Sum 5
```

结果：

```haskell
Sum 8
```

---

### **Product**

```haskell
data Product a = Product a
```

表示：

```text
这个数字用于乘法合并
```

```haskell
Product 3 <> Product 5
```

结果：

```haskell
Product 15
```

---

### **Max**

```haskell
Max 4 <> Max 3 <> Max 5
```

结果：

```haskell
Max 5
```

---

### **Min**

```haskell
Min 4 <> Min 3 <> Min 5
```

结果：

```haskell
Min 3
```

---

## **5. Semigroup 总结**

```text
Semigroup
=
只有 combine，没有 empty
```

核心：

```haskell
(<>) :: a -> a -> a
```

---

# **7.3.3 Monoid**

## **1. Monoid 是什么？**

Monoid 是：

```text
Semigroup + 单位元
```

Haskell 中：

```haskell
class Semigroup a => Monoid a where
    mempty :: a
```

---

## **2. 什么是单位元？**

单位元就是：

```text
和任何值合并，都不改变那个值。
```

加法单位元：

```haskell
0
```

因为：

```haskell
3 + 0 = 3
0 + 3 = 3
```

乘法单位元：

```haskell
1
```

因为：

```haskell
5 * 1 = 5
1 * 5 = 5
```

列表拼接单位元：

```haskell
[]
```

因为：

```haskell
[1,2] ++ [] = [1,2]
[] ++ [1,2] = [1,2]
```

---

## **3. Sum 的 Monoid**

```haskell
instance Num a => Monoid (Sum a) where
    mempty = Sum 0
```

因为加法单位元是 `0`。

---

## **4. Product 的 Monoid**

```haskell
instance Num a => Monoid (Product a) where
    mempty = Product 1
```

因为乘法单位元是 `1`。

---

## **5. List 的 Monoid**

```haskell
instance Monoid [a] where
    mempty = []
```

因为列表拼接的单位元是空列表。

---

## **6. Monoid 总结**

```text
Monoid 需要两个东西：

1. <>      合并操作
2. mempty  什么都不做的值
```

---

# **7.3.4 Why?**

## **1. 为什么需要 Monoid？**

因为很多时候我们要：

```text
把很多值合并成一个值
```

这就是 fold 的本质。

---

## **2. mconcat**

```haskell
mconcat :: Monoid a => [a] -> a
```

意思：

```text
把一堆 Monoid 值合并成一个。
```

例如：

```haskell
mconcat [Sum 1, Sum 2, Sum 3]
```

等价于：

```haskell
Sum 1 <> Sum 2 <> Sum 3 <> mempty
```

结果：

```haskell
Sum 6
```

---

## **3. mconcat 和 foldr**

```haskell
mconcat = foldr (<>) mempty
```

例如：

```haskell
mconcat [Sum 1, Sum 2, Sum 3]
```

等价于：

```haskell
foldr (<>) mempty [Sum 1, Sum 2, Sum 3]
```

展开：

```haskell
Sum 1 <> (Sum 2 <> (Sum 3 <> mempty))
```

---

## **4. 为什么需要 mempty？**

因为要处理空列表：

```haskell
mconcat [] :: Sum Int
```

结果：

```haskell
Sum 0
```

```haskell
mconcat [] :: Product Int
```

结果：

```haskell
Product 1
```

```haskell
mconcat [] :: [Int]
```

结果：

```haskell
[]
```

没有 `mempty`，空列表就无法处理。

---

# **foldMap**

## **1. foldMap 类型**

课程给出：

```haskell
foldMap
  :: (Foldable t, Monoid m)
  => (a -> m)
  -> t a
  -> m
```

先简化。

把：

```haskell
t a
```

看成普通列表：

```haskell
[a]
```

那么：

```haskell
foldMap
  :: Monoid m
  => (a -> m)
  -> [a]
  -> m
```

意思：

```text
给我一个函数 a -> m，
再给我一个 [a]，
我返回一个 m。
```

---

## **2. foldMap 本质**

```haskell
foldMap f xs = mconcat (map f xs)
```

也就是：

```text
先 map
再 mconcat
```

流程：

```text
普通元素列表
↓ map f
Monoid 列表
↓ mconcat
合并成一个 Monoid
```

---

## **3. 例子：求最大值**

```haskell
foldMap Max [1::Int,4,2]
```

第一步 map：

```haskell
map Max [1,4,2]
```

得到：

```haskell
[Max 1, Max 4, Max 2]
```

第二步 mconcat：

```haskell
Max 1 <> Max 4 <> Max 2
```

`Max` 的合并规则是取最大值。

结果：

```haskell
Max 4
```

---

## **4. 例子：求乘积**

```haskell
foldMap Product [1::Int,4,2]
```

第一步 map：

```haskell
[Product 1, Product 4, Product 2]
```

第二步 mconcat：

```haskell
Product 1 <> Product 4 <> Product 2
```

`Product` 的合并规则是乘法。

结果：

```haskell
Product 8
```

---

## **5. 例子：一次求最大值和乘积**

```haskell
foldMap
  (\x -> (Max x, Product x))
  [1::Int,4,2]
```

这里：

```haskell
\x -> (Max x, Product x)
```

是 lambda，等价于：

```haskell
f x = (Max x, Product x)
```

第一步 map：

```haskell
[
  (Max 1, Product 1),
  (Max 4, Product 4),
  (Max 2, Product 2)
]
```

第二步 mconcat。

元组也可以是 Monoid：

```haskell
(Monoid a, Monoid b) => Monoid (a,b)
```

也就是：

```text
元组第一项按第一项的 Monoid 合并
元组第二项按第二项的 Monoid 合并
```

所以：

```haskell
(Max 1, Product 1)
<>
(Max 4, Product 4)
```

等价于：

```haskell
(Max 1 <> Max 4, Product 1 <> Product 4)
```

结果：

```haskell
(Max 4, Product 4)
```

继续合并：

```haskell
(Max 4, Product 4)
<>
(Max 2, Product 2)
```

结果：

```haskell
(Max 4, Product 8)
```

---

## **6. foldMap 用到的语法**

### **类型标注**

```haskell
1 :: Int
```

表示：

```text
1 的类型是 Int
```

课程写：

```haskell
[1::Int,4,2]
```

是为了避免类型歧义。

---

### **Lambda**

```haskell
\x -> x + 1
```

等价于：

```haskell
f x = x + 1
```

---

### **Tuple**

```haskell
(Max x, Product x)
```

是二元组。

---

### **构造函数**

```haskell
Max 3
Product 3
Sum 3
```

都是把普通值放进 Box。

---

### **`<>`**

来自 `Semigroup`，表示合并。

---

### **`mconcat`**

来自 `Monoid`，表示合并一整个列表。

---

## **7. foldMap 一句话总结**

```text
foldMap f xs
=
先把 xs 里的每个元素变成 Monoid，
再把这些 Monoid 合并成一个。
```

---

# **7.3.5 How?**

## **1. 实际标准库定义更复杂**

概念上：

```haskell
class Semigroup a where
    (<>) :: a -> a -> a

class Semigroup a => Monoid a where
    mempty :: a
```

但实际标准库里还有更多函数。

---

## **2. Semigroup 实际结构**

```haskell
class Semigroup a where
    (<>) :: a -> a -> a

    sconcat :: NonEmpty a -> a

    stimes :: Integral b => b -> a -> a
```

---

## **3. sconcat**

```haskell
sconcat :: NonEmpty a -> a
```

意思：

```text
合并一个非空列表。
```

为什么必须是 `NonEmpty`？

因为 Semigroup 没有 `mempty`，不能处理空列表。

---

## **4. stimes**

```haskell
stimes :: Integral b => b -> a -> a
```

意思：

```text
把同一个值合并 n 次。
```

例如：

```haskell
stimes 3 (Sum 2)
```

等价于：

```haskell
Sum 2 <> Sum 2 <> Sum 2
```

结果：

```haskell
Sum 6
```

---

## **5. Monoid 实际结构**

```haskell
class Semigroup a => Monoid a where
    mempty  :: a

    mappend :: a -> a -> a
    mappend = (<>)

    mconcat :: [a] -> a
    mconcat = foldr (<>) mempty
```

---

## **6. mappend 为什么存在？**

历史原因。

以前 Haskell 先有 `Monoid`，后来才把 `Semigroup` 加进标准库。

现在：

```haskell
mappend
```

基本等价于：

```haskell
(<>)
```

---

## **7. 和 Lecture 6 的关系**

这就是 Lecture 6 的默认实现：

```haskell
mappend = (<>)
mconcat = foldr (<>) mempty
```

所以通常定义一个 Monoid，只需要写：

```haskell
instance Semigroup MyType where
    x <> y = ...

instance Monoid MyType where
    mempty = ...
```

---

# **7.4 Open and Closed Abstractions**

## **1. 这一节讨论什么？**

这一节讨论：

```text
什么时候用 ADT？
什么时候用 Type Class？
```

用 Java 类比就是：

```text
什么时候用 sealed class / enum？
什么时候用 interface？
```

---

## **2. ADT 方案：Closed Abstraction**

```haskell
data Vehicle
    = Car String
    | Airplane String
```

定义函数：

```haskell
sound :: Vehicle -> String

sound (Car _)      = "brum brum"
sound (Airplane _) = "zooooom"
```

特点：

```text
所有情况集中定义。
所有处理逻辑可以集中写。
```

---

## **3. Java 对应：sealed class**

Java 类似：

```java
sealed interface Vehicle permits Car, Airplane {}

final class Car implements Vehicle {}
final class Airplane implements Vehicle {}
```

然后：

```java
String sound(Vehicle v) {
    return switch (v) {
        case Car c -> "brum brum";
        case Airplane a -> "zooooom";
    };
}
```

---

## **4. ADT 的优缺点**

优点：

```text
容易新增函数。
编译器知道所有情况。
适合穷举处理。
```

例如新增：

```haskell
weight :: Vehicle -> Int
price :: Vehicle -> Int
canCollide :: Vehicle -> Vehicle -> Bool
```

都可以直接写模式匹配。

缺点：

```text
新增类型困难。
```

如果增加：

```haskell
Bike
```

就要修改原来的 `Vehicle` 定义，并且很多函数都要补分支。

---

## **5. Type Class 方案：Open Abstraction**

```haskell
data Car = Car String
data Airplane = Airplane String

class VehicleClass a where
    sound :: a -> String
```

实例：

```haskell
instance VehicleClass Car where
    sound (Car _) = "brum brum"

instance VehicleClass Airplane where
    sound (Airplane _) = "zooooom"
```

---

## **6. Java 对应：interface**

```java
interface Vehicle {
    String sound();
}

class Car implements Vehicle {
    public String sound() {
        return "brum brum";
    }
}

class Airplane implements Vehicle {
    public String sound() {
        return "zooooom";
    }
}
```

---

## **7. Type Class 的优缺点**

优点：

```text
容易新增类型。
```

比如另一个模块可以写：

```haskell
data Bike = Bike String

instance VehicleClass Bike where
    sound (Bike _) = "whirrr"
```

不用改原代码。

缺点：

```text
新增函数困难。
```

如果你想给所有 Vehicle 增加：

```haskell
weight
canCollide
```

就需要修改 type class 或另写复杂机制。

---

## **8. canCollide 为什么适合 ADT？**

ADT 版本：

```haskell
canCollide :: Vehicle -> Vehicle -> Bool

canCollide (Car _)      (Car _)      = True
canCollide (Airplane _) (Airplane _) = True
canCollide _            _            = False
```

因为 `Vehicle` 的所有情况固定，编译器可以帮助检查是否遗漏。

但 Type Class 版本是开放的，未来可能增加：

```haskell
Bike
Boat
Train
```

之前的 `canCollide` 不知道这些新类型存在，所以很难可靠穷举。

---

## **9. Open vs Closed 总结**

|**设计**|**Haskell**|**Java**|**优点**|**缺点**|
|---|---|---|---|---|
|Closed|ADT|sealed class / enum|容易新增函数，方便穷举|新增类型困难|
|Open|Type Class|interface|容易新增类型|新增函数困难|

---

## **10. 和面向对象的关系**

OOP 更像 Type Class / Interface：

```text
对象自己携带行为。
新增类型容易。
```

函数式 ADT 更像 sealed class + switch：

```text
先定义所有数据情况，
再用函数处理这些情况。
新增函数容易。
```

这就是著名的 Expression Problem：

```text
很难同时做到：
新增类型容易
新增操作也容易
```

---

# **7.5 Modeling with Languages**

## **1. 核心思想**

有时候我们不是直接执行操作，而是先定义一种“小语言”来描述操作。

这叫：

```text
EDSL
Embedded Domain-Specific Language
嵌入式领域专用语言
```

---

## **2. 什么是“先描述，再解释”？**

普通表达式：

```haskell
3 + 4 * 5
```

会直接计算出：

```haskell
23
```

但我们也可以用数据结构描述它：

```haskell
Add
  (Value 3)
  (Multiply
    (Value 4)
    (Value 5))
```

这不是立即计算，而是在描述：

```text
一个表达式：
左边是 3，
右边是 4 * 5，
最后做加法。
```

---

## **3. 用 ADT 定义表达式语言**

```haskell
data Expr
    = Value Int
    | Add Expr Expr
    | Multiply Expr Expr
```

这里定义了一门小语言，它有三种语法：

```text
Value      数字
Add        加法
Multiply   乘法
```

---

## **4. 表达式树 AST**

表达式：

```text
3 + 4 * 5
```

可以表示为：

```haskell
Add
  (Value 3)
  (Multiply
    (Value 4)
    (Value 5))
```

树形结构：

```text
        Add
       /   \
  Value 3  Multiply
            /    \
       Value 4  Value 5
```

这就是：

```text
AST
Abstract Syntax Tree
抽象语法树
```

---

## **5. 写解释器 eval**

```haskell
eval :: Expr -> Int
```

实现：

```haskell
eval (Value x) =
    x

eval (Add a b) =
    eval a + eval b

eval (Multiply a b) =
    eval a * eval b
```

---

## **6. 例子分析**

定义：

```haskell
expr =
    Add
      (Value 3)
      (Multiply
        (Value 4)
        (Value 5))
```

计算：

```haskell
eval expr
```

展开：

```text
eval (Add (Value 3) (Multiply (Value 4) (Value 5)))

= eval (Value 3) + eval (Multiply (Value 4) (Value 5))

= 3 + (eval (Value 4) * eval (Value 5))

= 3 + (4 * 5)

= 23
```

---

## **7. 为什么这样设计很强？**

因为：

```text
描述和执行分离。
```

同一个 `Expr` 可以有很多解释器。

---

### **解释器 1：计算结果**

```haskell
eval :: Expr -> Int
```

---

### **解释器 2：打印表达式**

```haskell
pretty :: Expr -> String
```

可能输出：

```text
3 + 4 * 5
```

---

### **解释器 3：统计节点数**

```haskell
size :: Expr -> Int
```

---

### **解释器 4：编译成指令**

```haskell
compile :: Expr -> [Instruction]
```

可能生成：

```text
PUSH 3
PUSH 4
PUSH 5
MUL
ADD
```

---

## **8. 和 Java 的关系**

Java 也可以这样建 AST。

```java
interface Expr {}

class Value implements Expr {
    int value;
}

class Add implements Expr {
    Expr left;
    Expr right;
}

class Multiply implements Expr {
    Expr left;
    Expr right;
}
```

然后写：

```java
int eval(Expr expr) {
    ...
}
```

本质一样：

```text
Java 的类层次结构
=
Haskell 的 ADT
```

只是 Haskell 写 ADT 更自然。

---

## **9. 和编译原理的关系**

编译器通常流程：

```text
源代码
↓
词法分析 Token
↓
语法分析 Parser
↓
AST
↓
语义分析
↓
优化
↓
代码生成
```

Lecture 7.5 就是在做一个迷你版编译器：

```text
定义 AST
+
写解释器
```

---

## **10. 为什么 7.5 接在 7.4 后面？**

因为 7.4 说：

```text
ADT 适合 Closed World。
```

而一门语言的语法通常就是固定的。

比如表达式语言只有：

```text
Value
Add
Multiply
```

所以 ADT 很适合。

然后可以不断添加解释器：

```haskell
eval
pretty
compile
optimize
```

这正是 Closed Abstraction 的优势：

```text
新增操作容易。
```

---

# **Lecture 7 总结**

## **1. 7.1 Boxes**

```text
给底层类型套业务外壳。
```

例子：

```haskell
data Plate = Plate String
data Money = Money Int
```

作用：

```text
防止 String / Int 混用。
```

---

## **2. 7.2 Cases**

```text
用 ADT 表示有限合法情况。
```

例子：

```haskell
data SortOrder = Ascending | Descending
data SortField = Name | Age
data NonEmpty a = a :| [a]
```

作用：

```text
让非法状态无法表示。
```

---

## **3. 7.3 Monoids**

```text
抽象“可合并”的东西。
```

核心类型类：

```haskell
class Semigroup a where
    (<>) :: a -> a -> a

class Semigroup a => Monoid a where
    mempty :: a
```

核心函数：

```haskell
mconcat = foldr (<>) mempty
foldMap f xs = mconcat (map f xs)
```

---

## **4. 7.4 Open and Closed Abstractions**

```text
ADT 是封闭抽象。
Type Class 是开放抽象。
```

ADT：

```text
容易新增函数，难新增类型。
```

Type Class：

```text
容易新增类型，难新增函数。
```

Java 类比：

```text
ADT ≈ sealed class / enum + switch
Type Class ≈ interface + implements
```

---

## **5. 7.5 Languages**

```text
用 ADT 定义小语言，
用递归函数解释执行。
```

例子：

```haskell
data Expr
    = Value Int
    | Add Expr Expr
    | Multiply Expr Expr
```

解释器：

```haskell
eval :: Expr -> Int
```

本质：

```text
定义 AST
+
写解释器
```

---

# **最终一句话总结**

Lecture 7 的核心不是某个单独语法，而是一种设计思路：

```text
用类型表达业务规则，
用 ADT 表达合法情况，
用 Type Class 表达可扩展行为，
用 Monoid 表达可合并结构，
用小语言表达复杂计算。
```

它真正想训练的是：

```text
让类型系统帮你设计程序，
而不是只在运行时发现错误。
```