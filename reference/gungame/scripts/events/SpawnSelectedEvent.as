// Readable reference copy - original obfuscated name: events.§_-3K§
package events
{
   import flash.events.Event;
   import flash.geom.Point;
   
   public class SpawnSelectedEvent extends Event
   {
      
      public static const SPAWN_SELECTED:String = "spawnSelected";
      
      public var position:Point;
      
      public function SpawnSelectedEvent(param1:String, param2:Point, param3:Boolean = true, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.position = param2;
      }
      
      override public function clone() : Event
      {
         return new SpawnSelectedEvent(type,this.position,bubbles,cancelable);
      }
   }
}

