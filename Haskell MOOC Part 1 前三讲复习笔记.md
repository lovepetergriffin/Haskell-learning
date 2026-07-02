下面是 **Haskell MOOC Part 1 前三个 Lecture** 的复习笔记，按原课程子标题整理。课程前三讲分别覆盖：Haskell 基础语法、递归与数据类型、函数式列表处理与高阶函数。原文目录显示 Lecture 1 含 1.1–1.14，Lecture 2 含 2.1–2.12，Lecture 3 含 3.1–3.13。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

# Haskell MOOC Part 1 前三讲复习笔记

## 1 Lecture 1: …And so It Begins

这一讲主要是入门：介绍课程、Haskell 语言特性、如何运行 Haskell、基本表达式与类型、程序结构、条件表达式、局部定义、模式匹配、递归和缩进规则。

------

## 1.1 About the Course

这是一门使用 **Haskell** 学习函数式编程的在线课程，适合函数式编程初学者，也适合已经有函数式经验但想学 Haskell 的人。

Part 1 主要内容：

- Haskell 基础语法
- 递归
- 高阶函数
- 代数数据类型
- 一些 Haskell 高级特性
- 只涉及 **纯函数式编程**
- I/O 和 Monad 放到 Part 2

课程需要一点命令行和 Git 基础。每讲后面都有练习。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 1.2 Read These

课程推荐了一些辅助资料，例如：

- course pages
- course GitHub repository
- *Learn You a Haskell for Great Good!*
- *A Gentle Introduction to Haskell*
- Haskell IRC / 社区资源

复习时建议：
**主线看 MOOC，遇到概念不清楚再查 Learn You a Haskell。**

------

## 1.3 Haskell

Haskell 的核心特点：

### Functional 函数式

程序的基本单位是函数。

函数可以：

```haskell
-- 函数作为参数
map length ["abc", "abcdef"]
```

结果：

```haskell
[3,6]
```

------

### Pure 纯函数

Haskell 函数默认没有副作用。

也就是说函数不能：

- 修改全局变量
- 直接打印东西
- 直接读写文件
- 偷偷改变输入

函数的所有输入来自参数，所有输出来自返回值。

------

### Lazy 惰性求值

值只有在真正需要时才会被计算。

这让 Haskell 可以处理无限列表：

```haskell
[1..]
```

只要你只取有限部分：

```haskell
take 5 [1..]
-- [1,2,3,4,5]
```

------

### Strongly typed 强类型

每个表达式都有类型，编译器会在编译期检查类型错误。

例如：

```haskell
True :: Bool
"abc" :: [Char]
1 :: Num a => a
```

------

### Type inferred 类型推导

大多数情况下不需要手写类型，编译器可以推出来。

但实际写代码时，给重要函数加类型签名更好：

```haskell
double :: Int -> Int
double x = x * 2
```

------

### Garbage-collected 自动内存管理

不用手动申请和释放内存。

------

### Compiled 编译型语言

虽然课程里常用 GHCi 交互环境，但 Haskell 本身是编译型语言。

------

## 1.3.1 Features

Haskell 展示的一些重要特性：

### 高阶函数

函数可以接收函数作为参数：

```haskell
map length ["abc", "abcdef"]
-- [3,6]
```

------

### Lambda 匿名函数

```haskell
filter (\x -> length x > 1) ["abc", "d", "ef"]
-- ["abc","ef"]
```

`\x -> ...` 表示一个临时函数。

------

### Partial application 部分应用

函数可以只传一部分参数，得到一个新函数：

```haskell
map (*3) [1,2,3]
-- [3,6,9]
```

`(*3)` 是一个函数，意思是“乘以 3”。

------

### Algebraic datatypes 代数数据类型

```haskell
data Shape = Point | Rectangle Double Double | Circle Double
```

表示 `Shape` 有三种可能：

```haskell
Point
Rectangle 3 6
Circle 5
```

------

### Pattern matching 模式匹配

```haskell
area Point = 0
area (Rectangle width height) = width * height
area (Circle radius) = pi * radius * radius
```

根据数据的结构选择不同处理方式。

------

### Lists 列表

```haskell
[1,2,3]
["abc","def"]
```

Haskell 列表元素类型必须一致。

------

### List comprehensions 列表推导

