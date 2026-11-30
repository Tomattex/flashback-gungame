// Readable reference copy - original obfuscated name: RegisterBox
package
{
   import mainmenu.CloseButton;
   import dialogs.OptionButton;
   import events.LoginEvent;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol957")]
   public class RegisterBox extends MovieClip
   {
      
      public var registerUsernameText:TextField;
      
      public var warning2:TextField;
      
      public var registerPasswordText:TextField;
      
      public var warning1:TextField;
      
      public var closeXButton:CloseButton;
      
      public var registerConfirmPasswordText:TextField;
      
      public var registerEmailText:TextField;
      
      public var rememberbox:ToggleCheckbox;
      
      public var statustext:TextField;
      
      private var registerButton:OptionButton;
      
      public function RegisterBox()
      {
         super();
         this.registerButton = new OptionButton("green","Register");
         this.registerButton.x = 24;
         this.registerButton.y = 151;
         addChild(this.registerButton);
         this.registerButton.addEventListener(MouseEvent.CLICK,this.onRegisterClicked);
         this.closeXButton.addEventListener(MouseEvent.CLICK,this.onCloseXClicked);
         this.warning1.visible = false;
         this.warning2.visible = false;
         this.registerUsernameText.addEventListener(Event.CHANGE,this.playTypingClick);
         this.registerEmailText.addEventListener(Event.CHANGE,this.playTypingClick);
         this.registerPasswordText.addEventListener(Event.CHANGE,this.playTypingClick);
         this.registerConfirmPasswordText.addEventListener(Event.CHANGE,this.playTypingClick);
         this.rememberbox.on = true;
      }
      
      private function onRegisterClicked(param1:MouseEvent) : *
      {
         if(Boolean(this.registerUsernameText.text) && Boolean(this.registerPasswordText.text) && this.registerPasswordText.text == this.registerConfirmPasswordText.text)
         {
            dispatchEvent(new LoginEvent(LoginEvent.REGISTER_PRESSED,this.registerUsernameText.text,this.registerPasswordText.text,"",this.registerEmailText.text,this.rememberbox.on));
         }
         else if(this.registerPasswordText.text != this.registerConfirmPasswordText.text)
         {
            this.showStatusMessage("Password don\'t match! Please re-enter",true);
         }
         else if(!this.registerUsernameText.text || !this.registerPasswordText.text || !this.registerConfirmPasswordText.text)
         {
            this.showStatusMessage("Username or password left blank!",true);
         }
      }
      
      private function onCloseXClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("closeClicked"));
      }
      
      public function showStatusMessage(param1:String, param2:Boolean = false) : *
      {
         this.statustext.text = param1;
         if(param2)
         {
            this.warning1.visible = true;
            this.warning2.visible = true;
         }
         else
         {
            this.warning1.visible = false;
            this.warning2.visible = false;
         }
      }
      
      private function playTypingClick(param1:Event) : *
      {
         SoundManager.playSound(subtleClick1);
      }
   }
}

