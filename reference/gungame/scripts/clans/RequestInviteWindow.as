// Readable reference copy - original obfuscated name: §_-7V§.§_-Ms§
package clans
{
   import mainmenu.CloseButton;
   import dialogs.OptionButton;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2095")]
   public class RequestInviteWindow extends MovieClip
   {
      
      public var requesttext:TextField;
      
      public var returnbutton:CloseButton;
      
      private var _requestButton:OptionButton;
      
      private var lastValidInputText:String;
      
      public function RequestInviteWindow()
      {
         super();
         this._requestButton = new OptionButton("green","Request Invite",true);
         addChild(this._requestButton);
         this._requestButton.addEventListener(MouseEvent.CLICK,this.onRequestInviteClicked);
         this._requestButton.x = -75;
         this._requestButton.y = 104;
         this.returnbutton.addEventListener(MouseEvent.CLICK,this.returnClicked);
         this.requesttext.addEventListener(Event.CHANGE,this.onLimitedTextChange);
         this.requesttext.text = "";
      }
      
      private function returnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("returnClicked"));
      }
      
      private function onRequestInviteClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("requestClicked"));
      }
      
      private function onLimitedTextChange(param1:Event) : *
      {
         if(this.requesttext.textHeight > 150)
         {
            this.requesttext.text = this.lastValidInputText;
         }
         else
         {
            this.lastValidInputText = this.requesttext.text;
         }
      }
   }
}

