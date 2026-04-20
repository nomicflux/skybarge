{-# OPTIONS_GHC -Wno-orphans #-}
module Skybarge.NodeProcess () where

import Control.Distributed.Process (Process, say)
import Skybarge.Node (MonadNodeEnv (..))

instance MonadNodeEnv Process where
  cancelTimer = pure ()
  logInfo     = say
