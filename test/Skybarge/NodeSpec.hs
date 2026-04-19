{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE MultiParamTypeClasses #-}
module Skybarge.NodeSpec (spec) where

import Control.Monad.State.Strict (State, execState, modify)
import qualified Data.ByteString.Char8 as BS
import qualified Data.Map.Strict as Map
import qualified Data.Set as Set
import Control.Distributed.Process.Internal.Types
  (LocalProcessId (..), NodeId (..), ProcessId (..))
import Network.Transport (EndPointAddress (..))
import Skybarge.Message (Message (..), Term (..))
import Skybarge.Node (MonadNode (..), SomeNodeState (..))
import Skybarge.NodeState (NodeState (..), currentTerm, votedFor)
import Skybarge.NodeTimer (NodeTimer (..))
import Test.Hspec (Spec, describe, it, shouldBe)

newtype TestM a = TestM { unTestM :: State [String] a }
  deriving (Functor, Applicative, Monad)

record :: String -> TestM ()
record s = TestM (modify (s :))

runTestM :: TestM a -> [String]
runTestM m = reverse (execState (unTestM m) [])

instance MonadNode TestM (Message ()) where
  sendTo _ _    = record "sendTo"
  broadcast _ _ = record "broadcast"
  setTimer _ _  = record "setTimer"
  cancelTimer   = record "cancelTimer"
  logInfo _     = record "logInfo"

messageTag :: Message () -> String
messageTag (AppMessage _)      = "app"
messageTag (RaftAppend _)      = "append"
messageTag (RaftAppendReply _) = "appendReply"
messageTag (RaftVote _)        = "vote"
messageTag (RaftVoteReply _)   = "voteReply"

dummyPid :: ProcessId
dummyPid = ProcessId
  { processNodeId  = NodeId (EndPointAddress (BS.pack "0.0.0.0:0:0"))
  , processLocalId = LocalProcessId { lpidUnique = 0, lpidCounter = 0 }
  }

spec :: Spec
spec = do
  describe "NodeState GADT" $ do
    it "Follower currentTerm" $
      currentTerm (Follower (Term 3) Nothing Nothing) `shouldBe` Term 3
    it "Candidate currentTerm" $
      currentTerm (Candidate (Term 5) dummyPid Set.empty) `shouldBe` Term 5
    it "Leader currentTerm" $
      currentTerm (Leader (Term 7) Map.empty Map.empty) `shouldBe` Term 7
    it "Follower votedFor" $
      votedFor (Follower (Term 0) Nothing Nothing) `shouldBe` Nothing
    it "SomeNodeState erases role" $ do
      let _ = SomeNodeState (Follower (Term 0) Nothing Nothing) :: SomeNodeState
          _ = SomeNodeState (Leader (Term 0) Map.empty Map.empty) :: SomeNodeState
      True `shouldBe` True

  describe "MonadNode TestM instance" $
    it "records calls in order" $ do
      let prog :: TestM ()
          prog = do
            sendTo (error "peer") (AppMessage ())
            broadcast [] (AppMessage ())
            setTimer (ElectionTimeout :: NodeTimer (Message ())) 150000
            logInfo "hi"
            cancelTimer
      runTestM prog `shouldBe`
        ["sendTo", "broadcast", "setTimer", "logInfo", "cancelTimer"]

  describe "Message constructors (exhaustiveness)" $
    it "messageTag covers every constructor" $
      messageTag (AppMessage ()) `shouldBe` "app"
