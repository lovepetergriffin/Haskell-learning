# **一、本章目标**

前面 1~7 章，我们学习的都是：

- 算术运算
- 列表处理
- 递归
- 代数数据类型
- 类型类
- Monoid

这些内容有一个共同特点：

**全部都是纯函数（Pure Functions）**。

但是现实中的程序需要：

- 读取用户输入
- 打印信息
- 读写文件
- 网络通信
- 数据库操作

这些都属于：

```text
Side Effects（副作用）
```

第八章的目标就是：

在保持 Haskell 纯函数特性的前提下，如何处理副作用。

Haskell 的解决方案：

```text
Monad
↓
IO Monad
```

---

# **二、8.1 A Taste of IO**

## **2.1 为什么纯函数不能表示输入？**

假设存在：

```haskell
readInputFromTheUser :: String -> String
```

调用：

```haskell
readInputFromTheUser "What is your name?"
```

可能返回：

```text
Sean
```

也可能返回：

```text
Bob
```

但是纯函数要求：

```text
相同输入
↓
必须得到相同输出
```

因此：

```text
读取输入不可能是纯函数。
```

---

# **2.2 Haskell 的解决方案**

Haskell 不直接执行副作用。

而是：

**把副作用描述成一个值（Value）。**

例如：

```haskell
getLine :: IO String
```

不是：

```haskell
String
```

而是：

```haskell
IO String
```

意思：

```text
一个执行后会产生 String 的 IO 动作。
```

---

# **2.3 什么是 IO a**

核心定义：

```haskell
IO a
```

读作：

```text
一个执行后会产生 a 类型值的 IO 动作。
```

例如：

### **读取输入**

```haskell
getLine :: IO String
```

### **输出**

```haskell
putStrLn :: String -> IO ()
```

### **读取文件**

```haskell
readFile :: FilePath -> IO String
```

---

# **三、普通值和 IO 值**

## **普通值**

```haskell
3 :: Int
"abc" :: String
```

## **IO值**

```haskell
getLine :: IO String
putStrLn "hello" :: IO ()
```

二者完全不同：

```text
String ≠ IO String
Int ≠ IO Int
```

---

## **为什么下面代码错？**

```haskell
reverse getLine
```

因为：

```haskell
reverse :: String -> String
```

需要：

```haskell
String
```

但：

```haskell
getLine :: IO String
```

类型不匹配。

---

#

#

# **四、**

**`<-`**

**的作用**

## **GHCi**

```haskell
Prelude> line <- getLine
hello
Prelude> line
"hello"
```

含义：

```text
执行 IO 动作
↓
取出里面产生的结果
↓
绑定给变量 line
```

---

## **与 let 的区别**

### **let**

```haskell
let x = getLine
```

得到：

```haskell
x :: IO String
```

---

### **`<-`**

```haskell
x <- getLine
```

得到：

```haskell
x :: String
```

---

# **五、putStrLn**

类型：

```haskell
putStrLn :: String -> IO ()
```

例如：

```haskell
putStrLn "Hello"
```

打印：

```text
Hello
```

返回：

```haskell
()
```

---

#

#

# **六、我专门提出的问题：**

**`val <- putStrLn "hello"`**

**是什么意思？**

代码：

```haskell
Prelude> val <- putStrLn "hello"
hello
Prelude> val
()
```

---

## **第一步**

执行：

```haskell
putStrLn "hello"
```

产生副作用：

```text
hello
```

---

## **第二步**

该 IO 动作返回：

```haskell
()
```

---

## **第三步**

绑定：

```haskell
val = ()
```

因此：

```haskell
Prelude> val
()
```

---

#

#

# **七、**

**`()`**

**到底是什么？**

```haskell
()
```

叫：

```text
Unit
```

只有一个值：

```haskell
()
```

---

## **类比 Java**

Java：

```java
void
```

Haskell：

```haskell
()
```

表示：

```text
没有有意义的返回值。
```

---

## **因此**

```haskell
IO ()
```

表示：

