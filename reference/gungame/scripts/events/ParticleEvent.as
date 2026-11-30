// Readable reference copy - original obfuscated name: events.§_-42§
package events
{
   import flash.events.Event;
   import flash.geom.Point;
   
   public class ParticleEvent extends Event
   {
      
      public static const START_PARTICLE:String = "startParticle";
      
      public static const STOP_PARTICLE:String = "stopParticle";
      
      public static const MOVE_PARTICLE:String = "moveParticle";
      
      public static const DELETE_PARTICLE:String = "deleteParticle";
      
      public var particleClass:Class;
      
      public var particlePosition:Point;
      
      public var particleIdentifier:String;
      
      public var particleVelocity:Point;
      
      public var particleLevel:Number;
      
      public function ParticleEvent(param1:String, param2:Number, param3:Class = null, param4:Point = null, param5:String = null, param6:Point = null, param7:Boolean = true, param8:Boolean = false)
      {
         super(param1,param7,param8);
         this.particleLevel = param2;
         this.particleClass = param3;
         this.particlePosition = param4;
         this.particleIdentifier = param5;
         this.particleVelocity = param6;
      }
      
      override public function clone() : Event
      {
         return new ParticleEvent(type,this.particleLevel,this.particleClass,this.particlePosition,this.particleIdentifier,this.particleVelocity,bubbles,cancelable);
      }
   }
}

