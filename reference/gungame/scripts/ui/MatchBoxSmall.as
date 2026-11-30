// Readable reference copy - original obfuscated name: ui.MatchBoxSmall
package ui
{
   import caurina_transitions.Tweener;
   import flash.display.MovieClip;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.utils.Timer;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1244")]
   public class MatchBoxSmall extends MovieClip
   {
      
      public var textfield:TextField;
      
      private var _timer:Timer;
      
      private var countdownSecondsLeft:Number;
      
      private var isNewRoundCountdown:Boolean;
      
      private var countdownLabel:String;
      
      public function MatchBoxSmall()
      {
         super();
         this.visible = false;
         this.mouseChildren = false;
         this.mouseEnabled = false;
      }
      
      public function showWaitingForPlayers() : *
      {
         this.textfield.text = "Waiting for players";
         this.slideIn();
      }
      
      private function slideIn() : *
      {
         this.alpha = 0;
         this.visible = true;
         this.y = 0;
         Tweener.removeTweens(this);
         Tweener.addTween(this,{
            "y":55,
            "alpha":1,
            "time":0.5,
            "transition":"easeInOutBack"
         });
      }
      
      public function hide() : *
      {
         var tweenOver:Function = null;
         tweenOver = function():*
         {
            this.visible = false;
         };
         Tweener.removeTweens(this);
         Tweener.addTween(this,{
            "y":0,
            "alpha":0,
            "time":0.5,
            "transition":"easeInOutBack",
            "onComplete":tweenOver
         });
         this.stopCountdownTimer();
      }
      
      public function startCountdown(param1:Number, param2:Boolean, param3:String = "") : *
      {
         this.isNewRoundCountdown = param2;
         this.countdownLabel = param3;
         this.stopCountdownTimer();
         if(this.visible == false)
         {
            this.slideIn();
         }
         this.countdownSecondsLeft = param1;
         this._timer = new Timer(1000,param1);
         this._timer.addEventListener(TimerEvent.TIMER,this.onCountdownTick);
         this._timer.start();
         if(this.isNewRoundCountdown)
         {
            this.textfield.text = "New round in " + String(this.countdownSecondsLeft);
         }
         else
         {
            this.textfield.text = this.countdownLabel + " - " + ChazTools.secondsToTimeString(this.countdownSecondsLeft);
         }
      }
      
      private function onCountdownTick(param1:TimerEvent) : *
      {
         --this.countdownSecondsLeft;
         if(this.isNewRoundCountdown)
         {
            this.textfield.text = "New round in " + String(this.countdownSecondsLeft);
         }
         else
         {
            this.textfield.text = this.countdownLabel + " - " + ChazTools.secondsToTimeString(this.countdownSecondsLeft);
         }
      }
      
      private function stopCountdownTimer() : *
      {
         if(this._timer)
         {
            this._timer.stop();
            this._timer.removeEventListener(TimerEvent.TIMER,this.onCountdownTick);
            this._timer = null;
         }
      }
      
      public function destroy() : *
      {
         this.stopCountdownTimer();
      }
   }
}