```text
执行一个动作，
但不会产生有意义的结果。
```

---

# **八、8.1.1 What About Purity?**

这是本章最重要的思想。

---

## **定义 IO Action**

```haskell
action = putStrLn "hello"
```

不会打印：

```text
hello
```

因为：

```text
只是定义了一个值。
```

---

## **执行 IO Action**

```haskell
action
```

或者：

```haskell
do
  action
```

才会打印。

---

# **核心结论**

```text
定义 IO Action
≠
执行 IO Action
```

---

# **九、我专门提出来的疑问：为什么 map 里面不会打印？**

代码：

```haskell
printAndIncrement :: Int -> Int
printAndIncrement x = x + 1
  where
    action = putStrLn "got a number!"
```

执行：

```haskell
map printAndIncrement [1,2,3]
```

结果：

```haskell
[2,3,4]
```

没有打印任何东西。

---

## **原因**

因为：

```haskell
action
```

只是：

```haskell
IO ()
```

的一个值。

没有被执行。

---

## **更进一步**

```haskell
printAndIncrement
```

返回：

```haskell
Int
```

不是：

```haskell
IO Int
```

所以：

```text
它根本不可能执行副作用。
```

---

# **十、第二个例子**

```haskell
map putStrLn ["string1","string2"]
```

类型：

```haskell
[IO ()]
```

仅仅是：

```text
一个 IO 动作的列表。
```

没有任何打印。

---

## **计算长度**

```haskell
length (map putStrLn ["string1","string2"])
```

结果：

```haskell
2
```

因为：

```text
只是计算列表长度，
没有执行里面的 IO 动作。
```

---

## **为什么下面会打印？**

```haskell
head (map putStrLn ["string1","string2"])
```

类型：

```haskell
IO ()
```

GHCi 会自动执行顶层的：

```haskell
IO ()
```

所以打印：

```text
string1
```

而：

```haskell
putStrLn "string2"
```

没有被执行。

---

# **十一、为什么 Haskell 仍然是纯函数式语言？**

因为：

```text
副作用被隔离在 IO 类型中。
```

---

## **类型已经告诉你有没有副作用**

### **纯函数**

```haskell
f :: Int -> Int
```

保证：

- 不打印
- 不读文件
- 不网络请求
- 不修改数据库

---

### **有副作用**

```haskell
f :: Int -> IO Int
```

说明：

```text
这个函数会产生副作用。
```

---

# **十二、do 语法**

可以组合多个 IO 动作：

```haskell
greet :: IO ()
greet = do
  putStrLn "What's your name?"
  name <- getLine
  putStrLn ("Hello, " ++ name)
```

执行：

```text
What's your name?
Sean
Hello, Sean
```

---

# **十三、真正的 Haskell 程序**

程序入口：

```haskell
main :: IO ()
```

例如：

```haskell
main = do
  print (polynomial phi)
  print (f phi)
```

程序运行时：

```text
执行 main 这个 IO 动作。
```

---

# **十四、本章核心思想总结**

## **1. 副作用不能直接用纯函数表示**

---

## **2. Haskell 用 IO Monad 表示副作用**

```haskell
IO a
```

---

## **3. IO Action 本身也是值**

可以：

- 保存
- 传递
- 返回
- 组合

---

## **4. 定义 IO Action 不会产生副作用**

```text
Define
≠
Execute
```

---

## **5. 副作用只有在执行 IO Action 时才会发生**

---

## **6. Haskell 的纯度由类型系统保证**

```haskell
Int -> Int
```

一定纯。

```haskell
Int -> IO Int
```

一定有副作用。

---

# **一句话总结 Lecture 8**

```text
前七章：
纯函数如何处理数据。

第八章：
如何在保持纯函数特性的同时与现实世界交互。

核心武器：
IO Monad。
```

后面 Part 2 会正式进入：

- `return`
- `>>=`
- `do` 的本质
- `Functor`
- `Applicative`
- `Monad`

这些概念理解透了以后，Haskell 的 IO 模型就会变得非常自然。