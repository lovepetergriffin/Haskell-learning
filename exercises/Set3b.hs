-- Exercise set 3b
--
-- This is a special exercise set. The exercises are about
-- implementing list functions using recursion and pattern matching,
-- without using any standard library functions. For this reason,
-- you'll be working in a limited environment where almost none of the
-- standard library is available.
--
-- At least the following standard library functions are missing:
--  * (++)
--  * head
--  * tail
--  * map
--  * filter
--  * concat
--  * (!!)
--
-- The (:) operator is available, as is list literal syntax [a,b,c].
--
-- Feel free to use if-then-else, guards, and ordering functions (< and > etc.).
--
-- The tests will check that you haven't added imports :)

--本章目的：用函数组合的思维来处理列表，而不是用递归或循环。
--1. 把复杂问题拆成一串简单变换：
--sumOfEvenSquares = sum . map (^2) . filter even
--2. 熟悉常用的列表工具函数：
--map, filter, zipWith, takeWhile, dropWhile, iterate, concatMap
--3. 学会用部分应用简化代码
--不用map (\x -> x * 2) xs，而用map (*2) xs
--4. 理解"数据在函数之间流动"的思维：即数据不是被修改的，而是被一层层变换的。每个函数只做一件事，组合起来完成复杂任务。


--构建与消耗列表：
--x:xs 模式匹配是"拆列表"的唯一方式
-- :操作符是"造列表"的基本砖块
--所有复杂的列表操作，最终都归结为这两件事


--尾递归与列表
--普通递归：每一层递归都要等待下一层的结果才能计算，所有中间状态都堆在内存里。列表很长时会栈溢出。
--mySum [] = 0
--mySum (x:xs) = x + mySum xs
--尾递归：即递归是最后一步操作。它用一个累加器acc，保存中间结果，不用保存上一步的状态，编译器可以优化成迭代，节省内存。
--mySum xs = helper 0 xs
--  where helper acc [] = acc
--        helper acc (x:xs) = helper (acc + x) xs
--但有时，普通递归更适合，比如：
--


