# **Haskell Lecture 5 学习笔记：Algebraic Datatypes**

## **0. Lecture 5 总览**

Lecture 5 的核心主题是：

如何在 Haskell 中自己定义数据类型。

前面几讲主要在学习如何使用函数处理已有数据，例如：

- `Int`
- `Bool`
- `String`
- `[a]`
- `Maybe a`

而 Lecture 5 开始进入一个更重要的问题：

如果现有类型不够用，我们如何自己设计新的数据结构？

这一讲主要包括：

1. Algebraic Datatypes，代数数据类型
2. Type Parameters，类型参数
3. Recursive Types，递归类型
4. Record Syntax，记录语法
5. Record Update，记录更新
6. Haskell 数据在内存中的共享机制
7. Quiz 中对构造器类型和字段访问器的考察

一句话总结：

Lecture 5 是从“使用数据”到“设计数据”的转折点。

---

## **1. Algebraic Datatypes，代数数据类型**

### **1.1 什么是 ADT？**

在 Haskell 中，可以使用 `data` 关键字定义新的数据类型。

例如：

```haskell
data Color = Red | Green | Blue
```

这表示：

```text
Color 类型的值可以是 Red、Green 或 Blue
```

其中：

```haskell
Color
```

是类型名。

```haskell
Red
Green
Blue
```

是构造器，也叫 value constructors。

---

### **1.2 构造器 Constructor**

构造器用来创建这个类型的值。

例如：

```haskell
Red :: Color
Green :: Color
Blue :: Color
```

如果有函数：

```haskell
rgb :: Color -> [Double]

rgb Red   = [1,0,0]
rgb Green = [0,1,0]
rgb Blue  = [0,0,1]
```

调用：

```haskell
rgb Red
```

结果：

```haskell
[1,0,0]
```

这里的 `Red`、`Green`、`Blue` 可以直接被模式匹配。

---

### **1.3 构造器可以带字段**

前面的 `Color` 只是几个固定值。

但实际编程中，数据类型往往需要携带信息。

例如：

```haskell
data Report =
    ConstructReport Int String String
```

可以理解为：

```text
Report =
    报告编号
    标题
    正文
```

创建一个值：

```haskell
report =
    ConstructReport 1 "Bug Report" "Something broke"
```

这里：

```haskell
ConstructReport
```

是构造器。

它的类型是：

```haskell
ConstructReport :: Int -> String -> String -> Report
```

也就是说：

构造器本质上也可以看成函数。

它接收若干字段，最后返回一个 `Report` 类型的值。

---

### **1.4 使用 Pattern Matching 取出字段**

例如：

```haskell
reportContents :: Report -> String

reportContents (ConstructReport id title contents) =
    contents
```

调用：

```haskell
reportContents report
```

会返回正文部分。

这里：

```haskell
(ConstructReport id title contents)
```

表示把 `Report` 里面的三个字段拆出来。

---

### **1.5 构造器不止一个**

例如定义扑克牌：

```haskell
data Card
    = Joker
    | Heart Int
    | Club Int
    | Spade Int
    | Diamond Int
```

含义是：

```text
Card 可以是 Joker
也可以是 Heart 加一个数字
也可以是 Club 加一个数字
也可以是 Spade 加一个数字
也可以是 Diamond 加一个数字
```

例如：

```haskell
Joker
Heart 7
Club 10
```

其中：

```haskell
Heart :: Int -> Card
Club  :: Int -> Card
```

所以可以写：

```haskell
map Heart [1,2,3]
```

结果类似：

```haskell
[Heart 1, Heart 2, Heart 3]
```

因为 `Heart` 本身就是一个接收 `Int` 并返回 `Card` 的函数。

---

### **1.6 deriving**

如果定义：

```haskell
data Card
    = Joker
    | Heart Int
```

直接在 GHCi 中输入：

```haskell
Joker
```

可能会报错，因为 Haskell 不知道如何打印 `Card` 类型。

解决方法：

```haskell
data Card
    = Joker
    | Heart Int
    deriving Show
```

如果还想支持相等比较：

```haskell
data Card
    = Joker
    | Heart Int
    deriving (Show, Eq)
```

这样就可以：

```haskell
Heart 7 == Heart 7
```

结果：

```haskell
True
```

常见的 deriving：

```haskell
deriving Show
deriving Eq
deriving Ord
deriving (Show, Eq)
```

---

## **2. 为什么叫 Algebraic？**

ADT 之所以叫 Algebraic Datatype，是因为它可以用类似代数的方式理解。

### **2.1 Sum Type，和类型**

