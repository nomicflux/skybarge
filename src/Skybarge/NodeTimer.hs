{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}
module Skybarge.NodeTimer (NodeTimer (..)) where

import Data.Binary (Binary)
import GHC.Generics (Generic)

data NodeTimer msg
  = ElectionTimeout
  | HeartbeatTimeout
  | AppTimer !msg
  deriving (Show, Eq, Generic, Binary)
