module Main (main) where

import qualified Skybarge.NodeSpec as NodeSpec
import Test.Hspec (hspec)

main :: IO ()
main = hspec NodeSpec.spec
