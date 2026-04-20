module Skybarge.NodeState
  ( NodeState (..)
  , currentTerm
  ) where

import Data.Map.Strict (Map)
import Data.Set (Set)
import Skybarge.Message (LogIndex, NodeId, Term)

data NodeState
  = Follower  !Term !(Maybe NodeId) !(Maybe NodeId)
  | Candidate !Term !NodeId !(Set NodeId)
  | Leader    !Term !(Map NodeId LogIndex) !(Map NodeId LogIndex)
  deriving (Show, Eq)

currentTerm :: NodeState -> Term
currentTerm (Follower  t _ _) = t
currentTerm (Candidate t _ _) = t
currentTerm (Leader    t _ _) = t
