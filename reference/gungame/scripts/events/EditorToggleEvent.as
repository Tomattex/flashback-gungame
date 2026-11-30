// Readable reference copy - original obfuscated name: events.§_-3q§
package events
{
   import flash.events.Event;
   
   public class EditorToggleEvent extends Event
   {
      
      public static const EDITOR_OPENED:String = "editorOpened";
      
      public static const EDITOR_CLOSED:String = "editorClosed";
      
      public function EditorToggleEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
      
      override public function clone() : Event
      {
         return new EditorToggleEvent(type,bubbles,cancelable);
      }
   }
}

