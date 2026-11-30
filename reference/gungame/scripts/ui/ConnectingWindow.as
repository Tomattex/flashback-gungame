// Readable reference copy - original obfuscated name: ui.ConnectingWindow
package ui
{
   import dialogs.OptionButton;
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1218")]
   public class ConnectingWindow extends MovieClip
   {
      
      public var biggertext:TextField;
      
      public var statustext:TextField;
      
      public var backbutton:OptionButton;
      
      public function ConnectingWindow()
      {
         super();
         this.backbutton = new OptionButton("red","Cancel");
         this.backbutton.x = 385;
         this.backbutton.y = 393;
         addChild(this.backbutton);
      }
   }
}

