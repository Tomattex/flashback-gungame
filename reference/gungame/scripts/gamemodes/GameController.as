// Readable reference copy - original obfuscated name: §_-V2§.§_-9M§
package gamemodes
{
   import caurina_transitions.Tweener;
   import levels.LevelData;
   import gameutils.LiveInstanceChecker;
   import network.PlayerAccount;
   import boots.*;
   import events.*;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.utils.*;
   import particles.*;
   import ui.MatchBoxSmall;
   import ui.TeamScoreText;
   import weapons.*;
   
   public class GameController extends Sprite
   {
      
      public static var $title1:String = "Sandbox";
      
      public static var $title2:String = "Teams or FFA";
      
      public static var $shortDescription1:String = "Continuous game";
      
      public static var $shortDescription2:String = "Get money for:\nKills";
      
      public static var $longDescription:String = "Just mess about, do whatever you like :)";
      
      public static var $active:* = true;
      
      public static var $tinyDescription:String = "Sandbox";
      
      public static var spawnOffsetX:Number = 7;
      
      public static var countdownDurationMs:Number = 5000;
      
      public static var matchEndResetDelayMs:Number = 5000;
      
      protected var gameWorld:GameWorld;
      
      protected var levelModel:LevelData;
      
      protected var _championArray:Array;
      
      protected var respawnTimeouts:Array;
      
      protected var respawnDelayMs:Number = 3000;
      
      protected var _respawnWindow:RespawnWindow;
      
      protected var selectedSpawnIndex:Number;
      
      protected var _camera:Camera;
      
      protected var availableSpawnPoints:Array;
      
      protected var selectedTeam:Number = 0;
      
      protected var unusedReward75:int = 75;
      
      protected var currencyIncomeInterval:*;
      
      protected var currencyIncomeDelayTimeout:*;
      
      protected var currencyTickMs:Number = 2500;
      
      protected var currencyPerTick:Number = 1;
      
      protected var _resetItemsEachRound:Boolean;
      
      protected var flagCaptureReward:int = 300;
      
      protected var unusedReward50:int = 50;
      
      protected var _startingMatchCurrency:Number;
      
      protected var rankUpdateInterval:*;
      
      protected var showFfaRanks:Boolean;
      
      protected var scoreboardPanel:MatchScoreboard;
      
      protected var _scoreLimit:Number;
      
      protected var _timeRemaining:Number;
      
      protected var _matchLength:Number;
      
      protected var _scores:Array;
      
      protected var _timer:Timer;
      
      protected var _matchActive:Boolean;
      
      protected var _countdownStarted:Boolean;
      
      protected var _matchComplete:Boolean;
      
      protected var _matchBoxSmall:MatchBoxSmall;
      
      protected var blueScoreDisplay:TeamScoreText;
      
      protected var redScoreDisplay:TeamScoreText;
      
      protected var countdownTimeout:*;
      
      protected var matchCompleteBanner:MatchMessagePopup;
      
      protected var unusedTimeout:*;
      
      protected var matchResetTimeout:*;
      
      public var areRoomSettingsLocked:Boolean = false;
      
      public var initialPlayerScore:Number = 0;
      
      public var rankEntries:Array;
      
      public function GameController(param1:GameWorld, param2:LevelData, param3:Array, param4:Camera, param5:Boolean)
      {
         super();
         this.gameWorld = param1;
         this.levelModel = param2;
         this._championArray = param3;
         this._camera = param4;
         this.respawnTimeouts = new Array();
         this.gameWorld.addEventListener(ChampionDiedEvent.CHAMPION_DIED,this.onChampionDied,false,1,true);
         this.selectedSpawnIndex = 0;
         this._matchBoxSmall = new MatchBoxSmall();
         addChild(this._matchBoxSmall);
         this._matchBoxSmall.x = StageSize.stageWidth / 2;
         this._matchBoxSmall.y = 55;
         this._resetItemsEachRound = param5;
         this.blueScoreDisplay = new TeamScoreText();
         this.blueScoreDisplay.setTeamColor("blue");
         this.blueScoreDisplay.x = 288;
         this.blueScoreDisplay.y = -39;
         this.blueScoreDisplay.alpha = 0;
         addChild(this.blueScoreDisplay);
         this.redScoreDisplay = new TeamScoreText();
         this.redScoreDisplay.setTeamColor("red");
         this.redScoreDisplay.x = 492;
         this.redScoreDisplay.y = -39;
         this.redScoreDisplay.alpha = 0;
         addChild(this.redScoreDisplay);
         this.rankUpdateInterval = setInterval(this.updateRanks,1000);
         this.setUpGameMode();
      }
      
      protected function setTeamScoreDisplays(param1:Number, param2:Number) : *
      {
         this.blueScoreDisplay.updateText(String(param1));
         this.redScoreDisplay.updateText(String(param2));
      }
      
      protected function showTeamScoreDisplays() : *
      {
         Tweener.addTween(this.redScoreDisplay,{
            "y":1,
            "alpha":1,
            "time":0.5,
            "transition":"easeInOutBack"
         });
         Tweener.addTween(this.blueScoreDisplay,{
            "y":1,
            "alpha":1,
            "time":0.5,
            "transition":"easeInOutBack"
         });
      }
      
      protected function hideTeamScoreDisplays() : *
      {
         Tweener.addTween(this.redScoreDisplay,{
            "y":-39,
            "alpha":0,
            "time":0.5,
            "transition":"easeInOutBack"
         });
         Tweener.addTween(this.blueScoreDisplay,{
            "y":-39,
            "alpha":0,
            "time":0.5,
            "transition":"easeInOutBack"
         });
      }
      
      public function onReadyKeyDown(param1:KeyboardEvent) : *
      {
         if(param1.keyCode == 70 && !this._matchActive && stage.focus != GameSession.bottomBar.inputtext)
         {
            GameSession.players[GameSession.localPlayerIndex].ready = !GameSession.players[GameSession.localPlayerIndex].ready;
            GameSession.networkEngine.sendStream.send("recvReadyChange",GameSession.localPlayerIndex,GameSession.players[GameSession.localPlayerIndex].ready);
         }
      }
      
      protected function setUpGameMode() : *
      {
         if(!this.gameWorld.championArray[GameSession.localPlayerIndex])
         {
            this.showRespawnWindow();
         }
         this.startCurrencyIncome(0);
         if(GameSession.localPlayerIndex == 0)
         {
            this.gameWorld.addEventListener(FlagEvent.FLAG_TOUCHED,this.onFlagTouched,false,0,true);
            this.gameWorld.addEventListener(FlagEvent.BASE_TOUCHED,this.onFlagBaseTouched,false,0,true);
         }
         GameSession.bottomBar.areRoomSettingsLocked = false;
         this.areRoomSettingsLocked = false;
         this.showFfaRanks = true;
      }
      
      protected function startWatchForReadyPlayers() : *
      {
         addEventListener(Event.ENTER_FRAME,this.onWatchReadyPlayersFrame);
      }
      
      protected function startWatchForEnoughPlayers() : *
      {
         addEventListener(Event.ENTER_FRAME,this.onWatchEnoughPlayersFrame);
      }
      
      protected function onWatchEnoughPlayersFrame(param1:Event) : *
      {
         var _loc2_:Number = this.checkEnoughPlayers();
         if(_loc2_ > 1)
         {
            removeEventListener(Event.ENTER_FRAME,this.onWatchEnoughPlayersFrame);
            this._countdownStarted = true;
            GameSession.networkEngine.sendStream.send("recvCountdownStart");
            this.countdownTimeout = setTimeout(this.onCountdownFinished,countdownDurationMs);
            this._matchBoxSmall.startCountdown(countdownDurationMs / 1000,true);
         }
      }
      
      protected function checkEnoughPlayers() : Number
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
         return _loc1_;
      }
      
      protected function onWatchReadyPlayersFrame(param1:Event) : *
      {
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         var _loc4_:* = 0;
         while(_loc4_ < GameSession.players.length)
         {
            if(GameSession.players[_loc4_])
            {
               if(GameSession.players[_loc4_].ready)
               {
                  _loc2_++;
               }
               else
               {
                  _loc3_++;
               }
            }
            _loc4_++;
         }
         if(_loc2_ >= _loc3_ && _loc2_ >= 2)
         {
            removeEventListener(Event.ENTER_FRAME,this.onWatchReadyPlayersFrame);
            this._countdownStarted = true;
            GameSession.networkEngine.sendStream.send("recvCountdownStart");
            this.countdownTimeout = setTimeout(this.onCountdownFinished,countdownDurationMs);
         }
      }
      
      protected function onCountdownFinished() : *
      {
      }
      
      public function recvCountdownComplete() : *
      {
      }
      
      public function updateScoreboard() : *
      {
      }
      
      public function startCurrencyIncome(param1:Number) : *
      {
         if(param1 == 0)
         {
            this.currencyIncomeInterval = setInterval(this.grantPassiveCurrency,this.currencyTickMs);
         }
         else
         {
            this.currencyIncomeDelayTimeout = setTimeout(this.startCurrencyIncomeInterval,param1);
         }
      }
      
      private function startCurrencyIncomeInterval() : *
      {
         this.currencyIncomeInterval = setInterval(this.grantPassiveCurrency,this.currencyTickMs);
      }
      
      private function grantPassiveCurrency() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < GameSession.players.length)
         {
            if(GameSession.players[_loc1_])
            {
               GameSession.players[_loc1_].matchCurrency += this.currencyPerTick;
            }
            _loc1_++;
         }
      }
      
      protected function onChampionDied(param1:ChampionDiedEvent) : *
      {
         if(param1.target.championID == GameSession.localPlayerIndex)
         {
            this.respawnTimeouts.push(setTimeout(this.showRespawnWindow,this.respawnDelayMs));
         }
         if(param1.shooterID != -99 && Boolean(GameSession.players[param1.shooterID]))
         {
            GameSession.players[param1.shooterID].matchCurrency += param1.killerWeaponType.$killReward;
            this.showMoneyReward(param1.shooterID,param1.killerWeaponType.$killReward);
         }
         if(param1.shooterID == GameSession.localPlayerIndex)
         {
            if(LiveInstanceChecker.isLocalInstanceKey(GameSession.players[param1.target.championID].liveKey) == true)
            {
               LiveInstanceChecker.isStatSavingBlocked = true;
            }
         }
         if(param1.shooterID != -99 && Boolean(GameSession.players[param1.shooterID]))
         {
            this.grantXP(param1.shooterID,60);
            this.addScore(param1.shooterID,1);
         }
         this.grantDeath(param1.target.championID);
         if(param1.shooterID == this.gameWorld.headsUpDisplay.trackedChampionId)
         {
            this.gameWorld.headsUpDisplay.showKillNotification(GameSession.players[param1.target.championID].userName,"$" + String(param1.killerWeaponType.$killReward));
         }
      }
      
      protected function onFlagTouched(param1:FlagEvent) : *
      {
         if(param1.championTeam != param1.flagTeam)
         {
            this.giveFlagToChampion(param1.flagTeam,param1.championID,param1.championName);
            GameSession.networkEngine.sendStream.send("recvGiveFlagToChampion",param1.flagTeam,param1.championID,param1.championName);
         }
         else if(param1.championTeam == param1.flagTeam)
         {
            if(!(Boolean(this.levelModel.flagBaseLocationArray[param1.flagTeam]) && Boolean(this.levelModel.flagLocationArray[param1.flagTeam].x == this.levelModel.flagBaseLocationArray[param1.flagTeam].x) && this.levelModel.flagLocationArray[param1.flagTeam].y == this.levelModel.flagBaseLocationArray[param1.flagTeam].y))
            {
               if(this.levelModel.flagBaseLocationArray[param1.flagTeam])
               {
                  this.returnFlag(param1.flagTeam,param1.championName);
                  GameSession.networkEngine.sendStream.send("recvReturnFlag",param1.flagTeam,param1.championName);
               }
            }
         }
      }
      
      protected function onFlagBaseTouched(param1:FlagEvent) : *
      {
         var _loc2_:Number = NaN;
         if(this._championArray[param1.championID].carryingFlag != 0 && param1.flagTeam == param1.championTeam)
         {
            _loc2_ = Number(this._championArray[param1.championID].carryingFlag);
            if(Boolean(this.levelModel.flagLocationArray[param1.championTeam]) && Boolean(this.levelModel.flagLocationArray[param1.championTeam].x == this.levelModel.flagBaseLocationArray[param1.flagTeam].x) && this.levelModel.flagLocationArray[param1.flagTeam].y == this.levelModel.flagBaseLocationArray[param1.flagTeam].y)
            {
               GameSession.networkEngine.sendStream.send("recvCaptureComplete",_loc2_,param1.championID);
               this.captureComplete(_loc2_,param1.championID);
            }
         }
      }
      
      public function dropCarriedFlag(param1:Number) : *
      {
         var _loc2_:Point = null;
         if(this._championArray[param1].carryingFlag != 0)
         {
            _loc2_ = this._championArray[param1].getBlockBelowChampion();
            if(!_loc2_)
            {
               this.returnFlag(this._championArray[param1].carryingFlag);
               GameSession.networkEngine.sendStream.send("recvReturnFlag",this._championArray[param1].carryingFlag,null);
            }
            else
            {
               this.dropFlagToPosition(this._championArray[param1].carryingFlag,_loc2_);
               GameSession.networkEngine.sendStream.send("recvDropFlagToPosition",this._championArray[param1].carryingFlag,_loc2_);
            }
         }
      }
      
      public function dropFlagToPosition(param1:Number, param2:Point) : *
      {
         this.levelModel.flagLocationArray[param1] = new Point();
         this.levelModel.flagLocationArray[param1].x = param2.x;
         this.levelModel.flagLocationArray[param1].y = param2.y;
         this.gameWorld.tileLayer.setFlagPosition(param1,param2);
      }
      
      public function captureComplete(param1:Number, param2:Number) : *
      {
         this.returnFlag(param1);
         this._championArray[param2].carryingFlag = 0;
         this.gameWorld.notificationManager.addFlagNotification(GameSession.players[param2].userName,"capture",param1);
      }
      
      public function returnFlag(param1:Number, param2:String = null) : *
      {
         if(this.levelModel.flagBaseLocationArray[param1])
         {
            if(param2)
            {
               if(param1 == 1)
               {
                  dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleFlagRespawnBlue,new Point(this.levelModel.flagLocationArray[param1].x * this.levelModel.brickSize,this.levelModel.flagLocationArray[param1].y * this.levelModel.brickSize),"respawnflagblue"));
               }
               else
               {
                  dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleFlagRespawnRed,new Point(this.levelModel.flagLocationArray[param1].x * this.levelModel.brickSize,this.levelModel.flagLocationArray[param1].y * this.levelModel.brickSize),"respawnflagred"));
               }
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,flagReturnedSound,new Point(this.levelModel.flagLocationArray[param1].x * this.levelModel.brickSize,this.levelModel.flagLocationArray[param1].y * this.levelModel.brickSize),String(param1) + "flagresetsound",false));
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,flagReturnedBaseSound,new Point(this.levelModel.flagBaseLocationArray[param1].x * this.levelModel.brickSize,this.levelModel.flagBaseLocationArray[param1].y * this.levelModel.brickSize),String(param1) + "flagresetbasesound",false));
            }
            this.levelModel.flagLocationArray[param1] = new Point();
            this.levelModel.flagLocationArray[param1].x = this.levelModel.flagBaseLocationArray[param1].x;
            this.levelModel.flagLocationArray[param1].y = this.levelModel.flagBaseLocationArray[param1].y;
            this.gameWorld.tileLayer.setFlagPosition(param1,new Point(this.levelModel.flagBaseLocationArray[param1].x,this.levelModel.flagBaseLocationArray[param1].y));
            if(Boolean(param2) && !this._matchComplete)
            {
               this.gameWorld.notificationManager.addFlagNotification(param2,"return",param1);
            }
         }
      }
      
      public function giveFlagToChampion(param1:Number, param2:Number, param3:String = null) : *
      {
         this._championArray[param2].carryingFlag = param1;
         this.levelModel.flagLocationArray[param1] = null;
         this.gameWorld.tileLayer.removeFlagGraphic(param1);
         if(Boolean(param3) && !this._matchComplete)
         {
            this.gameWorld.notificationManager.addFlagNotification(param3,"taken",param1);
         }
      }
      
      public function spawnInitialFlags() : *
      {
         var _loc1_:* = 1;
         while(_loc1_ <= 2)
         {
            if(this.levelModel.flagBaseLocationArray[_loc1_])
            {
               this.returnFlag(_loc1_);
            }
            _loc1_++;
         }
      }
      
      public function showRespawnWindow() : *
      {
         var centerX:Function = function():*
         {
            return StageSize.stageWidth / 2;
         };
         ++GunGameMain.openWindowCount;
         this._respawnWindow = new RespawnWindow();
         addChild(this._respawnWindow);
         this._respawnWindow.x = centerX() + 50;
         this._respawnWindow.y = 250;
         this._respawnWindow.alpha = 0;
         Tweener.addTween(this._respawnWindow,{
            "x":centerX(),
            "alpha":1,
            "time":0.5,
            "transition":"easeInOutBack"
         });
         if(this.gameWorld.teams && this.selectedTeam == 0)
         {
            this.selectedTeam = Math.round(Math.random() + 1);
         }
         else if(!this.gameWorld.teams && this.selectedTeam != 0)
         {
            this.selectedTeam = 0;
         }
         if(this.selectedTeam == 0)
         {
            this._respawnWindow.teamNameText.text = "No team";
         }
         else if(this.selectedTeam == 1)
         {
            this._respawnWindow.teamNameText.text = "Blue team";
         }
         else if(this.selectedTeam == 2)
         {
            this._respawnWindow.teamNameText.text = "Red team";
         }
         this._respawnWindow.addEventListener("minusclicked",this.selectPrevSpawn);
         this._respawnWindow.addEventListener("plusclicked",this.selectNextSpawn);
         this._respawnWindow.addEventListener("spawnclicked",this.spawnClicked);
         this._respawnWindow.addEventListener("teamminusclicked",this.onTeamButtonClicked);
         this._respawnWindow.addEventListener("teamplusclicked",this.onTeamButtonClicked);
         this.pickRandomSpawnPoint();
         this.updateRespawnWindowButtons();
      }
      
      protected function pickRandomSpawnPoint() : *
      {
         this.availableSpawnPoints = this.allSpawnPoints(this.selectedTeam);
         this.selectedSpawnIndex = Math.floor(Math.random() * this.availableSpawnPoints.length);
         if(this.selectedSpawnIndex < this.availableSpawnPoints.length)
         {
            this.previewSelectedSpawn();
         }
         else if(this.availableSpawnPoints.length > 0)
         {
            this.selectedSpawnIndex = 0;
            this.previewSelectedSpawn();
         }
      }
      
      private function updateRespawnWindowButtons() : *
      {
         if(this.availableSpawnPoints.length == 0)
         {
            this._respawnWindow.disableSpawnButton();
            this._respawnWindow.disableSpawnPointButtons();
         }
         else if(this.availableSpawnPoints.length == 1)
         {
            this._respawnWindow.enableSpawnButton();
            this._respawnWindow.disableSpawnPointButtons();
         }
         else
         {
            this._respawnWindow.enableSpawnButton();
            this._respawnWindow.enableSpawnPointButtons();
         }
         if(!this.gameWorld.teams && this.gameWorld.pvpEnabled)
         {
            this._respawnWindow.disableTeamButtons();
         }
         else
         {
            this._respawnWindow.enableTeamButtons();
         }
      }
      
      public function refreshTeamSelection() : *
      {
         var _loc1_:Event = null;
         if(this._respawnWindow)
         {
            _loc1_ = new Event("dontchange");
            this.onTeamButtonClicked(_loc1_);
         }
      }
      
      protected function onTeamButtonClicked(param1:Event) : *
      {
         var _loc2_:Number = this.selectedTeam;
         if(param1.type == "teamminusclicked")
         {
            if(--this.selectedTeam < 0)
            {
               this.selectedTeam = 0;
            }
         }
         else if(param1.type == "teamplusclicked")
         {
            if(++this.selectedTeam > 2)
            {
               this.selectedTeam = 2;
            }
         }
         if(this.gameWorld.pvpEnabled)
         {
            if(!this.gameWorld.teams)
            {
               this.selectedTeam = 0;
            }
            if(this.gameWorld.teams && this.selectedTeam == 0)
            {
               if(_loc2_ != 0)
               {
                  this.selectedTeam = _loc2_;
               }
               else
               {
                  this.selectedTeam = Math.round(Math.random() + 1);
               }
            }
         }
         if(this.selectedTeam == 0)
         {
            this._respawnWindow.teamNameText.text = "No team";
         }
         else if(this.selectedTeam == 1)
         {
            this._respawnWindow.teamNameText.text = "Blue team";
         }
         else if(this.selectedTeam == 2)
         {
            this._respawnWindow.teamNameText.text = "Red team";
         }
         if(_loc2_ != this.selectedTeam)
         {
            this.selectedSpawnIndex = 0;
            this.pickRandomSpawnPoint();
            this.updateRespawnWindowButtons();
         }
         else
         {
            this.updateRespawnWindowButtons();
         }
      }
      
      protected function selectPrevSpawn(param1:Event) : *
      {
         if(--this.selectedSpawnIndex < 0)
         {
            this.selectedSpawnIndex = this.availableSpawnPoints.length - 1;
         }
         if(this.availableSpawnPoints[this.selectedSpawnIndex])
         {
            this.previewSelectedSpawn();
         }
      }
      
      protected function selectNextSpawn(param1:Event) : *
      {
         if(++this.selectedSpawnIndex >= this.availableSpawnPoints.length)
         {
            this.selectedSpawnIndex = 0;
         }
         if(this.availableSpawnPoints[this.selectedSpawnIndex])
         {
            this.previewSelectedSpawn();
         }
      }
      
      protected function spawnClicked(param1:Event) : *
      {
         if(this.availableSpawnPoints[this.selectedSpawnIndex])
         {
            this.spawnAtPoint(new Point(this.availableSpawnPoints[this.selectedSpawnIndex].x,this.availableSpawnPoints[this.selectedSpawnIndex].y));
            this._respawnWindow.mouseChildren = false;
            this.gameWorld.gameLayers.spawnHighlight.stopPulse();
         }
      }
      
      protected function spawnAtPoint(param1:Point) : *
      {
         if(GameSession.localPlayerIndex == 0)
         {
            if(this._championArray[0])
            {
               return;
            }
            GameSession.players[GameSession.localPlayerIndex].team = this.selectedTeam;
            this.gameWorld.spawnChampion(GameSession.localPlayerIndex,this.selectedTeam,new Point(param1.x * this.levelModel.brickSize + spawnOffsetX,param1.y * this.levelModel.brickSize));
            if(this.selectedTeam == 0)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleRespawnNeutral,new Point(param1.x * this.levelModel.brickSize + spawnOffsetX,param1.y * this.levelModel.brickSize),"respawn" + String(GameSession.localPlayerIndex)));
            }
            else if(this.selectedTeam == 1)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleRespawnBlue,new Point(param1.x * this.levelModel.brickSize + spawnOffsetX,param1.y * this.levelModel.brickSize),"respawn" + String(GameSession.localPlayerIndex)));
            }
            else if(this.selectedTeam == 2)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleRespawnRed,new Point(param1.x * this.levelModel.brickSize + spawnOffsetX,param1.y * this.levelModel.brickSize),"respawn" + String(GameSession.localPlayerIndex)));
            }
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,respawnSound,new Point(param1.x * this.levelModel.brickSize + spawnOffsetX,param1.y * this.levelModel.brickSize),"respawnsound" + GameSession.localPlayerIndex,false));
            GameSession.networkEngine.sendStream.send("recvRespawn",GameSession.localPlayerIndex,this.selectedTeam,param1.x * this.levelModel.brickSize + spawnOffsetX,param1.y * this.levelModel.brickSize);
            this.closeRespawnWindow();
         }
         else
         {
            GameSession.networkEngine.sendStream.send("recvSpawnRequest",GameSession.localPlayerIndex,this.selectedTeam,param1.x,param1.y);
         }
      }
      
      protected function previewSelectedSpawn() : *
      {
         this._camera.moveTo(new Point(this.availableSpawnPoints[this.selectedSpawnIndex].x * this.levelModel.brickSize - StageSize.stageWidth / 2 + this.levelModel.brickSize / 2,this.availableSpawnPoints[this.selectedSpawnIndex].y * this.levelModel.brickSize - StageSize.fullStageHeight / 2 - 100));
         this.gameWorld.gameLayers.spawnHighlight.showSpawnHighlight(this.availableSpawnPoints[this.selectedSpawnIndex].x * this.levelModel.brickSize,this.availableSpawnPoints[this.selectedSpawnIndex].y * this.levelModel.brickSize);
      }
      
      public function closeRespawnWindow() : *
      {
         var centerX:Function;
         var fullyRemove:Function;
         if(this._respawnWindow)
         {
            centerX = function():*
            {
               return StageSize.stageWidth / 2;
            };
            fullyRemove = function():*
            {
               removeChild(_respawnWindow);
               _respawnWindow.removeEventListener("minusclicked",selectPrevSpawn);
               _respawnWindow.removeEventListener("plusclicked",selectNextSpawn);
               _respawnWindow.removeEventListener("spawnclicked",spawnClicked);
               _respawnWindow = null;
               stage.focus = GunGameMain.focusTool;
            };
            Tweener.addTween(this._respawnWindow,{
               "x":centerX() - 50,
               "alpha":0,
               "time":0.3,
               "transition":"easeInOutBack",
               "onComplete":fullyRemove
            });
            --GunGameMain.openWindowCount;
            this._respawnWindow.mouseChildren = false;
         }
      }
      
      public function clearRespawnTimeouts() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.respawnTimeouts.length)
         {
            clearInterval(this.respawnTimeouts[_loc1_]);
            this.respawnTimeouts[_loc1_] = null;
            _loc1_++;
         }
      }
      
      public function recvSpawnRequest(param1:Number, param2:Number, param3:Number, param4:Number) : *
      {
         if(!this._championArray[param1])
         {
            GameSession.players[param1].team = param2;
            this.gameWorld.spawnChampion(param1,param2,new Point(param3 * this.levelModel.brickSize + spawnOffsetX,param4 * this.levelModel.brickSize));
            if(param2 == 0)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleRespawnNeutral,new Point(param3 * this.levelModel.brickSize + spawnOffsetX,param4 * this.levelModel.brickSize),"respawn" + String(param1)));
            }
            else if(param2 == 1)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleRespawnBlue,new Point(param3 * this.levelModel.brickSize + spawnOffsetX,param4 * this.levelModel.brickSize),"respawn" + String(param1)));
            }
            else if(param2 == 2)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleRespawnRed,new Point(param3 * this.levelModel.brickSize + spawnOffsetX,param4 * this.levelModel.brickSize),"respawn" + String(param1)));
            }
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,respawnSound,new Point(param3 * this.levelModel.brickSize + spawnOffsetX,param4 * this.levelModel.brickSize),"respawnsound" + param1,false));
            GameSession.networkEngine.sendStream.send("recvRespawn",param1,param2,param3 * this.levelModel.brickSize + spawnOffsetX,param4 * this.levelModel.brickSize);
         }
      }
      
      protected function respawnChampionOld(param1:Number, param2:Number) : *
      {
         var _loc3_:Array = null;
         var _loc4_:Number = NaN;
         var _loc5_:Point = null;
         if(GameSession.players[param1])
         {
            _loc3_ = this.allSpawnPoints(param2);
            _loc4_ = Math.floor(Math.random() * _loc3_.length);
            _loc5_ = new Point(_loc3_[_loc4_].x * this.levelModel.brickSize,_loc3_[_loc4_].y * this.levelModel.brickSize);
            this.gameWorld.spawnChampion(param1,param2,_loc5_);
            GameSession.networkEngine.sendStream.send("recvRespawn",param1,param2,_loc5_.x,_loc5_.y);
         }
      }
      
      public function allSpawnPoints(param1:Number = -1) : Array
      {
         var _loc3_:* = undefined;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc2_:Array = new Array();
         _loc3_ = 0;
         while(_loc3_ < this.levelModel.minimalSpawnpointList.length)
         {
            if(param1 == -1 || param1 == this.levelModel.minimalSpawnpointList[_loc3_].t)
            {
               _loc2_.push(new Object());
               _loc2_[_loc2_.length - 1].x = this.levelModel.minimalSpawnpointList[_loc3_].x;
               _loc2_[_loc2_.length - 1].y = this.levelModel.minimalSpawnpointList[_loc3_].y;
               _loc2_[_loc2_.length - 1].distance = Infinity;
               _loc2_[_loc2_.length - 1].id = _loc3_;
            }
            _loc3_++;
         }
         var _loc4_:Array = [0,0,0];
         _loc3_ = 0;
         while(_loc3_ < this.levelModel.minimalSpawnpointList.length)
         {
            ++_loc4_[this.levelModel.minimalSpawnpointList[_loc3_].t];
            _loc3_++;
         }
         var _loc5_:Boolean = false;
         if(_loc2_.length == 0)
         {
            if(!this.gameWorld.teams)
            {
               _loc5_ = true;
            }
            else if(_loc4_[1] == 0 && _loc4_[2] == 0)
            {
               _loc5_ = true;
            }
         }
         if(_loc5_)
         {
            _loc3_ = 0;
            while(_loc3_ < this.levelModel.minimalBrickList.length)
            {
               _loc6_ = Number(this.levelModel.minimalBrickList[_loc3_].x);
               _loc7_ = Number(this.levelModel.minimalBrickList[_loc3_].y);
               if((this.levelModel.brickArray[_loc6_][_loc7_].block.type == 1 || this.levelModel.brickArray[_loc6_][_loc7_].block.type == 4) && (_loc7_ < 1 || !this.levelModel.brickArray[_loc6_][_loc7_ - 1].block) && (_loc7_ < 2 || !this.levelModel.brickArray[_loc6_][_loc7_ - 2].block))
               {
                  _loc2_.push(new Object());
                  _loc2_[_loc2_.length - 1].x = _loc6_;
                  _loc2_[_loc2_.length - 1].y = _loc7_ - 1;
                  _loc2_[_loc2_.length - 1].distance = Infinity;
               }
               _loc3_++;
            }
         }
         _loc2_.sortOn("x",Array.NUMERIC);
         return _loc2_;
      }
      
      public function findFarthestSpawnPoint() : Point
      {
         var _loc3_:* = undefined;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:* = undefined;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:* = undefined;
         var _loc1_:Array = new Array();
         if(this.levelModel.minimalSpawnpointList.length == 0)
         {
            _loc3_ = 0;
            while(_loc3_ < this.levelModel.minimalBrickList.length)
            {
               _loc4_ = Number(this.levelModel.minimalBrickList[_loc3_].x);
               _loc5_ = Number(this.levelModel.minimalBrickList[_loc3_].y);
               if(this.levelModel.brickArray[_loc4_][_loc5_].block.type == 1 && !this.levelModel.brickArray[_loc4_][_loc5_ - 1].block && !this.levelModel.brickArray[_loc4_][_loc5_ - 2].block)
               {
                  _loc1_.push(new Object());
                  _loc1_[_loc1_.length - 1].x = _loc4_;
                  _loc1_[_loc1_.length - 1].y = _loc5_ - 1;
                  _loc1_[_loc1_.length - 1].distance = Infinity;
               }
               _loc3_++;
            }
         }
         else
         {
            _loc1_ = this.allSpawnPoints();
         }
         var _loc2_:* = 0;
         while(_loc2_ < _loc1_.length)
         {
            _loc6_ = 0;
            while(_loc6_ < this._championArray.length)
            {
               if(this._championArray[_loc6_])
               {
                  _loc7_ = this._championArray[_loc6_].x - _loc1_[_loc2_].x * this.levelModel.brickSize;
                  _loc8_ = this._championArray[_loc6_].y - _loc1_[_loc2_].y * this.levelModel.brickSize;
                  _loc9_ = ChazTools.hypotenuse(_loc7_,_loc8_);
                  if(_loc9_ < _loc1_[_loc2_].distance)
                  {
                     _loc1_[_loc2_].distance = _loc9_;
                  }
               }
               _loc6_++;
            }
            _loc2_++;
         }
         _loc1_.sortOn("distance",Array.NUMERIC);
         if(_loc1_.length > 0)
         {
            return new Point(_loc1_[_loc1_.length - 1].x * this.levelModel.brickSize + spawnOffsetX,_loc1_[_loc1_.length - 1].y * this.levelModel.brickSize);
         }
         return new Point(0,0);
      }
      
      public function destroy() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.respawnTimeouts.length)
         {
            clearInterval(this.respawnTimeouts[_loc1_]);
            this.respawnTimeouts[_loc1_] = null;
            _loc1_++;
         }
         this.gameWorld.removeEventListener(ChampionDiedEvent.CHAMPION_DIED,this.onChampionDied);
         this.gameWorld.removeEventListener(FlagEvent.FLAG_TOUCHED,this.onFlagTouched);
         this.gameWorld.removeEventListener(FlagEvent.BASE_TOUCHED,this.onFlagBaseTouched);
         removeEventListener(Event.ENTER_FRAME,this.onWatchReadyPlayersFrame);
         removeEventListener(Event.ENTER_FRAME,this.onWatchEnoughPlayersFrame);
         this.respawnTimeouts = null;
         this.gameWorld = null;
         this.levelModel = null;
         this._championArray = null;
         this._camera = null;
         if(this._timer)
         {
            this._timer.removeEventListener(TimerEvent.TIMER,this.onTimerTick);
            this._timer.stop();
            this._timer = null;
         }
         this.closeRespawnWindow();
         clearInterval(this.currencyIncomeInterval);
         clearTimeout(this.currencyIncomeDelayTimeout);
         clearTimeout(this.countdownTimeout);
         clearTimeout(this.unusedTimeout);
         clearInterval(this.matchResetTimeout);
         this.currencyIncomeInterval = null;
         this.currencyIncomeDelayTimeout = null;
         this.countdownTimeout = null;
         this._matchBoxSmall.destroy();
         clearInterval(this.rankUpdateInterval);
         this.rankUpdateInterval = null;
         this.onDestroy();
      }
      
      protected function onDestroy() : *
      {
      }
      
      public function get respawnWindow() : RespawnWindow
      {
         return this._respawnWindow;
      }
      
      public function get matchData() : GameControllerMatchData
      {
         var _loc1_:GameControllerMatchData = new GameControllerMatchData();
         _loc1_.scoreLimit = this._scoreLimit;
         _loc1_.timeRemaining = this._timeRemaining;
         _loc1_.matchLength = this._matchLength;
         _loc1_.scores = this._scores;
         _loc1_.controllerClass = getDefinitionByName(getQualifiedClassName(this)) as Class;
         _loc1_.active = this._matchActive;
         _loc1_.complete = this._matchComplete;
         _loc1_.resetItemsEachRound = this._resetItemsEachRound;
         _loc1_.startingMatchCurrency = this._startingMatchCurrency;
         return _loc1_;
      }
      
      public function set matchData(param1:GameControllerMatchData) : *
      {
         this._scoreLimit = param1.scoreLimit;
         this._timeRemaining = param1.timeRemaining;
         this._scores = param1.scores;
         this._matchActive = param1.active;
         this._countdownStarted = param1.countdownStarted;
         this._matchComplete = param1.complete;
         this._resetItemsEachRound = param1.resetItemsEachRound;
         this._startingMatchCurrency = param1.startingMatchCurrency;
      }
      
      public function set countdownRunning(param1:Boolean) : *
      {
         this._countdownStarted = param1;
         this._matchBoxSmall.startCountdown(countdownDurationMs / 1000,true);
      }
      
      public function startMatch() : *
      {
         this._matchActive = true;
      }
      
      protected function startTimer() : *
      {
         this._timer = new Timer(1000);
         this._timer.addEventListener(TimerEvent.TIMER,this.onTimerTick);
         this._timer.start();
      }
      
      protected function stopTimer() : *
      {
         if(this._timer)
         {
            this._timer.stop();
         }
      }
      
      protected function onTimerTick(param1:Event) : *
      {
      }
      
      protected function getLeaderIndex() : Number
      {
         var _loc3_:Number = NaN;
         var _loc1_:Number = -Infinity;
         var _loc2_:Boolean = false;
         var _loc4_:* = 0;
         while(_loc4_ < this._scores.length)
         {
            if(this._scores[_loc4_] > _loc1_)
            {
               _loc1_ = Number(this._scores[_loc4_]);
               _loc3_ = _loc4_;
               _loc2_ = false;
            }
            else if(this._scores[_loc4_] == _loc1_)
            {
               _loc2_ = true;
            }
            _loc4_++;
         }
         if(_loc2_ == true || this._scores.length == 0)
         {
            return -1;
         }
         return _loc3_;
      }
      
      public function resetMatchCurrencyToStart() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < GameSession.players.length)
         {
            if(GameSession.players[_loc1_])
            {
               GameSession.players[_loc1_].matchCurrency = this._startingMatchCurrency;
            }
            _loc1_++;
         }
      }
      
      protected function resetAllPlayersItems() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < GameSession.players.length)
         {
            if(GameSession.players[_loc1_])
            {
               GameSession.players[_loc1_].weaponArray[0] = WD_P1;
               GameSession.players[_loc1_].weaponArray[1] = WD_NoWeapon;
               GameSession.players[_loc1_].jetpack = JetpackTutorial;
               GameSession.players[_loc1_].boots = TD_None;
            }
            _loc1_++;
         }
      }
      
      protected function resetScores() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this._scores.length)
         {
            this._scores[_loc1_] = 0;
            _loc1_++;
         }
         GameSession.resetScores();
      }
      
      protected function showMatchCompleteBanner(param1:String) : *
      {
         this.matchCompleteBanner = new MatchMessagePopup();
         this.matchCompleteBanner.toptext.htmlText = param1;
         this.matchCompleteBanner.x = 425;
         this.matchCompleteBanner.y = 250;
         addChild(this.matchCompleteBanner);
         this.matchCompleteBanner.mouseChildren = false;
         this.matchCompleteBanner.mouseEnabled = false;
      }
      
      protected function removeMatchCompleteBanner() : *
      {
         removeChild(this.matchCompleteBanner);
         this.matchCompleteBanner = null;
      }
      
      public function completeMatch(param1:String) : *
      {
         this.showMatchCompleteBanner(param1);
         this._matchComplete = true;
         this.stopTimer();
      }
      
      public function resetAfterMatchComplete() : *
      {
         this._matchActive = false;
         this._countdownStarted = false;
         this._matchComplete = false;
         GameSession.resetAllReadyFlags();
         this.removeMatchCompleteBanner();
         this._timeRemaining = this._matchLength;
         this.resetScores();
         this.setTeamScoreDisplays(0,0);
         if(GameSession.localPlayerIndex == 0)
         {
            GameSession.networkEngine.sendStream.send("recvResetAfterMatchComplete");
            this.startWatchForEnoughPlayers();
         }
      }
      
      protected function respawnAfterReset() : *
      {
      }
      
      protected function returnToSandbox() : *
      {
         var _loc1_:GameControllerMatchData = new GameControllerMatchData();
         _loc1_.controllerClass = GameController;
         _loc1_.scores = new Array();
         _loc1_.timeRemaining = 300;
         _loc1_.scoreLimit = 2;
         _loc1_.active = false;
         this.gameWorld.changeGameController(_loc1_,false);
         GameSession.networkEngine.sendStream.send("recvChangeGameController",_loc1_,false);
      }
      
      protected function showMoneyReward(param1:Number, param2:Number) : *
      {
         if(this.gameWorld.championArray[param1])
         {
            this.gameWorld.showMoneyRewardPopup(param1,param2);
         }
      }
      
      protected function grantXP(param1:Number, param2:Number) : *
      {
         var _loc4_:Number = NaN;
         var _loc3_:Number = Number(GameSession.players[param1].playerStats.checkXPWithinDailyLimit(param2));
         if(_loc3_ > 0)
         {
            _loc4_ = PlayerAccount.xpPerSecondaryCurrency;
            GameSession.players[param1].playerStats.delegateXP(_loc3_);
            GameSession.players[param1].playerStats.increaseSecondaryCurrency(Math.round(_loc3_ / _loc4_));
            if(param1 == GameSession.localPlayerIndex)
            {
               this.gameWorld.experienceBar.setXpTargets(GameSession.players[param1].playerStats.xp,GameSession.players[param1].playerStats.level,GameSession.players[param1].playerStats.xpClanContribution,GameSession.players[param1].playerStats.secondaryCurrency);
               GunGameMain.localPlayerAccount.saveAccountToServer();
               if(!(this is GameControllerTutorial))
               {
                  GunGameMain.statTracker.trackNUP(9);
                  GunGameMain.statTracker.trackMilestone("Real player killed");
               }
               else
               {
                  GunGameMain.statTracker.trackMilestone("Bot killed");
               }
            }
         }
      }
      
      protected function addScore(param1:Number, param2:Number) : *
      {
         GameSession.players[param1].score += param2;
      }
      
      protected function grantDeath(param1:Number) : *
      {
         ++GameSession.players[param1].deaths;
      }
      
      public function get scores() : Array
      {
         return this._scores;
      }
      
      public function get timeRemaining() : Number
      {
         return this._timeRemaining;
      }
      
      private function updateRanks() : *
      {
         if(this.gameWorld.teams == false && this.gameWorld.pvpEnabled == true && this.showFfaRanks == true)
         {
            this.computeFfaRanks();
         }
         else
         {
            this.clearRankTexts();
         }
      }
      
      private function getRankPrefix(param1:Number) : String
      {
         switch(param1)
         {
            case 0:
               return "|1st| ";
            case 1:
               return "|2nd| ";
            case 2:
               return "|3rd| ";
            case 3:
               return "|4th| ";
            case 4:
               return "|5th| ";
            case 5:
               return "|6th| ";
            case 6:
               return "|7th| ";
            case 7:
               return "|8th| ";
            case 8:
               return "|9th| ";
            case 9:
               return "|10th| ";
            case 10:
               return "|11th| ";
            case 11:
               return "|12th| ";
            case 12:
               return "|13th| ";
            case 13:
               return "|14th| ";
            case 14:
               return "|15th| ";
            case 15:
               return "|16th| ";
            case 16:
               return "|17th| ";
            case 17:
               return "|18th| ";
            case 18:
               return "|19th| ";
            case 19:
               return "|20th| ";
            case 20:
               return "|21st| ";
            case 21:
               return "|22nd| ";
            default:
               return "";
         }
      }
      
      private function computeFfaRanks() : *
      {
         var _loc1_:* = undefined;
         var _loc3_:Object = null;
         this.rankEntries = new Array();
         _loc1_ = 0;
         while(_loc1_ < GameSession.players.length)
         {
            if(GameSession.players[_loc1_])
            {
               _loc3_ = new Object();
               _loc3_.score = GameSession.players[_loc1_].score;
               _loc3_.id = _loc1_;
               this.rankEntries[_loc1_] = _loc3_;
            }
            _loc1_++;
         }
         var _loc2_:Array = this.rankEntries.slice();
         _loc2_.sortOn("score",Array.NUMERIC | Array.DESCENDING);
         _loc1_ = 0;
         while(_loc1_ < _loc2_.length)
         {
            if(_loc2_[_loc1_])
            {
               _loc2_[_loc1_].rankText = this.getRankPrefix(_loc1_);
               this.rankEntries[_loc2_[_loc1_].id].rankText = _loc2_[_loc1_].rankText;
            }
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this.rankEntries.length)
         {
            if(Boolean(this.rankEntries[_loc1_]) && Boolean(this._championArray[this.rankEntries[_loc1_].id]))
            {
               this._championArray[this.rankEntries[_loc1_].id].updateRankText(this.rankEntries[_loc1_].rankText);
            }
            _loc1_++;
         }
      }
      
      private function clearRankTexts() : *
      {
         var _loc1_:* = undefined;
         this.rankEntries = new Array();
         _loc1_ = 0;
         while(_loc1_ < 20)
         {
            this.rankEntries.push({"rankText":""});
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < this.rankEntries.length)
         {
            if(Boolean(this.rankEntries[_loc1_]) && Boolean(this._championArray[this.rankEntries[_loc1_].id]))
            {
               this._championArray[this.rankEntries[_loc1_].id].updateRankText(this.rankEntries[_loc1_].rankText);
            }
            _loc1_++;
         }
      }
   }
}