{-# LANGUAGE NoImplicitPrelude #-}

module Set3b where

import Mooc.LimitedPrelude
import Mooc.Todo

------------------------------------------------------------------------------
-- Ex 1: given numbers start, count and end, build a list that starts
-- with count copies of start and ends with end.
--
-- Use recursion and the : operator to build the list.
--
-- Examples:
--   buildList 1 5 2 ==> [1,1,1,1,1,2]
--   buildList 7 0 3 ==> [3]

buildList :: Int -> Int -> Int -> [Int]
buildList start count end = if count <= 0 then [end] 
                            else start : buildList start (count-1) end

------------------------------------------------------------------------------
-- Ex 2: given i, build the list of sums [1, 1+2, 1+2+3, .., 1+2+..+i]
--
-- Use recursion and the : operator to build the list.
--
-- Ps. you'll probably need a recursive helper function

sums :: Int -> [Int]
sums i = sumsHelper 1 0
  where
    sumsHelper n acc = 
        if n > i then []
        else
            let newAcc = acc + n in newAcc : sumsHelper (n+1) newAcc
        

------------------------------------------------------------------------------
-- Ex 3: define a function mylast that returns the last value of the
-- given list. For an empty list, a provided default value is
-- returned.
--
-- Use only pattern matching and recursion (and the list constructors : and [])
--
-- Examples:
--   mylast 0 [] ==> 0
--   mylast 0 [1,2,3] ==> 3

mylast :: a -> [a] -> a
mylast def xs = case xs of
    [] -> def
    [x] -> x
    (x:rest) -> mylast def rest
------------------------------------------------------------------------------
-- Ex 4: safe list indexing. Define a function indexDefault so that
--   indexDefault xs i def
-- gets the element at index i in the list xs. If i is not a valid
-- index, def is returned.
--
-- Use only pattern matching and recursion (and the list constructors : and [])
--
-- Examples:
--   indexDefault [True] 1 False         ==>  False
--   indexDefault [10,20,30] 0 7         ==>  10
--   indexDefault [10,20,30] 2 7         ==>  30
--   indexDefault [10,20,30] 3 7         ==>  7
--   indexDefault ["a","b","c"] (-1) "d" ==> "d"

indexDefault :: [a] -> Int -> a -> a
indexDefault xs i def 
    | i < 0 = def
    |otherwise = case xs of
        [] -> def
        (x:rest) -> if i == 0 then x else indexDefault rest (i-1) def
    
------------------------------------------------------------------------------
-- Ex 5: define a function that checks if the given list is in
-- increasing order.
--
-- Use pattern matching and recursion to iterate through the list.
--
-- Examples:
--   sorted [1,2,3] ==> True
--   sorted []      ==> True
--   sorted [2,7,7] ==> True
--   sorted [1,3,2] ==> False
--   sorted [7,2,7] ==> False

sorted :: [Int] -> Bool
sorted xs = case xs of
    [] -> True
    [x] -> True
    (x:y:rest) -> if x <= y then sorted (y:rest) else False

------------------------------------------------------------------------------
-- Ex 6: compute the partial sums of the given list like this:
--
--   sumsOf [a,b,c]  ==>  [a,a+b,a+b+c]
--   sumsOf [a,b]    ==>  [a,a+b]
--   sumsOf []       ==>  []
--
-- Use pattern matching and recursion (and the list constructors : and [])

sumsOf :: [Int] -> [Int]
sumsOf xs = helper 0 xs
    where
        helper acc [] = [] --acc是累计到当前的前缀和，初始为0
        helper acc (x:rest) = let newAcc = acc + x in newAcc : helper newAcc rest

------------------------------------------------------------------------------
-- Ex 7: implement the function merge that merges two sorted lists of
-- Ints into a sorted list
--
-- Use only pattern matching and recursion (and the list constructors : and [])
--
-- Examples:
--   merge [1,3,5] [2,4,6] ==> [1,2,3,4,5,6]
--   merge [1,1,6] [1,2]   ==> [1,1,1,2,6]
--   merge [1,2,3,20] [7]  ==> [1,2,3,7,20]
--   merge [1] [2,3,4,5,6] ==> [1,2,3,4,5,6]

merge :: [Int] -> [Int] -> [Int]
merge xs ys = case (xs, ys) of
    ([], []) -> []
    ([], _) -> ys
    (_, []) -> xs
    ((x:restX), (y:restY)) -> if x <= y then x : merge restX (y:restY) else y : merge (x:restX) restY

------------------------------------------------------------------------------
-- Ex 8: compute the biggest element, using a comparison function
-- passed as an argument.
--
-- That is, implement the function mymaximum that takes
--
-- * a function `bigger` :: a -> a -> Bool
-- * a value `initial` of type a
-- * a list `xs` of values of type a
--
-- and returns the biggest value it sees, considering both `initial`
-- and all element in `xs`.
--
-- Examples:
--   mymaximum (>) 3 [] ==> 3
--   mymaximum (>) 0 [1,3,2] ==> 3
--   mymaximum (>) 4 [1,3,2] ==> 4    -- initial value was biggest
--   mymaximum (<) 4 [1,3,2] ==> 1    -- note changed biggerThan
--   mymaximum (\(a,b) (c,d) -> b > d) ("",0) [("Banana",7),("Mouse",8)]
--     ==> ("Mouse",8)

mymaximum :: (a -> a -> Bool) -> a -> [a] -> a
mymaximum bigger initial xs = case xs of
    [] -> initial
    (x:rest) -> let tempMax = bigger x initial in if tempMax then mymaximum bigger x rest else mymaximum bigger initial rest

------------------------------------------------------------------------------
-- Ex 9: define a version of map that takes a two-argument function
-- and two lists. Example:
--
--   map2 f [x,y,z,w] [a,b,c]  ==> [f x a, f y b, f z c]
--
-- If the lists have differing lengths, ignore the trailing elements
-- of the longer list.
--
-- Use recursion and pattern matching. Do not use any library functions.

map2 :: (a -> b -> c) -> [a] -> [b] -> [c]
map2 f as bs = case (as, bs) of
    ([], _) -> []
    (_, []) -> []
    (a:restA, b:restB) -> f a b : map2 f restA restB

------------------------------------------------------------------------------
-- Ex 10: implement the function maybeMap, which works a bit like a
-- combined map & filter.
---
-- maybeMap is given a list ([a]) and a function of type a -> Maybe b.
-- This function is called for all values in the list. If the function
-- returns Just x, x will be in the result list. If the function
-- returns Nothing, no value gets added to the result list.
--
-- Examples:
--
-- let f x = if x>0 then Just (2*x) else Nothing
-- in maybeMap f [0,1,-1,4,-2,2]
--   ==> [2,8,4]
--
-- maybeMap Just [1,2,3]
--   ==> [1,2,3]
--
-- maybeMap (\x -> Nothing) [1,2,3]
--   ==> []

maybeMap :: (a -> Maybe b) -> [a] -> [b]
maybeMap f xs = case xs of
    [] -> []
    (x:rest) -> case f x of
        Just val -> val : maybeMap f rest
        Nothing -> maybeMap f rest
