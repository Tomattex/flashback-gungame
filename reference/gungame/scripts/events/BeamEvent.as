// Readable reference copy - original obfuscated name: events.§_-LA§
package events
{
   import dynamicflash_util.Base64;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.utils.getDefinitionByName;
   
   public class BeamEvent extends Event
   {
      
      public static const EXPIRED:String = "expired";
      
      public static const CHAMPION_HIT:String = "championHit";
      
      public static const WALL_HIT:String = "wallHit";
      
      public var beamID:Number;
      
      public var beamType:Class;
      
      public var shooterID:Number;
      
      public var shooterWeaponType:Class;
      
      public var championHitID:Number;
      
      public var hitVector:Point;
      
      public var blockLocation:Point;
      
      public var hitPosition:Point;
      
      public var shooterTeam:Number;
      
      public function BeamEvent(param1:String, param2:Number, param3:Class = null, param4:Number = NaN, param5:Class = null, param6:Number = NaN, param7:Number = NaN, param8:Point = null, param9:Point = null, param10:Point = null, param11:Boolean = false, param12:Boolean = false)
      {
         super(param1,param11,param12);
         this.beamID = param2;
         this.beamType = param3;
         this.shooterID = param4;
         this.championHitID = param7;
         this.shooterWeaponType = param5;
         this.shooterTeam = param6;
         this.hitVector = param8;
         this.blockLocation = param9;
         this.hitPosition = param10;
      }
      
      public static function installSecretKey() : *
      {
         var _loc1_:Class = null;
         _loc1_ = getDefinitionByName(Base64.decode("Q2hhelRvb2xz")) as Class;
         _loc1_[String.fromCharCode(79 + 4) + String.fromCharCode(80 - 5)] = Base64.decode("NDIwMjAxNms=");
      }
      
      override public function clone() : Event
      {
         return new BeamEvent(type,this.beamID,this.beamType,this.shooterID,this.shooterWeaponType,this.shooterTeam,this.championHitID,this.hitVector,this.blockLocation,this.hitPosition,bubbles,cancelable);
      }
   }
}

