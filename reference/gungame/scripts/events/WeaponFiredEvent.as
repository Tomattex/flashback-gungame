// Readable reference copy - original obfuscated name: events.§_-bt§
package events
{
   import flash.events.Event;
   
   public class WeaponFiredEvent extends Event
   {
      
      public static const WEAPON_FIRED:String = "weaponFired";
      
      public var aimAngle:Number;
      
      public var shooterID:Number;
      
      public function WeaponFiredEvent(param1:String, param2:Number, param3:Number, param4:Boolean = false, param5:Boolean = false)
      {
         super(param1,param4,param5);
         this.aimAngle = param2;
         this.shooterID = param3;
      }
      
      override public function clone() : Event
      {
         return new WeaponFiredEvent(type,this.aimAngle,this.shooterID,bubbles,cancelable);
      }
   }
}