```haskell
[x * 2 | x <- [1..5]]
-- [2,4,6,8,10]
```

------

### Parameterized types 参数化类型

```haskell
[Int]
[Bool]
[a]
```

`[a]` 表示“某种类型 a 的列表”。

------

### Type classes 类型类

类似“某些类型支持某种操作”。

例如：

```haskell
show :: Show a => a -> String
```

表示只要类型 `a` 属于 `Show`，就可以转成字符串。

------

## 1.3.2 Some History

Haskell 的历史大致来自：

- Lambda Calculus
- Lisp
- ML
- Miranda
- 1990 Haskell 1.0
- 1999 Haskell 98
- 2009 Haskell 2010

Haskell 这个名字来自逻辑学家 **Haskell Curry**。

------

## 1.3.3 Uses of Haskell

Haskell 被用于：

- Darcs 版本控制系统
- Pandoc 文档转换工具
- Elm / PureScript 编译器实现
- PostgREST
- 一些金融、验证、编译器、后端系统

复习重点：
Haskell 不是只存在于理论里，它也被用于真实工程项目。

------

## 1.4 Running Haskell

课程推荐使用 **Stack**。

安装后进入 GHCi：

```bash
stack ghci
```

GHCi 是 Haskell 的交互式环境。

退出：

```haskell
:quit
```

或：

```haskell
:q
```

课程指出练习主要围绕 Stack 运行。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 1.5 Let’s Start!

GHCi 里可以直接计算表达式：

```haskell
Prelude> 1 + 1
2

Prelude> "asdf"
"asdf"

Prelude> reverse "asdf"
"fdsa"
```

查看类型：

```haskell
Prelude> :type "asdf"
"asdf" :: [Char]
```

`:type` 可以简写成 `:t`。

```haskell
:t tail
tail :: [a] -> [a]
```

意思是：

> `tail` 接收一个任意类型元素组成的列表，返回同类型列表。

------

## 1.6 Expressions and Types

Haskell 中几乎所有东西都是 **expression 表达式**。

表达式有：

- 值
- 类型

写法：

```haskell
expression :: type
```

例子：

```haskell
True :: Bool
not True :: Bool
"as" ++ "df" :: [Char]
```

------

## 1.6.1 Syntax of Expressions

函数调用不需要括号和逗号。

Haskell：

```haskell
f 1
f 1 2
```

类似其他语言：

```python
f(1)
f(1, 2)
```

函数应用优先级很高：

```haskell
f a + g b
```

等价于：

```haskell
(f a) + (g b)
```

不是：

```haskell
f (a + g) b
```

------

## 1.6.2 Syntax of Types

常见基础类型：

```haskell
Int       -- 固定范围整数
Integer   -- 任意大小整数
Double    -- 浮点数
Bool      -- True / False
String    -- 字符串，本质是 [Char]
```

函数类型：

```haskell
Int -> Int
```

表示接收一个 `Int`，返回一个 `Int`。

两个参数：

```haskell
Int -> Int -> Int
```

可以理解为：

```haskell
Int -> (Int -> Int)
```

这和后面的“部分应用”有关。

------

## 1.6.3 Note About Misleading Types

GHCi 里有些类型看起来一开始会有点奇怪。

例如：

```haskell
:t 1 + 1
1 + 1 :: Num a => a
```

意思是：

> 这个表达式可以是任何数字类型，比如 `Int`、`Integer`、`Double`。

字符串：

```haskell
:t "asdf"
"asdf" :: [Char]
```

因为：

```haskell
String = [Char]
```

`String` 只是 `[Char]` 的类型别名。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 1.7 The Structure of a Haskell Program

一个 Haskell 文件通常是一个 module。

例子：

```haskell
module Gold where

phi :: Double
phi = (sqrt 5 + 1) / 2

polynomial :: Double -> Double
polynomial x = x^2 - x - 1

f x = polynomial (polynomial x)

main = do
  print (polynomial phi)
  print (f phi)
```

重点：

```haskell
phi :: Double
```

是类型签名。

```haskell
phi = ...
```

是定义。

函数定义：

```haskell
polynomial x = x^2 - x - 1
```

`x` 是参数。

注意：

```haskell
^
```

在 Haskell 中表示幂运算，不是很多语言里的 xor。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 1.8 Working with Examples

