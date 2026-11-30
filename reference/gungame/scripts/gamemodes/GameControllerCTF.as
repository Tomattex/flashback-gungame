// Readable reference copy - original obfuscated name: §_-V2§.GameControllerCTF
package gamemodes
{
   import levels.LevelData;
   import events.*;
   import flash.events.Event;
   import flash.utils.*;
   
   public class GameControllerCTF extends GameController
   {
      
      public static var $title1:String = "Capture the Flag";
      
      public static var $title2:String = "Teams";
      
      public static var $shortDescription1:String = "Game ends after:\nFlags captured: 3\nTime: 6 minutes";
      
      public static var $shortDescription2:String = "Get money for:\nKills\nCapturing flag\nDefending flag";
      
      public static var $longDescription:String = "Get to the enemy base, grab their flag, and bring it home. You must have both flags to score a point.";
      
      public static var $active:* = true;
      
      public static var $tinyDescription:String = "CTF";
      
      private var teamSelectWindow:TeamSelectWindow;
      
      private var spawnSelectBox:SpawnPointSelector;
      
      public function GameControllerCTF(param1:GameWorld, param2:LevelData, param3:Array, param4:Camera, param5:Boolean)
      {
         super(param1,param2,param3,param4,param5);
      }
      
      override protected function setUpGameMode() : *
      {
         _scores = [0,0,0];
         startCurrencyIncome(0);
         respawnDelayMs = 3000;
         this.showTeamSelectWindow();
         setTeamScoreDisplays(_scores[1],_scores[2]);
         if(GameSession.localPlayerIndex == 0)
         {
            startWatchForEnoughPlayers();
            _matchBoxSmall.showWaitingForPlayers();
         }
         gameWorld.editEnabled = false;
         if(gameWorld.levelEditor)
         {
            gameWorld.closeLevelEditor();
         }
         gameWorld.pvpEnabled = true;
         GameSession.bottomBar.updateRoomToggles(gameWorld.editEnabled,gameWorld.pvpEnabled,gameWorld.teams,gameWorld.terrainDamageEnabled);
         GameSession.bottomBar.areRoomSettingsLocked = true;
         areRoomSettingsLocked = true;
         showFfaRanks = false;
         if(GameSession.localPlayerIndex == 0)
         {
            gameWorld.addEventListener(FlagEvent.FLAG_TOUCHED,onFlagTouched,false,0,true);
            gameWorld.addEventListener(FlagEvent.BASE_TOUCHED,onFlagBaseTouched,false,0,true);
         }
         showTeamScoreDisplays();
      }
      
      override public function captureComplete(param1:Number, param2:Number) : *
      {
         var _loc3_:Number = NaN;
         var _loc4_:String = null;
         returnFlag(param1);
         _championArray[param2].carryingFlag = 0;
         if(_matchActive && !_matchComplete)
         {
            GameSession.players[param2].matchCurrency += flagCaptureReward;
            showMoneyReward(param2,flagCaptureReward);
            if(param1 == 1)
            {
               _loc3_ = 2;
            }
            else
            {
               _loc3_ = 1;
            }
            ++_scores[_loc3_];
            setTeamScoreDisplays(_scores[1],_scores[2]);
            gameWorld.notificationManager.addFlagNotification(GameSession.players[param2].userName,"capture",param1);
            if(GameSession.localPlayerIndex == 0)
            {
               if(_scores[_loc3_] >= _scoreLimit || _timeRemaining < 0 && ChazTools.isThisTheHighestValueInArray(_loc3_,_scores))
               {
                  if(_loc3_ == 1)
                  {
                     _loc4_ = "Blue Team";
                  }
                  else
                  {
                     _loc4_ = "Red Team";
                  }
                  completeMatch(_loc4_);
                  GameSession.networkEngine.sendStream.send("recvMatchComplete",_loc4_);
                  matchResetTimeout = setTimeout(resetAfterMatchComplete,matchEndResetDelayMs);
               }
            }
         }
      }
      
      override protected function onTimerTick(param1:Event) : *
      {
         var _loc2_:Number = NaN;
         var _loc3_:String = null;
         var _loc5_:Number = _timeRemaining - 1;
         _timeRemaining = _loc5_;
         if(_timeRemaining == 0 && GameSession.localPlayerIndex == 0)
         {
            _loc2_ = getLeaderIndex();
            if(_loc2_ != -1)
            {
               if(_loc2_ == 1)
               {
                  _loc3_ = "Blue Team";
               }
               else
               {
                  _loc3_ = "Red Team";
               }
               completeMatch(_loc3_);
               GameSession.networkEngine.sendStream.send("recvMatchComplete",_loc3_);
               matchResetTimeout = setTimeout(resetAfterMatchComplete,matchEndResetDelayMs);
            }
         }
      }
      
      private function showTeamSelectWindow() : *
      {
         if(!this.teamSelectWindow)
         {
            ++GunGameMain.openWindowCount;
            this.teamSelectWindow = new TeamSelectWindow();
            this.teamSelectWindow.x = StageSize.stageWidth / 2;
            this.teamSelectWindow.y = 500 / 2;
            addChild(this.teamSelectWindow);
            this.teamSelectWindow.addEventListener("bluePicked",this.onTeamPicked);
            this.teamSelectWindow.addEventListener("redPicked",this.onTeamPicked);
         }
      }
      
      private function removeTeamSelectWindow() : *
      {
         if(this.teamSelectWindow)
         {
            this.teamSelectWindow.removeEventListener("bluePicked",this.onTeamPicked);
            this.teamSelectWindow.removeEventListener("redPicked",this.onTeamPicked);
            this.teamSelectWindow.destroy();
            removeChild(this.teamSelectWindow);
            this.teamSelectWindow = null;
            --GunGameMain.openWindowCount;
         }
      }
      
      private function onTeamPicked(param1:Event) : *
      {
         if(param1.type == "bluePicked")
         {
            selectedTeam = 1;
         }
         else if(param1.type == "redPicked")
         {
            selectedTeam = 2;
         }
         GameSession.players[GameSession.localPlayerIndex].team = selectedTeam;
         GameSession.networkEngine.sendStream.send("recvTeamChoice",GameSession.localPlayerIndex,selectedTeam);
         this.removeTeamSelectWindow();
         this.showSpawnSelectBox();
      }
      
      public function showSpawnSelectBox() : *
      {
         if(!this.spawnSelectBox)
         {
            ++GunGameMain.openWindowCount;
            availableSpawnPoints = allSpawnPoints(selectedTeam);
            this.spawnSelectBox = new SpawnPointSelector(_camera,availableSpawnPoints,levelModel.brickSize);
            this.spawnSelectBox.x = StageSize.stageWidth / 2;
            this.spawnSelectBox.y = 500 / 2;
            addChild(this.spawnSelectBox);
            this.spawnSelectBox.addEventListener(SpawnSelectedEvent.SPAWN_SELECTED,this.spawnBoxSpawnSelected);
            this.spawnSelectBox.addEventListener("selectTeamClicked",this.spawnBoxChangeTeamClicked);
         }
      }
      
      private function spawnBoxChangeTeamClicked(param1:Event) : *
      {
         selectedTeam = 0;
         GameSession.players[GameSession.localPlayerIndex].team = 0;
         GameSession.networkEngine.sendStream.send("recvTeamChoice",GameSession.localPlayerIndex,0);
         this.removeSpawnSelectBox();
         this.showTeamSelectWindow();
      }
      
      private function spawnBoxSpawnSelected(param1:SpawnSelectedEvent) : *
      {
         spawnAtPoint(param1.position);
      }
      
      private function removeSpawnSelectBox() : *
      {
         if(this.spawnSelectBox)
         {
            this.spawnSelectBox.removeEventListener(SpawnSelectedEvent.SPAWN_SELECTED,this.spawnBoxSpawnSelected);
            this.spawnSelectBox.removeEventListener("selectTeamClicked",this.spawnBoxChangeTeamClicked);
            removeChild(this.spawnSelectBox);
            this.spawnSelectBox = null;
            --GunGameMain.openWindowCount;
         }
      }
      
      override public function closeRespawnWindow() : *
      {
         if(this.spawnSelectBox)
         {
            this.removeSpawnSelectBox();
            stage.focus = GunGameMain.focusTool;
         }
      }
      
      override protected function onCountdownFinished() : *
      {
         GameSession.networkEngine.sendStream.send("recvCountdownComplete");
         this.startMatch();
      }
      
      override public function recvCountdownComplete() : *
      {
         this.startMatch();
      }
      
      override protected function onChampionDied(param1:ChampionDiedEvent) : *
      {
         if(!_matchComplete)
         {
            if(param1.shooterID != -99 && _matchActive && Boolean(GameSession.players[param1.shooterID]))
            {
               GameSession.players[param1.shooterID].matchCurrency += param1.killerWeaponType.$killReward;
               showMoneyReward(param1.shooterID,param1.killerWeaponType.$killReward);
            }
            if(param1.shooterID != -99 && Boolean(GameSession.players[param1.shooterID]))
            {
               grantXP(param1.shooterID,60);
               addScore(param1.shooterID,1);
            }
            if(_matchActive)
            {
               grantDeath(param1.target.championID);
            }
            if(!_matchComplete)
            {
               if(param1.target.championID == GameSession.localPlayerIndex)
               {
                  respawnTimeouts.push(setTimeout(this.showSpawnSelectBox,respawnDelayMs));
               }
            }
         }
         if(param1.shooterID == gameWorld.headsUpDisplay.trackedChampionId)
         {
            gameWorld.headsUpDisplay.showKillNotification(GameSession.players[param1.target.championID].userName,"$" + String(param1.killerWeaponType.$killReward));
         }
      }
      
      override public function updateScoreboard() : *
      {
         var _loc1_:Array = new Array();
         var _loc2_:Object = new Object();
         _loc2_.name = "<font color=\'#00CCFF\'>Blue Team";
         if(_scores[1] < 0)
         {
            _scores[1] = 0;
         }
         if(_scores[2] < 0)
         {
            _scores[2] = 0;
         }
         _loc2_.score = _scores[1];
         var _loc3_:Object = new Object();
         _loc3_.name = "<font color=\'#FFA4A4\'>Red Team";
         _loc3_.score = _scores[2];
         _loc1_ = [_loc2_,_loc3_];
         _loc1_.sortOn(["score"],Array.NUMERIC | Array.DESCENDING);
         scoreboardPanel.updateScoreboard(_loc1_);
         scoreboardPanel.setTimeRemaining(_timeRemaining);
         scoreboardPanel.setScoreLimit(_scoreLimit);
      }
      
      override public function set matchData(param1:GameControllerMatchData) : *
      {
         var _loc2_:String = null;
         _scoreLimit = param1.scoreLimit;
         _timeRemaining = param1.timeRemaining;
         _matchLength = param1.matchLength;
         _scores = param1.scores;
         _matchActive = param1.active;
         _countdownStarted = param1.countdownStarted;
         _matchComplete = param1.complete;
         _startingMatchCurrency = param1.startingMatchCurrency;
         if(_matchComplete)
         {
            if(_scores[1] > _scores[2])
            {
               _loc2_ = "Blue Team";
            }
            else
            {
               _loc2_ = "Red Team";
            }
            completeMatch(_loc2_);
         }
         else if(!_countdownStarted && _matchActive)
         {
            _matchBoxSmall.startCountdown(_timeRemaining,false,"CTF");
         }
         setTeamScoreDisplays(_scores[1],_scores[2]);
         if(_matchActive && !_matchComplete)
         {
            startTimer();
         }
      }
      
      override public function startMatch() : *
      {
         _matchActive = true;
         gameWorld.removeAllChampionsAndProjectiles();
         if(_resetItemsEachRound)
         {
            resetMatchCurrencyToStart();
            resetAllPlayersItems();
         }
         _matchBoxSmall.startCountdown(_matchLength,false,"CTF");
         var _loc1_:* = 0;
         while(_loc1_ < respawnTimeouts.length)
         {
            clearInterval(respawnTimeouts[_loc1_]);
            respawnTimeouts[_loc1_] = null;
            _loc1_++;
         }
         if(selectedTeam != 0 && !this.teamSelectWindow)
         {
            this.showSpawnSelectBox();
         }
         else
         {
            this.showTeamSelectWindow();
         }
         startTimer();
         returnFlag(1);
         returnFlag(2);
      }
      
      override protected function onDestroy() : *
      {
         this.removeTeamSelectWindow();
         this.removeSpawnSelectBox();
      }
      
      override protected function respawnAfterReset() : *
      {
         if(!gameWorld.championArray[GameSession.localPlayerIndex])
         {
            if(selectedTeam != 0 && !this.teamSelectWindow)
            {
               this.showSpawnSelectBox();
            }
            else
            {
               this.showTeamSelectWindow();
            }
         }
      }
   }
}

