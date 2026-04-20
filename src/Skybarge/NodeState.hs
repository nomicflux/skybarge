module Skybarge.NodeState
  ( Follower (..)
  , Candidate (..)
  , Leader (..)
  , NodeState (..)
  , currentTerm
  , votedFor
  ) where

import Data.Map.Strict (Map)
import Data.Set (Set)
import Skybarge.Message (LogIndex, NodeId, Term)

data Follower  = Follower  !Term !(Maybe NodeId) !(Maybe NodeId)
  deriving (Show, Eq)

data Candidate = Candidate !Term !NodeId !(Set NodeId)
  deriving (Show, Eq)

data Leader    = Leader    !Term !(Map NodeId LogIndex) !(Map NodeId LogIndex)
  deriving (Show, Eq)

data NodeState
  = AsFollower  !Follower
  | AsCandidate !Candidate
  | AsLeader    !Leader
  deriving (Show, Eq)

currentTerm :: NodeState -> Term
currentTerm (AsFollower  (Follower  t _ _)) = t
currentTerm (AsCandidate (Candidate t _ _)) = t
currentTerm (AsLeader    (Leader    t _ _)) = t

votedFor :: Follower -> Maybe NodeId
votedFor (Follower _ v _) = v
