module Skybarge.Runtime
  ( NodeConfig (..)
  , runNode
  ) where

import Control.Concurrent (threadDelay)
import Control.Distributed.Process (Process, getSelfPid, liftIO, say)
import Control.Distributed.Process.Node (initRemoteTable, newLocalNode, runProcess)
import Control.Monad (forever)
import Network.Transport (Transport)
import Network.Transport.TCP
  ( TCPAddr (Addressable)
  , TCPAddrInfo (..)
  , createTransport
  , defaultTCPParameters
  )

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

heartbeatLoop :: NodeConfig -> Process ()
heartbeatLoop cfg = do
  pid <- getSelfPid
  say $ "skybarge node started: " <> show pid
  forever $ do
    liftIO $ threadDelay (ncHeartbeatSec cfg * 1000000)
    say $ "heartbeat " <> show pid
