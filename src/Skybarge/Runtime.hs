module Skybarge.Runtime
  ( NodeConfig (..)
  , runNode
  ) where

import Control.Concurrent (threadDelay)
import Control.Distributed.Process (Process, getSelfPid, liftIO)
import Control.Distributed.Process.Node (initRemoteTable, newLocalNode, runProcess)
import Control.Monad (forever)
import Network.Transport (Transport)
import Network.Transport.TCP
  ( TCPAddr (Addressable)
  , TCPAddrInfo (..)
  , createTransport
  , defaultTCPParameters
  )
import Skybarge.Message (NodeId, Message, Term (..))
import Skybarge.Node (Node (..), MonadNodeEnv (..))
import Skybarge.NodeProcess ()
import Skybarge.NodeState (NodeState (Follower))

data NodeConfig = NodeConfig
  { ncBindHost     :: !String
  , ncBindPort     :: !String
  , ncExternalHost :: !String
  , ncHeartbeatSec :: !Int
  } deriving (Show)

runNode :: NodeConfig -> IO ()
runNode cfg = do
  transport <- mkTransport cfg
  node <- newLocalNode transport initRemoteTable
  runProcess node (heartbeatLoop cfg)

mkTransport :: NodeConfig -> IO Transport
mkTransport cfg = do
  result <- createTransport (tcpAddr cfg) defaultTCPParameters
  either (error . show) pure result

tcpAddr :: NodeConfig -> TCPAddr
tcpAddr cfg = Addressable TCPAddrInfo
  { tcpBindHost = ncBindHost cfg
  , tcpBindPort = ncBindPort cfg
  , tcpExternalAddress = \port -> (ncExternalHost cfg, port)
  }

initialNode :: NodeId -> Node Process () (Message ())
initialNode self = Node
  { nodeId    = self
  , peers     = []
  , roleState = Follower (Term 0) Nothing Nothing
  , appState  = ()
  , processes = []
  }

heartbeatLoop :: NodeConfig -> Process ()
heartbeatLoop cfg = do
  self <- getSelfPid
  let n = initialNode self
  logInfo $ "skybarge started " <> show (nodeId n) <> " role=follower term=0"
  forever $ do
    liftIO $ threadDelay (ncHeartbeatSec cfg * 1000000)
    logInfo $ "heartbeat " <> show (nodeId n)
