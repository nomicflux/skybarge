module Main (main) where

import Data.Maybe (fromMaybe)
import Skybarge.Runtime (NodeConfig (..), runNode)
import System.Environment (lookupEnv)

main :: IO ()
main = do
  bindHost <- envOr "SKYBARGE_BIND_HOST" "0.0.0.0"
  bindPort <- envOr "SKYBARGE_BIND_PORT" "9000"
  extHost  <- envOr "SKYBARGE_EXTERNAL_HOSTNAME" "127.0.0.1"
  hb       <- envOr "SKYBARGE_HEARTBEAT_SEC" "1"
  runNode NodeConfig
    { ncBindHost     = bindHost
    , ncBindPort     = bindPort
    , ncExternalHost = extHost
    , ncHeartbeatSec = read hb
    }

envOr :: String -> String -> IO String
envOr k d = fromMaybe d <$> lookupEnv k
