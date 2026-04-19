{-# LANGUAGE AllowAmbiguousTypes #-}
{-# LANGUAGE ExistentialQuantification #-}
{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE MultiParamTypeClasses #-}
module Skybarge.Node
  ( MonadNode (..)
  , Node (..)
  , SomeNodeState (..)
  ) where

import Skybarge.Message (NodeId)
import Skybarge.NodeState (NodeState)
import Skybarge.NodeTimer (NodeTimer)

class Monad m => MonadNode m msg where
  sendTo      :: NodeId -> msg -> m ()
  broadcast   :: [NodeId] -> msg -> m ()
  setTimer    :: NodeTimer msg -> m ()
  cancelTimer :: m ()
  logInfo     :: String -> m ()

data SomeNodeState = forall r. SomeNodeState !(NodeState r)

data Node m state message = Node
  { nodeId    :: !NodeId
  , peers     :: ![NodeId]
  , roleState :: !SomeNodeState
  , appState  :: !state
  , processes :: ![m message]
  }