例如：

```haskell
data Bool = True | False
```

`Bool` 有两个可能值：

```text
True
False
```

可以理解为：

```text
1 + 1 = 2
```

再比如：

```haskell
data Color = Red | Green | Blue
```

可以理解为：

```text
1 + 1 + 1 = 3
```

也就是三种可能。

---

### **2.2 Product Type，积类型**

例如：

```haskell
data TwoBools =
    TwoBools Bool Bool
```

`Bool` 有两个可能值。

那么：

```haskell
TwoBools Bool Bool
```

就有：

```text
2 × 2 = 4
```

种可能：

```haskell
TwoBools True True
TwoBools True False
TwoBools False True
TwoBools False False
```

---

### **2.3 Sum + Product**

例如：

```haskell
data Shape
    = Circle Double
    | Rectangle Double Double
```

这可以理解为：

```text
Shape =
    Circle Double
    或
    Rectangle Double Double
```

代数上类似：

```text
Double + Double × Double
```

这就是 ADT 名字中 Algebraic 的来源。

---

## **3. Type Parameters，类型参数**

### **3.1 为什么需要类型参数？**

如果写：

```haskell
data Box = Box Int
```

这个盒子只能装 `Int`。

如果希望盒子可以装任意类型，就需要类型参数。

```haskell
data Box a = Box a
```

这里：

```haskell
a
```

就是类型参数。

它类似 Java 中的泛型：

```java
class Box<T> {
    T value;
}
```

---

### **3.2 使用 Box**

```haskell
Box 3
```

类型是：

```haskell
Box Int
```

```haskell
Box "Hello"
```

类型是：

```haskell
Box String
```

```haskell
Box True
```

类型是：

```haskell
Box Bool
```

构造器 `Box` 的类型是：

```haskell
Box :: a -> Box a
```

意思是：

给我一个 `a` 类型的值，我返回一个 `Box a`。

---

### **3.3 Maybe 的定义**

我们常用的 `Maybe` 其实也可以这样理解：

```haskell
data Maybe a
    = Nothing
    | Just a
```

其中：

```haskell
Nothing :: Maybe a
Just    :: a -> Maybe a
```

例如：

```haskell
Just 5
```

类型是：

```haskell
Maybe Int
```

```haskell
Just "Hello"
```

类型是：

```haskell
Maybe String
```

`Maybe a` 表示：

```text
可能没有值，也可能有一个 a 类型的值
```

---

### **3.4 多个类型参数**

类型参数可以有多个。

例如：

```haskell
data Pair a b =
    Pair a b
```

构造器类型：

```haskell
Pair :: a -> b -> Pair a b
```

使用：

```haskell
Pair 1 "Hello"
```

类型是：

```haskell
Pair Int String
```

---

### **3.5 Type Constructor 与 Value Constructor**

以 `Maybe` 为例：

```haskell
data Maybe a
    = Nothing
    | Just a
```

这里：

```haskell
Maybe
```

是 type constructor，类型构造器。

它本身还不是完整类型，因为它还需要一个类型参数。

例如：

```haskell
Maybe Int
Maybe String
Maybe Bool
```

才是完整类型。

而：

```haskell
Nothing
Just
```

是 value constructors，值构造器。

它们用来创建具体的值。

---

## **4. Recursive Types，递归类型**

### **4.1 什么是递归类型？**

递归类型就是：

一个类型在定义中引用自己。

例如：

```haskell
data IntList
    = Empty
    | Node Int IntList
    deriving Show
```

这里：

```haskell
Node Int IntList
```

里面又出现了 `IntList`。

含义是：

```text
一个 IntList 要么是 Empty
要么是一个 Int 加上另一个 IntList
```

这其实就是链表。

---

### **4.2 创建递归列表**

一个空列表：

```haskell
Empty
```

一个元素：

```haskell
Node 1 Empty
```

两个元素：

```haskell
Node 1 (Node 2 Empty)
```

三个元素：

```haskell
Node 1 (Node 2 (Node 3 Empty))
```

可以画成：

```text
1 -> 2 -> 3 -> Empty
```

---

### **4.3 为什么不会无限递归？**

因为有终止情况：

```haskell
Empty
```

这就像递归函数必须有 base case。

递归函数：

```haskell
factorial 0 = 1
factorial n = n * factorial (n-1)
```

递归类型：

```haskell
data IntList
    = Empty
    | Node Int IntList
```

其中 `Empty` 就是 base case。

---

### **4.4 操作递归类型**

取头部：

```haskell
ihead :: IntList -> Int

ihead (Node i _) = i
```

