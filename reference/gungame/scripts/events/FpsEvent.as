// Readable reference copy - original obfuscated name: events.§_-1X§
package events
{
   import flash.events.Event;
   
   public class FpsEvent extends Event
   {
      
      public static const SEND_FPS:String = "sendfps";
      
      public static const NEW_FPS_VALUE:String = "newfpsvalue";
      
      public var fps:Number;
      
      public function FpsEvent(param1:String, param2:Number, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.fps = param2;
      }
      
      override public function clone() : Event
      {
         return new FpsEvent(type,this.fps,bubbles,cancelable);
      }
   }
}

