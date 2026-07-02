
polynomial :: Double -> Double
polynomial x = x^2 - x - 1

main :: IO ()
main = print (polynomial 3.0)