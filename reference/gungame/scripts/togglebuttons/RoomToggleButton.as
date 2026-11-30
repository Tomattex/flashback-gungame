// Readable reference copy - original obfuscated name: §_-3V§.§_-Ql§
package togglebuttons
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1502")]
   public class RoomToggleButton extends MovieClip
   {
      
      public var toggleOnLabel:TextField;
      
      public var toggleOffLabel:TextField;
      
      public var button:ToggleStateButton;
      
      public function RoomToggleButton(param1:String, param2:Boolean = true)
      {
         super();
         this.button = new ToggleStateButton(param2);
         this.updateText(param1);
         this.setToggleOn(param2);
         addChild(this.button);
         this.toggleOnLabel.mouseEnabled = false;
         this.toggleOffLabel.mouseEnabled = false;
         setChildIndex(this.toggleOnLabel,this.numChildren - 1);
         setChildIndex(this.toggleOffLabel,this.numChildren - 1);
      }
      
      public function updateText(param1:String) : *
      {
         this.toggleOnLabel.text = param1;
         this.toggleOffLabel.text = param1;
      }
      
      public function setToggleOn(param1:Boolean) : *
      {
         this.button.setToggleOn(param1);
         if(param1)
         {
            this.toggleOnLabel.visible = true;
            this.toggleOffLabel.visible = false;
         }
         else
         {
            this.toggleOnLabel.visible = false;
            this.toggleOffLabel.visible = true;
         }
      }
   }
}