取尾部：

```haskell
itail :: IntList -> IntList

itail (Node _ t) = t
```

计算长度：

```haskell
ilength :: IntList -> Int

ilength Empty = 0

ilength (Node _ t) =
    1 + ilength t
```

例如：

```haskell
ilength (Node 1 (Node 2 (Node 3 Empty)))
```

展开过程：

```text
1 + ilength (Node 2 (Node 3 Empty))
= 1 + 1 + ilength (Node 3 Empty)
= 1 + 1 + 1 + ilength Empty
= 1 + 1 + 1 + 0
= 3
```

---

### **4.5 Haskell 的列表本质上也是递归类型**

我们平时写：

```haskell
[1,2,3]
```

实际上可以理解为：

```haskell
1 : (2 : (3 : []))
```

类似于：

```haskell
Node 1 (Node 2 (Node 3 Empty))
```

也就是说：

```haskell
[]
```

对应空列表。

```haskell
(:)
```

对应一个元素加剩下的列表。

可以粗略理解为：

```haskell
data List a
    = Empty
    | Node a (List a)
```

真实 Haskell 列表的写法更特殊，但核心思想一样。

---

### **4.6 泛型递归类型**

前面的 `IntList` 只能存 `Int`。

可以写成泛型版本：

```haskell
data MyList a
    = Empty
    | Node a (MyList a)
```

这样可以有：

```haskell
MyList Int
MyList String
MyList Bool
```

例如：

```haskell
Node 1 (Node 2 Empty)
```

类型是：

```haskell
MyList Int
```

```haskell
Node "Hello" (Node "World" Empty)
```

类型是：

```haskell
MyList String
```

---

### **4.7 Tree 也是递归类型**

树也是递归类型的经典例子：

```haskell
data Tree a
    = Leaf a
    | Branch (Tree a) (Tree a)
```

表示：

```text
一棵树要么是一个叶子
要么是左右两棵子树组成的分支
```

例如：

```text
   *
  / \
 1   2
```

可以表示为：

```haskell
Branch (Leaf 1) (Leaf 2)
```

编译器中的 AST，抽象语法树，本质上也经常用递归类型表示。

---

## **5. Record Syntax，记录语法**

### **5.1 为什么需要 Record Syntax？**

普通写法：

```haskell
data Person =
    Person String Int String String String
```

创建值：

```haskell
Person "Jane" 21 "Houston" "Texas" "Engineer"
```

问题是可读性很差。

你必须回去看定义才知道：

```text
第一个 String 是什么？
第二个 String 是什么？
第三个 String 是什么？
```

所以 Haskell 提供了 Record Syntax。

---

### **5.2 Record Syntax 写法**

```haskell
data Person =
    Person
        { name       :: String
        , age        :: Int
        , town       :: String
        , country    :: String
        , profession :: String
        }
        deriving Show
```

这样字段就有了名字。

创建值：

```haskell
john =
    Person
        { name = "John"
        , age = 20
        , town = "London"
        , country = "UK"
        , profession = "Student"
        }
```

比位置参数清楚很多。

---

### **5.3 Record Syntax 自动生成 getter**

定义：

```haskell
data Person =
    Person
        { name :: String
        , age  :: Int
        }
```

Haskell 会自动生成：

```haskell
name :: Person -> String
age  :: Person -> Int
```

所以可以：

```haskell
name john
```

得到：

```haskell
"John"
```

```haskell
age john
```

得到：

```haskell
20
```

这类似于 Java 里的：

```java
person.getName()
person.getAge()
```

但 Haskell 中字段访问器本质上是函数。

---

### **5.4 Record Pattern Matching**

可以对 record 做模式匹配：

```haskell
showName :: Person -> String

showName Person{name = n} = n
```

也可以写：

```haskell
showAge :: Person -> Int

showAge Person{age = a} = a
```

这里的意思是：

从 `Person` 里取出指定字段，并绑定到变量上。

---

## **6. Record Update，记录更新**

### **6.1 Record Update 是什么？**

对于 Record 类型，可以写：

```haskell
john2 = john { age = 21 }
```

看起来像是在修改 `john` 的年龄。

但在 Haskell 里，事情不是这样的。

---

### **6.2 Haskell 中的数据不可变**

Haskell 默认是 immutable，也就是不可变。

所以：

```haskell
john2 = john { age = 21 }
```

并不是修改原来的 `john`。

而是：

```text
基于 john 创建一个新的 Person
其中 age 字段变成 21
其他字段保持一样
```

原来的 `john` 仍然不变。

