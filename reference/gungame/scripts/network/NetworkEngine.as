// Readable reference copy - original obfuscated name: §_-hn§.NetworkEngine
package network
{
   import adobe_crypto.MD5;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.events.NetStatusEvent;
   import flash.net.NetConnection;
   import flash.net.NetStream;
   import flash.net.SharedObject;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.utils.*;
   
   public class NetworkEngine extends MovieClip
   {
      
      public static var unusedEngineStatic:*;
      
      public static var nearLongitude:*;
      
      public static var nearLatitude:*;
      
      public static var basePasswordString:Number = 77564898;
      
      public static var SCRIPTS_URL:String = "http://www.multiplayer.gg/gungame/scripts/";
      
      private const RTMFP_SERVER_URL:String = "rtmfp://pggpackets.multiplayer.gg/";
      
      private const RTMFP_DEVELOPER_KEY:String = "";
      
      public var netConnection:NetConnection;
      
      public var myPeerID:String;
      
      public var farPeerID:String;
      
      public var sendStream:NetStream;
      
      private var recvStreams:Array;
      
      public var individualSendStreams:Object;
      
      private var unusedCounterA:Number = 0;
      
      private var unusedCounterB:Number = 0;
      
      public var isHost:Boolean;
      
      private var roomSettings:Object = new Object();
      
      private var connectionTimeoutInterval:*;
      
      private var continueRoomInterval:*;
      
      private var unusedIntervalID:*;
      
      private var gameVersion:Number = GunGameMain.buildVersion;
      
      private const CONNECTION_TIMEOUT_MS:Number = 12000;
      
      private var _clientObject:Object;
      
      private var playingPeerIDs:Array;
      
      private var averagePing:Number = 150;
      
      private var unusedNumber500:Number = 500;
      
      public function NetworkEngine(param1:Object, param2:String, param3:String, param4:Number)
      {
         super();
         this._clientObject = param1;
         this.playingPeerIDs = new Array();
         this.roomSettings.roomName = param2;
         this.roomSettings.password = param3;
         this.roomSettings.maxPlayers = param4;
         var _loc5_:SharedObject = SharedObject.getLocal("gungame/averageping","/");
         if(Boolean(_loc5_.data) && _loc5_.data.hasOwnProperty("storeAveragePingValue"))
         {
            this.averagePing = _loc5_.data.storeAveragePingValue;
         }
      }
      
      public function startConnection(param1:String) : void
      {
         if(Boolean(param1) && param1 != "null")
         {
            this.farPeerID = param1;
            this.isHost = false;
         }
         else
         {
            this.farPeerID = null;
            this.isHost = true;
         }
         if(this.netConnection)
         {
            this.netConnection.close();
         }
         this.recvStreams = new Array();
         this.individualSendStreams = new Object();
         this.netConnection = null;
         this.unusedCounterB = 0;
         this.unusedCounterA = 0;
         this.netConnection = new NetConnection();
         this.netConnection.addEventListener(NetStatusEvent.NET_STATUS,this.onNetConnectionStatus);
         this.netConnection.connect(this.RTMFP_SERVER_URL + this.RTMFP_DEVELOPER_KEY);
         if(this.isHost)
         {
            this.netConnection.maxPeerConnections = 98;
         }
         else
         {
            this.netConnection.maxPeerConnections = 1;
         }
         this.connectionTimeoutInterval = setInterval(this.connectionTimeout,this.CONNECTION_TIMEOUT_MS);
         SoundManager.startConnectingLoop();
      }
      
      internal function connectionTimeout() : *
      {
         SoundManager.stopConnectingLoop();
         clearInterval(this.connectionTimeoutInterval);
         dispatchEvent(new Event("connectionTimeout",true));
      }
      
      internal function onNetConnectionStatus(param1:NetStatusEvent) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:* = undefined;
         if(param1.info.code == "NetConnection.Connect.Success")
         {
            this.myPeerID = this.netConnection.nearID;
            this.initSendStream();
            if(this.isHost)
            {
               if(this.roomSettings.roomName != "Tutorial")
               {
                  this.registerRoomInDatabase(this.roomSettings.roomName,this.myPeerID,this.roomSettings.password,this.roomSettings.maxPlayers,this.gameVersion,GunGameMain.nearLatitude,GunGameMain.nearLongitude,GunGameMain.nearCountry,0);
               }
               clearInterval(this.connectionTimeoutInterval);
               dispatchEvent(new RoomCreatedEvent(RoomCreatedEvent.ROOM_CREATED,this.myPeerID));
               SoundManager.stopConnectingLoop();
            }
            if(this.farPeerID != null)
            {
               this.playFarPeerMediaStream();
            }
         }
         if(param1.info.code == "NetStream.Connect.Closed")
         {
            _loc2_ = false;
            _loc3_ = 0;
            while(_loc3_ < this.playingPeerIDs.length)
            {
               if(this.playingPeerIDs[_loc3_] == param1.info.stream.farID)
               {
                  _loc2_ = true;
                  this.playingPeerIDs.splice(_loc3_,1);
                  break;
               }
               _loc3_++;
            }
            if(!_loc2_)
            {
               if(this.isHost)
               {
                  this.onPeerDisconnected(param1.info.stream.farID);
               }
               else
               {
                  this.hostDisconnected();
               }
            }
         }
         if(param1.info.code == "NetStream.Connect.Success")
         {
         }
      }
      
      internal function onPeerDisconnected(param1:String) : void
      {
         var _loc2_:* = undefined;
         _loc2_ = 1;
         while(_loc2_ < GameSession.players.length)
         {
            if(Boolean(GameSession.players[_loc2_]) && GameSession.players[_loc2_].peerID == param1)
            {
               dispatchEvent(new PlayerDisconnectedEvent(PlayerDisconnectedEvent.PLAYER_DISCONNECTED,_loc2_));
               break;
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.recvStreams.length)
         {
            if(Boolean(this.recvStreams[_loc2_]) && this.recvStreams[_loc2_].farID == param1)
            {
               this.recvStreams[_loc2_].removeEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
               this.recvStreams[_loc2_].close();
               this.recvStreams[_loc2_] = null;
               break;
            }
            _loc2_++;
         }
         if(this.individualSendStreams["individual" + param1])
         {
            this.individualSendStreams["individual" + param1].removeEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
            this.individualSendStreams["individual" + param1].close();
            this.individualSendStreams["individual" + param1] = null;
            delete this.individualSendStreams["individual" + param1];
         }
      }
      
      internal function unusedEmptyHandler(param1:Number) : *
      {
      }
      
      internal function hostDisconnected() : void
      {
         dispatchEvent(new HostDisconnectedEvent(HostDisconnectedEvent.HOST_DISCONNECTED));
      }
      
      internal function initSendStream() : void
      {
         var sendStreamClient:Object;
         this.sendStream = new NetStream(this.netConnection,NetStream.DIRECT_CONNECTIONS);
         this.sendStream.addEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
         this.sendStream.publish("media");
         this.sendStream.bufferTime = 0;
         sendStreamClient = new Object();
         sendStreamClient.onPeerConnect = function(param1:NetStream):Boolean
         {
            if(isHost)
            {
               if(allowNewConnection())
               {
                  farPeerID = param1.farID;
                  playFarPeerMediaStream();
                  return true;
               }
               return false;
            }
            farPeerID = param1.farID;
            return true;
         };
         this.sendStream.client = sendStreamClient;
      }
      
      private function createIndividualSendStream(param1:String) : *
      {
         var _loc2_:NetStream = new NetStream(this.netConnection,NetStream.DIRECT_CONNECTIONS);
         _loc2_.addEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
         _loc2_.publish("individual" + param1);
         _loc2_.bufferTime = 0;
         _loc2_.client = new Object();
         this.individualSendStreams["individual" + param1] = _loc2_;
      }
      
      internal function allowNewConnection() : Boolean
      {
         var _loc1_:Number = 0;
         var _loc2_:* = 0;
         while(_loc2_ < GameSession.players.length)
         {
            if(GameSession.players[_loc2_])
            {
               _loc1_++;
            }
            _loc2_++;
         }
         if(_loc1_ < this.roomSettings.maxPlayers)
         {
            return true;
         }
         return false;
      }
      
      internal function playFarPeerMediaStream(param1:MouseEvent = null) : void
      {
         this.recvStreams.push(new NetStream(this.netConnection,this.farPeerID));
         this.recvStreams[this.recvStreams.length - 1].addEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
         this.recvStreams[this.recvStreams.length - 1].play("media");
         this.recvStreams[this.recvStreams.length - 1].bufferTime = 0;
         this.recvStreams[this.recvStreams.length - 1].client = this._clientObject;
      }
      
      public function listenToIndividualStream(param1:String) : *
      {
         this.recvStreams.push(new NetStream(this.netConnection,this.farPeerID));
         this.recvStreams[this.recvStreams.length - 1].addEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
         this.recvStreams[this.recvStreams.length - 1].play("individual" + param1);
         this.recvStreams[this.recvStreams.length - 1].bufferTime = 0;
         this.recvStreams[this.recvStreams.length - 1].client = this._clientObject;
      }
      
      public function closeIndividualSendStream(param1:String) : *
      {
         if(this.individualSendStreams[param1])
         {
            this.individualSendStreams[param1].removeEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
            this.individualSendStreams[param1].close();
            this.individualSendStreams[param1] = null;
            delete this.individualSendStreams[param1];
         }
      }
      
      internal function onNetStreamStatus(param1:NetStatusEvent) : void
      {
         var _loc2_:* = undefined;
         if(param1.info.code == "NetStream.Play.Start")
         {
            if(param1.target.farID)
            {
               this.playingPeerIDs.push(param1.target.farID);
               if(this.isHost)
               {
                  this.createIndividualSendStream(param1.target.farID);
                  this.sendStream.send("recvPrivateStreamID",param1.target.farID);
               }
               else
               {
                  clearInterval(this.connectionTimeoutInterval);
                  dispatchEvent(new Event("connectionEstablished",true));
                  SoundManager.stopConnectingLoop();
               }
            }
            else if(param1.info.description.substr(0,26) == "Started playing individual")
            {
               this.sendStream.send("hostRequestsUsername",param1.info.description.substr(26,64));
            }
         }
         if(!this.isHost && param1.info.code == "NetStream.Play.Failed")
         {
            this.netConnection.close();
            clearInterval(this.connectionTimeoutInterval);
            _loc2_ = new NetworkEvent("hostRefusedConnection");
            dispatchEvent(_loc2_);
            SoundManager.stopConnectingLoop();
         }
      }
      
      private function cancelConnectionTimeout(param1:MouseEvent = null) : *
      {
         if(!param1)
         {
         }
         clearInterval(this.connectionTimeoutInterval);
      }
      
      private function registerRoomInDatabase(param1:String, param2:String, param3:String, param4:Number, param5:Number, param6:Number, param7:Number, param8:String, param9:Number) : void
      {
         var variables:URLVariables;
         var request:URLRequest = null;
         var loader:URLLoader = null;
         var handleLoaderError:Function = null;
         var onComplete:Function = null;
         var roomString:String = param1;
         var addressString:String = param2;
         var passwordString:String = param3;
         var maxPlayersString:Number = param4;
         var versionString:Number = param5;
         var hostLatitude:Number = param6;
         var hostLongitude:Number = param7;
         var hostCountry:String = param8;
         var taskString:Number = param9;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(request);
         };
         onComplete = function(param1:Event):void
         {
            continueRoomInterval = setInterval(continueRoomDatabase,25000);
         };
         request = new URLRequest(SCRIPTS_URL + "updateroominfo.php");
         request.method = URLRequestMethod.POST;
         variables = new URLVariables();
         if(roomString == "")
         {
            roomString = "A game!";
         }
         roomString = roomString.replace(/&/g,"and");
         variables.roomnamestring = roomString;
         variables.addressstring = addressString;
         if(passwordString != "")
         {
            variables.passwordstring = MD5.hash(passwordString + "blah");
         }
         else
         {
            variables.passwordstring = "";
         }
         variables.maxplayersstring = maxPlayersString;
         variables.versionstring = versionString;
         variables.taskstring = taskString;
         variables.pvpon = 1;
         variables.editon = 1;
         variables.gamemode = "Sandbox";
         variables.latitude = hostLatitude;
         variables.longitude = hostLongitude;
         variables.country = hostCountry;
         variables.userid = 0;
         variables.basePasswordString = basePasswordString;
         request.data = variables;
         loader = new URLLoader(request);
         loader.addEventListener(Event.COMPLETE,onComplete);
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         loader.load(request);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function continueRoomDatabase() : void
      {
         var randomShit:Number;
         var medianPing:Number;
         var pingArray:Array;
         var activeCount:Number;
         var i:*;
         var averagePingSO:SharedObject;
         var variables:URLVariables;
         var request:URLRequest = null;
         var loader:URLLoader = null;
         var handleLoaderError:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(request);
         };
         var onComplete:Function = function(param1:Event):void
         {
         };
         request = new URLRequest(SCRIPTS_URL + "updateroominfo.php");
         request.method = URLRequestMethod.POST;
         randomShit = Math.floor(Math.random() * 10000) + 1;
         medianPing = 0;
         pingArray = new Array();
         activeCount = 0;
         i = 1;
         while(i < GameSession.players.length)
         {
            if(GameSession.players[i])
            {
               pingArray.push(GameSession.players[i].ping);
               activeCount++;
            }
            i++;
         }
         pingArray.sort(Array.NUMERIC);
         if(activeCount == 2)
         {
            medianPing = Math.round((pingArray[0] + pingArray[1]) / 2);
            this.averagePing = Math.round(this.averagePing * 0.99 + medianPing * 0.01);
         }
         else if(activeCount > 2)
         {
            medianPing = Math.round(pingArray[Math.floor(activeCount / 2)]);
            this.averagePing = Math.round(this.averagePing * 0.99 + medianPing * 0.01);
         }
         else if(activeCount == 1)
         {
            medianPing = Number(pingArray[0]);
         }
         else
         {
            medianPing = 0;
         }
         averagePingSO = SharedObject.getLocal("gungame/averageping","/");
         averagePingSO.data.storeAveragePingValue = this.averagePing;
         averagePingSO.flush();
         variables = new URLVariables();
         variables.addressstring = this.myPeerID;
         variables.basePasswordString = basePasswordString;
         variables.taskstring = 1;
         variables.ping = medianPing;
         variables.ignore = randomShit;
         request.data = variables;
         loader = new URLLoader(request);
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         loader.load(request);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function updateRoomVisibility(param1:Boolean, param2:String, param3:Number) : void
      {
         var randomShit:Number;
         var variables:URLVariables;
         var request:URLRequest = null;
         var loader:URLLoader = null;
         var handleLoaderError:Function = null;
         var _hidden:Boolean = param1;
         var _password:String = param2;
         var _maxPlayers:Number = param3;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(request);
         };
         var onComplete:Function = function(param1:Event):void
         {
         };
         request = new URLRequest(SCRIPTS_URL + "updateroominfo.php");
         request.method = URLRequestMethod.POST;
         randomShit = Math.floor(Math.random() * 10000) + 1;
         variables = new URLVariables();
         variables.addressstring = this.myPeerID;
         variables.basePasswordString = basePasswordString;
         variables.hiddenstring = _hidden;
         variables.passwordstring = _password;
         variables.maxplayersstring = _maxPlayers;
         variables.taskstring = 4;
         variables.ignore = randomShit;
         request.data = variables;
         loader = new URLLoader(request);
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         loader.load(request);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      public function updateRoomPlayerCount() : void
      {
         var variables:URLVariables;
         var request:URLRequest = null;
         var loader:URLLoader = null;
         var handleLoaderError:Function = null;
         var onComplete:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(request);
         };
         onComplete = function(param1:Event):void
         {
         };
         var howManyPlayers:Number = 0;
         var j:* = 0;
         while(j < GameSession.players.length)
         {
            if(Boolean(GameSession.players[j]) && GameSession.players[j].userName != "serverhost")
            {
               howManyPlayers++;
            }
            j++;
         }
         request = new URLRequest(SCRIPTS_URL + "updateroominfo.php");
         request.method = URLRequestMethod.POST;
         variables = new URLVariables();
         variables.randomshit = String(Math.random() * 10000);
         variables.addressstring = this.myPeerID;
         variables.howmanyplayers = howManyPlayers;
         variables.basePasswordString = basePasswordString;
         variables.taskstring = 3;
         request.data = variables;
         loader = new URLLoader(request);
         loader.addEventListener(Event.COMPLETE,onComplete);
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         loader.load(request);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      public function updateRoomGameMode(param1:Boolean, param2:Boolean, param3:String) : *
      {
         var variables:URLVariables;
         var request:URLRequest = null;
         var loader:URLLoader = null;
         var handleLoaderError:Function = null;
         var onComplete:Function = null;
         var pvp:Boolean = param1;
         var edit:Boolean = param2;
         var gamemode:String = param3;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(request);
         };
         onComplete = function(param1:Event):void
         {
         };
         request = new URLRequest(SCRIPTS_URL + "updateroominfo.php");
         request.method = URLRequestMethod.POST;
         variables = new URLVariables();
         variables.randomshit = String(Math.random() * 10000);
         variables.addressstring = this.myPeerID;
         variables.basePasswordString = basePasswordString;
         variables.pvpon = Number(pvp);
         variables.editon = Number(edit);
         variables.gamemode = gamemode;
         variables.taskstring = 5;
         request.data = variables;
         loader = new URLLoader(request);
         loader.addEventListener(Event.COMPLETE,onComplete);
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         loader.load(request);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      public function removeRoomFromDatabase() : void
      {
         var variables:URLVariables;
         var roomToRemove:String = null;
         var request:URLRequest = null;
         var loaderremove:URLLoader = null;
         var handleLoaderError:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loaderremove.load(request);
         };
         roomToRemove = this.myPeerID;
         var randomShit1:Number = getTimer();
         var randomShit2:Number = Math.floor(Math.random() * 1000) + 1;
         var randomShit3:Number = randomShit1 * randomShit2;
         request = new URLRequest(SCRIPTS_URL + "updateroominfo.php");
         request.method = URLRequestMethod.POST;
         variables = new URLVariables();
         variables.addressstring = roomToRemove;
         variables.basePasswordString = basePasswordString;
         variables.taskstring = 2;
         variables.ignore = randomShit3;
         request.data = variables;
         loaderremove = new URLLoader(request);
         loaderremove.dataFormat = URLLoaderDataFormat.VARIABLES;
         loaderremove.load(request);
         loaderremove.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      public function cleanUpRecvStreams() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.recvStreams.length)
         {
            if(this.recvStreams[_loc1_])
            {
               this.recvStreams[_loc1_].removeEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
               this.recvStreams[_loc1_].close();
               this.recvStreams[_loc1_] = null;
            }
            _loc1_++;
         }
      }
      
      public function destroy() : *
      {
         var _loc2_:String = null;
         this.netConnection.close();
         this.netConnection.removeEventListener(NetStatusEvent.NET_STATUS,this.onNetConnectionStatus);
         if(this.sendStream)
         {
            this.sendStream.removeEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
            this.sendStream.close();
         }
         var _loc1_:* = 0;
         while(_loc1_ < this.recvStreams.length)
         {
            if(this.recvStreams[_loc1_])
            {
               this.recvStreams[_loc1_].removeEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
               this.recvStreams[_loc1_].close();
               this.recvStreams[_loc1_] = null;
            }
            _loc1_++;
         }
         for(_loc2_ in this.individualSendStreams)
         {
            this.individualSendStreams[_loc2_].removeEventListener(NetStatusEvent.NET_STATUS,this.onNetStreamStatus);
            this.individualSendStreams[_loc2_].close();
            this.individualSendStreams[_loc2_] = null;
         }
         this.individualSendStreams = null;
         this.recvStreams = null;
         this.sendStream = null;
         this.netConnection = null;
         this._clientObject = null;
         this.roomSettings = null;
         clearInterval(this.connectionTimeoutInterval);
         clearInterval(this.continueRoomInterval);
         this.connectionTimeoutInterval = null;
         SoundManager.stopConnectingLoop();
      }
   }
}