看到示例代码时，最好自己在 GHCi 里跑一下。

单行函数可以直接在 GHCi 里定义：

```haskell
polynomial x = x^2 - x - 1
polynomial 3.0
-- 5.0
```

也可以写入 `.hs` 文件，再用 GHCi 加载。

常用命令：

```haskell
:load File.hs
:reload
:t expression
```

------

## 1.9 How Do I Get Anything Done?

Haskell 没有传统意义上的：

- 语句
- 变量赋值
- for / while 循环
- 可变状态

所以需要用其他结构完成程序逻辑：

- 条件表达式
- 局部定义
- 模式匹配
- 递归

------

## 1.9.1 Conditionals

Haskell 中 `if` 是表达式，不是语句。

必须有 `then` 和 `else`：

```haskell
absoluteValue n =
  if n < 0
  then -n
  else n
```

因为 `if` 本身要产生一个值，所以不能省略 `else`。

------

## 1.9.1.1 Functions Returning Bool

常见产生 `Bool` 的方式：

```haskell
==
/=
<
<=
>
>=
```

注意 Haskell 的“不等于”是：

```haskell
/=
```

不是：

```haskell
!=
```

布尔运算：

```haskell
&&
||
not
```

例子：

```haskell
2 /= 3
-- True
```

------

## 1.9.1.2 Examples

```haskell
checkPassword password =
  if password == "swordfish"
  then "You're in."
  else "ACCESS DENIED!"
```

嵌套条件：

```haskell
login user password =
  if user == "unicorn73"
  then if password == "f4bulous!"
       then "unicorn73 logged in"
       else "wrong password"
  else "unknown user"
```

------

## 1.9.2 Local Definitions

Haskell 有两种局部定义方式：

### where

```haskell
circleArea r = pi * rsquare
  where
    pi = 3.1415926
    rsquare = r * r
```

### let ... in

```haskell
circleArea r =
  let pi = 3.1415926
      rsquare = r * r
  in pi * rsquare
```

区别先不用深究。

复习时先记：

- `where` 附在函数定义后面
- `let ... in ...` 本身是表达式

------

## 1.9.3 A Word About Immutability

Haskell 中变量不可变。

这类写法不是“更新变量”：

```haskell
a = a * 2
```

而是试图定义一个递归的 `a`，可能导致无限循环或冲突。

Haskell 里的变量更像是：

> 一个名字绑定到一个表达式。

不是：

> 一个可以反复修改的盒子。

局部定义可以 shadow 外层名字，但不建议滥用，因为会降低可读性。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 1.9.4 Pattern Matching

函数可以有多个方程，Haskell 会从上到下匹配。

```haskell
greet :: String -> String -> String
greet "Finland" name = "Hei, " ++ name
greet "Italy"   name = "Ciao, " ++ name
greet "England" name = "How do you do, " ++ name
greet _         name = "Hello, " ++ name
```

`_` 是通配符，匹配任何值。

注意顺序很重要：

```haskell
brokenGreet _ name = "Hello, " ++ name
brokenGreet "Finland" name = "Hei, " ++ name
```

第二行永远匹配不到。

------

## 1.9.5 Recursion

Haskell 没有传统循环，主要用递归。

阶乘：

```haskell
factorial :: Int -> Int
factorial 1 = 1
factorial n = n * factorial (n - 1)
```

递归通常需要：

- base case 基准情况
- recursive case 递归情况

如果没有正确的 base case，会无限递归。

------

## 1.10 All Together Now!

这一节把前面内容组合起来。

核心思路：

写 Haskell 函数时，经常组合使用：

- 类型签名
- 条件表达式
- 局部定义
- 模式匹配
- 递归

建议写函数的步骤：

1. 先写类型
2. 想清楚输入和输出
3. 写 base case
4. 写 recursive case
5. 用 GHCi 测试

------

## 1.11 A Word About Indentation

Haskell 对缩进敏感。

例如：

```haskell
circleArea r = pi * rsquare
  where
    pi = 3.1415926
    rsquare = r * r
```

同一层级的定义要对齐。

错误缩进经常导致奇怪报错。

复习建议：

- `where` 后面的定义对齐
- `let` 中的定义对齐
- 多分支代码保持清晰缩进
- 不要混用 tab 和空格

