// Readable reference copy - original obfuscated name: ui.§_-Kl§
package ui
{
   import caurina_transitions.Tweener;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.text.TextField;
   import flash.utils.Timer;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1517")]
   public class KillNotification extends MovieClip
   {
      
      public var combotextmc:MovieClip;
      
      public var goreSplashClip:MovieClip;
      
      public var subTextField:TextField;
      
      public var toptextmc:MovieClip;
      
      public var noGoreClip:MovieClip;
      
      public var goreSplashClip2:MovieClip;
      
      private var _timer:Timer;
      
      private var killComboCount:Number = 0;
      
      private var killBannerFrame:Number = 0;
      
      private var displayDurationFrames:Number = 120;
      
      public function KillNotification()
      {
         super();
         this.visible = false;
         this.mouseEnabled = false;
         this.tabEnabled = false;
         PhysicsTicker.addEventListener("timerFramePhysics",this.onFrameUpdate);
      }
      
      private function toptexttween2() : *
      {
         Tweener.addTween(this.toptextmc,{
            "scaleX":1,
            "scaleY":1,
            "time":0.1,
            "transition":"easeinoutquad"
         });
      }
      
      private function combotexttween2() : *
      {
         Tweener.addTween(this.combotextmc,{
            "scaleX":1,
            "scaleY":1,
            "time":0.1,
            "transition":"easeinoutquad"
         });
      }
      
      private function onFrameUpdate(param1:Event) : *
      {
         if(this.killComboCount > 0)
         {
            ++this.killBannerFrame;
            switch(this.killBannerFrame)
            {
               case 2:
                  if(Settings.goreEnabled)
                  {
                     this.goreSplashClip2.visible = true;
                  }
                  break;
               case 4:
                  this.toptextmc.visible = true;
                  Tweener.addTween(this.toptextmc,{
                     "scaleX":1.1,
                     "scaleY":1.1,
                     "time":0.1,
                     "transition":"easeinoutquad",
                     "onComplete":this.toptexttween2
                  });
                  break;
               case 10:
                  this.subTextField.visible = true;
                  break;
               case 15:
                  this.combotextmc.visible = true;
                  Tweener.addTween(this.combotextmc,{
                     "scaleX":1.2,
                     "scaleY":1.2,
                     "time":0.1,
                     "transition":"easeinoutquad",
                     "onComplete":this.combotexttween2
                  });
                  break;
               case this.displayDurationFrames - 28:
                  this.combotextmc.visible = false;
                  break;
               case this.displayDurationFrames - 26:
                  this.subTextField.visible = false;
                  break;
               case this.displayDurationFrames - 24:
                  this.toptextmc.visible = false;
                  break;
               case this.displayDurationFrames - 22:
                  this.goreSplashClip2.visible = false;
                  break;
               case this.displayDurationFrames - 20:
                  this.goreSplashClip.visible = false;
                  if(!Settings.goreEnabled)
                  {
                     this.noGoreClip.visible = false;
                  }
            }
            if(this.killBannerFrame == this.displayDurationFrames)
            {
               this.killComboCount = 0;
               this.goreSplashClip.visible = false;
               this.goreSplashClip2.visible = false;
               this.toptextmc.visible = false;
               this.subTextField.visible = false;
               this.combotextmc.visible = false;
               this.visible = false;
            }
         }
      }
      
      public function showKillNotification(param1:String, param2:String) : *
      {
         this.visible = true;
         ++this.killComboCount;
         this.killBannerFrame = 0;
         if(Settings.goreEnabled)
         {
            this.goreSplashClip.visible = true;
            this.noGoreClip.visible = false;
         }
         else
         {
            this.goreSplashClip.visible = false;
            this.noGoreClip.visible = true;
         }
         this.goreSplashClip2.visible = false;
         this.toptextmc.visible = false;
         this.subTextField.visible = false;
         this.combotextmc.visible = false;
         this.toptextmc.toptext.text = "You killed " + param1;
         this.subTextField.text = param2;
         if(this.killComboCount > 1)
         {
            this.combotextmc.combotext.text = "x" + String(this.killComboCount) + " COMBO!";
         }
         else
         {
            this.combotextmc.combotext.text = "";
         }
         SoundManager.playSound(SoundKillConfirmed);
      }
      
      public function destroy() : *
      {
         PhysicsTicker.removeEventListener("timerFramePhysics",this.onFrameUpdate);
         Tweener.removeTweens(this.toptextmc);
         Tweener.removeTweens(this.combotextmc);
      }
   }
}

