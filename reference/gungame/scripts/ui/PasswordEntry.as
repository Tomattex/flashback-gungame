// Readable reference copy - original obfuscated name: ui.PasswordEntry
package ui
{
   import dialogs.OptionButton;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1213")]
   public class PasswordEntry extends MovieClip
   {
      
      public var passwordlabel:TextField;
      
      public var passwordtext:TextField;
      
      public var backbutton:OptionButton;
      
      public var continuebutton:OptionButton;
      
      public function PasswordEntry()
      {
         super();
         this.backbutton = new OptionButton("red","Back");
         this.backbutton.x = 306;
         this.backbutton.y = 393;
         addChild(this.backbutton);
         this.continuebutton = new OptionButton("green","Connect");
         this.continuebutton.x = 464;
         this.continuebutton.y = 393;
         addChild(this.continuebutton);
         this.passwordtext.addEventListener(Event.CHANGE,this.playTypingClick);
      }
      
      private function playTypingClick(param1:Event) : *
      {
         SoundManager.playSound(subtleClick1);
      }
   }
}