------

## 1.12 Quiz

Quiz 用来检查：

- 表达式和类型
- 函数调用语法
- 条件表达式
- 局部定义
- 模式匹配
- 递归基础

建议做题时多用 GHCi 验证。

------

## 1.13 Working on the Exercises

练习文件通常在 `exercises` 目录里。

常见文件：

```text
Set1.hs
Set1Test.hs
```

只改：

```text
Set1.hs
```

运行测试：

```bash
stack runhaskell Set1Test.hs
```

如果某题失败，可以加载到 GHCi 里手动测试：

```bash
stack ghci Set1.hs
```

课程说明练习可以多次提交。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 1.13.1 Model Solutions

完成练习后可以查看参考答案。

重点不是照抄，而是比较：

- 有没有更简洁的写法
- 有没有更好的模式匹配
- 有没有更自然的递归结构

------

## 1.14 Exercises

Lecture 1 对应：

```text
Set1
```

主要练习：

- 基础函数定义
- 类型签名
- 条件表达式
- 局部定义
- 模式匹配
- 简单递归

------

# 2 Lecture 2: Either You Die a Hero…

这一讲主要内容：

- 更深入的递归
- helper function
- guards
- lists
- immutability
- type inference
- polymorphism
- Maybe
- Either
- case-of
- pattern matching 回顾

------

## 2.1 Recursion and Helper Functions

递归中经常需要 helper function 保存中间状态。

例如命令式语言中的循环变量，在 Haskell 中通常变成 helper 函数的额外参数。

递归函数结构：

```haskell
function input = helper initialState input
  where
    helper state remaining = ...
```

典型思想：

- 外层函数提供简洁接口
- 内层 helper 负责递归和状态累计

例如求最大值：

```haskell
myMaximum :: [Int] -> Int
myMaximum [] = 0
myMaximum (x:xs) = go x xs
  where
    go biggest [] = biggest
    go biggest (x:xs) = go (max biggest x) xs
```

意思是：

- 空列表返回 `0`
- 非空列表先把第一个元素 `x` 当作当前最大值
- `xs` 是剩下的列表
- `go biggest []`：如果没有剩余元素，返回当前最大值
- `go biggest (x:xs)`：拿当前元素 `x` 和 `biggest` 比较，继续递归

------

## 2.2 Guards

Guards 适合写多条件分支。

```haskell
describe n
  | n < 0 = "negative"
  | n == 0 = "zero"
  | otherwise = "positive"
```

结构：

```haskell
function args
  | condition1 = result1
  | condition2 = result2
  | otherwise  = defaultResult
```

`otherwise` 本质上就是 `True`，通常放最后。

Guards 比嵌套 `if` 更适合多分支逻辑。

------

## 2.3 Lists

列表是 Haskell 中非常核心的数据结构。

```haskell
[1,2,3] :: [Int]
["a","b"] :: [String]
```

列表元素类型必须一致。

不合法：

```haskell
[1, "hello", True]
```

------

## 2.3.1 List Operations

常见列表操作：

```haskell
head [1,2,3]      -- 1
tail [1,2,3]      -- [2,3]
last [1,2,3]      -- 3
init [1,2,3]      -- [1,2]
null []           -- True
length [1,2,3]    -- 3
reverse [1,2,3]   -- [3,2,1]
take 2 [1,2,3]    -- [1,2]
drop 2 [1,2,3]    -- [3]
[1,2] ++ [3,4]    -- [1,2,3,4]
```

索引：

```haskell
[7,10,4,5] !! 2
-- 4
```

注意索引从 0 开始。

------

## 2.3.2 Examples

删除第 3、4 个元素：

```haskell
f xs = take 2 xs ++ drop 4 xs

f [1,2,3,4,5,6]
-- [1,2,5,6]
```

旋转列表：

```haskell
g xs = tail xs ++ [head xs]

g [1,2,3]
-- [2,3,1]
```

区间语法：

```haskell
[1..4]
-- [1,2,3,4]

reverse [1..4]
-- [4,3,2,1]
```

课程中的列表例子强调了 `take`、`drop`、`!!`、range syntax 等基础操作。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 2.4 A Word About Immutability

列表函数不会修改原列表。

