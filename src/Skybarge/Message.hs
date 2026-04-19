{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}
module Skybarge.Message
  ( Message (..)
  , Term (..)
  , NodeId
  , LogIndex (..)
  , AppendEntries (..)
  , AppendEntriesReply (..)
  , RequestVote (..)
  , RequestVoteReply (..)
  ) where

import Control.Distributed.Process (ProcessId)
import Data.Binary (Binary)
import Data.Word (Word64)
import GHC.Generics (Generic)

type NodeId = ProcessId

newtype Term = Term Word64
  deriving (Show, Eq, Ord, Generic, Binary)

newtype LogIndex = LogIndex Word64
  deriving (Show, Eq, Ord, Generic, Binary)

-- Raft paper §5, Figure 2 — AppendEntries RPC
data AppendEntries entry = AppendEntries
  { aeTerm         :: !Term
  , aeLeaderId     :: !NodeId
  , aePrevLogIndex :: !LogIndex
  , aePrevLogTerm  :: !Term
  , aeEntries      :: ![entry]
  , aeLeaderCommit :: !LogIndex
  } deriving (Show, Eq, Generic, Binary)

data AppendEntriesReply = AppendEntriesReply
  { aerTerm    :: !Term
  , aerSuccess :: !Bool
  } deriving (Show, Eq, Generic, Binary)

-- Raft paper §5, Figure 2 — RequestVote RPC
data RequestVote = RequestVote
  { rvTerm         :: !Term
  , rvCandidateId  :: !NodeId
  , rvLastLogIndex :: !LogIndex
  , rvLastLogTerm  :: !Term
  } deriving (Show, Eq, Generic, Binary)

data RequestVoteReply = RequestVoteReply
  { rvrTerm        :: !Term
  , rvrVoteGranted :: !Bool
  } deriving (Show, Eq, Generic, Binary)

data Message a
  = AppMessage !a
  | RaftAppend !(AppendEntries a)
  | RaftAppendReply !AppendEntriesReply
  | RaftVote !RequestVote
  | RaftVoteReply !RequestVoteReply
  deriving (Show, Eq, Generic, Binary)