例如：

```haskell
data Person =
    Person
        { name :: String
        , age  :: Int
        }
        deriving Show

john =
    Person
        { name = "John"
        , age = 20
        }

john2 =
    john { age = 21 }
```

此时：

```haskell
john
```

仍然是：

```haskell
Person {name = "John", age = 20}
```

而：

```haskell
john2
```

是：

```haskell
Person {name = "John", age = 21}
```

---

### **6.3 Record Update 的本质**

这句：

```haskell
john2 = john { age = 21 }
```

可以理解为：

```haskell
john2 =
    Person
        { name = name john
        , age = 21
        }
```

也就是：

```text
读取旧值中未改变的字段
替换需要更新的字段
构造一个新值
```

所以不要把它理解为 Java 中的：

```java
john.setAge(21);
```

更接近于：

```java
Person john2 = john.copyWithAge(21);
```

---

## **7. Haskell 数据在内存中的共享机制**

### **7.1 不可变数据会不会很浪费？**

一个自然的问题是：

如果每次“更新”都生成新对象，那岂不是很浪费内存？

Lecture 5 后面解释了 Haskell 的数据共享机制。

Haskell 的数据在内存中更像是 directed graph，有向图。

多个值可以共享同一部分数据。

---

### **7.2 列表共享**

例如：

```haskell
x = [1,2,3,4]

y = drop 2 x
```

结果：

```haskell
y = [3,4]
```

在命令式语言中，可能会理解成复制了一份 `[3,4]`。

但 Haskell 中可以共享原列表后半部分。

可以理解为：

```text
x -> 1 -> 2 -> 3 -> 4 -> []

          y -> 3 -> 4 -> []
```

`y` 只是指向原来列表中的第三个节点。

因为列表不可变，所以共享是安全的。

---

### **7.3 添加新节点也可以共享旧结构**

例如：

```haskell
z = 5 : y
```

得到：

```haskell
z = [5,3,4]
```

可以理解为：

```text
z -> 5 -> 3 -> 4 -> []
          ^
          |
          y
```

其中 `[3,4]` 这部分被 `y` 和 `z` 共享。

---

### **7.4 Path Copying，路径复制**

如果要构造一个和旧结构大部分相同、只有一部分不同的新结构，Haskell 通常可以共享不变部分，只创建变化路径上的新节点。

这叫：

```text
Path Copying
```

例如旧列表：

```text
old = [1,2,3,4]
```

想得到：

```text
new = [1,2,99,4]
```

不能直接修改 `3` 为 `99`，因为旧列表不可变。

所以会创建新的前半路径，但后面不变部分可以共享：

```text
old: 1 -> 2 -> 3  -> 4 -> []

new: 1 -> 2 -> 99 -> 4 -> []
                    ^
                    |
                 共享尾部
```

核心思想是：

创建新值，但尽量共享旧值中没有变化的部分。

---

### **7.5 Record Update 也类似**

对于：

```haskell
john2 = john { age = 21 }
```

如果 `john` 中有很多字段，其中大部分字段没变，那么这些没变的字段可以被共享。

例如：

```text
john:
Person
  name = "John"
  age = 20
  city = "London"

john2:
Person
  name = "John"
  age = 21
  city = "London"
```

`name` 和 `city` 这样的不可变值可以共享。

所以 Haskell 的不可变数据并不一定意味着暴力复制所有内容。

---

## **8. Quiz 重点**

### **8.1 为什么不能 map Nothing？**

`map` 的类型是：

```haskell
map :: (a -> b) -> [a] -> [b]
```

它作用于列表。

而：

```haskell
Nothing
```

不是列表，而是 `Maybe a` 的一个构造器。

`Nothing` 的类型是：

```haskell
Nothing :: Maybe a
```

所以不能直接把 `Nothing` 当成列表来 `map`。

---

### **8.2 构造器类型怎么推？**

规则：

```haskell
data TypeName =
    Constructor Field1 Field2 Field3
```

那么构造器类型是：

```haskell
Constructor :: Field1 -> Field2 -> Field3 -> TypeName
```

例如：

```haskell
data Boing =
    Frick String Boing (Int -> Bool)
```

那么：

```haskell
Frick :: String -> Boing -> (Int -> Bool) -> Boing
```

---

### **8.3 带类型参数的构造器类型**

例如：

```haskell
data ThreeLists a b c =
    ThreeLists [a] [b] [c]
```

构造器类型是：

```haskell
ThreeLists :: [a] -> [b] -> [c] -> ThreeLists a b c
```

规律仍然是：

