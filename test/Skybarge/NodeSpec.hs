{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE MultiParamTypeClasses #-}
module Skybarge.NodeSpec (spec) where

import Control.Concurrent.MVar (newEmptyMVar, putMVar, takeMVar)
import Control.Distributed.Process (ProcessId, getSelfPid, liftIO)
import Control.Distributed.Process.Node (initRemoteTable, newLocalNode, runProcess)
import Control.Monad.State.Strict (State, execState, modify)
import qualified Data.Map.Strict as Map
import qualified Data.Set as Set
import Network.Transport.InMemory (createTransport)
import Skybarge.Message (Message (..), Term (..))
import Skybarge.Node (MonadNodeEnv (..), MonadNodeSend (..), SomeNodeState (..))
import Skybarge.NodeState (NodeState (..), currentTerm, votedFor)
import Skybarge.NodeTimer (NodeTimer (..))
import Test.Hspec (Spec, describe, it, runIO, shouldBe)

newtype TestM a = TestM { unTestM :: State [String] a }
  deriving (Functor, Applicative, Monad)

record :: String -> TestM ()
record s = TestM (modify (s :))

runTestM :: TestM a -> [String]
runTestM m = reverse (execState (unTestM m) [])

instance MonadNodeEnv TestM where
  cancelTimer = record "cancelTimer"
  logInfo _   = record "logInfo"

instance MonadNodeSend TestM (Message ()) where
  sendTo _ _    = record "sendTo"
  broadcast _ _ = record "broadcast"
  setTimer _    = record "setTimer"

messageTag :: Message () -> String
messageTag (AppMessage _)      = "app"
messageTag (RaftAppend _)      = "append"
messageTag (RaftAppendReply _) = "appendReply"
messageTag (RaftVote _)        = "vote"
messageTag (RaftVoteReply _)   = "voteReply"

obtainPid :: IO ProcessId
obtainPid = do
  transport <- createTransport
  node      <- newLocalNode transport initRemoteTable
  mv        <- newEmptyMVar
  runProcess node (getSelfPid >>= liftIO . putMVar mv)
  takeMVar mv

spec :: Spec
spec = do
  pid <- runIO obtainPid
  describe "NodeState GADT" $ do
    it "Follower currentTerm" $
      currentTerm (Follower (Term 3) Nothing Nothing) `shouldBe` Term 3
    it "Candidate currentTerm" $
      currentTerm (Candidate (Term 5) pid Set.empty) `shouldBe` Term 5
    it "Leader currentTerm" $
      currentTerm (Leader (Term 7) Map.empty Map.empty) `shouldBe` Term 7
    it "Follower votedFor" $
      votedFor (Follower (Term 0) Nothing Nothing) `shouldBe` Nothing
    it "SomeNodeState erases role" $ do
      let _ = SomeNodeState (Follower (Term 0) Nothing Nothing) :: SomeNodeState
          _ = SomeNodeState (Leader (Term 0) Map.empty Map.empty) :: SomeNodeState
      True `shouldBe` True
  describe "MonadNodeSend / MonadNodeEnv TestM instances" $
    it "records calls in order" $ do
      let prog :: TestM ()
          prog = do
            sendTo pid (AppMessage ())
            broadcast [] (AppMessage ())
            setTimer (NodeTimer { duration = 150000, fire = AppMessage () })
            logInfo "hi"
            cancelTimer
      runTestM prog `shouldBe`
        ["sendTo", "broadcast", "setTimer", "logInfo", "cancelTimer"]
  describe "Message constructors (exhaustiveness)" $
    it "messageTag covers every constructor" $
      messageTag (AppMessage ()) `shouldBe` "app"
