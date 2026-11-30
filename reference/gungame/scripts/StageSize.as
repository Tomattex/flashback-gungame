// Readable reference copy - original obfuscated name: §_-9G§
package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class StageSize extends MovieClip
   {
      
      public static var stageWidth:Number = 850;
      
      public static var stageHeight:Number = 600;
      
      public static var fullStageHeight:Number = 600;
      
      public static var playAreaHeight:Number = 500;
      
      public static var isResizeAllowed:Boolean = false;
      
      private static var staticDispatcher:EventDispatcher = new EventDispatcher();
      
      public function StageSize()
      {
         super();
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
      }
      
      public static function addEventListener(param1:String, param2:Function, param3:Boolean = false, param4:int = 0, param5:Boolean = false) : void
      {
         staticDispatcher.addEventListener(param1,param2,param3,param4,param5);
      }
      
      public static function removeEventListener(param1:String, param2:Function, param3:Boolean = false) : void
      {
         staticDispatcher.removeEventListener(param1,param2,param3);
      }
      
      public static function dispatchEvent(param1:Event) : Boolean
      {
         return staticDispatcher.dispatchEvent(param1);
      }
      
      public static function hasEventListener(param1:String) : Boolean
      {
         return staticDispatcher.hasEventListener(param1);
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         if(isResizeAllowed)
         {
            this.updateStageSize();
         }
         stage.addEventListener(Event.RESIZE,this.onStageResized);
      }
      
      private function onStageResized(param1:Event) : *
      {
         if(isResizeAllowed)
         {
            this.updateStageSize();
            staticDispatcher.dispatchEvent(new Event("stageResized"));
         }
      }
      
      private function updateStageSize() : *
      {
         stageWidth = stage.stageWidth;
         stageHeight = stage.stageHeight;
         fullStageHeight = stageHeight;
         playAreaHeight = stageHeight - 100;
      }
   }
}

