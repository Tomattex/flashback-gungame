// Readable reference copy - original obfuscated name: §_-V2§.§_-cM§
package gamemodes
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1583")]
   public class ReadyStatusPanel extends MovieClip
   {
      
      public var toptext:TextField;
      
      public var readyPanelAltText:TextField;
      
      public var subTextField:TextField;
      
      public function ReadyStatusPanel()
      {
         super();
      }
      
      public function setUp(param1:Boolean, param2:Boolean, param3:Boolean) : *
      {
         this.visible = true;
         if(param1)
         {
            this.visible = false;
         }
         else if(param2)
         {
            this.showAltTextState();
         }
         else if(param3)
         {
            this.showReadyState();
         }
         else
         {
            this.showNotReadyState();
         }
      }
      
      public function showReadyState() : *
      {
         this.subTextField.text = "You are ready!";
         this.subTextField.visible = true;
         this.toptext.visible = true;
         this.readyPanelAltText.visible = false;
      }
      
      public function showNotReadyState() : *
      {
         this.subTextField.text = "Press F to mark yourself as ready";
         this.subTextField.visible = true;
         this.toptext.visible = true;
         this.readyPanelAltText.visible = false;
      }
      
      public function showAltTextState() : *
      {
         this.subTextField.visible = false;
         this.toptext.visible = false;
         this.readyPanelAltText.visible = true;
      }
   }
}

