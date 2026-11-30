// Readable reference copy - original obfuscated name: §_-V2§.§_-Es§
package gamemodes
{
   import levels.LevelData;
   import events.*;
   import flash.geom.Point;
   import flash.utils.*;
   
   public class GameControllerTutorial extends GameController
   {
      
      public static var $tinyDescription:String = "Tutorial";
      
      public function GameControllerTutorial(param1:GameWorld, param2:LevelData, param3:Array, param4:Camera, param5:Boolean)
      {
         super(param1,param2,param3,param4,param5);
      }
      
      override protected function setUpGameMode() : *
      {
         showFfaRanks = false;
      }
      
      override protected function respawnChampionOld(param1:Number, param2:Number) : *
      {
         if(param1 == 0)
         {
            gameWorld.spawnChampion(param1,param2,new Point(8160,6592),true);
         }
      }
      
      override protected function onChampionDied(param1:ChampionDiedEvent) : *
      {
         if(GameSession.localPlayerIndex == 0)
         {
            respawnTimeouts.push(setTimeout(this.respawnChampionOld,respawnDelayMs,param1.target.championID,0));
         }
         if(param1.shooterID != -99)
         {
            GameSession.players[param1.shooterID].matchCurrency += param1.killerWeaponType.$killReward;
            showMoneyReward(param1.shooterID,param1.killerWeaponType.$killReward);
         }
         if(param1.shooterID != -99)
         {
            if(GunGameMain.localPlayerAccount.playerStats.level < 3)
            {
               grantXP(param1.shooterID,60);
            }
            addScore(param1.shooterID,1);
            grantDeath(param1.target.championID);
         }
         if(param1.shooterID == gameWorld.headsUpDisplay.trackedChampionId)
         {
            gameWorld.headsUpDisplay.showKillNotification(GameSession.players[param1.target.championID].userName,"$" + String(param1.killerWeaponType.$killReward));
         }
      }
   }
}

