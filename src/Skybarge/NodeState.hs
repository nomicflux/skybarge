{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE StandaloneDeriving #-}
module Skybarge.NodeState
  ( Role (..)
  , NodeState (..)
  , currentTerm
  , votedFor
  ) where

import Data.Map.Strict (Map)
import Data.Set (Set)
import Skybarge.Message (LogIndex, NodeId, Term)

data Role = LeaderR | CandidateR | FollowerR

data NodeState (r :: Role) where
  Follower  :: !Term -> !(Maybe NodeId) -> !(Maybe NodeId) -> NodeState 'FollowerR
  Candidate :: !Term -> !NodeId -> !(Set NodeId) -> NodeState 'CandidateR
  Leader    :: !Term -> !(Map NodeId LogIndex) -> !(Map NodeId LogIndex) -> NodeState 'LeaderR

deriving instance Show (NodeState r)

currentTerm :: NodeState r -> Term
currentTerm (Follower t _ _)  = t
currentTerm (Candidate t _ _) = t
currentTerm (Leader t _ _)    = t

votedFor :: NodeState 'FollowerR -> Maybe NodeId
votedFor (Follower _ v _) = v
