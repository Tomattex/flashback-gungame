// Readable reference copy - original obfuscated name: events.§_-BI§
package events
{
   import flash.events.Event;
   import flash.geom.Point;
   
   public class ProjectileEvent extends Event
   {
      
      public static const WALL_HIT:String = "wallHit";
      
      public static const CHAMPION_HIT:String = "championHit";
      
      public static const EXPIRED:String = "projectileExpired";
      
      public var projectileID:Number;
      
      public var projectileType:Class;
      
      public var shooterID:Number;
      
      public var shooterWeaponType:Class;
      
      public var championHitID:Number;
      
      public var hitVector:Point;
      
      public var blockLocation:Point;
      
      public var shooterTeam:Number;
      
      public function ProjectileEvent(param1:String, param2:Number, param3:Class, param4:Number, param5:Class, param6:Number, param7:Number = NaN, param8:Point = null, param9:Point = null, param10:Boolean = false, param11:Boolean = false)
      {
         super(param1,param10,param11);
         this.projectileID = param2;
         this.projectileType = param3;
         this.shooterID = param4;
         this.championHitID = param7;
         this.shooterWeaponType = param5;
         this.hitVector = param8;
         this.blockLocation = param9;
         this.shooterTeam = param6;
      }
      
      override public function clone() : Event
      {
         return new ProjectileEvent(type,this.projectileID,this.projectileType,this.shooterID,this.shooterWeaponType,this.shooterTeam,this.championHitID,this.hitVector,this.blockLocation,bubbles,cancelable);
      }
   }
}

