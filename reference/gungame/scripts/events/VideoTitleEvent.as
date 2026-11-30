// Readable reference copy - original obfuscated name: events.§_-4N§
package events
{
   import flash.events.Event;
   
   public class VideoTitleEvent extends Event
   {
      
      public static const GOT_TITLE:String = "got_title";
      
      public var title:String;
      
      public function VideoTitleEvent(param1:String, param2:String, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.title = param2;
      }
      
      override public function clone() : Event
      {
         return new VideoTitleEvent(type,this.title,bubbles,cancelable);
      }
   }
}

