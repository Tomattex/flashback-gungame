// Readable reference copy - original obfuscated name: §_-b7§
package
{
   import caurina_transitions.Tweener;
   import events.*;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1389")]
   public class LoginBox extends MovieClip
   {
      
      public static var loginTweenTransition:String = "easeinoutback";
      
      public static var loginTweenTime:Number = 0.7;
      
      public var switchLoginModeButton:MenuButton;
      
      public var accounts:MovieClip;
      
      public var guests:MovieClip;
      
      public var loginModeLabel:MovieClip;
      
      private var activeState:String = "guests";
      
      public function LoginBox(param1:Boolean)
      {
         super();
         this.accounts.loginbutton.addEventListener(MouseEvent.CLICK,this.onLoginClicked);
         this.guests.guestbutton.addEventListener(MouseEvent.CLICK,this.onPlayAsGuestClicked);
         this.accounts.loginbutton.addEventListener(MouseEvent.ROLL_OVER,SoundManager.playMenuRollOverSound);
         this.guests.guestbutton.addEventListener(MouseEvent.ROLL_OVER,SoundManager.playMenuRollOverSound);
         this.guests.guesttext.addEventListener(KeyboardEvent.KEY_DOWN,this.onGuestNameKeyDown);
         this.accounts.passwordtext.addEventListener(KeyboardEvent.KEY_DOWN,this.onPasswordKeyDown);
         this.guests.guesttext.addEventListener(Event.CHANGE,this.playTypingClick);
         this.accounts.usernametext.addEventListener(Event.CHANGE,this.playTypingClick);
         this.accounts.passwordtext.addEventListener(Event.CHANGE,this.playTypingClick);
         this.switchLoginModeButton.addEventListener(MouseEvent.CLICK,this.onSwitchLoginModeClicked);
         if(param1)
         {
            this.accounts.y = 183;
            this.guests.y = 562;
            this.activeState = "accounts";
         }
      }
      
      private function playTypingClick(param1:Event) : *
      {
         SoundManager.playSound(subtleClick1);
      }
      
      private function onGuestNameKeyDown(param1:KeyboardEvent) : *
      {
         if(param1.keyCode == 13)
         {
            this.onPlayAsGuestClicked(null);
         }
      }
      
      private function onPasswordKeyDown(param1:KeyboardEvent) : *
      {
         if(param1.keyCode == 13)
         {
            this.onLoginClicked(null);
         }
      }
      
      private function onSwitchLoginModeClicked(param1:MouseEvent) : *
      {
         if(this.activeState == "guests")
         {
            this.activeState = "accounts";
            Tweener.addTween(this.accounts,{
               "y":183,
               "time":loginTweenTime,
               "transition":loginTweenTransition
            });
            Tweener.addTween(this.guests,{
               "y":562,
               "time":loginTweenTime,
               "transition":loginTweenTransition
            });
         }
         else
         {
            this.activeState = "guests";
            Tweener.addTween(this.accounts,{
               "y":562,
               "time":loginTweenTime,
               "transition":loginTweenTransition
            });
            Tweener.addTween(this.guests,{
               "y":205,
               "time":loginTweenTime,
               "transition":loginTweenTransition
            });
         }
         Tweener.addTween(this.loginModeLabel,{
            "alpha":0,
            "time":loginTweenTime / 3,
            "transition":"linear",
            "onComplete":this.fadeInLoginModeLabel
         });
      }
      
      private function fadeInLoginModeLabel() : *
      {
         Tweener.addTween(this.loginModeLabel,{
            "alpha":1,
            "time":loginTweenTime / 3,
            "transition":"linear"
         });
      }
      
      private function onLoginClicked(param1:MouseEvent) : *
      {
         if(this.accounts.usernametext.text != "" && this.accounts.passwordtext.text != "")
         {
            this.disableLoginButton();
            dispatchEvent(new LoginEvent(LoginEvent.LOGIN_PRESSED,this.accounts.usernametext.text,this.accounts.passwordtext.text,"","",this.accounts.rememberbox.on));
            SoundManager.playSound(click1);
         }
      }
      
      private function onPlayAsGuestClicked(param1:MouseEvent) : *
      {
         if(this.guests.guesttext.text != "")
         {
            dispatchEvent(new LoginEvent(LoginEvent.GUEST_PRESSED,"","",this.guests.guesttext.text));
            SoundManager.playSound(click1);
         }
      }
      
      public function disableLoginButton() : *
      {
         this.accounts.loginbutton.mouseEnabled = false;
      }
      
      public function buttonReset() : *
      {
         this.accounts.loginbutton.mouseEnabled = true;
      }
   }
}

