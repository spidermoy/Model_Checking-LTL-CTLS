module RandomKS where
import Core(KripkeS(..))
import Data.List(nub, sort)
import System.Random(mkStdGen, randomR, randomRs)


--Esta función genera un modelo aleatorio con 2^n estados a partir de una lista de semillas.
randomKS::Int->[Int]->KripkeS
randomKS n rs = KS (r_random, l_random)
  where
    r_random s    = let g = mkStdGen (rs !! s)
                        m = fst $ randomR (1, n^2) g in
                    (sort . nub . take m) $ randomRs (0, 2^n - 1) g
    l_random s pj = pj /= "" && (statesbin n !! s) !! (read . tail) pj


statesbin::Int->[[Bool]]
statesbin n = completeZeros n <$> take (2^n) bins
  where
    bins = [False] : nexts bins
    nexts bss = case bss of
      (b:bs) -> sucB b : nexts bs
      _      -> []
    sucB []         = [True]
    sucB (False:bs) = True  : bs
    sucB (True:bs)  = False : sucB bs
    completeZeros n' bs = let m = length bs in
                          if   m < n'
                          then bs ++ replicate (n'-m) False
                          else bs


cycleKS::Int->KripkeS
cycleKS n = KS (r, l)
  where
    r i
      | i < n     = [(i + 1) `mod` n]
      | otherwise = []
    l s p = s >= 0 && s < n && p == 'p' : show s


hardCycleKS::Int->KripkeS
hardCycleKS n = KS (r, l)
  where
    total = 2*n
    r s
      | s < 0 || s >= total = []
      | even s              = [(s + 2) `mod` total, (s + 1) `mod` total]
      | otherwise           = [(s + 1) `mod` total, (s - 1) `mod` total]
    l s p
      | s < 0 || s >= total = False
      | otherwise           = case p of
          "p0" -> even s
          "p1" -> s `mod` 3 == 1
          "p2" -> s `mod` 5 == 2
          "p3" -> s `mod` 7 == 3
          _    -> False


hardCycleKSTrue :: Int -> KripkeS
hardCycleKSTrue n = KS (r, l)
  where
    total = 2*n
    r s
      | s < 0 || s >= total = []
      | even s              = [(s + 2) `mod` total, (s + 1) `mod` total]
      | otherwise           = [(s + 1) `mod` total, (s - 1) `mod` total]
    l s p
      | s < 0 || s >= total = False
      | otherwise           = case p of
          "p0" -> even s
          "p1" -> odd s
          "p2" -> s `mod` 4 == 0
          "p3" -> s /= total - 1
          _    -> False