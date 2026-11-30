// Readable reference copy - original obfuscated name: §_-S2§
package
{
   import caurina_transitions.Tweener;
   import gamemodes.*;
   import levels.*;
   import gameutils.LiveInstanceChecker;
   import dialogs.MessageBox;
   import network.*;
   import boots.*;
   import events.*;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   import flash.utils.getDefinitionByName;
   import flash.utils.setInterval;
   import weapons.*;
   
   public class GameSession extends Sprite
   {
      
      public static var players:Array;
      
      public static var networkEngine:NetworkEngine;
      
      public static var world:GameWorld;
      
      public static var localPlayerIndex:Number;
      
      public static var bottomBar:BottomBar;
      
      public static var chatCommands:ChatCommands;
      
      public var currentWorld:GameWorld;
      
      private var inputController:LocalInputController;
      
      private var lostConnectionDialog:MessageBox;
      
      private var startLevelName:String;
      
      private var _levelDataRaw:LevelDataRaw;
      
      private var pingManager:PingManager;
      
      private var isWorldReady:Boolean;
      
      private var gameModeWindow:GameModeSelectPanel;
      
      private var levelVault:LevelVault;
      
      private var bannedMachineKeys:Array;
      
      private var bannedUserNames:Array;
      
      private var allFinishedFrame:Number;
      
      public function GameSession(param1:String, param2:String, param3:String, param4:Number, param5:String, param6:LevelDataRaw = null)
      {
         var chatTweenFinished:Function = null;
         var destination:String = param1;
         var roomName:String = param2;
         var password:String = param3;
         var maxPlayers:Number = param4;
         var levelName:String = param5;
         var levelDataRaw:LevelDataRaw = param6;
         super();
         chatTweenFinished = function():*
         {
            bottomBar.showMainMenuButton();
         };
         this.startLevelName = levelName;
         if(levelDataRaw)
         {
            this._levelDataRaw = levelDataRaw;
         }
         networkEngine = new NetworkEngine(this,roomName,password,maxPlayers);
         networkEngine.addEventListener(RoomCreatedEvent.ROOM_CREATED,this.roomCreated);
         networkEngine.addEventListener(PlayerDisconnectedEvent.PLAYER_DISCONNECTED,this.onPlayerDisconnected);
         networkEngine.addEventListener(HostDisconnectedEvent.HOST_DISCONNECTED,this.onHostDisconnected);
         networkEngine.addEventListener("connectionTimeout",this.onConnectionTimeout);
         networkEngine.addEventListener("connectionEstablished",this.onConnectionEstablished);
         networkEngine.addEventListener("hostRefusedConnection",this.onConnectionRefused);
         if(!destination)
         {
            networkEngine.startConnection(null);
         }
         else
         {
            networkEngine.startConnection(destination);
         }
         players = new Array();
         if(destination)
         {
            bottomBar = new BottomBar(false);
         }
         else
         {
            bottomBar = new BottomBar(true);
            bottomBar.addEventListener("pvpClicked",this.onRoomSettingButton);
            bottomBar.addEventListener("editClicked",this.onRoomSettingButton);
            bottomBar.addEventListener("terrainClicked",this.onRoomSettingButton);
            bottomBar.addEventListener("modeClicked",this.onRoomSettingButton);
         }
         addChild(bottomBar);
         bottomBar.x = 0;
         bottomBar.y = 600;
         Tweener.addTween(bottomBar,{
            "y":500,
            "time":0.3,
            "transition":"easeInOutSine",
            "onComplete":chatTweenFinished
         });
         this.pingManager = new PingManager();
         this.isWorldReady = false;
         chatCommands = new ChatCommands(this);
         chatCommands.addEventListener("openVault",this.openVault);
         chatCommands.addEventListener(KickButtonEvent.KICK_CLICKED,this.onKickPlayer);
         this.tabChildren = false;
         this.bannedUserNames = new Array();
         this.bannedMachineKeys = new Array();
      }
      
      public static function applyItemPurchase(param1:Number, param2:Class) : *
      {
         var _loc3_:Number = Number(param2.$matchCurrencyCost);
         players[param1].matchCurrency -= _loc3_;
         if(param2.$type == "weapon")
         {
            if(players[param1].weaponArray[0] == WD_NoWeapon)
            {
               players[param1].weaponArray[0] = param2;
               if(world.championArray[param1])
               {
                  world.championArray[param1].replaceWeaponInSlot(0,param2);
               }
            }
            else
            {
               players[param1].weaponArray[1] = param2;
               if(world.championArray[param1])
               {
                  world.championArray[param1].replaceWeaponInSlot(1,param2);
               }
            }
         }
         else if(param2.$type == "jetpack")
         {
            players[param1].jetpack = param2;
            if(world.championArray[param1])
            {
               world.championArray[param1].replaceJetpack(param2);
            }
         }
         else if(param2.$type == "boots")
         {
            players[param1].boots = param2;
            if(world.championArray[param1])
            {
               world.championArray[param1].replaceBoots(param2);
            }
         }
      }
      
      public static function applyItemSale(param1:Number, param2:String) : *
      {
         var _loc5_:Number = NaN;
         var _loc3_:Class = getDefinitionByName(param2) as Class;
         var _loc4_:Number = Math.round(_loc3_.$matchCurrencyCost * GunGameMain.sellRefundRatio);
         players[param1].matchCurrency += _loc4_;
         if(_loc3_.$type == "weapon")
         {
            if(players[param1].weaponArray[0] == _loc3_)
            {
               _loc5_ = 0;
            }
            else
            {
               _loc5_ = 1;
            }
            players[param1].weaponArray[_loc5_] = WD_NoWeapon;
            if(world.championArray[param1])
            {
               world.championArray[param1].replaceWeaponInSlot(_loc5_,WD_NoWeapon);
            }
         }
         else if(_loc3_.$type == "jetpack")
         {
            players[param1].jetpack = JetpackNone;
            if(world.championArray[param1])
            {
               world.championArray[param1].replaceJetpack(JetpackNone);
            }
         }
         else if(_loc3_.$type == "boots")
         {
            players[param1].boots = TD_None;
            if(world.championArray[param1])
            {
               world.championArray[param1].replaceBoots(TD_None);
            }
         }
      }
      
      public static function resetAllReadyFlags() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < GameSession.players.length)
         {
            if(GameSession.players[_loc1_])
            {
               GameSession.players[_loc1_].ready = false;
            }
            _loc1_++;
         }
      }
      
      public static function resetTeams() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < GameSession.players.length)
         {
            if(GameSession.players[_loc1_])
            {
               GameSession.players[_loc1_].team = 0;
            }
            _loc1_++;
         }
      }
      
      public static function resetScores(param1:Number = 0) : *
      {
         var _loc2_:* = 0;
         while(_loc2_ < GameSession.players.length)
         {
            if(GameSession.players[_loc2_])
            {
               GameSession.players[_loc2_].score = param1;
               GameSession.players[_loc2_].deaths = 0;
            }
            _loc2_++;
         }
      }
      
      public function startCopyLogSpam() : *
      {
         setInterval(this.sendCopyLog,50);
      }
      
      private function sendCopyLog() : *
      {
         networkEngine.sendStream.send("copyLog");
      }
      
      public function recvMessageDoNothing() : *
      {
      }
      
      public function sendDoNothingMessage() : *
      {
         networkEngine.sendStream.send("recvMessageDoNothing");
      }
      
      private function roomCreated(param1:RoomCreatedEvent) : *
      {
         var _loc3_:GameControllerMatchData = null;
         localPlayerIndex = 0;
         var _loc2_:PlayerData = new PlayerData();
         _loc2_.userName = GunGameMain.localPlayerAccount.userName;
         _loc2_.ping = 0;
         _loc2_.peerID = param1.hostPeerID;
         _loc2_.playerInputs = new PlayerInputs();
         _loc2_.matchCurrency = 300;
         _loc2_.weaponArray = [WD_P1,WD_NoWeapon];
         _loc2_.jetpack = JetpackTutorial;
         _loc2_.boots = TD_None;
         _loc2_.canEdit = 1;
         _loc2_.playerStats = GunGameMain.localPlayerAccount.playerStats;
         _loc2_.liveKey = LiveInstanceChecker.localLiveKey;
         _loc2_.machineKey = LiveInstanceChecker.localMachineKey;
         _loc2_.countryCode = GunGameMain.nearCountry;
         players[0] = _loc2_;
         this.inputController = new LocalInputController(localPlayerIndex);
         addChild(this.inputController);
         if(this.startLevelName == "Tutorial")
         {
            _loc2_.matchCurrency = 5000;
            _loc2_.weaponArray = [WD_UMP,WD_NoWeapon];
            _loc3_ = new GameControllerMatchData();
            _loc3_.controllerClass = GameControllerTutorial;
            _loc3_.scores = new Array();
            _loc3_.timeRemaining = 200;
            _loc3_.scoreLimit = 10;
            world = new GameWorld(new LevelData(BuiltInLevels.getLevelByName(this.startLevelName)),_loc3_,true,false);
            dispatchEvent(new Event("createdTutorialSuccessfully"));
         }
         else
         {
            _loc3_ = new GameControllerMatchData();
            _loc3_.controllerClass = GameController;
            _loc3_.scores = new Array();
            _loc3_.timeRemaining = 200;
            _loc3_.scoreLimit = 2;
            _loc3_.active = false;
            _loc3_.startingMatchCurrency = 300;
            if(this.startLevelName == "custom6969")
            {
               world = new GameWorld(new LevelData(this._levelDataRaw),_loc3_,false,true);
               this._levelDataRaw = null;
            }
            else
            {
               world = new GameWorld(new LevelData(BuiltInLevels.getLevelByName(this.startLevelName)),_loc3_,false,true);
            }
            GunGameMain.musicManager.changeToSad();
            GunGameMain.statTracker.trackNUP(7);
            GunGameMain.statTracker.trackMilestone("Created multiplayer game");
            dispatchEvent(new Event("createdRoomSuccessfully"));
         }
         world.gameController.spawnInitialFlags();
         this.currentWorld = world;
         addChild(world);
         world.addEventListener(EditorToggleEvent.EDITOR_OPENED,this.onEditorToggled);
         world.addEventListener(EditorToggleEvent.EDITOR_CLOSED,this.onEditorToggled);
         world.addEventListener(KickButtonEvent.KICK_CLICKED,this.onKickPlayer);
         if(this.startLevelName == "Tutorial")
         {
            world.spawnChampion(0,0,new Point(6528,6784),true);
            this.spawnTutorialTargets();
         }
         setChildIndex(bottomBar,this.numChildren - 1);
         this.pingManager.startPinging();
         this.isWorldReady = true;
         this.allFinishedFrame = PhysicsTicker.frameCount + 5;
         addEventListener(Event.ENTER_FRAME,this.onEnterFrameWaitAllFinished);
      }
      
      private function onEnterFrameWaitAllFinished(param1:Event) : *
      {
         if(PhysicsTicker.frameCount == this.allFinishedFrame)
         {
            removeEventListener(Event.ENTER_FRAME,this.onEnterFrameWaitAllFinished);
            dispatchEvent(new Event("allfinished",true));
         }
      }
      
      private function spawnTutorialTargets() : *
      {
         var _loc1_:PlayerData = null;
         var _loc2_:Number = NaN;
         _loc1_ = new PlayerData();
         _loc1_.peerID = "abcdefg";
         _loc1_.userName = "YOLO_swag.420";
         _loc1_.ping = 0;
         _loc1_.playerInputs = new PlayerInputs();
         _loc1_.weaponArray = [WD_NoWeapon,WD_NoWeapon];
         _loc1_.jetpack = JetpackNone;
         _loc1_.boots = TD_None;
         _loc1_.playerStats = new PlayerStats();
         _loc2_ = 1;
         players[1] = _loc1_;
         world.spawnChampion(1,0,new Point(7178,6752));
         _loc1_ = new PlayerData();
         _loc1_.peerID = "abcdefg";
         _loc1_.userName = "Stefanoo";
         _loc1_.ping = 0;
         _loc1_.playerInputs = new PlayerInputs();
         _loc1_.weaponArray = [WD_NoWeapon,WD_NoWeapon];
         _loc1_.jetpack = JetpackNone;
         _loc1_.boots = TD_None;
         _loc1_.playerStats = new PlayerStats();
         _loc2_ = 2;
         players[2] = _loc1_;
         world.spawnChampion(2,1,new Point(10570,6496));
         _loc1_ = new PlayerData();
         _loc1_.peerID = "abcdefg";
         _loc1_.userName = "DeChristian";
         _loc1_.ping = 0;
         _loc1_.playerInputs = new PlayerInputs();
         _loc1_.weaponArray = [WD_NoWeapon,WD_NoWeapon];
         _loc1_.jetpack = JetpackNone;
         _loc1_.boots = TD_None;
         _loc1_.playerStats = new PlayerStats();
         _loc2_ = 3;
         players[3] = _loc1_;
         world.spawnChampion(3,2,new Point(10634,6400));
         _loc1_ = new PlayerData();
         _loc1_.peerID = "abcdefg";
         _loc1_.userName = "DaeJong";
         _loc1_.ping = 0;
         _loc1_.playerInputs = new PlayerInputs();
         _loc1_.weaponArray = [WD_NoWeapon,WD_NoWeapon];
         _loc1_.jetpack = JetpackNone;
         _loc1_.boots = TD_None;
         _loc1_.playerStats = new PlayerStats();
         _loc2_ = 4;
         players[4] = _loc1_;
         world.spawnChampion(4,0,new Point(10826,6464));
         _loc1_ = new PlayerData();
         _loc1_.peerID = "abcdefg";
         _loc1_.userName = "ArdI";
         _loc1_.ping = 0;
         _loc1_.playerInputs = new PlayerInputs();
         _loc1_.weaponArray = [WD_NoWeapon,WD_NoWeapon];
         _loc1_.jetpack = JetpackNone;
         _loc1_.boots = TD_None;
         _loc1_.playerStats = new PlayerStats();
         _loc2_ = 5;
         players[5] = _loc1_;
         world.spawnChampion(5,1,new Point(11082,6400));
         _loc1_ = new PlayerData();
         _loc1_.peerID = "abcdefg";
         _loc1_.userName = "undeRcontroL";
         _loc1_.ping = 0;
         _loc1_.playerInputs = new PlayerInputs();
         _loc1_.weaponArray = [WD_NoWeapon,WD_NoWeapon];
         _loc1_.jetpack = JetpackNone;
         _loc1_.boots = TD_None;
         _loc1_.playerStats = new PlayerStats();
         _loc2_ = 6;
         players[6] = _loc1_;
         world.spawnChampion(6,2,new Point(11433,6464));
      }
      
      private function acceptVerifiedPlayer(param1:String, param2:String, param3:PlayerStats, param4:String, param5:String, param6:String) : *
      {
         var _loc7_:LevelDataRaw = world.levelData.rawLevelData;
         var _loc8_:ByteArray = ChazTools.levelDataRawToByteArray(_loc7_);
         var _loc9_:Array = this.collectChampionFullStates();
         var _loc10_:JukeBoxData = bottomBar.jukeboxState;
         var _loc11_:GameControllerMatchData = world.gameController.matchData;
         var _loc12_:PlayerData = new PlayerData();
         _loc12_.peerID = param2;
         _loc12_.userName = param1;
         _loc12_.ping = 150;
         _loc12_.matchCurrency = _loc11_.startingMatchCurrency;
         _loc12_.weaponArray = [WD_P1,WD_NoWeapon];
         _loc12_.jetpack = JetpackTutorial;
         _loc12_.boots = TD_None;
         _loc12_.canEdit = 0;
         _loc12_.playerStats = param3;
         _loc12_.playerInputs = new PlayerInputs();
         _loc12_.liveKey = param4;
         _loc12_.machineKey = param5;
         _loc12_.score = world.gameController.initialPlayerScore;
         _loc12_.countryCode = param6;
         var _loc13_:Number = this.findFreePlayerIndex();
         players[_loc13_] = _loc12_;
         networkEngine.sendStream.send("connectedToHost",param2,_loc13_,param1,param3,players,param6,null,_loc9_,_loc10_,world.editEnabled,world.pvpEnabled,world.terrainDamageEnabled,world.teams,_loc11_,world.blockRespawnTime,world.blockDamageMultiplier,world.spriteSheetChampions);
         networkEngine.individualSendStreams["individual" + param2].send("connectedToHost",param2,_loc13_,param1,param3,players,param6,_loc8_,_loc9_,_loc10_,world.editEnabled,world.pvpEnabled,world.terrainDamageEnabled,world.teams,_loc11_,world.blockRespawnTime,world.blockDamageMultiplier,world.spriteSheetChampions);
         networkEngine.closeIndividualSendStream("individual" + param2);
         bottomBar.showPlayerJoinedMessage(param1);
      }
      
      public function connectedToHost(param1:String, param2:Number, param3:String, param4:PlayerStats, param5:Array, param6:String, param7:ByteArray, param8:Array, param9:JukeBoxData, param10:Boolean, param11:Boolean, param12:Boolean, param13:Boolean, param14:GameControllerMatchData, param15:Number, param16:Number, param17:Boolean = false) : *
      {
         var _loc18_:PlayerData = null;
         if(param1 == networkEngine.myPeerID)
         {
            if(param7)
            {
               this.isWorldReady = true;
               localPlayerIndex = param2;
               players = param5;
               players[param2].playerStats = GunGameMain.localPlayerAccount.playerStats;
               this.inputController = new LocalInputController(localPlayerIndex);
               addChild(this.inputController);
               world = new GameWorld(new LevelData(ChazTools.byteArrayToLevelDataRaw(param7)),param14,false,false,param17);
               this.currentWorld = world;
               addChild(world);
               world.spawnMultipleChampions(param8);
               world.addEventListener(EditorToggleEvent.EDITOR_OPENED,this.onEditorToggled);
               world.addEventListener(EditorToggleEvent.EDITOR_CLOSED,this.onEditorToggled);
               setChildIndex(bottomBar,this.numChildren - 1);
               bottomBar.jukeboxState = param9;
               this.recvEditToggle(param10);
               this.recvPvpToggle(param11,param13);
               this.recvTerrainDamageToggle(param12,param15,param16);
               dispatchEvent(new Event("joinedRoomSuccessfully"));
               GunGameMain.statTracker.trackMilestone("Joined multiplayer game");
               GunGameMain.musicManager.changeToElectronic();
               this.allFinishedFrame = PhysicsTicker.frameCount + 5;
               addEventListener(Event.ENTER_FRAME,this.onEnterFrameWaitAllFinished);
            }
         }
         else
         {
            _loc18_ = new PlayerData();
            _loc18_.peerID = param1;
            _loc18_.userName = param3;
            _loc18_.ping = 0;
            _loc18_.matchCurrency = param14.startingMatchCurrency;
            _loc18_.weaponArray = [WD_P1,WD_NoWeapon];
            _loc18_.jetpack = JetpackTutorial;
            _loc18_.boots = TD_None;
            _loc18_.canEdit = 0;
            _loc18_.playerStats = param4;
            _loc18_.playerInputs = new PlayerInputs();
            _loc18_.score = world.gameController.initialPlayerScore;
            _loc18_.countryCode = param6;
            players[param2] = _loc18_;
            bottomBar.showPlayerJoinedMessage(param3);
         }
      }
      
      private function onPlayerDisconnected(param1:PlayerDisconnectedEvent) : *
      {
         this.handlePlayerLeft(param1.id);
         networkEngine.sendStream.send("handlePlayerLeft",param1.id);
         networkEngine.updateRoomPlayerCount();
      }
      
      public function handlePlayerLeft(param1:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.championLeft(param1);
         bottomBar.showPlayerLeftMessage(players[param1].userName);
         players[param1] = null;
      }
      
      private function onHostDisconnected(param1:HostDisconnectedEvent) : *
      {
         this.lostConnectionDialog = new MessageBox("Lost Connection","Lost connection to host","Ok",false);
         addChild(this.lostConnectionDialog);
         this.lostConnectionDialog.x = stage.stageWidth / 2 - this.lostConnectionDialog.width / 2 + 50;
         this.lostConnectionDialog.y = stage.stageHeight / 2 - this.lostConnectionDialog.width / 2;
         this.lostConnectionDialog.addEventListener("buttonClicked",this.onLostConnectionDialogClosed);
         this.lostConnectionDialog.alpha = 0;
         Tweener.addTween(this.lostConnectionDialog,{
            "alpha":1,
            "x":stage.stageWidth / 2 - this.lostConnectionDialog.width / 2,
            "time":0.4,
            "transition":"easeInOutBack"
         });
      }
      
      private function onLostConnectionDialogClosed(param1:Event) : *
      {
         var tweenComplete:Function = null;
         var e:Event = param1;
         tweenComplete = function():*
         {
            lostConnectionDialog.removeEventListener("buttonClicked",onLostConnectionDialogClosed);
            removeChild(lostConnectionDialog);
            lostConnectionDialog = null;
         };
         Tweener.addTween(this.lostConnectionDialog,{
            "alpha":0,
            "x":this.lostConnectionDialog.x - 50,
            "time":0.4,
            "transition":"easeInOutBack",
            "onComplete":tweenComplete
         });
      }
      
      private function onConnectionTimeout(param1:Event) : *
      {
         dispatchEvent(new Event("connectionTimeout"));
      }
      
      private function onConnectionEstablished(param1:Event) : *
      {
         dispatchEvent(new Event("connectionEstablished"));
      }
      
      private function onConnectionRefused(param1:Event) : *
      {
         dispatchEvent(new Event("connectionRefused"));
      }
      
      private function findFreePlayerIndex() : Number
      {
         var _loc1_:* = 0;
         while(_loc1_ < players.length)
         {
            if(!players[_loc1_])
            {
               return _loc1_;
            }
            _loc1_++;
         }
         return _loc1_;
      }
      
      private function collectChampionFullStates() : Array
      {
         var _loc1_:Array = new Array();
         var _loc2_:* = 0;
         while(_loc2_ < world.championArray.length)
         {
            if(world.championArray[_loc2_])
            {
               _loc1_[_loc2_] = world.championArray[_loc2_].fullState;
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function hostRequestsUsername(param1:*) : *
      {
         if(networkEngine.myPeerID == param1)
         {
            this.sendVerifyName();
         }
      }
      
      public function recvPrivateStreamID(param1:*) : *
      {
         if(networkEngine.myPeerID == param1)
         {
            networkEngine.listenToIndividualStream(param1);
         }
      }
      
      private function sendVerifyName() : *
      {
         networkEngine.sendStream.send("verifyName",GunGameMain.localPlayerAccount.userName,networkEngine.myPeerID,GunGameMain.localPlayerAccount.playerStats,LiveInstanceChecker.localLiveKey,LiveInstanceChecker.localMachineKey,GunGameMain.nearCountry);
      }
      
      public function verifyName(param1:String, param2:String, param3:PlayerStats, param4:String, param5:String, param6:String) : *
      {
         var _loc7_:Boolean = true;
         var _loc8_:* = 0;
         while(_loc8_ < this.bannedUserNames.length)
         {
            if(this.bannedUserNames[_loc8_] == param1)
            {
               _loc7_ = false;
               break;
            }
            if(this.bannedMachineKeys[_loc8_] == param5)
            {
               _loc7_ = false;
               break;
            }
            _loc8_++;
         }
         if(!_loc7_)
         {
            GameSession.networkEngine.sendStream.send("denyConnection",param2);
         }
         else
         {
            this.acceptVerifiedPlayer(param1,param2,param3,param4,param5,param6);
            networkEngine.updateRoomPlayerCount();
         }
      }
      
      public function denyConnection(param1:String) : *
      {
         if(param1 == networkEngine.myPeerID)
         {
            dispatchEvent(new Event("hostEnforcesBan"));
         }
      }
      
      public function recvChampionActions(param1:Number, param2:ChampionActionData) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         if(param1 != localPlayerIndex)
         {
            players[param1].playerInputs.upPressed = param2.upPressed;
            players[param1].playerInputs.downPressed = param2.downPressed;
            players[param1].playerInputs.leftPressed = param2.leftPressed;
            players[param1].playerInputs.rightPressed = param2.rightPressed;
            players[param1].playerInputs.mousePosition.x = param2.aimMouseX;
            players[param1].playerInputs.mousePosition.y = param2.aimMouseY;
            if(world.championArray[param1])
            {
               world.championArray[param1].recvActions(param2);
            }
            if(param2.fireStart)
            {
               players[param1].playerInputs.firePressed = true;
               if(Boolean(world.championArray[param1]) && world.championArray[param1].weapon.continuous == false)
               {
                  world.fireFromActionData(param1,param2);
               }
            }
            if(param2.fireReleased || Boolean(world.championArray[param1]) && Boolean(world.championArray[param1].weapon.continuous == false))
            {
               players[param1].playerInputs.firePressed = false;
            }
         }
         if(localPlayerIndex == 0)
         {
            networkEngine.sendStream.send("recvChampionActions",param1,param2);
         }
      }
      
      public function recvChampionHit(param1:ChampionHitData) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.recvChampionHit(param1);
      }
      
      public function recvChampionEnvironmentDamage(param1:ChampionEnvironmentDamageData) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.applyEnvironmentDamage(param1);
      }
      
      public function recvSignpostEdit(param1:Number, param2:Number, param3:String) : *
      {
         world.setSignpostText(new Point(param1,param2),param3);
         if(localPlayerIndex == 0)
         {
            networkEngine.sendStream.send("recvSignpostEdit",param1,param2,param3);
         }
      }
      
      private function onEditorToggled(param1:EditorToggleEvent) : *
      {
         if(param1.type == EditorToggleEvent.EDITOR_OPENED)
         {
            this.inputController.disableFireInput();
         }
         if(param1.type == EditorToggleEvent.EDITOR_CLOSED)
         {
            this.inputController.enableFireInput();
         }
      }
      
      private function onKickPlayer(param1:KickButtonEvent) : *
      {
         this.bannedMachineKeys.push(players[param1.targetUserID].machineKey);
         if(players[param1.targetUserID].userName != "Bob (guest)")
         {
            this.bannedUserNames.push(players[param1.targetUserID].userName);
         }
         else
         {
            this.bannedUserNames.push("justsothatthetwoarraysstaythesamelength");
         }
         GameSession.networkEngine.sendStream.send("recvKickPlayer",param1.targetUserID);
      }
      
      public function recvKickPlayer(param1:Number) : *
      {
         if(localPlayerIndex == param1)
         {
            dispatchEvent(new Event("beenKicked"));
         }
      }
      
      public function recvLevelEdit(param1:*, param2:String, param3:Boolean, param4:int, param5:int, param6:int) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         if(param1 != localPlayerIndex)
         {
            world.applyLevelEdit(param2,param3,param4,param5,param6);
         }
         if(localPlayerIndex == 0)
         {
            GameSession.networkEngine.sendStream.send("recvLevelEdit",param1,param2,param3,param4,param5,param6);
         }
      }
      
      public function recvHostProcessChatMessage(param1:Number, param2:String) : *
      {
         bottomBar.hostProcessChatMessage(param1,param2);
      }
      
      public function recvChatMessageClient(param1:Number, param2:String) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         bottomBar.displayChatMessage(param1,param2);
      }
      
      public function showChatSystemMessage(param1:String) : *
      {
         bottomBar.addSystemMessage(param1);
      }
      
      public function onRoomSettingButton(param1:Event) : *
      {
         var _loc2_:Boolean = false;
         var _loc3_:Boolean = false;
         if(!this.isWorldReady)
         {
            return;
         }
         if(world)
         {
            if(param1.type == "pvpClicked")
            {
               if(!world.pvpEnabled)
               {
                  _loc2_ = true;
                  _loc3_ = false;
               }
               else if(world.pvpEnabled && !world.teams)
               {
                  _loc2_ = true;
                  _loc3_ = true;
               }
               else if(world.pvpEnabled && world.teams)
               {
                  _loc2_ = false;
                  _loc3_ = true;
               }
               this.recvPvpToggle(_loc2_,_loc3_);
               networkEngine.sendStream.send("recvPvpToggle",_loc2_,_loc3_);
               networkEngine.updateRoomGameMode(world.pvpEnabled,world.editEnabled,world.gameModeDescription);
            }
            else if(param1.type == "editClicked")
            {
               this.recvEditToggle(!world.editEnabled);
               networkEngine.sendStream.send("recvEditToggle",world.editEnabled);
               networkEngine.updateRoomGameMode(world.pvpEnabled,world.editEnabled,world.gameModeDescription);
            }
            else if(param1.type == "terrainClicked")
            {
               this.recvTerrainDamageToggle(!world.terrainDamageEnabled);
               networkEngine.sendStream.send("recvTerrainDamageToggle",world.terrainDamageEnabled);
            }
            else if(param1.type == "modeClicked")
            {
               this.openGameModeWindow();
            }
         }
      }
      
      public function recvPvpToggle(param1:Boolean, param2:Boolean) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.pvpEnabled = param1;
         world.teams = param2;
         if(world.pvpEnabled)
         {
            if(param2)
            {
               bottomBar.pvpToggle.updateText("PVP On: Teams");
            }
            else
            {
               bottomBar.pvpToggle.updateText("PVP On: FFA");
            }
            bottomBar.pvpToggle.setToggleOn(true);
         }
         else
         {
            bottomBar.pvpToggle.updateText("PVP Off");
            bottomBar.pvpToggle.setToggleOn(false);
         }
         world.gameController.refreshTeamSelection();
      }
      
      public function recvEditToggle(param1:Boolean) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.editEnabled = param1;
         if(Boolean(world.levelEditor) && players[localPlayerIndex].canEdit != 1)
         {
            world.closeLevelEditor();
         }
         this.updateEditButton();
         if(Boolean(world.gameLayers.signpostLayer.currentSignpostBubble) && world.gameLayers.signpostLayer.currentSignpostBubble.isEditingText)
         {
            world.gameLayers.signpostLayer.currentSignpostBubble.endSignpostEdit();
         }
      }
      
      public function updateEditButton() : *
      {
         if((world.editEnabled && players[localPlayerIndex].canEdit != 2 || players[localPlayerIndex].canEdit == 1 && localPlayerIndex != 0) && !world.gameController.areRoomSettingsLocked)
         {
            bottomBar.editToggle.updateText("Edit On");
            bottomBar.editToggle.setToggleOn(true);
         }
         else
         {
            bottomBar.editToggle.updateText("Edit Off");
            bottomBar.editToggle.setToggleOn(false);
         }
      }
      
      public function recvTerrainDamageToggle(param1:Boolean, param2:Number = -1, param3:Number = -1) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.terrainDamageEnabled = param1;
         if(world.terrainDamageEnabled)
         {
            bottomBar.terrainDamageToggle.updateText("Terrain Dmg On");
            bottomBar.terrainDamageToggle.setToggleOn(true);
         }
         else
         {
            bottomBar.terrainDamageToggle.updateText("Terrain Dmg Off");
            bottomBar.terrainDamageToggle.setToggleOn(false);
         }
         if(param2 != -1)
         {
            world.blockRespawnTime = param2;
         }
         if(param3 != -1)
         {
            world.blockDamageMultiplier = param3;
         }
      }
      
      public function recvRespawn(param1:Number, param2:Number, param3:Number, param4:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.recvRespawn(param1,param2,param3,param4);
      }
      
      public function recvPing(param1:Array, param2:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         this.pingManager.recvPing(param1,param2);
      }
      
      public function recvPong(param1:Number, param2:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         this.pingManager.recvPong(param1,param2);
      }
      
      public function recvSpawnRequest(param1:Number, param2:Number, param3:Number, param4:Number) : *
      {
         world.gameController.recvSpawnRequest(param1,param2,param3,param4);
      }
      
      public function recvDropFlagToPosition(param1:Number, param2:Object) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.gameController.dropFlagToPosition(param1,new Point(param2.x,param2.y));
      }
      
      public function recvCaptureComplete(param1:Number, param2:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.gameController.captureComplete(param1,param2);
      }
      
      public function recvReturnFlag(param1:Number, param2:String) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.gameController.returnFlag(param1,param2);
      }
      
      public function recvGiveFlagToChampion(param1:Number, param2:Number, param3:String) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.gameController.giveFlagToChampion(param1,param2,param3);
      }
      
      public function recvJukeBoxSong(param1:String) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         bottomBar.recvJukeBoxSong(param1);
      }
      
      public function recvStopSong() : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         bottomBar.recvStopSong();
      }
      
      public function recvToggleLoop(param1:Boolean) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         bottomBar.recvToggleLoop(param1);
      }
      
      public function recvAreaHitData(param1:AreaHitData) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.recvAreaHitData(param1);
      }
      
      public function recvItemBuyRequest(param1:Number, param2:String) : *
      {
         var _loc3_:Class = getDefinitionByName(param2) as Class;
         var _loc4_:Boolean = this.canAffordItem(param1,_loc3_);
         if(_loc4_)
         {
            applyItemPurchase(param1,_loc3_);
            networkEngine.sendStream.send("recvBuyItemComplete",param1,param2);
         }
         else
         {
            networkEngine.sendStream.send("recvBuyItemFailed",param1,param2);
         }
      }
      
      public function recvBuyItemComplete(param1:Number, param2:String) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         var _loc3_:Class = getDefinitionByName(param2) as Class;
         if(param1 != localPlayerIndex)
         {
            applyItemPurchase(param1,_loc3_);
         }
      }
      
      public function canAffordItem(param1:Number, param2:Class) : Boolean
      {
         var _loc3_:Number = Number(param2.$matchCurrencyCost);
         if(players[param1].matchCurrency >= _loc3_)
         {
            return true;
         }
         return false;
      }
      
      public function recvBuyItemFailed(param1:Number, param2:String) : *
      {
         var _loc3_:Class = null;
         var _loc4_:* = undefined;
         if(!this.isWorldReady)
         {
            return;
         }
         if(localPlayerIndex == param1)
         {
            _loc3_ = getDefinitionByName(param2) as Class;
            if(_loc3_.$type == "weapon")
            {
               _loc4_ = 0;
               while(_loc4_ < players[localPlayerIndex].weaponArray.length)
               {
                  if(players[localPlayerIndex].weaponArray[_loc4_] == _loc3_)
                  {
                     players[localPlayerIndex].weaponArray[_loc4_] = WD_NoWeapon;
                     if(world.championArray[localPlayerIndex])
                     {
                        world.championArray[localPlayerIndex].replaceWeaponInSlot(_loc4_,WD_NoWeapon);
                     }
                     break;
                  }
                  _loc4_++;
               }
            }
            else if(_loc3_.$type == "jetpack")
            {
               players[localPlayerIndex].jetpack = JetpackNone;
            }
            else if(_loc3_.$type == "boots")
            {
               players[localPlayerIndex].boots = TD_None;
            }
            players[localPlayerIndex].matchCurrency += _loc3_.$matchCurrencyCost;
            if(world.purchaseWindow)
            {
               world.purchaseWindow.updateInventoryDisplay();
            }
         }
      }
      
      public function recvSellItemMatch(param1:Number, param2:String) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         if(param1 == localPlayerIndex)
         {
            return;
         }
         applyItemSale(param1,param2);
         if(localPlayerIndex == 0)
         {
            networkEngine.sendStream.send("recvSellItemMatch",param1,param2);
         }
      }
      
      public function recvBlockDestroyed(param1:Number, param2:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.blockDestroyed(param1,param2);
      }
      
      public function recvTeamChoice(param1:Number, param2:Number) : *
      {
         if(param1 != localPlayerIndex)
         {
            players[param1].team = param2;
         }
         if(localPlayerIndex == 0)
         {
            networkEngine.sendStream.send("recvTeamChoice",param1,param2);
         }
      }
      
      public function recvReadyChange(param1:Number, param2:Boolean) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         if(param1 != localPlayerIndex)
         {
            players[param1].ready = param2;
            if(localPlayerIndex == 0)
            {
               networkEngine.sendStream.send("recvReadyChange",param1,param2);
            }
         }
      }
      
      public function recvCountdownStart() : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.gameController.countdownRunning = true;
      }
      
      public function recvCountdownComplete() : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.gameController.recvCountdownComplete();
      }
      
      public function recvMatchStart() : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.gameController.startMatch();
      }
      
      public function recvChangeGameController(param1:GameControllerMatchData, param2:Boolean) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.changeGameController(param1,param2);
      }
      
      public function recvMatchComplete(param1:String) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.gameController.completeMatch(param1);
      }
      
      public function recvResetAfterMatchComplete() : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         world.gameController.resetAfterMatchComplete();
      }
      
      public function recvMakeRich(param1:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         players[param1].matchCurrency = 9999;
         if(localPlayerIndex == 0)
         {
            networkEngine.sendStream.send("recvMakeRich",param1);
         }
      }
      
      public function recvFps(param1:Number, param2:Number) : *
      {
      }
      
      public function recvSuicide(param1:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         if(world.championArray[param1])
         {
            world.applySuicide(param1);
         }
         if(localPlayerIndex == 0)
         {
            networkEngine.sendStream.send("recvSuicide",param1);
         }
      }
      
      public function recvUserEditPriviliges(param1:Number, param2:int) : *
      {
         var _loc3_:String = null;
         if(!this.isWorldReady)
         {
            return;
         }
         players[param1].canEdit = param2;
         if(Boolean(world.levelEditor) && Boolean(localPlayerIndex == param1) && param2 == 2)
         {
            world.closeLevelEditor();
         }
         if(param2 == 1)
         {
            _loc3_ = "*" + players[param1].userName + " now has special editing privileges!";
         }
         else if(param2 == 2)
         {
            _loc3_ = "*" + players[param1].userName + " can no longer edit!";
         }
         GameSession.bottomBar.addSystemMessage(_loc3_);
         if(param1 == localPlayerIndex)
         {
            this.updateEditButton();
         }
      }
      
      public function recvChangeLevel(param1:ByteArray) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         var _loc2_:LevelDataRaw = ChazTools.byteArrayToLevelDataRaw(param1);
         world.changeLevel(_loc2_);
      }
      
      public function recvPlayerNameChange(param1:Number, param2:String) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         var _loc3_:String = players[param1].userName;
         if(localPlayerIndex == 0)
         {
            GameSession.networkEngine.sendStream.send("recvPlayerNameChange",param1,param2);
         }
         players[param1].userName = param2;
         if(GameSession.world.championArray[param1])
         {
            GameSession.world.championArray[param1].changeName(param2);
         }
         bottomBar.addSystemMessage("*" + _loc3_ + " has registered and is now called " + param2);
      }
      
      public function recvPlayerCurrentSetupChange(param1:Number, param2:String) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         if(localPlayerIndex == 0)
         {
            GameSession.networkEngine.sendStream.send("recvPlayerCurrentSetupChange",param1,param2);
         }
         if(localPlayerIndex != param1)
         {
            players[param1].playerStats.currentSetup.fromString(param2);
         }
      }
      
      public function recvLevelSaved(param1:String, param2:String, param3:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         if(world)
         {
            world.recvLevelSaved(param1,param2,param3);
         }
         if(GameSession.localPlayerIndex == 0)
         {
            GameSession.networkEngine.sendStream.send("recvLevelSaved",this._levelDataRaw.name,this._levelDataRaw.description,this._levelDataRaw.id);
         }
      }
      
      public function recvLightingChanged(param1:*) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         if(world)
         {
            world.recvLightingChanged(param1);
         }
      }
      
      public function recvRespawnBlock(param1:Number, param2:Number) : *
      {
         if(!this.isWorldReady)
         {
            return;
         }
         if(world)
         {
            world.respawnBlock(param1,param2);
         }
      }
      
      private function openGameModeWindow() : *
      {
         if(!this.gameModeWindow)
         {
            ++GunGameMain.openWindowCount;
            this.gameModeWindow = new GameModeSelectPanel();
            this.gameModeWindow.x = (850 - this.gameModeWindow.width) / 2;
            this.gameModeWindow.y = (500 - 386) / 2;
            addChild(this.gameModeWindow);
            this.gameModeWindow.addEventListener("quitClicked",this.closeGameModeWindow);
            this.gameModeWindow.addEventListener(ModeSelectedEvent.MODE_SELECTED,this.onGameModeSelected);
         }
      }
      
      private function closeGameModeWindow(param1:* = null) : *
      {
         if(this.gameModeWindow)
         {
            this.gameModeWindow.destroy();
            removeChild(this.gameModeWindow);
            this.gameModeWindow.removeEventListener("quitClicked",this.closeGameModeWindow);
            this.gameModeWindow.removeEventListener(ModeSelectedEvent.MODE_SELECTED,this.onGameModeSelected);
            this.gameModeWindow = null;
            --GunGameMain.openWindowCount;
         }
      }
      
      private function onGameModeSelected(param1:ModeSelectedEvent) : *
      {
         var _loc2_:Class = param1.controller;
         var _loc3_:GameControllerMatchData = new GameControllerMatchData();
         _loc3_.controllerClass = _loc2_;
         _loc3_.scores = [0,0,0];
         _loc3_.resetItemsEachRound = param1.resetItemsEachRound;
         _loc3_.startingMatchCurrency = param1.startingMatchCurrency;
         if(_loc2_ == GameControllerDeathmatch)
         {
            _loc3_.timeRemaining = 360;
            _loc3_.matchLength = 360;
            _loc3_.scoreLimit = 999;
         }
         else if(_loc2_ == GameControllerTeamDeathmatch)
         {
            _loc3_.timeRemaining = 360;
            _loc3_.matchLength = 360;
            _loc3_.scoreLimit = 999;
         }
         else if(_loc2_ == GameControllerCTF)
         {
            _loc3_.timeRemaining = 360;
            _loc3_.matchLength = 360;
            _loc3_.scoreLimit = 3;
         }
         else if(_loc2_ == GameControllerNewDeathmatch)
         {
            _loc3_.timeRemaining = 20;
            _loc3_.matchLength = 20;
            _loc3_.scoreLimit = 999;
         }
         _loc3_.active = false;
         GameSession.networkEngine.sendStream.send("recvChangeGameController",_loc3_,true);
         world.changeGameController(_loc3_,true);
         networkEngine.updateRoomGameMode(world.pvpEnabled,world.editEnabled,world.gameModeDescription);
         this.closeGameModeWindow();
      }
      
      private function openVault(param1:Event) : *
      {
         this.levelVault = new LevelVault();
         addChild(this.levelVault);
         this.levelVault.x = StageSize.stageWidth / 2;
         this.levelVault.y = StageSize.fullStageHeight / 2;
         this.levelVault.addEventListener(LevelLoadedEvent.LEVEL_LOADED,this.onVaultLevelSelected);
         this.levelVault.addEventListener("backClicked",this.onVaultBackClicked);
         ++GunGameMain.openWindowCount;
      }
      
      private function closeVault() : *
      {
         removeChild(this.levelVault);
         this.levelVault.removeEventListener(LevelLoadedEvent.LEVEL_LOADED,this.onVaultLevelSelected);
         this.levelVault.removeEventListener("backClicked",this.onVaultBackClicked);
         this.levelVault = null;
         --GunGameMain.openWindowCount;
      }
      
      private function onVaultLevelSelected(param1:LevelLoadedEvent) : *
      {
         this.closeVault();
         world.changeLevel(param1.levelDataRaw);
         networkEngine.sendStream.send("recvChangeLevel",ChazTools.levelDataRawToByteArray(param1.levelDataRaw));
      }
      
      private function onVaultBackClicked(param1:Event) : *
      {
         this.closeVault();
      }
      
      public function destroy() : *
      {
         if(world)
         {
            world.destroy();
            world.removeEventListener(KickButtonEvent.KICK_CLICKED,this.onKickPlayer);
            world.removeEventListener(EditorToggleEvent.EDITOR_OPENED,this.onEditorToggled);
            world.removeEventListener(EditorToggleEvent.EDITOR_CLOSED,this.onEditorToggled);
            world = null;
         }
         if(networkEngine.isHost)
         {
            networkEngine.removeRoomFromDatabase();
         }
         networkEngine.removeEventListener("connectionEstablished",this.onConnectionEstablished);
         networkEngine.destroy();
         networkEngine = null;
         players = null;
         if(this.inputController)
         {
            this.inputController.destroy();
            this.inputController = null;
         }
         bottomBar.removeEventListener("pvpClicked",this.onRoomSettingButton);
         bottomBar.removeEventListener("editClicked",this.onRoomSettingButton);
         bottomBar.removeEventListener("terrainClicked",this.onRoomSettingButton);
         bottomBar.removeEventListener("modeClicked",this.onRoomSettingButton);
         bottomBar.destroy();
         bottomBar = null;
         this.pingManager.destroy();
         this.pingManager = null;
         chatCommands.destroy();
         chatCommands.removeEventListener("openVault",this.openVault);
         chatCommands = null;
         this._levelDataRaw = null;
         if(this.levelVault)
         {
            this.closeVault();
         }
         stage.focus = GunGameMain.focusTool;
         this.bannedMachineKeys = null;
         this.bannedUserNames = null;
      }
      
      public function copyLog() : *
      {
      }
   }
}

