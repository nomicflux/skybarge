{-# LANGUAGE ExistentialQuantification #-}
{-# LANGUAGE FunctionalDependencies #-}
module Skybarge.Node
  ( MonadNode (..)
  , Node (..)
  , SomeNodeState (..)
  ) where

import Skybarge.Message (NodeId)
import Skybarge.NodeState (NodeState)
import Skybarge.NodeTimer (NodeTimer)

class Monad m => MonadNode m msg | m -> msg where
  sendTo      :: NodeId -> msg -> m ()
  broadcast   :: [NodeId] -> msg -> m ()
  setTimer    :: NodeTimer msg -> Int -> m ()
  cancelTimer :: m ()
  logInfo     :: String -> m ()

data SomeNodeState = forall r. SomeNodeState !(NodeState r)

data Node m state = Node
  { nodeId    :: !NodeId
  , peers     :: ![NodeId]
  , roleState :: !SomeNodeState
  , appState  :: !state
  , runEffect :: m ()
  }
