// Readable reference copy - original obfuscated name: §_-bc§.§_-KX§
package dialogs
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1013")]
   public class MessageBox extends MovieClip
   {
      
      public var maintext:TextField;
      
      public var titleText:TextField;
      
      private var messageBoxButton:*;
      
      public var id:Number;
      
      public function MessageBox(param1:String, param2:String, param3:String, param4:Boolean, param5:Number = -1)
      {
         super();
         this.setUp(param1,param2,param3,param4);
         this.id = param5;
         this.tabEnabled = false;
         this.tabChildren = false;
      }
      
      private function setUp(param1:String, param2:String, param3:String, param4:Boolean) : *
      {
         this.titleText.text = param1;
         this.maintext.text = param2;
         if(param4)
         {
            this.messageBoxButton = new OptionButton("green",param3);
         }
         else
         {
            this.messageBoxButton = new OptionButton("red",param3);
         }
         this.messageBoxButton.x = 141;
         this.messageBoxButton.y = 182;
         addChild(this.messageBoxButton);
         this.messageBoxButton.addEventListener(MouseEvent.CLICK,this.buttonClicked);
      }
      
      private function buttonClicked(param1:Event) : *
      {
         dispatchEvent(new Event("buttonClicked"));
      }
   }
}