```haskell
list = [1,2,3,4]

reverse list
-- [4,3,2,1]

list
-- [1,2,3,4]
```

`reverse`、`drop`、`take` 都是返回新列表。

这和 Haskell 的纯函数特性一致：函数不能 mutate 输入。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 2.5 A Word About Type Inference and Polymorphism

Haskell 可以推导类型。

例如：

```haskell
head :: [a] -> a
```

这里的 `a` 是类型变量。

意思是：

> 对任意类型 `a`，`head` 接收 `[a]`，返回 `a`。

所以：

```haskell
head [1,2,3]      -- Int
head ["a","b"]    -- String
head [True,False] -- Bool
```

这叫 polymorphism，多态。

------

## 2.6 The Maybe Type

`Maybe` 用来表示“可能有值，也可能没有值”。

定义思想：

```haskell
Maybe a
```

有两种情况：

```haskell
Nothing
Just value
```

例如：

```haskell
Just 3      :: Maybe Int
Nothing     :: Maybe a
Just "abc"  :: Maybe String
```

适合替代很多语言里的 `null`。

例子：

```haskell
safeHead :: [a] -> Maybe a
safeHead [] = Nothing
safeHead (x:_) = Just x
```

------

## 2.7 Sidenote: Constructors

`Just` 和 `Nothing` 是 constructors。

构造器特点：

- 首字母大写
- 可以用于创建值
- 可以用于模式匹配

例如：

```haskell
case value of
  Nothing -> ...
  Just x  -> ...
```

`Just` 像函数：

```haskell
:t Just
Just :: a -> Maybe a
```

课程指出构造器可以像普通值一样使用，无参数构造器像常量，有参数构造器像函数。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 2.8 The Either Type

`Either` 表示两种可能结果。

```haskell
Either a b
```

有两个构造器：

```haskell
Left a
Right b
```

习惯上：

- `Left` 表示错误
- `Right` 表示成功

例子：

```haskell
readInt :: String -> Either String Int
readInt "0" = Right 0
readInt "1" = Right 1
readInt s = Left ("Unsupported string: " ++ s)
```

和 `Maybe` 的区别：

```haskell
Maybe a
```

只能表示有没有结果。

```haskell
Either error success
```

可以在失败时附带错误信息。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 2.9 The case-of Expression

`case-of` 可以在表达式中做模式匹配。

语法：

```haskell
case value of
  pattern1 -> expression1
  pattern2 -> expression2
```

例子：

```haskell
describe :: Integer -> String
describe n =
  case n of
    0 -> "zero"
    1 -> "one"
    2 -> "an even prime"
    n -> "the number " ++ show n
```

适合：

- 不是直接匹配函数参数时
- 想在函数内部对某个中间值模式匹配时

课程展示了用 `case` 重写普通模式匹配函数。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 2.10 Recap: Pattern Matching

模式匹配可以用于：

### 字面量

```haskell
describe 0 = "zero"
describe 1 = "one"
describe n = "other"
```

### 通配符

```haskell
f _ = "anything"
```

### 列表

```haskell
safeHead [] = Nothing
safeHead (x:xs) = Just x
```

### Maybe

```haskell
fromMaybe defaultValue Nothing = defaultValue
fromMaybe _ (Just x) = x
```

### Either

```haskell
handle (Left err) = err
handle (Right value) = show value
```

模式匹配顺序从上到下，顺序写错可能导致后面的分支永远用不上。

------

## 2.11 Quiz

Lecture 2 的 Quiz 主要检查：

- 递归
- guards
- list 操作
- `Maybe`
- `Either`
- `case-of`
- 模式匹配

建议做题时先判断类型，再判断表达式如何求值。

------

## 2.12 Exercises

Lecture 2 对应练习主要训练：

- 递归 helper function
- guards
- 列表操作
- `Maybe`
- `Either`
- case expression
- pattern matching

------

# 3 Lecture 3: Catamorphic

这一讲开始真正进入函数式编程风格，重点是：

- 高阶函数
- `map`
- `filter`
- partial application
- prefix / infix
- lambda
- `.` 和 `$`
- 列表递归
- list comprehension
- custom operators
- typed holes

------

## 3.1 Functional Programming, at Last

函数式编程的核心之一：

> 把函数当作值传来传去。

比如：

```haskell
map addThree [1,2,3]
```

