// Readable reference copy - original obfuscated name: ui.§_-Cr§
package ui
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol863")]
   public class MatchCurrencyDisplay extends MovieClip
   {
      
      public var shopbutton1:MenuButton;
      
      public var matchCurrencyText:TextField;
      
      private var displayedMatchCurrency:Number = 0;
      
      public function MatchCurrencyDisplay()
      {
         super();
         addEventListener(Event.ENTER_FRAME,this.onFrameUpdate);
         this.tabEnabled = false;
         this.tabChildren = false;
      }
      
      private function onFrameUpdate(param1:Event) : *
      {
         if(GameSession.players[GameSession.localPlayerIndex].matchCurrency != this.displayedMatchCurrency)
         {
            this.displayedMatchCurrency = GameSession.players[GameSession.localPlayerIndex].matchCurrency;
            this.matchCurrencyText.text = "$" + String(this.displayedMatchCurrency);
         }
      }
      
      public function destroy() : *
      {
         removeEventListener(Event.ENTER_FRAME,this.onFrameUpdate);
      }
   }
}

