// Readable reference copy - original obfuscated name: §_-V2§.GameControllerSurvival
package gamemodes
{
   import levels.LevelData;
   import gameutils.LiveInstanceChecker;
   import boots.*;
   import events.*;
   import flash.utils.*;
   import weapons.*;
   
   public class GameControllerSurvival extends GameController
   {
      
      public static var $title1:String = "Survival";
      
      public static var $title2:String = "Free For All";
      
      public static var $shortDescription1:String = "Continuous game";
      
      public static var $shortDescription2:String = "Get money for:\nKills";
      
      public static var $longDescription:String = "Survive for as long as you can. When you die you must start again with nothing, and your killer gains half of your score. Team up with other players if you think you can trust them.";
      
      public static var $active:* = true;
      
      public static var $tinyDescription:String = "Survival";
      
      private var killerScoreDivisor:Number = 2;
      
      public function GameControllerSurvival(param1:GameWorld, param2:LevelData, param3:Array, param4:Camera, param5:Boolean)
      {
         super(param1,param2,param3,param4,param5);
         initialPlayerScore = 300;
         currencyPerTick = 0;
         GameSession.bottomBar.areRoomSettingsLocked = true;
         areRoomSettingsLocked = true;
         gameWorld.editEnabled = false;
         if(gameWorld.levelEditor)
         {
            gameWorld.closeLevelEditor();
         }
         gameWorld.pvpEnabled = true;
         showFfaRanks = true;
         GameSession.bottomBar.updateRoomToggles(gameWorld.editEnabled,gameWorld.pvpEnabled,gameWorld.teams,gameWorld.terrainDamageEnabled);
      }
      
      override protected function onChampionDied(param1:ChampionDiedEvent) : *
      {
         var _loc2_:Number = NaN;
         if(param1.target.championID == GameSession.localPlayerIndex)
         {
            respawnTimeouts.push(setTimeout(showRespawnWindow,respawnDelayMs));
         }
         if(param1.shooterID != -99 && Boolean(GameSession.players[param1.shooterID]))
         {
            _loc2_ = Math.round(GameSession.players[param1.target.championID].score / this.killerScoreDivisor);
            GameSession.players[param1.shooterID].matchCurrency += _loc2_;
            showMoneyReward(param1.shooterID,_loc2_);
            addScore(param1.shooterID,_loc2_);
            if(param1.shooterID == GameSession.localPlayerIndex)
            {
               if(GunGameMain.localPlayerAccount.playerStats.currentSurvivalScore < GameSession.players[GameSession.localPlayerIndex].score)
               {
                  GunGameMain.localPlayerAccount.playerStats.currentSurvivalScore = GameSession.players[GameSession.localPlayerIndex].score;
               }
            }
            grantXP(param1.shooterID,60);
         }
         if(param1.shooterID == GameSession.localPlayerIndex)
         {
            if(LiveInstanceChecker.isLocalInstanceKey(GameSession.players[param1.target.championID].liveKey) == true)
            {
               LiveInstanceChecker.isStatSavingBlocked = true;
            }
         }
         grantDeath(param1.target.championID);
         GameSession.players[param1.target.championID].score = initialPlayerScore;
         this.resetPlayerLoadout(param1.target.championID);
         if(param1.shooterID == gameWorld.headsUpDisplay.trackedChampionId)
         {
            gameWorld.headsUpDisplay.showKillNotification(GameSession.players[param1.target.championID].userName,"$" + String(_loc2_));
         }
      }
      
      private function resetPlayerLoadout(param1:Number) : *
      {
         if(GameSession.players[param1])
         {
            GameSession.players[param1].weaponArray[0] = WD_P1;
            GameSession.players[param1].weaponArray[1] = WD_NoWeapon;
            GameSession.players[param1].jetpack = JetpackTutorial;
            GameSession.players[param1].boots = TD_None;
            GameSession.players[param1].matchCurrency = _startingMatchCurrency;
         }
      }
      
      override protected function resetScores() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < _scores.length)
         {
            _scores[_loc1_] = initialPlayerScore;
            _loc1_++;
         }
         GameSession.resetScores(initialPlayerScore);
      }
      
      override public function set matchData(param1:GameControllerMatchData) : *
      {
         _scoreLimit = param1.scoreLimit;
         _timeRemaining = param1.timeRemaining;
         _scores = param1.scores;
         _matchActive = param1.active;
         _countdownStarted = param1.countdownStarted;
         _matchComplete = param1.complete;
         _resetItemsEachRound = param1.resetItemsEachRound;
         _startingMatchCurrency = param1.startingMatchCurrency;
      }
   }
}