`map` 接收一个函数和一个列表，把函数应用到列表每个元素上。

------

## 3.1.1 Functional Programming on Lists

### map

```haskell
map :: (a -> b) -> [a] -> [b]
```

意思是：

> 给我一个 `a -> b` 的函数，再给我 `[a]`，我返回 `[b]`。

例子：

```haskell
map (+1) [1,2,3]
-- [2,3,4]
```

------

### filter

```haskell
filter :: (a -> Bool) -> [a] -> [a]
```

意思是：

> 给我一个判断条件，把满足条件的元素留下。

例子：

```haskell
positive :: Int -> Bool
positive x = x > 0

filter positive [0,1,-1,3,-3]
-- [1,3]
```

课程强调 `map` 和 `filter` 是最经典的列表高阶函数。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 3.1.2 Examples of Functional Programming on Lists

判断回文：

```haskell
palindrome :: String -> Bool
palindrome str = str == reverse str
```

找出 1 到 n 中回文形式的数字：

```haskell
palindromes :: Int -> [String]
palindromes n = filter palindrome (map show [1..n])
```

理解过程：

```haskell
[1..n]
```

先生成数字列表。

```haskell
map show [1..n]
```

把数字转字符串。

```haskell
filter palindrome ...
```

留下回文字符串。

------

## 3.2 Partial Application

Haskell 函数可以只传一部分参数。

例如：

```haskell
add :: Int -> Int -> Int
add x y = x + y
```

调用：

```haskell
add 3 4
-- 7
```

部分应用：

```haskell
add 3
```

得到一个新函数：

```haskell
\y -> 3 + y
```

所以：

```haskell
map (add 3) [1,2,3]
-- [4,5,6]
```

课程强调：给多参数函数少传参数不是错误，而是得到一个新函数。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 3.3 Prefix and Infix Notations

普通函数默认是 prefix：

```haskell
div 6 2
```

操作符默认是 infix：

```haskell
6 + 2
```

操作符可以变 prefix：

```haskell
(+) 1 2
-- 3
```

普通函数可以变 infix：

```haskell
6 `div` 2
-- 3
```

这在传函数给高阶函数时很有用：

```haskell
zipWith (+) [0,2,5] [1,3,3]
-- [1,5,8]
```

------

## 3.4 Lambdas

Lambda 是匿名函数。

语法：

```haskell
\x -> expression
```

例子：

```haskell
map (\x -> x + 1) [1,2,3]
-- [2,3,4]
```

多个参数：

```haskell
\x y -> x + y
```

等价于：

```haskell
\x -> \y -> x + y
```

常用于临时传给 `map`、`filter` 等函数。

------

## 3.5 Sidenote: The `.` and `$` Operators

### `.` 函数组合

```haskell
(.) :: (b -> c) -> (a -> b) -> a -> c
```

核心规则：

```haskell
(f . g) x = f (g x)
```

例子：

```haskell
double x = 2 * x
quadruple = double . double
```

`quadruple x` 等于：

```haskell
double (double x)
```

------

### `$` 函数应用

```haskell
($) :: (a -> b) -> a -> b
f $ x
```

等价于：

```haskell
f x
```

它的主要作用是减少括号。

```haskell
head (reverse "abcd")
```

可以写成：

```haskell
head $ reverse "abcd"
```

组合使用：

```haskell
reverse . map head . map reverse $ ["Haskell","pro"]
```

`$` 的右侧会整体作为参数传给左侧函数。课程提醒：不必一开始就强迫自己大量使用 `.` 和 `$`，但读 Haskell 代码时会经常遇到。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 3.6 Example: Rewriting whatFollows

这一节用前面学到的：

- partial application
- lambda
- function composition
- `$`

来重写一个字符串处理函数。

原始思路大概是：

1. 取字符串所有 tails
2. 截取固定长度 substring
3. filter 出以某字符开头的片段
4. map tail 去掉开头字符

关键训练点不是记住这个函数，而是理解：

> 多个列表处理函数可以组合成一条数据处理流水线。

------

## 3.7 More Functional List Wrangling Examples

引入更多列表函数。

### takeWhile

```haskell
takeWhile :: (a -> Bool) -> [a] -> [a]
```

从开头开始取，只要条件成立就继续。