```text
字段类型 -> 字段类型 -> 最终类型
```

---

### **8.4 Record Getter 类型怎么推？**

例如：

```haskell
data TwoLists a b =
    TwoList
        { aList :: [a]
        , bList :: [b]
        }
```

Haskell 自动生成：

```haskell
aList :: TwoLists a b -> [a]
bList :: TwoLists a b -> [b]
```

规律：

```haskell
fieldName :: TypeName -> FieldType
```

---

## **9. 本讲核心概念整理**

### **9.1 Type，类型**

类型描述一类值。

例如：

```haskell
Int
Bool
String
Color
Person
Maybe Int
```

---

### **9.2 Type Constructor，类型构造器**

类型构造器用来构造类型。

例如：

```haskell
Maybe
Box
Either
Tree
```

它们通常需要类型参数。

例如：

```haskell
Maybe Int
Box String
Tree Bool
```

---

### **9.3 Value Constructor，值构造器**

值构造器用来构造值。

例如：

```haskell
Just
Nothing
Red
Green
Blue
Person
Node
Leaf
```

例如：

```haskell
Just 3
Person "John" 20
Node 1 Empty
```

---

### **9.4 Field，字段**

字段是构造器携带的数据。

例如：

```haskell
data Person =
    Person String Int
```

这里 `String` 和 `Int` 是字段类型。

Record Syntax 中字段有名字：

```haskell
data Person =
    Person
        { name :: String
        , age  :: Int
        }
```

---

### **9.5 Constructor as Function**

构造器可以看成函数。

例如：

```haskell
data Card =
    Heart Int
```

则：

```haskell
Heart :: Int -> Card
```

再如：

```haskell
data Pair a b =
    Pair a b
```

则：

```haskell
Pair :: a -> b -> Pair a b
```

---

## **10. 本讲最重要的代码模板**

### **10.1 普通 ADT**

```haskell
data Color
    = Red
    | Green
    | Blue
    deriving Show
```

---

### **10.2 带字段的 ADT**

```haskell
data Card
    = Joker
    | Heart Int
    | Club Int
    | Spade Int
    | Diamond Int
    deriving (Show, Eq)
```

---

### **10.3 类型参数**

```haskell
data Box a =
    Box a
    deriving Show
```

---

### **10.4 Maybe 风格**

```haskell
data MaybeValue a
    = NoValue
    | HasValue a
    deriving Show
```

---

### **10.5 递归列表**

```haskell
data MyList a
    = Empty
    | Node a (MyList a)
    deriving Show
```

---

### **10.6 递归树**

```haskell
data Tree a
    = Leaf a
    | Branch (Tree a) (Tree a)
    deriving Show
```

---

### **10.7 Record Syntax**

```haskell
data Person =
    Person
        { name :: String
        , age  :: Int
        , city :: String
        }
        deriving Show
```

---

### **10.8 Record Update**

```haskell
john =
    Person
        { name = "John"
        , age = 20
        , city = "London"
        }

john2 =
    john { age = 21 }
```

注意：

```text
john 不变
john2 是新值
```

---

## **11. 一句话总结合集**

### **ADT**

ADT 是用 `data` 定义的新类型，由一个或多个构造器组成。

### **Constructor**

构造器用来创建值，也可以看成函数。

### **Type Parameter**

类型参数让数据类型变成泛型，例如 `Maybe a`、`Box a`、`Tree a`。

### **Recursive Type**

递归类型是在定义中引用自己的类型，常用于列表、树、AST。

### **Record Syntax**

Record Syntax 给字段命名，并自动生成字段访问函数。

### **Record Update**

Record Update 看起来像更新，但本质是基于旧值创建新值，原值不变。

### **Sharing**

Haskell 数据不可变，所以不同值可以安全共享相同的数据结构部分。

---

## **12. Lecture 5 最终理解**

Lecture 5 的核心不是某一个语法点，而是理解 Haskell 如何建模数据。

从最简单的：

```haskell
data Color = Red | Green | Blue
```

到泛型：

```haskell
data Box a = Box a
```

再到递归结构：

```haskell
data Tree a = Leaf a | Branch (Tree a) (Tree a)
```

最后到更可读的记录写法：

```haskell
data Person =
    Person
        { name :: String
        , age  :: Int
        }
```

它们都在表达同一个思想：

用类型把数据结构清楚地表达出来，然后用构造器创建数据，用模式匹配处理数据。

这就是 Haskell 中数据建模的基础，也是后续学习 `Maybe`、`Either`、List、Tree、Functor、Monad 等内容的前提。