{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}
module Skybarge.NodeTimer (NodeTimer (..)) where

import Data.Binary (Binary)
import GHC.Generics (Generic)

data NodeTimer msg = NodeTimer
  { duration :: !Int
  , fire     :: !msg
  } deriving (Show, Eq, Generic, Binary)