```haskell
takeWhile even [2,4,1,2,3]
-- [2,4]
```

------

### dropWhile

```haskell
dropWhile :: (a -> Bool) -> [a] -> [a]
```

从开头开始丢，只要条件成立就继续丢。

```haskell
dropWhile even [2,4,1,2,3]
-- [1,2,3]
```

------

### elem

```haskell
elem 3 [1,2,3]
-- True
```

判断元素是否在列表中。

------

### id

```haskell
id :: a -> a
```

返回原值：

```haskell
id 3
-- 3
```

可以配合高阶函数：

```haskell
filter id [True, False, True]
-- [True, True]
```

课程在这一节展示了 `takeWhile`、`dropWhile`、`elem`、`id` 等函数在列表处理中的组合方式。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 3.8 Lists and Recursion

这一节是重点。

Haskell 列表本质上有两种结构：

```haskell
[]
```

空列表。

```haskell
x : xs
```

一个头元素 `x`，加一个尾列表 `xs`。

`:` 叫 cons operator。

```haskell
1 : []
-- [1]

1 : [2,3]
-- [1,2,3]
```

类型：

```haskell
(:) :: a -> [a] -> [a]
```

意思是：

> 给一个元素 `a` 和一个 `[a]`，构造一个新的 `[a]`。

课程指出 `x : xs` 相当于 `[x] ++ xs`，但 `:` 是更基础、更常用的列表构造方式。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 3.8.1 Building a List

递归构造列表时，常见模式：

```haskell
f [] = []
f (x:xs) = something x : f xs
```

例子：

```haskell
doubleAll [] = []
doubleAll (x:xs) = x * 2 : doubleAll xs
```

执行过程：

```haskell
doubleAll [1,2,3]
= 2 : doubleAll [2,3]
= 2 : 4 : doubleAll [3]
= 2 : 4 : 6 : []
= [2,4,6]
```

这其实就是自己手写 `map`。

------

## 3.8.2 Pattern Matching for Lists

列表模式匹配常见形式：

```haskell
[]        -- 空列表
[x]       -- 只有一个元素
[x,y]     -- 只有两个元素
(x:xs)    -- 至少一个元素
(x:y:xs)  -- 至少两个元素
```

例子：

```haskell
second :: [a] -> a
second (_:x:_) = x
```

意思是：

- 忽略第一个元素
- 把第二个元素绑定为 `x`
- 忽略剩下的部分
- 返回 `x`

注意这个函数对长度小于 2 的列表会崩，因为没有匹配分支。

更安全写法：

```haskell
safeSecond :: [a] -> Maybe a
safeSecond (_:x:_) = Just x
safeSecond _ = Nothing
```

------

## 3.8.3 Examples

列表递归常用于：

### 求和

```haskell
sumList [] = 0
sumList (x:xs) = x + sumList xs
```

### 求长度

```haskell
lengthList [] = 0
lengthList (_:xs) = 1 + lengthList xs
```

### 判断是否包含元素

```haskell
contains _ [] = False
contains y (x:xs)
  | y == x = True
  | otherwise = contains y xs
```

### 找最大值

```haskell
myMaximum :: [Int] -> Int
myMaximum [] = 0
myMaximum (x:xs) = go x xs
  where
    go biggest [] = biggest
    go biggest (x:xs) = go (max biggest x) xs
```

重点是看懂：

```haskell
(x:xs)
```

不是“第一个元素和第二个元素”，而是：

- `x`：头元素
- `xs`：剩下的列表

------

## 3.9 Something Fun: List Comprehensions

列表推导式类似数学里的集合构造。

```haskell
[x * 2 | x <- [1..5]]
-- [2,4,6,8,10]
```

加条件：

```haskell
[x | x <- [1..10], even x]
-- [2,4,6,8,10]
```

多个生成器：

```haskell
[(x,y) | x <- [1,2], y <- [3,4]]
-- [(1,3),(1,4),(2,3),(2,4)]
```

可以理解为：

- 从列表中取值
- 可选过滤条件
- 生成新列表

------

## 3.10 Something Fun: Custom Operators

Haskell 允许自定义操作符。

例如：

```haskell
(<+>) x y = x + y
```

然后可以：

```haskell
1 <+> 2
```

但实际写代码时，不要滥用自定义符号。

