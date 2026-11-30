// Readable reference copy - original obfuscated name: NotificationManager
package
{
   import caurina_transitions.Tweener;
   import events.*;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class NotificationManager extends Sprite
   {
      
      public static var $stayTime:Number = 4000;
      
      public static var notificationCheckIntervalMs:Number = 500;
      
      public static var notificationSpacing:Number = 4;
      
      public static var $maxItems:Number = 10;
      
      private var notificationItems:Array;
      
      private var _timer:Timer;
      
      public function NotificationManager()
      {
         super();
         this.notificationItems = new Array();
         this._timer = new Timer(notificationCheckIntervalMs);
         this._timer.addEventListener(TimerEvent.TIMER,this.onTimerTick);
         this._timer.start();
         this.mouseChildren = false;
         this.mouseEnabled = false;
      }
      
      public function addKillNotification(param1:String, param2:String, param3:Class, param4:Number, param5:Number) : *
      {
         if(param4 == 1)
         {
            param1 = "<font color=\'#64C5FF\'>" + param1;
         }
         else if(param4 == 2)
         {
            param1 = "<font color=\'#FFB3B5\'>" + param1;
         }
         if(param5 == 1)
         {
            param2 = "<font color=\'#64C5FF\'>" + param2;
         }
         else if(param5 == 2)
         {
            param2 = "<font color=\'#FFB3B5\'>" + param2;
         }
         var _loc7_:NotificationObject = new NotificationObject(param1,param2,param3,false,getTimer() + $stayTime);
         this.notificationItems.push(_loc7_);
         addChild(_loc7_);
         _loc7_.y = (this.notificationItems.length - 1) * (NotificationObject.notificationHeight + notificationSpacing);
      }
      
      public function addFlagNotification(param1:String, param2:String, param3:Number) : *
      {
         var _loc4_:NotificationFlagObject = new NotificationFlagObject(param2,param1,param3,getTimer() + $stayTime);
         this.notificationItems.push(_loc4_);
         addChild(_loc4_);
         _loc4_.y = (this.notificationItems.length - 1) * (NotificationObject.notificationHeight + notificationSpacing);
         if(param2 == "return")
         {
            SoundManager.playSound(flag_returned_all);
         }
         var _loc5_:Number = Number(GameSession.players[GameSession.localPlayerIndex].team);
         if(param2 == "capture" && param3 != _loc5_ && _loc5_ != 0)
         {
            SoundManager.playSound(flag_captured_friendly);
         }
         else if(param2 == "capture" && param3 == _loc5_)
         {
            SoundManager.playSound(flag_captured_enemy);
         }
         if(param2 == "taken")
         {
            SoundManager.playSound(flag_taken_all);
         }
         if(this.notificationItems.length > $maxItems)
         {
            this.removeOldestNotification();
         }
      }
      
      private function onTimerTick(param1:Event) : *
      {
         var _loc2_:* = undefined;
         if(this.notificationItems.length > 0)
         {
            if(this.notificationItems[0].expiryTime < getTimer())
            {
               _loc2_ = this.notificationItems.shift();
               Tweener.addTween(_loc2_,{
                  "alpha":0,
                  "time":notificationCheckIntervalMs / 1000 / 2,
                  "transition":"linear",
                  "onComplete":this.fadeComplete,
                  "onCompleteParams":[_loc2_]
               });
               _loc2_ = null;
            }
         }
      }
      
      private function fadeComplete(param1:*) : *
      {
         this.removeChild(param1);
         param1 = null;
         var _loc2_:* = 0;
         while(_loc2_ < this.notificationItems.length)
         {
            Tweener.addTween(this.notificationItems[_loc2_],{
               "y":_loc2_ * (NotificationObject.notificationHeight + notificationSpacing),
               "time":notificationCheckIntervalMs / 1000 / 2,
               "transition":"linear"
            });
            _loc2_++;
         }
      }
      
      private function removeOldestNotification() : *
      {
         var _loc1_:* = this.notificationItems.shift();
         this.removeChild(_loc1_);
         _loc1_ = null;
         var _loc2_:* = 0;
         while(_loc2_ < this.notificationItems.length)
         {
            this.notificationItems[_loc2_].y = _loc2_ * (NotificationObject.notificationHeight + notificationSpacing);
            _loc2_++;
         }
      }
      
      public function destroy() : *
      {
         this._timer.stop();
         this._timer.removeEventListener(TimerEvent.TIMER,this.onTimerTick);
         this._timer = null;
      }
   }
}

