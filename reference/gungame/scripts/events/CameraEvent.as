// Readable reference copy - original obfuscated name: events.§_-45§
package events
{
   import flash.events.Event;
   import flash.geom.Point;
   
   public class CameraEvent extends Event
   {
      
      public static const CAMERA_MOVED:String = "cameraMoved";
      
      public var position:Point;
      
      public function CameraEvent(param1:String, param2:Point, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.position = param2;
      }
      
      override public function clone() : Event
      {
         return new CameraEvent(type,this.position,bubbles,cancelable);
      }
   }
}