适合自定义操作符的情况：

- 符号含义非常清楚
- 在领域内有自然意义
- 能明显提升可读性

不适合：

- 为了炫技
- 让别人看不懂
- 普通函数硬写成符号

------

## 3.11 Something Useful: Typed Holes

Typed holes 是 GHC 帮你写代码的工具。

可以用 `_` 留一个洞：

```haskell
foo x = _
```

GHC 会报错，但会告诉你：

- 这个洞应该是什么类型
- 当前作用域里有哪些可用变量
- 可能能填什么

这对学习类型和调试很有用。

复习建议：

> 不知道某处该写什么时，可以先写 `_`，看 GHC 给出的类型提示。

------

## 3.12 Quiz

Lecture 3 的 Quiz 检查：

- lambda
- partial application
- `map`
- `filter`
- prefix / infix
- `.` 和 `$`
- list pattern matching
- 函数组合
- 多态类型

例如课程中出现的问题包括判断 `drop 2` 还需要几个参数、`f (_:x:_) = x` 做什么等。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 3.13 Exercises

Lecture 3 有两组练习：

```text
Set3a
Set3b
```

其中：

- `Set3a`：普通列表练习
- `Set3b`：列表递归练习

课程明确列出 Set3a 是 normal list exercises，Set3b 是 list recursion exercises。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

## 3.13.1 Common Errors

常见错误：

```text
No instance for (Eq a) arising from a use of ‘==’
```

常见原因：

你可能写了：

```haskell
x == Nothing
```

但对于：

```haskell
Maybe a
```

Haskell 不一定知道怎么比较里面的 `a`。

更推荐用模式匹配：

```haskell
case x of
  Nothing -> ...
  Just y  -> ...
```

课程建议：现在阶段先用模式匹配，而不是用 `== Nothing`。([Haskell MOOC](https://haskell.mooc.fi/part1))

------

# 前三讲核心知识总复习

## 1. Haskell 程序的基本单位是表达式

Haskell 几乎所有东西都有值、有类型。

```haskell
1 + 1 :: Num a => a
True :: Bool
"abc" :: [Char]
```

------

## 2. 函数调用不写括号

```haskell
f x y
```

不是：

```haskell
f(x, y)
```

------

## 3. 类型签名很重要

```haskell
square :: Int -> Int
square x = x * x
```

建议养成先写类型的习惯。

------

## 4. 递归代替循环

```haskell
factorial 1 = 1
factorial n = n * factorial (n - 1)
```

递归一定要有 base case。

------

## 5. 模式匹配是核心语法

```haskell
f [] = ...
f (x:xs) = ...
```

列表递归几乎都围绕这两个模式。

------

## 6. Haskell 变量不可变

```haskell
x = x + 1
```

不是更新变量，而是递归定义，通常是错误思路。

------

## 7. Maybe 和 Either 用来表达失败

```haskell
Maybe a
-- Nothing | Just a
Either e a
-- Left e | Right a
```

习惯上：

- `Nothing`：没有结果
- `Just x`：有结果
- `Left err`：失败
- `Right value`：成功

------

## 8. 高阶函数是函数式编程核心

```haskell
map
filter
takeWhile
dropWhile
```

这些函数都接收函数作为参数。

------

## 9. 部分应用让函数更灵活

```haskell
map (+1) [1,2,3]
filter (>0) [-1,0,1]
```

`(+1)` 和 `(>0)` 都是函数。

------

## 10. `.` 和 `$` 是读 Haskell 代码必备

```haskell
(f . g) x = f (g x)
f $ x = f x
```

简单理解：

- `.`：组合函数
- `$`：减少括号

------

# 建议复习顺序

1. 先熟悉 GHCi：`:t`、`:load`、`:reload`
2. 熟悉基础类型：`Int`、`Integer`、`Double`、`Bool`、`String`
3. 练习函数定义和类型签名
4. 重点练模式匹配
5. 重点练列表递归：`[]` 和 `(x:xs)`
6. 理解 `Maybe` / `Either`
7. 熟练 `map`、`filter`
8. 再慢慢适应 `.`、`$`、lambda、partial application

这前三讲最重要的主线是：

> 从“写普通函数”过渡到“用模式匹配、递归和高阶函数处理数据”。