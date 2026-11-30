// Readable reference copy - original obfuscated name: events.§_-QV§
package events
{
   import flash.events.Event;
   import flash.geom.Point;
   
   public class ChampionDiedEvent extends Event
   {
      
      public static const CHAMPION_DIED:String = "championDied";
      
      public var killerWeaponType:Class;
      
      public var shooterID:Number;
      
      public var vector:Point;
      
      public var shooterTeam:Number;
      
      public function ChampionDiedEvent(param1:String, param2:Number, param3:Class, param4:Point, param5:Number, param6:Boolean = false, param7:Boolean = false)
      {
         super(param1,param6,param7);
         this.killerWeaponType = param3;
         this.shooterID = param2;
         this.vector = param4;
         this.shooterTeam = param5;
      }
      
      override public function clone() : Event
      {
         return new ChampionDiedEvent(type,this.shooterID,this.killerWeaponType,this.vector,this.shooterTeam,bubbles,cancelable);
      }
   }
}

