// Readable reference copy - original obfuscated name: §_-Dk§.§_-dA§
package choicedialog
{
   import dialogs.OptionButton;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol772")]
   public class TwoButtonMessageBox extends MovieClip
   {
      
      public var maintext:TextField;
      
      public var titleText:TextField;
      
      private var leftOptionButton:*;
      
      private var rightOptionButton:*;
      
      public var id:Number;
      
      public function TwoButtonMessageBox(param1:String, param2:String, param3:String, param4:String, param5:Boolean, param6:Boolean, param7:Number = -1)
      {
         super();
         this.setUp(param1,param2,param3,param4,param5,param6);
         this.id = param7;
         this.tabEnabled = false;
         this.tabChildren = false;
      }
      
      private function setUp(param1:String, param2:String, param3:String, param4:String, param5:Boolean, param6:Boolean) : *
      {
         this.titleText.text = param1;
         this.maintext.text = param2;
         if(param5)
         {
            this.leftOptionButton = new OptionButton("green",param3);
         }
         else
         {
            this.leftOptionButton = new OptionButton("red",param3);
         }
         this.leftOptionButton.x = 32;
         this.leftOptionButton.y = 132;
         addChild(this.leftOptionButton);
         if(param6)
         {
            this.rightOptionButton = new OptionButton("green",param4);
         }
         else
         {
            this.rightOptionButton = new OptionButton("red",param4);
         }
         this.rightOptionButton.x = 162;
         this.rightOptionButton.y = 132;
         addChild(this.rightOptionButton);
         this.leftOptionButton.addEventListener(MouseEvent.CLICK,this.leftClicked);
         this.rightOptionButton.addEventListener(MouseEvent.CLICK,this.rightClicked);
      }
      
      private function leftClicked(param1:Event) : *
      {
         dispatchEvent(new Event("leftClicked"));
      }
      
      private function rightClicked(param1:Event) : *
      {
         dispatchEvent(new Event("rightClicked"));
      }
   }
}

