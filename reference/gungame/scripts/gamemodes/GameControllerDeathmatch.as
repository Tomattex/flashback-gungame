// Readable reference copy - original obfuscated name: §_-V2§.GameControllerDeathmatch
package gamemodes
{
   import levels.LevelData;
   import events.*;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.utils.*;
   
   public class GameControllerDeathmatch extends GameController
   {
      
      public static var $title1:String = "Deathmatch";
      
      public static var $title2:String = "Free for all";
      
      public static var $shortDescription1:String = "Game ends after:\nTime: 6 minutes";
      
      public static var $shortDescription2:String = "Get money for:\nKills";
      
      public static var $longDescription:String = "Straight up deathmatch. If it moves, kill it.";
      
      public static var $active:* = true;
      
      public static var $tinyDescription:String = "Deathmatch";
      
      public function GameControllerDeathmatch(param1:GameWorld, param2:LevelData, param3:Array, param4:Camera, param5:Boolean)
      {
         super(param1,param2,param3,param4,param5);
      }
      
      override protected function setUpGameMode() : *
      {
         var _loc1_:Array = null;
         var _loc2_:Number = NaN;
         var _loc3_:Point = null;
         _scores = new Array();
         startCurrencyIncome(0);
         respawnDelayMs = 3000;
         if(GameSession.localPlayerIndex == 0)
         {
            respawnChampionOld(GameSession.localPlayerIndex,selectedTeam);
            startWatchForEnoughPlayers();
            _matchBoxSmall.showWaitingForPlayers();
         }
         else
         {
            _loc1_ = allSpawnPoints(selectedTeam);
            _loc2_ = Math.floor(Math.random() * _loc1_.length);
            _loc3_ = new Point(_loc1_[_loc2_].x,_loc1_[_loc2_].y);
            GameSession.networkEngine.sendStream.send("recvSpawnRequest",GameSession.localPlayerIndex,0,_loc3_.x,_loc3_.y);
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
         showFfaRanks = true;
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
               _loc3_ = GameSession.players[_loc2_].userName;
               completeMatch(_loc3_);
               GameSession.networkEngine.sendStream.send("recvMatchComplete",_loc3_);
               matchResetTimeout = setTimeout(resetAfterMatchComplete,matchEndResetDelayMs);
            }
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
         var _loc2_:String = null;
         if(!_matchComplete)
         {
            if(param1.shooterID != -99 && Boolean(GameSession.players[param1.shooterID]))
            {
               grantXP(param1.shooterID,60);
            }
            if(_matchActive)
            {
               grantDeath(param1.target.championID);
            }
            if(param1.shooterID != -99 && _matchActive && Boolean(GameSession.players[param1.shooterID]))
            {
               GameSession.players[param1.shooterID].matchCurrency += param1.killerWeaponType.$killReward;
               showMoneyReward(param1.shooterID,param1.killerWeaponType.$killReward);
               if(param1.shooterID != -99)
               {
                  addScore(param1.shooterID,1);
               }
               if(_scores[param1.shooterID] >= 0)
               {
                  ++_scores[param1.shooterID];
               }
               else
               {
                  _scores[param1.shooterID] = 1;
               }
               if(GameSession.localPlayerIndex == 0)
               {
                  if(_scores[param1.shooterID] >= _scoreLimit || _timeRemaining < 0 && ChazTools.isThisTheHighestValueInArray(param1.shooterID,_scores))
                  {
                     _loc2_ = GameSession.players[param1.shooterID].userName;
                     completeMatch(_loc2_);
                     GameSession.networkEngine.sendStream.send("recvMatchComplete",_loc2_);
                     matchResetTimeout = setTimeout(resetAfterMatchComplete,matchEndResetDelayMs);
                  }
               }
            }
            if(!_matchComplete)
            {
               if(GameSession.localPlayerIndex == 0)
               {
                  respawnTimeouts.push(setTimeout(respawnChampionOld,respawnDelayMs,param1.target.championID,0));
               }
            }
         }
         if(param1.shooterID == gameWorld.headsUpDisplay.trackedChampionId)
         {
            gameWorld.headsUpDisplay.showKillNotification(GameSession.players[param1.target.championID].userName,"$" + String(param1.killerWeaponType.$killReward));
         }
      }
      
      private function buildPlayerScoreRows() : Array
      {
         var _loc4_:Object = null;
         var _loc1_:Array = new Array();
         var _loc2_:* = 0;
         while(_loc2_ < GameSession.players.length)
         {
            if(!_scores[_loc2_] && Boolean(GameSession.players[_loc2_]))
            {
               _scores[_loc2_] = 0;
            }
            else if(!GameSession.players[_loc2_] && _scores[_loc2_] >= 0)
            {
               _scores[_loc2_] = null;
            }
            _loc2_++;
         }
         var _loc3_:* = 0;
         while(_loc3_ < _scores.length)
         {
            if(_scores[_loc3_] != null && _scores[_loc3_] >= 0)
            {
               _loc4_ = new Object();
               _loc4_.name = GameSession.players[_loc3_].userName;
               _loc4_.score = _scores[_loc3_];
               _loc1_.push(_loc4_);
            }
            _loc3_++;
         }
         _loc1_.sortOn(["score"],Array.NUMERIC | Array.DESCENDING);
         return _loc1_;
      }
      
      override public function updateScoreboard() : *
      {
         scoreboardPanel.updateScoreboard(this.buildPlayerScoreRows());
         scoreboardPanel.setTimeRemaining(_timeRemaining);
         scoreboardPanel.setScoreLimit(_scoreLimit);
      }
      
      override public function set matchData(param1:GameControllerMatchData) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:String = null;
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
            _loc2_ = 0;
            while(_loc2_ < _scores.length)
            {
               if(_scores[_loc2_] >= _scoreLimit)
               {
                  _loc3_ = GameSession.players[_loc2_].userName;
                  completeMatch(_loc3_);
                  break;
               }
               _loc2_++;
            }
         }
         if(!_countdownStarted && _matchActive)
         {
            _matchBoxSmall.startCountdown(_timeRemaining,false,"DM");
         }
         if(_matchActive && !_matchComplete)
         {
            startTimer();
         }
      }
      
      override public function startMatch() : *
      {
         var _loc2_:Array = null;
         var _loc3_:Number = NaN;
         var _loc4_:Point = null;
         _matchActive = true;
         gameWorld.removeAllChampionsAndProjectiles();
         _matchBoxSmall.startCountdown(_matchLength,false,"DM");
         if(_resetItemsEachRound)
         {
            resetMatchCurrencyToStart();
            resetAllPlayersItems();
         }
         var _loc1_:* = 0;
         while(_loc1_ < respawnTimeouts.length)
         {
            clearInterval(respawnTimeouts[_loc1_]);
            respawnTimeouts[_loc1_] = null;
            _loc1_++;
         }
         if(GameSession.localPlayerIndex == 0)
         {
            respawnChampionOld(GameSession.localPlayerIndex,selectedTeam);
         }
         else
         {
            _loc2_ = allSpawnPoints(selectedTeam);
            _loc3_ = Math.floor(Math.random() * _loc2_.length);
            _loc4_ = new Point(_loc2_[_loc3_].x,_loc2_[_loc3_].y);
            GameSession.networkEngine.sendStream.send("recvSpawnRequest",GameSession.localPlayerIndex,0,_loc4_.x,_loc4_.y);
         }
         startTimer();
      }
      
      override protected function onDestroy() : *
      {
      }
      
      override protected function respawnAfterReset() : *
      {
         if(!gameWorld.championArray[GameSession.localPlayerIndex])
         {
            if(GameSession.localPlayerIndex == 0)
            {
               respawnChampionOld(GameSession.localPlayerIndex,selectedTeam);
            }
            else
            {
               GameSession.networkEngine.sendStream.send("recvSpawnRequest",GameSession.localPlayerIndex,0,-1,-1);
            }
         }
      }
   }
}

