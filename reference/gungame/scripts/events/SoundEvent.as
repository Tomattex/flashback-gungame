// Readable reference copy - original obfuscated name: events.§_-Ar§
package events
{
   import flash.events.Event;
   import flash.geom.Point;
   
   public class SoundEvent extends Event
   {
      
      public static const START_SOUND:String = "startSound";
      
      public static const STOP_SOUND:String = "stopSound";
      
      public static const MOVE_SOUND:String = "moveSound";
      
      public var soundClass:Class;
      
      public var soundPosition:Point;
      
      public var soundIdentifier:String;
      
      public var loop:Boolean;
      
      public var expiryTime:Number;
      
      public var soundVolume:Number;
      
      public var allowRestartSameId:Boolean;
      
      public function SoundEvent(param1:String, param2:Class = null, param3:Point = null, param4:String = null, param5:Boolean = false, param6:Number = NaN, param7:Number = 1, param8:Boolean = true, param9:Boolean = true, param10:Boolean = false)
      {
         super(param1,param9,param10);
         this.soundClass = param2;
         this.soundPosition = param3;
         this.soundIdentifier = param4;
         this.loop = param5;
         this.expiryTime = param6;
         this.soundVolume = param7;
         this.allowRestartSameId = param8;
      }
      
      override public function clone() : Event
      {
         return new SoundEvent(type,this.soundClass,this.soundPosition,this.soundIdentifier,this.loop,this.expiryTime,this.soundVolume,this.allowRestartSameId,bubbles,cancelable);
      }
   }
}

