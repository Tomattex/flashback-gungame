// Readable reference copy - original obfuscated name: events.§_-5Y§
package events
{
   import flash.events.Event;
   
   public class ProjectileExpiredEvent extends Event
   {
      
      public static const EXPIRED:String = "projectileExpired";
      
      public var projectileID:Number;
      
      public var projectileType:Class;
      
      public var shooterID:Number;
      
      public var shooterWeaponType:Class;
      
      public var shooterTeam:Number;
      
      public var explodeOnExpire:Boolean;
      
      public function ProjectileExpiredEvent(param1:String, param2:Number, param3:Class, param4:Number, param5:Class, param6:Number, param7:Boolean, param8:Boolean = false, param9:Boolean = false)
      {
         super(param1,param8,param9);
         this.projectileID = param2;
         this.projectileType = param3;
         this.shooterID = param4;
         this.shooterWeaponType = param5;
         this.shooterTeam = param6;
         this.explodeOnExpire = param7;
      }
      
      override public function clone() : Event
      {
         return new ProjectileExpiredEvent(type,this.projectileID,this.projectileType,this.shooterID,this.shooterWeaponType,this.shooterTeam,this.explodeOnExpire,bubbles,cancelable);
      }
   }
}

